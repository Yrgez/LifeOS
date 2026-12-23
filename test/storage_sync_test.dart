import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/data/change_set.dart';
import 'package:catenna/data/sqlite_app_repository.dart';
import 'package:catenna/models/day_snapshot.dart';
import 'package:catenna/models/models.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Контроль соответствия: любая последовательность действий контроллера, после сохранения и
/// перезагрузки из SQLite, должна давать ровно то же состояние. Это страховка отслеживания изменений (ChangeSet):
/// если какая-то мутация журнала не попала в ChangeSet, база разойдётся с памятью, и тест это покажет.

/// Репозиторий-обёртка: умеет «ронять» запись и запоминает, какие ChangeSet получал.
class _FlakyRepo implements AppRepository {
  final AppRepository inner;
  int failNext = 0;
  Completer<void>? gate; // следующая запись ждёт его
  final List<ChangeSet?> seen = [];
  _FlakyRepo(this.inner);

  @override
  Future<AppData?> load() => inner.load();

  @override
  Future<void> save(AppData data, {ChangeSet? changes}) async {
    seen.add(changes);
    final wait = gate;
    gate = null;
    final fail = failNext > 0;
    if (wait != null) await wait.future;
    if (fail && failNext > 0) {
      failNext--;
      throw StateError('сбой записи');
    }
    return inner.save(data, changes: changes);
  }
}

void main() {
  setUpAll(sqfliteFfiInit);

  late Database db;
  late DateTime now;

  SqliteAppRepository sqlite() => SqliteAppRepository(opener: () async => db);

  AppController make(AppRepository repo, {int maxSets = kMaxWorkoutSets, int maxTx = kMaxTransactions, InitialData? initial}) =>
      AppController(
        repo,
        clock: () => now,
        saveDelay: const Duration(days: 1), // автосохранение по таймеру не мешает: сохраняем только явно
        maxWorkoutSets: maxSets,
        maxTransactions: maxTx,
        initialData: initial,
      );

  /// Состояние, как его увидит новый запуск приложения.
  Future<String> reloaded() async {
    final c = make(sqlite());
    await c.load();
    return c.exportBackup();
  }

  Future<int> count(String table) async => (await db.rawQuery('SELECT COUNT(*) AS n FROM $table')).first['n'] as int;
  Future<int> totalChanges() async => (await db.rawQuery('SELECT total_changes() AS n')).first['n'] as int;
  void tick() => now = now.add(const Duration(minutes: 1)); // у записей разные метки времени — порядок однозначен

  setUp(() async {
    now = DateTime(2026, 10, 24, 12);
    db = await SqliteAppRepository.openDb(databaseFactoryFfi, inMemoryDatabasePath);
  });
  tearDown(() => db.close());

  test('подходы: запись, удаление, возврат', () async {
    final c = make(sqlite());
    await c.load();
    for (int i = 0; i < 5; i++) {
      tick();
      c.logWorkout(i.isEven ? 'chest' : 'abs', 40.0 + i, 5 + i);
    }
    await c.flush();
    expect(await reloaded(), c.exportBackup());

    final victim = c.sets[2];
    final removed = c.deleteSet(victim.id)!;
    await c.flush();
    expect(await reloaded(), c.exportBackup());
    expect(await count('workout_sets'), 4);

    c.restoreSet(removed);
    tick();
    c.logWorkout('chest', 100, 3, daysAgo: 2);
    await c.flush();
    expect(await reloaded(), c.exportBackup());
    expect(await count('workout_sets'), 6);
  });

  test('операции: добавление, правка, удаление, возврат', () async {
    final c = make(sqlite());
    await c.load();
    for (int i = 0; i < 4; i++) {
      tick();
      c.addTransaction(categoryId: i.isEven ? 'food' : 'salary', amount: 1000 + i, note: 'n$i');
    }
    await c.flush();
    expect(await reloaded(), c.exportBackup());

    final t = c.transactions[1];
    c.updateTransaction(t.id, categoryId: 'fun', amount: 555, at: t.at, note: 'правка', affectsNetWorth: false);
    final removed = c.deleteTransaction(c.transactions[3].id)!;
    await c.flush();
    expect(await reloaded(), c.exportBackup());

    c.restoreTransaction(removed);
    await c.flush();
    expect(await reloaded(), c.exportBackup());
    expect(await count('money_tx'), 4);
  });

  test('повторяющиеся операции, созданные при смене дня, попадают в базу', () async {
    final c = make(sqlite());
    await c.load();
    c.addRecurring(categoryId: 'subs', amount: 500, dayOfMonth: 24);
    await c.flush();
    now = DateTime(2027, 1, 24, 10);
    await c.onResume();
    await c.flush();
    expect(c.transactions.length, 4); // окт, ноя, дек, янв
    expect(await reloaded(), c.exportBackup());
    expect(await count('money_tx'), 4);
  });

  test('предел журналов: сверх него новые записи не принимаются, старые не вытесняются', () async {
    final c = make(sqlite(), maxSets: 5, maxTx: 4);
    await c.load();
    final setsOk = <bool>[], txOk = <bool>[];
    for (int i = 0; i < 8; i++) {
      tick();
      setsOk.add(c.logWorkout('chest', 50.0 + i, 5).ok);
    }
    for (int i = 0; i < 7; i++) {
      tick();
      txOk.add(c.addTransaction(categoryId: 'food', amount: 100 + i));
    }
    await c.flush();
    expect(setsOk, [true, true, true, true, true, false, false, false]);
    expect(txOk, [true, true, true, true, false, false, false]);
    expect(c.setsFull && c.transactionsFull, isTrue);
    expect(c.sets.map((s) => s.weight), [50, 51, 52, 53, 54]); // первые записи на месте
    expect(c.transactions.map((t) => t.amount), [100, 101, 102, 103]);
    expect(await count('workout_sets'), 5);
    expect(await count('money_tx'), 4);
    expect(await reloaded(), c.exportBackup());
  });

  test('импорт копии и сброс данных', () async {
    final a = make(MemoryAppRepository());
    await a.load();
    tick();
    a.logWorkout('abs', 20, 15);
    tick();
    a.addTransaction(categoryId: 'salary', amount: 90000);
    final backup = a.exportBackup();

    final c = make(sqlite());
    await c.load();
    tick();
    c.logWorkout('chest', 100, 5);
    tick();
    c.addTransaction(categoryId: 'food', amount: 700);
    await c.flush();

    expect(c.importBackup(backup), isTrue);
    await c.flush();
    expect(await reloaded(), c.exportBackup());
    expect(await count('workout_sets'), 1);
    expect(c.sets.single.muscleId, 'abs');

    c.resetAllData();
    await c.flush();
    expect(await count('workout_sets'), 0);
    expect(await count('money_tx'), 0);
    expect(await reloaded(), c.exportBackup());
  });

  test('сбой записи: следующее сохранение переписывает журналы целиком и восстанавливает состояние', () async {
    final flaky = _FlakyRepo(sqlite());
    final c = make(flaky);
    await c.load();
    tick();
    c.logWorkout('chest', 100, 5);
    await c.flush();

    flaky.failNext = 1;
    tick();
    c.logWorkout('abs', 20, 10);
    await c.flush(); // упадёт, ошибка проглочена и записана в журнал
    tick();
    c.addTransaction(categoryId: 'food', amount: 700);
    await c.flush(); // успешно

    expect(flaky.seen.last!.full, isTrue);
    expect(await reloaded(), c.exportBackup());
    expect(await count('workout_sets'), 2);
    expect(await count('money_tx'), 1);
  });

  test('параллельные flush-и не теряют изменения', () async {
    final c = make(sqlite());
    await c.load();
    tick();
    c.logWorkout('chest', 100, 5);
    final f1 = c.flush();
    tick();
    c.logWorkout('abs', 20, 10);
    tick();
    c.addTransaction(categoryId: 'food', amount: 300);
    final f2 = c.flush();
    tick();
    c.deleteSet(c.sets.first.id);
    final f3 = c.flush();
    await Future.wait([f1, f2, f3]);
    expect(await reloaded(), c.exportBackup());
  });

  test('flush без изменений ничего не пишет в базу', () async {
    final c = make(sqlite());
    await c.load();
    tick();
    c.logWorkout('chest', 100, 5);
    await c.flush();
    final before = await totalChanges();
    await c.flush();
    await c.flush();
    expect(await totalChanges() - before, 0);
  });

  test('точечное сохранение пишет только изменённые строки журнала', () async {
    final c = make(sqlite());
    await c.load();
    for (int i = 0; i < 30; i++) {
      tick();
      c.logWorkout('chest', 40.0 + i, 5);
    }
    await c.flush();
    final before = await totalChanges();
    tick();
    c.logWorkout('abs', 20, 10);
    await c.flush();
    final delta = await totalChanges() - before;
    // одна строка журнала + немного малых данных (мышца, граф); но не 30+ строк журнала
    expect(delta, lessThan(10));
    expect(await count('workout_sets'), 31);
  });

  test('свежая установка: стартовые журналы записываются целиком', () async {
    final c = make(
      sqlite(),
      initial: (n) {
        final d = AppData.defaults(now: n);
        d.workoutSets.add(WorkoutSet(id: 'seed', muscleId: 'chest', at: n, weight: 80, reps: 5));
        d.transactions.add(MoneyTx(id: 'seedtx', at: n, isIncome: true, amount: 5, categoryId: 'salary'));
        return d;
      },
    );
    await c.load();
    await c.flush();
    expect(await count('workout_sets'), 1);
    expect(await count('money_tx'), 1);
    expect(await reloaded(), c.exportBackup());
  });

  test('длинная смешанная последовательность действий', () async {
    final c = make(sqlite(), maxSets: 12, maxTx: 10);
    await c.load();
    for (int round = 0; round < 6; round++) {
      for (int i = 0; i < 4; i++) {
        tick();
        c.logWorkout(['chest', 'abs', 'quads'][i % 3], 30.0 + round * 5 + i, 3 + i);
        tick();
        c.addTransaction(categoryId: ['food', 'salary', 'fun'][i % 3], amount: 100 * (round + 1) + i);
      }
      if (c.sets.isNotEmpty) c.deleteSet(c.sets[c.sets.length ~/ 2].id);
      if (c.transactions.isNotEmpty) c.deleteTransaction(c.transactions.first.id);
      if (round == 2) c.resetAllData();
      if (round == 4) {
        now = now.add(const Duration(days: 40));
        await c.onResume();
      }
      await c.flush();
      expect(await reloaded(), c.exportBackup(), reason: 'раунд $round');
    }
  });

  test('записи с одинаковым временем: порядок создания — и в памяти, и после перезапуска', () async {
    final c = make(sqlite()); // часы стоят: у всех записей одно время
    await c.load();
    for (var i = 0; i < 30; i++) {
      c.addTransaction(categoryId: 'food', amount: 100 + i, note: 'n$i');
      c.logWorkout('chest', 40.0 + i, 5);
      c.addEvent(title: 'e$i', dimensions: ['mind']);
    }
    final order = [for (var i = 0; i < 30; i++) 'n$i'];
    expect([for (final t in c.transactions) t.note], order);
    expect([for (final s in c.sets) s.weight], [for (var i = 0; i < 30; i++) 40.0 + i]);
    expect([for (final e in c.events) e.title], [for (var i = 0; i < 30; i++) 'e$i']);
    await c.flush();
    final again = make(sqlite());
    await again.load();
    expect([for (final t in again.transactions) t.note], order);
    expect(again.exportBackup(), c.exportBackup());
  });

  test('сбой записи: повтор сам, с паузами; предупреждение — пока запись не пройдёт', () async {
    final repo = _FlakyRepo(sqlite())..failNext = 2;
    final c = AppController(repo,
        clock: () => now, saveDelay: const Duration(days: 1), saveRetryDelays: const [Duration(milliseconds: 20), Duration(milliseconds: 40)]);
    await c.load();
    c.logWorkout('chest', 50, 5);
    await c.flush();
    expect(c.saveFailing, isTrue);
    expect(c.storageProblem, contains('не сохранены'));
    expect(c.loaded, isTrue); // чтение и правки не запрещены — изменения в памяти, запись повторяется

    await Future<void>.delayed(const Duration(milliseconds: 300)); // повтор через 20 мс — снова сбой, через 40 мс — успех
    expect(repo.seen, hasLength(3));
    expect(repo.seen.skip(1).every((x) => x == null || x.full), isTrue); // повтор переписывает журналы целиком
    expect(c.saveFailing, isFalse);
    expect(c.storageProblem, isNull);
    expect(await reloaded(), c.exportBackup());
    c.dispose();
  });

  test('сбой одной записи не прячется за успехом другой, начатой раньше', () async {
    final repo = _FlakyRepo(sqlite());
    final c = AppController(repo, clock: () => now, saveDelay: const Duration(days: 1), saveRetryDelays: const [Duration(milliseconds: 30)]);
    await c.load();
    await c.flush();
    final gate = repo.gate = Completer<void>();
    c.logWorkout('chest', 50, 5);
    final first = c.flush(); // медленная
    c.logWorkout('chest', 60, 5);
    repo.failNext = 1;
    await c.flush(); // не удалась
    gate.complete();
    await first; // удалась — но второго подхода в ней нет
    expect(c.saveFailing, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(c.saveFailing, isFalse);
    expect(await reloaded(), c.exportBackup());
    c.dispose();
  });

  test('сбой посреди транзакции SQLite: откатывается всё записанное в ней, отпечатки не сдвигаются', () async {
    final c = make(sqlite());
    await c.load();
    c.logWorkout('chest', 40, 5);
    await c.flush();
    final before = await reloaded();
    final counts = {for (final t in SqliteAppRepository.tables) t: await count(t)};

    // в одной записи — всё сразу: скаляр и снимок дня, документ (цель), подход, операция, событие
    tick();
    c.updateWealth(netWorth: 777);
    c.addGoal('Goal', 'mind', []);
    c.logWorkout('back', 60, 5);
    c.addTransaction(categoryId: 'food', amount: 10);
    c.addEvent(title: 'E', dimensions: ['mind']);
    // снимки дня пишутся последними: к этому моменту транзакция уже записала всё остальное
    await db.execute("CREATE TRIGGER fail_snap BEFORE INSERT ON day_snapshots BEGIN SELECT RAISE(ABORT, 'simulated failure'); END");
    final changesBefore = await totalChanges();
    await c.flush();
    expect(c.saveFailing, isTrue);
    expect(await totalChanges(), greaterThan(changesBefore)); // строки писались — и все откатились
    expect(await reloaded(), before);
    expect({for (final t in SqliteAppRepository.tables) t: await count(t)}, counts);

    await db.execute('DROP TRIGGER fail_snap');
    await c.flush();
    expect(c.saveFailing, isFalse);
    expect(await reloaded(), c.exportBackup());
    c.dispose();
  });

  test('репозиторий: после отката точечное сохранение того же ChangeSet пишет всё заново (отпечатки — только после успеха)', () async {
    final repo = sqlite();
    final d = AppData.blank(now: now);
    await repo.save(d);
    d.netWorth = 555;
    d.userName = 'Name';
    final snap = DaySnapshot(day: '2026-10-24')..netWorth = 555;
    d.snapshots[snap.day] = snap;
    ChangeSet changes() => ChangeSet()..upsertSnapshot(snap);
    await db.execute("CREATE TRIGGER fail_snap BEFORE INSERT ON day_snapshots BEGIN SELECT RAISE(ABORT, 'simulated failure'); END");
    await expectLater(repo.save(d, changes: changes()), throwsA(anything));
    expect((await db.query('kv', where: "k = 'netWorth'")).single['v'], isNot('555')); // откат
    await db.execute('DROP TRIGGER fail_snap');
    await repo.save(d, changes: changes()); // не полное: скаляры пишутся, потому что отпечатки не сдвинулись
    final again = await SqliteAppRepository(opener: () async => db).load();
    expect((again!.netWorth, again.userName, again.snapshots['2026-10-24']?.netWorth), (555, 'Name', 555));
  });
}

