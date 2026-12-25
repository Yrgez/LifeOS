import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:catenna/core/app_log.dart';
import 'package:catenna/core/reminders.dart';
import 'package:catenna/data/file_source.dart';
import 'package:catenna/data/folder_backup_storage.dart';
import 'package:catenna/data/health_connect_source.dart';
import 'package:catenna/data/local_reminder_scheduler.dart';
import 'package:catenna/data/system_file_source.dart';
import 'package:catenna/security/biometric_authenticator.dart';
import 'package:catenna/security/local_auth_authenticator.dart';
import 'package:catenna/security/secure_key_store.dart';

/// Адаптеры плагинов — единственные места, которые знают о плагинах. Здесь проверяется их сторона:
/// что уходит в канал (имена методов и аргументов совпадают с обработчиками в Java), как разбирается ответ,
/// как ошибки плагина становятся исходами приложения. Нативная сторона проверяется на Android (integration_test).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Перехват канала: запоминает вызовы, отвечает [reply].
  List<MethodCall> mockChannel(String name, Object? Function(MethodCall) reply) {
    final calls = <MethodCall>[];
    final ch = MethodChannel(name);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(ch, (call) async {
      calls.add(call);
      return reply(call);
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(ch, null));
    return calls;
  }

  String java(String path) => File(path).readAsStringSync();

  group('папка копий (канал catenna/backup_folder)', () {
    const javaPath = 'packages/backup_folder/android/src/main/java/dev/catenna/backup_folder/BackupFolderPlugin.java';

    test('каждый вызов — метод, который обрабатывает Java, с её именами аргументов; ответ разбирается', () async {
      final calls = mockChannel('catenna/backup_folder', (call) => switch (call.method) {
            'pickFolder' => 'content://tree/backups',
            'hasAccess' => true,
            'folderName' => 'Backups',
            'writeFile' => 'doc-1',
            'listFiles' => [
                {'id': 'doc-1', 'name': 'catenna-backup-2026-11-20-1200.catenna', 'modified': 1700000000000, 'size': 42},
              ],
            'saveAs' => true,
            _ => null,
          });
      const s = FolderBackupStorage();
      final bytes = Uint8List.fromList([1, 2, 3]);
      expect(await s.pickFolder(), 'content://tree/backups');
      expect(await s.hasAccess('f'), isTrue);
      expect(await s.folderName('f'), 'Backups');
      await s.write('f', 'a.catenna', bytes);
      final list = await s.list('f');
      expect((list.single.id, list.single.name), ('doc-1', 'catenna-backup-2026-11-20-1200.catenna'));
      await s.delete('f', 'doc-1');
      await s.release('f');
      expect(await s.saveAs('events.csv', bytes, 'text/csv'), isTrue);

      final src = java(javaPath);
      for (final c in calls) {
        expect(src, contains('case "${c.method}"'), reason: 'Java не обрабатывает ${c.method}');
        for (final k in (c.arguments as Map<Object?, Object?>? ?? const {}).keys) {
          expect(src, contains('argument("$k")'), reason: '${c.method}: Java не читает аргумент $k');
        }
      }
      expect([for (final c in calls) c.method], ['pickFolder', 'hasAccess', 'folderName', 'writeFile', 'listFiles', 'deleteFile', 'releaseFolder', 'saveAs']);
      // ключи ответа listFiles — те, что кладёт Java
      for (final k in ['id', 'name', 'modified', 'size']) {
        expect(src, contains('put("$k"'));
      }
    });

    test('отказ доступа и отмена — false, а не ошибка', () async {
      mockChannel('catenna/backup_folder', (_) => null);
      const s = FolderBackupStorage();
      expect(await s.hasAccess('f'), isFalse);
      expect(await s.saveAs('x', Uint8List(0), 'text/plain'), isFalse);
      expect(await s.list('f'), isEmpty);
    });
  });

  group('выбор файла (канал catenna/backup_folder)', () {
    const files = SystemFileSource(maxBytes: 100);

    test('имя и содержимое приходят из канала, предел уходит в Java; отмена — null', () async {
      Object? reply = {'name': 'Выписка.csv', 'bytes': Uint8List.fromList([1, 2, 3])};
      final calls = mockChannel('catenna/backup_folder', (_) => reply);
      final f = (await files.pickFile())!;
      expect(f.name, 'Выписка.csv');
      expect(f.bytes, [1, 2, 3]);
      expect(calls.single.method, 'openFile');
      expect(calls.single.arguments, {'maxBytes': 100});
      final src = java('packages/backup_folder/android/src/main/java/dev/catenna/backup_folder/BackupFolderPlugin.java');
      expect(src, allOf(contains('case "openFile"'), contains('argument("maxBytes")'), contains('put("name"'), contains('put("bytes"'), contains('"too_large"')));
      // файл не попадает на диск телефона: там он остался бы открытым и при зашифрованной базе
      expect(src, isNot(contains('FileOutputStream')));
      reply = null;
      expect(await files.pickFile(), isNull);
    });

    test('слишком большой файл — свой отказ, прочие ошибки доходят как есть', () async {
      var code = 'too_large';
      mockChannel('catenna/backup_folder', (_) => throw PlatformException(code: code));
      await expectLater(files.pickFile(), throwsA(isA<FileTooLargeException>()));
      code = 'io';
      await expectLater(files.pickFile(), throwsA(isA<PlatformException>()));
    });
  });

  group('напоминания (канал catenna/local_reminders)', () {
    test('расписание уходит целиком, с id и временем; методы и поля — те, что читает Java', () async {
      final calls = mockChannel('catenna/local_reminders', (call) => call.method == 'replaceAll' ? null : true);
      const s = LocalReminderScheduler();
      expect(s.supported, isTrue);
      expect(await s.permitted(), isTrue);
      expect(await s.requestPermission(openSettings: true), isTrue);
      final at = DateTime(2026, 11, 20, 21);
      await s.replaceAll([ReminderPlan(at, 'Catenna', 'How was the day?', 'checkin'), ReminderPlan(at.add(const Duration(days: 1)), 'T', 'B', 'bill')]);
      final items = ((calls.last.arguments as Map<Object?, Object?>)['items']! as List<Object?>).cast<Map<Object?, Object?>>();
      expect([for (final i in items) i['id']], [7000, 7001]);
      expect(items.first['at'], at.millisecondsSinceEpoch);

      final src = java('packages/local_reminders/android/src/main/java/dev/catenna/local_reminders/LocalRemindersPlugin.java');
      for (final c in calls) {
        expect(src, contains('case "${c.method}"'));
      }
      expect(src, allOf(contains('argument("items")'), contains('argument("openSettings")')));
      for (final k in items.first.keys) {
        expect(src, contains('m.get("$k")'));
      }
    });
  });

  group('хранилище ключей', () {
    test('запись, чтение, удаление', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final k = SecureKeyStore();
      expect(await k.read('db_key'), isNull);
      await k.write('db_key', 'secret');
      expect(await k.read('db_key'), 'secret');
      await k.delete('db_key');
      expect(await k.read('db_key'), isNull);
    });
  });

  group('биометрия', () {
    test('ответы и ошибки плагина → исходы приложения; причина — в журнале', () async {
      AppLog.reset();
      final auth = _FakeLocalAuth();
      final a = LocalAuthAuthenticator(auth: auth);
      expect(await a.isAvailable(), isTrue);
      auth.supported = StateError('no activity');
      expect(await a.isAvailable(), isFalse);
      auth.result = PlatformException(code: auth_error.notAvailable);
      expect(await a.authenticate('r'), AuthOutcome.failed); // не узнали, есть ли защита, — не открываем
      auth.supported = false;
      expect(await a.authenticate('r'), AuthOutcome.notAvailable);
      auth.supported = true;

      auth.result = true;
      expect(await a.authenticate('r'), AuthOutcome.success);
      auth.result = false;
      expect(await a.authenticate('r'), AuthOutcome.cancelled);
      for (final (code, outcome) in [
        // защита экрана на месте: это сбой датчика, а не её отсутствие — приложение должно остаться закрытым
        (auth_error.notAvailable, AuthOutcome.failed),
        (auth_error.notEnrolled, AuthOutcome.failed),
        (auth_error.passcodeNotSet, AuthOutcome.failed),
        (auth_error.lockedOut, AuthOutcome.lockedOut),
        (auth_error.permanentlyLockedOut, AuthOutcome.lockedOut),
        ('Something', AuthOutcome.failed),
      ]) {
        auth.result = PlatformException(code: code);
        expect(await a.authenticate('r'), outcome, reason: code);
      }
      auth.result = StateError('boom');
      expect(await a.authenticate('r'), AuthOutcome.failed);
      expect(auth.reasons.toSet(), {'r'});
      // системное окно: свои тексты плагина — по-английски, поэтому заголовок — имя приложения, а его окно об ошибке не показывается
      final window = auth.messages.whereType<AndroidAuthMessages>().single;
      expect((window.signInTitle, window.biometricHint), ('Catenna', ''));
      expect(auth.options!.useErrorDialogs, isFalse);
      expect(AppLog.export(), allOf(contains('code=LockedOut'), contains('unexpected authentication error')));
    });
  });

  group('Health Connect: разбор записей', () {
    final day = DateTime(2026, 11, 18);
    // Поля — как их кладёт HealthPlugin.kt: source_id всегда пустой, источник называет только source_name.
    // Разбор — настоящий, плагина: выдуманная точка (с заполненным sourceId) однажды скрыла ошибку в расчёте калорий.
    HealthDataPoint point(HealthDataType type, HealthValue v, DateTime from, DateTime to, {String source = 'com.sec.android.app.shealth'}) =>
        HealthDataPoint.fromHealthDataPoint(type, {
          'uuid': '${type.name}-${from.microsecondsSinceEpoch}-$source',
          if (v is NumericHealthValue) 'value': v.numericValue,
          if (v is NutritionHealthValue) 'protein': v.protein,
          'date_from': from.millisecondsSinceEpoch,
          'date_to': to.millisecondsSinceEpoch,
          'source_id': '',
          'source_name': source,
          'recording_method': 1,
        });
    NumericHealthValue n(num v) => NumericHealthValue(numericValue: v);

    test('поля источника — как в установленной версии плагина', () {
      final config = File('.dart_tool/package_config.json').readAsStringSync();
      final root = RegExp(r'"rootUri":\s*"(file://[^"]*/health-[\d.]+)"').firstMatch(config)!.group(1)!;
      final kt = File.fromUri(Uri.parse('$root/android/src/main/kotlin/cachet/plugins/health/HealthPlugin.kt')).readAsStringSync();
      expect(RegExp(r'"source_id" to (?!"")').hasMatch(kt), isFalse, reason: 'плагин стал заполнять source_id — пересмотреть HealthConnectSource');
      expect(kt, contains('response[StepsRecord.COUNT_TOTAL] ?: 0L')); // «нет записей» → 0
    });

    test('калории и белок — сумма за день, сон — к дню пробуждения, вес — последний замер дня, шаги — агрегат по дням', () async {
      final kcal1 = point(HealthDataType.ACTIVE_ENERGY_BURNED, n(200), day.add(const Duration(hours: 9)), day.add(const Duration(hours: 10)));
      final h = _FakeHealth(
        granted: true,
        steps: {day: 8000, day.add(const Duration(days: 1)): 6000},
        points: {
          HealthDataType.ACTIVE_ENERGY_BURNED: [
            kcal1,
            kcal1, // дубль от второго приложения — убирается
            point(HealthDataType.ACTIVE_ENERGY_BURNED, n(150.4), day.add(const Duration(hours: 18)), day.add(const Duration(hours: 19))),
          ],
          HealthDataType.NUTRITION: [
            point(HealthDataType.NUTRITION, NutritionHealthValue(protein: 30), day.add(const Duration(hours: 8)), day.add(const Duration(hours: 8))),
            point(HealthDataType.NUTRITION, NutritionHealthValue(protein: 45.6), day.add(const Duration(hours: 13)), day.add(const Duration(hours: 13))),
          ],
          HealthDataType.SLEEP_SESSION: [
            // ночь с 17 на 18 — к 18-му (дню пробуждения)
            point(HealthDataType.SLEEP_SESSION, n(420), day.subtract(const Duration(hours: 1)), day.add(const Duration(hours: 6))),
          ],
          HealthDataType.WEIGHT: [
            point(HealthDataType.WEIGHT, n(72.4), day.add(const Duration(hours: 7)), day.add(const Duration(hours: 7))),
            point(HealthDataType.WEIGHT, n(72.1), day.add(const Duration(hours: 21)), day.add(const Duration(hours: 21))),
          ],
        },
      );
      final src = HealthConnectSource(health: h);
      expect(await src.requestPermission(), isTrue);
      expect(h.requested, hasLength(3)); // активность, питание, сон и вес — отдельными запросами
      expect(await src.hasPermission(), isTrue);

      final days = await src.readDays(day, day.add(const Duration(days: 1)));
      expect(days, hasLength(2));
      final d = days.first;
      expect((d.steps, d.activeCalories, d.protein, d.sleepMinutes, d.weight!.kg), (8000, 350, 76, 420, 72.1));
      expect(days.last.steps, 6000);
      expect(days.last.activeCalories, isNull); // нет записей ≠ 0
    });

    test('два приложения об одном и том же: сон — объединение отрезков, калории и белок — самое полное приложение, а не сумма', () async {
      DateTime at(int h, [int m = 0]) => DateTime(day.year, day.month, day.day, h, m);
      HealthDataPoint sleep(DateTime a, DateTime b, String source) => point(HealthDataType.SLEEP_SESSION, n(b.difference(a).inMinutes), a, b, source: source);
      HealthDataPoint kcal(num v, int h, String source) => point(HealthDataType.ACTIVE_ENERGY_BURNED, n(v), at(h), at(h + 1), source: source);
      HealthDataPoint meal(double g, int h, String source) => point(HealthDataType.NUTRITION, NutritionHealthValue(protein: g), at(h), at(h), source: source);
      final h = _FakeHealth(granted: true, steps: {day: 1}, points: {
        HealthDataType.NUTRITION: [meal(40, 13, 'Дневник'), meal(35, 19, 'Дневник'), meal(40, 13, 'Телефон')], // обед — в обоих
        HealthDataType.SLEEP_SESSION: [
          sleep(at(-1), at(6), 'Часы'),
          sleep(at(-1, 10), at(6, 20), 'Телефон'), // та же ночь
          sleep(at(14), at(14, 30), 'Часы'), // дневной сон — отдельно
        ],
        HealthDataType.ACTIVE_ENERGY_BURNED: [kcal(200, 9, 'Часы'), kcal(150, 18, 'Часы'), kcal(180, 9, 'Телефон')],
      });
      final d = (await HealthConnectSource(health: h).readDays(day, day)).single;
      expect((d.sleepMinutes, d.activeCalories, d.protein), (7 * 60 + 20 + 30, 350, 75));
    });

    test('без доступа к питанию, сну и весу — только шаги и калории; сбой одного запроса не роняет остальные', () async {
      AppLog.reset();
      final h = _FakeHealth(granted: false, steps: {day: 5000}, points: {}, failSteps: true);
      final days = await HealthConnectSource(health: h).readDays(day, day);
      expect(days.single.steps, isNull); // запрос шагов упал — «нет данных», а не 0
      expect(days.single.protein, isNull);
      expect(AppLog.export(), allOf(contains('reading steps failed'), contains('protein skipped: no nutrition permission'), contains('no active calorie records')));

      h.only = const {};
      expect(await HealthConnectSource(health: h).requestPermission(), isFalse);
      expect(h.requested, hasLength(1)); // без основного доступа необязательные не спрашиваются
    });

    test('день без записей шагов плагин отдаёт нулём — для приложения это «нет данных»', () async {
      AppLog.reset();
      final h = _FakeHealth(granted: true, steps: {day: 3000}, points: {});
      final days = await HealthConnectSource(health: h).readDays(day, day.add(const Duration(days: 1)));
      expect([for (final d in days) d.steps], [3000, null]);
      expect(AppLog.export(), allOf(contains('daysWithoutRecords=1'), contains('failedDays=0')));
    });

    test('разрешена только часть: подключается и читает разрешённое', () async {
      final kcal = point(HealthDataType.ACTIVE_ENERGY_BURNED, n(300), day.add(const Duration(hours: 9)), day.add(const Duration(hours: 10)));
      final sleep = point(HealthDataType.SLEEP_SESSION, n(420), day.subtract(const Duration(hours: 1)), day.add(const Duration(hours: 6)));
      final weight = point(HealthDataType.WEIGHT, n(72), day.add(const Duration(hours: 7)), day.add(const Duration(hours: 7)));
      Future<(int?, int?, int?, double?)> read(Set<HealthDataType> only) async {
        AppLog.reset();
        final src = HealthConnectSource(
            health: _FakeHealth(granted: true, only: only, steps: {day: 5000}, points: {
          HealthDataType.ACTIVE_ENERGY_BURNED: [kcal],
          HealthDataType.SLEEP_SESSION: [sleep],
          HealthDataType.WEIGHT: [weight],
        }));
        expect(await src.requestPermission(), isTrue);
        expect(await src.hasPermission(), isTrue);
        final d = (await src.readDays(day, day)).single;
        expect(AppLog.errors, 0);
        return (d.steps, d.activeCalories, d.sleepMinutes, d.weight?.kg);
      }

      expect(await read({HealthDataType.STEPS}), (5000, null, null, null));
      expect(AppLog.export(), contains('active calories skipped: no permission'));
      expect(await read({HealthDataType.ACTIVE_ENERGY_BURNED, HealthDataType.SLEEP_SESSION}), (null, 300, 420, null));
      expect(AppLog.export(), contains('steps skipped: no permission'));
      expect(await read({HealthDataType.STEPS, HealthDataType.WEIGHT}), (5000, null, null, 72.0));
    });
  });
}

class _FakeLocalAuth implements LocalAuthentication {
  Object supported = true; // bool или ошибка
  Object result = true; // bool или ошибка
  final reasons = <String>[];
  Iterable<Object?> messages = const [];
  AuthenticationOptions? options;

  @override
  Future<bool> isDeviceSupported() async => supported is bool ? supported as bool : Error.throwWithStackTrace(supported, StackTrace.current);

  @override
  Future<bool> authenticate({required String localizedReason, Iterable<Object?> authMessages = const [], AuthenticationOptions options = const AuthenticationOptions()}) async {
    reasons.add(localizedReason);
    messages = authMessages;
    this.options = options;
    return result is bool ? result as bool : Error.throwWithStackTrace(result, StackTrace.current);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHealth implements Health {
  _FakeHealth({required this.granted, required this.steps, required this.points, this.failSteps = false, this.only});

  final bool granted; // питание, сон и вес
  Set<HealthDataType>? only; // разрешено ровно это; null — шаги и калории, остальное по [granted]
  final Map<DateTime, int> steps;
  final Map<HealthDataType, List<HealthDataPoint>> points;
  final bool failSteps;
  final requested = <List<HealthDataType>>[];

  bool _allowed(HealthDataType t) => only?.contains(t) ?? (granted || t == HealthDataType.STEPS || t == HealthDataType.ACTIVE_ENERGY_BURNED);

  @override
  Future<void> configure() async {}

  @override
  Future<bool?> hasPermissions(List<HealthDataType> types, {List<HealthDataAccess>? permissions}) async => types.every(_allowed);

  // как плагин: выдано хоть что-то из запрошенного — true
  @override
  Future<bool> requestAuthorization(List<HealthDataType> types, {List<HealthDataAccess>? permissions}) async {
    requested.add(types);
    return types.any(_allowed);
  }

  @override
  Future<List<HealthDataPoint>> getHealthDataFromTypes(
      {required List<HealthDataType> types, required DateTime startTime, required DateTime endTime, List<RecordingMethod> recordingMethodsToFilter = const []}) async {
    return [
      for (final t in types) ...?points[t]
    ].where((p) => !p.dateTo.isBefore(startTime) && !p.dateFrom.isAfter(endTime)).toList();
  }

  @override
  List<HealthDataPoint> removeDuplicates(List<HealthDataPoint> points) => {...points}.toList();

  @override
  Future<int?> getTotalStepsInInterval(DateTime startTime, DateTime endTime, {bool includeManualEntry = true}) async {
    if (failSteps) throw PlatformException(code: 'HC_UNAVAILABLE');
    return steps[DateTime(startTime.year, startTime.month, startTime.day)] ?? 0; // как плагин: нет записей — 0
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
