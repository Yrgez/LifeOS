import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/chronicle.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/data/sqlite_app_repository.dart';
import 'package:catenna/models/day_snapshot.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/models/life_process.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late DateTime now;
  AppController make(AppRepository repo) => AppController(
        repo,
        clock: () => now,
        saveDelay: const Duration(days: 1),
        initialData: (n) => AppData.blank(now: n),
      );

  setUp(() => now = DateTime(2026, 11, 15, 12));

  group('дневной снимок', () {
    test('JSON и проверка', () {
      final s = DaySnapshot(day: '2026-11-15', steps: 8000, netWorth: -500, graphNodes: 4, activitySource: 'health');
      final back = DaySnapshot.tryFromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>)!;
      expect(back.signature, s.signature);
      expect(back.activeCalories, isNull);
      expect(DaySnapshot.tryFromJson({'day': '2026-02-30'}), isNull);
      expect(DaySnapshot.tryFromJson({'day': '15.11.2026'}), isNull);
      expect(DaySnapshot.tryFromJson({'day': '2026-11-15', 'steps': -1}), isNull);
      expect(DaySnapshot.tryFromJson({'day': '2026-11-15', 'steps': 1.5}), isNull);
      expect(DaySnapshot.tryFromJson({'day': '2026-11-15', 'src': 'guess'}), isNull);
    });
  });

  group('контроллер', () {
    test('снимок дня: ноль не записывается как значение, пока не было ненулевого', () async {
      final c = make(MemoryAppRepository());
      await c.load();
      final today = c.snapshotFor(now)!;
      expect(today.steps, isNull);
      expect(today.netWorth, isNull); // капитал не указан — это не ноль
      c.updateHealth(steps: 5000);
      expect(c.snapshotFor(now)!.steps, 5000);
      expect(c.snapshotFor(now)!.activitySource, 'manual');
      c.updateHealth(steps: 0); // исправление — уже значение
      expect(c.snapshotFor(now)!.steps, 0);
    });

    test('смена дня: прошлый снимок сохраняется, пропущенные дни — без снимков', () async {
      final c = make(MemoryAppRepository());
      await c.load();
      c.updateHealth(steps: 7000, protein: 120);
      c.updateWealth(netWorth: 100000);
      now = DateTime(2026, 11, 18, 9); // три дня спустя
      c.refresh();
      expect(c.snapshotFor(DateTime(2026, 11, 15))!.steps, 7000);
      expect(c.snapshotFor(DateTime(2026, 11, 15))!.netWorth, 100000);
      expect(c.snapshotFor(DateTime(2026, 11, 16)), isNull);
      expect(c.snapshotFor(DateTime(2026, 11, 17)), isNull);
      expect(c.snapshotFor(now)!.steps, isNull); // новый день: шагов ещё нет
      expect(c.snapshotFor(now)!.netWorth, 100000);
      expect(c.stepsWeekHistory, [null, null, null, 7000, null, null, null]); // пропуск — не ноль шагов
    });

    test('история не ограничена неделей', () async {
      final c = make(MemoryAppRepository());
      await c.load();
      for (var i = 0; i < 30; i++) {
        c.updateHealth(steps: 1000 + i);
        now = now.add(const Duration(days: 1));
        c.refresh();
      }
      expect(c.snapshots.where((s) => s.steps != null), hasLength(30));
      expect(c.snapshotFor(DateTime(2026, 11, 15))!.steps, 1000);
    });
  });

  group('хроника', () {
    test('события (и вехи) и статусы процессов в одной ленте', () {
      final ev = LifeEvent(
        id: 'e',
        at: DateTime(2026, 11, 10, 18),
        recordedAt: DateTime(2026, 11, 10, 18),
        dimensions: [LifeDimension.mind],
        kind: LifeEventKind.milestone,
        title: 'Сдал экзамен',
      );
      final p = LifeProcess(
        id: 'p',
        title: 'Java',
        dimensions: [LifeDimension.mind],
        createdAt: DateTime(2026, 9, 1),
        statusLog: [
          ProcessStatusChange(at: DateTime(2026, 9, 1), status: ProcessStatus.active),
          ProcessStatusChange(at: DateTime(2026, 11, 12), status: ProcessStatus.completed, note: 'сертификат'),
        ],
      );
      final entries = chronicleEntries(currentEvents: [ev], processes: [p]);
      expect(entries.map((e) => e.title), ['Процесс завершён: «Java»', 'Сдал экзамен', 'Начат процесс «Java»']);
      expect(entries.first.detail, 'сертификат');
      expect(entries[1].detail, 'Веха');

      final months = groupChronicle(entries, snapshots: {'2026-11-11': DaySnapshot(day: '2026-11-11', steps: 9000)});
      expect(months.map((m) => m.month), [DateTime(2026, 11), DateTime(2026, 9)]);
      expect(months.first.days.map((d) => d.day), ['2026-11-12', '2026-11-10']); // тихий день скрыт

      final withQuiet = groupChronicle(entries, snapshots: {'2026-11-11': DaySnapshot(day: '2026-11-11', steps: 9000)}, includeQuietDays: true);
      expect(withQuiet.first.days.map((d) => d.day), ['2026-11-12', '2026-11-11', '2026-11-10']);
      expect(withQuiet.first.days[1].snapshot!.steps, 9000);
    });

    test('месяц из строки', () {
      expect(parseMonthYear('Октябрь 2026'), DateTime(2026, 10));
      expect(parseMonthYear('  май   2025 '), DateTime(2025, 5));
      expect(parseMonthYear('2026'), isNull);
    });
  });

  group('копии и хранилище', () {
    test('экспорт → импорт сохраняет снимки; строгий импорт отвергает битые и повторы', () async {
      final c = make(MemoryAppRepository());
      await c.load();
      c.updateHealth(steps: 4000);
      now = now.add(const Duration(days: 1));
      c.refresh();
      final raw = c.exportBackup();
      final c2 = make(MemoryAppRepository());
      await c2.load();
      expect(c2.importBackup(raw), isTrue);
      expect(c2.exportBackup(), raw);

      final j = jsonDecode(raw) as Map<String, dynamic>;
      final snaps = j['snapshots'] as List;
      expect(() => AppData.fromJson({...j, 'snapshots': [...snaps, snaps.first]}, strict: true), throwsFormatException);
      expect(() => AppData.fromJson({...j, 'snapshots': [{'day': 'вчера'}]}, strict: true), throwsFormatException);
    });

    test('копия схемы старше 22 (тестовые сборки LIFE OS) не принимается', () async {
      final c = make(MemoryAppRepository());
      await c.load();
      final j = AppData.blank(now: now).toJson()..['schemaVersion'] = 21;
      expect(c.importBackup(jsonEncode(j)), isFalse);
      expect(c.importBackup(jsonEncode(j..['schemaVersion'] = kMinSchemaVersion)), isTrue);
    });

    test('SQLite: снимки пишутся точечно и переживают перезапуск', () async {
      final db = await SqliteAppRepository.openDb(databaseFactoryFfi, inMemoryDatabasePath);
      addTearDown(db.close);
      final c = make(SqliteAppRepository(opener: () async => db));
      await c.load();
      await c.flush();
      Future<int> total() async => (await db.rawQuery('SELECT total_changes() AS n')).first['n'] as int;
      final before = await total();
      c.updateHealth(steps: 3000);
      await c.flush();
      expect(await total() - before, 2); // снимок дня и скаляр шагов (в чистом графе нет узла «Шаги»)
      final c2 = make(SqliteAppRepository(opener: () async => db));
      await c2.load();
      expect(c2.snapshotFor(now)!.steps, 3000);
      expect(c2.exportBackup(), c.exportBackup());
    });

    test('база v4 со схемой 22: достижения становятся вехами, у операций появляется журнал правок', () async {
      final dir = await Directory.systemTemp.createTemp('catenna_v4');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/v4.db';
      final old = await SqliteAppRepository.openDb(databaseFactoryFfi, path);
      final c1 = make(SqliteAppRepository(opener: () async => old));
      await c1.load();
      c1.addGoal('Миллион', 'Финансы', []);
      c1.addTransaction(categoryId: 'food', amount: 500);
      await c1.flush();
      final goalId = c1.goals.single.id;
      // «откат» к формату v4 / схеме 22: достижения в docs, без колонки правок операции
      await old.execute('ALTER TABLE money_tx DROP COLUMN hist');
      await old.execute('ALTER TABLE money_tx DROP COLUMN import_key');
      await old.insert('docs', {
        'coll': 'achievements',
        'id': 'goal_done_$goalId',
        'pos': 0,
        'body': jsonEncode({'id': 'goal_done_$goalId', 'title': 'Достигнута цель: Миллион', 'date': 'Ноябрь 2026', 'atMs': DateTime(2026, 11, 2, 10).millisecondsSinceEpoch, 'category': 'Финансы'}),
      });
      await old.insert('docs', {'coll': 'achievements', 'id': 'a2', 'pos': 1, 'body': jsonEncode({'id': 'a2', 'title': 'Жим 95', 'date': 'Сентябрь 2026', 'category': 'Сила'})});
      await old.update('kv', {'v': jsonEncode(22)}, where: "k = 'schemaVersion'");
      await old.setVersion(4);
      await old.close();

      final db = await SqliteAppRepository.openDb(databaseFactoryFfi, path);
      addTearDown(db.close);
      final c = make(SqliteAppRepository(opener: () async => db));
      await c.load();
      final byGoal = c.milestones.firstWhere((e) => e.goalIds.contains(goalId));
      expect(byGoal.source, EventSource.auto);
      expect(byGoal.dimensions, [LifeDimension.material]);
      final bench = c.milestones.firstWhere((e) => e.title == 'Жим 95');
      expect(bench.at, DateTime(2026, 9)); // известен только месяц — первое число, и это сказано
      expect(bench.dimensions, [LifeDimension.body]);
      expect(bench.note, contains('известен только месяц'));
      expect(await db.query('docs', where: "coll = 'achievements'"), isEmpty);
      expect((await db.query('kv', where: "k = 'schemaVersion'")).single['v'], '$kSchemaVersion');
      expect((await db.rawQuery('PRAGMA table_info(money_tx)')).map((r) => r['name']), containsAll(['hist', 'import_key']));

      c.updateTransaction(c.transactions.single.id, categoryId: 'food', amount: 450, at: c.transactions.single.at, affectsNetWorth: true);
      await c.flush();
      final again = make(SqliteAppRepository(opener: () async => db));
      await again.load();
      expect(again.transactions.single.history.single.text, contains('сумма'));
      expect(again.exportBackup(), c.exportBackup());
    });
  });
}
