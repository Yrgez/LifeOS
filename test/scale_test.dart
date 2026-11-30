import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/app_log.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/sqlite_app_repository.dart';
import 'package:catenna/models/day_snapshot.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/models/models.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Объём: журналы на пределе (по 50 000 событий, операций и подходов, 3 года дневных снимков).
/// Пределы времени — с большим запасом (CI медленнее телефона не бывает настолько); их цель — поймать
/// квадратичный рост, а не мерить миллисекунды. Замеры пишутся в журнал диагностики и печатаются.
void main() {
  setUpAll(sqfliteFfiInit);

  test('50 000 записей в каждом журнале: загрузка, добавление, сохранение', () async {
    final now = DateTime(2026, 11, 20, 12);
    final start = now.subtract(const Duration(days: 3 * 365));
    final step = now.difference(start).inMilliseconds ~/ 50000;
    final data = AppData.blank(now: now);
    final muscles = data.muscles.keys.toList();
    for (var i = 0; i < 49900; i++) { // +100 в тесте — ровно предел
      final at = start.add(Duration(milliseconds: step * i));
      data.events.add(LifeEvent(
        id: 'ev_$i',
        at: at,
        recordedAt: at,
        dimensions: [LifeDimension.all[i % 3]],
        kind: LifeEventKind.action,
        title: 'Event $i',
        cost: ResourceCost(minutes: 30 + i % 60, money: i % 7 == 0 ? 100 : null, energy: 1 + i % 5),
      ));
      data.transactions.add(MoneyTx(id: 'tx_$i', at: at, isIncome: i % 10 == 0, amount: 100 + i % 900, categoryId: i % 10 == 0 ? 'salary' : 'food'));
      data.workoutSets.add(WorkoutSet(id: 'set_$i', muscleId: muscles[i % muscles.length], at: at, weight: 40 + (i % 40).toDouble(), reps: 5 + i % 8));
    }
    for (var d = 0; d < 3 * 365; d++) {
      final day = start.add(Duration(days: d));
      final key = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      data.snapshots[key] = DaySnapshot(day: key)..steps = 5000 + d % 5000;
    }

    final db = await SqliteAppRepository.openDb(databaseFactoryFfi, inMemoryDatabasePath);
    addTearDown(db.close);
    final repo = SqliteAppRepository(opener: () async => db);
    await repo.save(data);

    final times = <String, int>{};
    Future<T> measure<T>(String name, Future<T> Function() f) async {
      final sw = Stopwatch()..start();
      final r = await f();
      times[name] = sw.elapsedMilliseconds;
      return r;
    }

    final c = AppController(repo, clock: () => now, saveDelay: const Duration(days: 1));
    await measure('load', c.load);
    expect(c.events.length, 49900);

    // отдельное добавление — без полной сортировки журнала (раньше: сортировка 50 000 на каждую запись)
    await measure('100 events', () async {
      for (var i = 0; i < 100; i++) {
        c.addEvent(title: 'New $i', dimensions: [LifeDimension.mind], at: now.subtract(Duration(days: i * 3)));
      }
    });
    await measure('100 transactions', () async {
      for (var i = 0; i < 100; i++) {
        c.addTransaction(categoryId: 'food', amount: 10 + i, at: now.subtract(Duration(days: i * 3)));
      }
    });
    await measure('100 sets', () async {
      for (var i = 0; i < 100; i++) {
        c.logWorkout(muscles[i % muscles.length], 50, 5, daysAgo: i % 30);
      }
    });
    await measure('incremental save', c.flush);

    // экраны читают производное при перерисовке — через кэш, второй раз почти бесплатно
    await measure('resources 30d (cold)', () async => c.resourceBreakdownFor(30));
    await measure('resources 30d (memo)', () async => c.resourceBreakdownFor(30));

    // порядок журналов сохранён — бинарная вставка не ошиблась
    bool sorted<T>(List<T> xs, DateTime Function(T) at) {
      for (var i = 1; i < xs.length; i++) {
        if (at(xs[i]).isBefore(at(xs[i - 1]))) return false;
      }
      return true;
    }

    expect(sorted(c.events, (e) => e.at), isTrue);
    expect(sorted(c.transactions, (t) => t.at), isTrue);
    expect(sorted(c.sets, (s) => s.at), isTrue);

    final reloaded = AppController(SqliteAppRepository(opener: () async => db), clock: () => now, saveDelay: const Duration(days: 1));
    await measure('reload', reloaded.load);
    expect(reloaded.events.length, 50000);
    expect(reloaded.transactions.length, 50000);
    expect(reloaded.exportBackup(), c.exportBackup());

    AppLog.i('app', 'scale test', times);
    // ignore: avoid_print
    print('scale: $times');
    expect(times['load']!, lessThan(20000));
    expect(times['100 events']! + times['100 transactions']! + times['100 sets']!, lessThan(3000));
    expect(times['incremental save']!, lessThan(3000));
    expect(times['resources 30d (memo)']!, lessThan(50));
    c.dispose();
    reloaded.dispose();
  }, timeout: const Timeout(Duration(minutes: 5)));
}
