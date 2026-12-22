import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:catenna/core/app_log.dart';
import 'package:catenna/core/reminders.dart';
import 'package:catenna/data/folder_backup_storage.dart';
import 'package:catenna/data/health_connect_source.dart';
import 'package:catenna/data/local_reminder_scheduler.dart';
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
      expect(await s.saveAs('events.csv', bytes, 'text/csv'), isTrue);

      final src = java(javaPath);
      for (final c in calls) {
        expect(src, contains('case "${c.method}"'), reason: 'Java не обрабатывает ${c.method}');
        for (final k in (c.arguments as Map<Object?, Object?>? ?? const {}).keys) {
          expect(src, contains('argument("$k")'), reason: '${c.method}: Java не читает аргумент $k');
        }
      }
      expect([for (final c in calls) c.method], ['pickFolder', 'hasAccess', 'folderName', 'writeFile', 'listFiles', 'deleteFile', 'saveAs']);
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

  group('напоминания (канал catenna/local_reminders)', () {
    test('расписание уходит целиком, с id и временем; методы и поля — те, что читает Java', () async {
      final calls = mockChannel('catenna/local_reminders', (call) => call.method == 'replaceAll' ? null : true);
      const s = LocalReminderScheduler();
      expect(s.supported, isTrue);
      expect(await s.permitted(), isTrue);
      expect(await s.requestPermission(), isTrue);
      final at = DateTime(2026, 11, 20, 21);
      await s.replaceAll([ReminderPlan(at, 'Catenna', 'How was the day?', 'checkin'), ReminderPlan(at.add(const Duration(days: 1)), 'T', 'B', 'bill')]);
      final items = ((calls.last.arguments as Map<Object?, Object?>)['items']! as List<Object?>).cast<Map<Object?, Object?>>();
      expect([for (final i in items) i['id']], [7000, 7001]);
      expect(items.first['at'], at.millisecondsSinceEpoch);

      final src = java('packages/local_reminders/android/src/main/java/dev/catenna/local_reminders/LocalRemindersPlugin.java');
      for (final c in calls) {
        expect(src, contains('case "${c.method}"'));
      }
      expect(src, contains('argument("items")'));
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

      auth.result = true;
      expect(await a.authenticate('r'), AuthOutcome.success);
      auth.result = false;
      expect(await a.authenticate('r'), AuthOutcome.cancelled);
      for (final (code, outcome) in [
        (auth_error.notAvailable, AuthOutcome.notAvailable),
        (auth_error.notEnrolled, AuthOutcome.notAvailable),
        (auth_error.passcodeNotSet, AuthOutcome.notAvailable),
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
      expect(AppLog.export(), allOf(contains('code=LockedOut'), contains('unexpected authentication error')));
    });
  });

  group('Health Connect: разбор записей', () {
    final day = DateTime(2026, 11, 18);
    HealthDataPoint point(HealthDataType type, HealthValue v, DateTime from, DateTime to, {String source = 'Samsung Health'}) => HealthDataPoint(
          uuid: '${type.name}-${from.microsecondsSinceEpoch}-$source',
          value: v,
          type: type,
          unit: HealthDataUnit.NO_UNIT,
          dateFrom: from,
          dateTo: to,
          sourcePlatform: HealthPlatformType.googleHealthConnect,
          sourceDeviceId: 'd',
          sourceId: source,
          sourceName: source,
        );
    NumericHealthValue n(num v) => NumericHealthValue(numericValue: v);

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

    test('два приложения об одном и том же: сон — объединение отрезков, калории — самое полное приложение, а не сумма', () async {
      DateTime at(int h, [int m = 0]) => DateTime(day.year, day.month, day.day, h, m);
      HealthDataPoint sleep(DateTime a, DateTime b, String source) => point(HealthDataType.SLEEP_SESSION, n(b.difference(a).inMinutes), a, b, source: source);
      HealthDataPoint kcal(num v, int h, String source) => point(HealthDataType.ACTIVE_ENERGY_BURNED, n(v), at(h), at(h + 1), source: source);
      final h = _FakeHealth(granted: true, steps: {day: 1}, points: {
        HealthDataType.SLEEP_SESSION: [
          sleep(at(-1), at(6), 'Часы'),
          sleep(at(-1, 10), at(6, 20), 'Телефон'), // та же ночь
          sleep(at(14), at(14, 30), 'Часы'), // дневной сон — отдельно
        ],
        HealthDataType.ACTIVE_ENERGY_BURNED: [kcal(200, 9, 'Часы'), kcal(150, 18, 'Часы'), kcal(180, 9, 'Телефон')],
      });
      final d = (await HealthConnectSource(health: h).readDays(day, day)).single;
      expect((d.sleepMinutes, d.activeCalories), (7 * 60 + 20 + 30, 350));
    });

    test('без доступа к питанию, сну и весу — только шаги и калории; сбой одного запроса не роняет остальные', () async {
      AppLog.reset();
      final h = _FakeHealth(granted: false, steps: {day: 5000}, points: {}, failSteps: true);
      final days = await HealthConnectSource(health: h).readDays(day, day);
      expect(days.single.steps, isNull); // запрос шагов упал — «нет данных», а не 0
      expect(days.single.protein, isNull);
      expect(AppLog.export(), allOf(contains('reading steps failed'), contains('protein skipped: no nutrition permission'), contains('no active calorie records')));

      h.grantFirst = false;
      expect(await HealthConnectSource(health: h).requestPermission(), isFalse);
      expect(h.requested, hasLength(1)); // без основного доступа необязательные не спрашиваются
    });
  });
}

class _FakeLocalAuth implements LocalAuthentication {
  Object supported = true; // bool или ошибка
  Object result = true; // bool или ошибка
  final reasons = <String>[];

  @override
  Future<bool> isDeviceSupported() async => supported is bool ? supported as bool : Error.throwWithStackTrace(supported, StackTrace.current);

  @override
  Future<bool> authenticate({required String localizedReason, Iterable<Object?> authMessages = const [], AuthenticationOptions options = const AuthenticationOptions()}) async {
    reasons.add(localizedReason);
    return result is bool ? result as bool : Error.throwWithStackTrace(result, StackTrace.current);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHealth implements Health {
  _FakeHealth({required this.granted, required this.steps, required this.points, this.failSteps = false});

  bool granted;
  bool grantFirst = true;
  final Map<DateTime, int> steps;
  final Map<HealthDataType, List<HealthDataPoint>> points;
  final bool failSteps;
  final requested = <List<HealthDataType>>[];

  @override
  Future<void> configure() async {}

  @override
  Future<bool?> hasPermissions(List<HealthDataType> types, {List<HealthDataAccess>? permissions}) async =>
      types.contains(HealthDataType.STEPS) ? grantFirst : granted;

  @override
  Future<bool> requestAuthorization(List<HealthDataType> types, {List<HealthDataAccess>? permissions}) async {
    requested.add(types);
    return types.contains(HealthDataType.STEPS) ? grantFirst : granted;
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
    return steps[DateTime(startTime.year, startTime.month, startTime.day)];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
