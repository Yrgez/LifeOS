import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/backup_schedule.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/state/app_controller.dart';

// Часы телефона не всегда идут вперёд: перелёт через полночь, сбой батареи, ручной перевод. История от этого не меняется.
void main() {
  late DateTime now;
  Future<AppController> make() async {
    final c = AppController(MemoryAppRepository(), clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    addTearDown(c.dispose);
    await c.load();
    return c;
  }

  int? steps(AppController c, DateTime day) => c.snapshotFor(day)?.steps;

  test('перелёт на запад через полночь: вчерашний день продолжается со своих чисел', () async {
    now = DateTime(2026, 12, 10, 23, 50);
    final c = await make();
    c.updateHealth(steps: 8000, calories: 400, protein: 90);
    now = DateTime(2026, 12, 11, 0, 30);
    c.refresh();
    expect(c.dailySteps, isNull);
    c.updateHealth(steps: 100);

    now = DateTime(2026, 12, 10, 19); // телефон перешёл на местное время
    c.refresh();
    expect((c.dailySteps, c.activeCalories, c.proteinGrams), (8000, 400, 90));
    c.updateHealth(steps: 9000);
    now = DateTime(2026, 12, 11, 8);
    c.refresh();
    expect(c.dailySteps, 100); // и одиннадцатое — со своих
    expect((steps(c, DateTime(2026, 12, 10)), steps(c, DateTime(2026, 12, 11))), (9000, 100));
    expect(c.snapshotFor(DateTime(2026, 12, 10))!.protein, 90);
  });

  test('скачок часов на год вперёд и назад не копирует шаги в другие дни', () async {
    now = DateTime(2026, 12, 10, 12);
    final c = await make();
    c.updateHealth(steps: 5000);
    now = DateTime(2027, 12, 10, 12);
    c.refresh();
    now = DateTime(2026, 12, 10, 13);
    c.refresh();
    expect(c.dailySteps, 5000);
    for (var d = 11; d <= 13; d++) {
      now = DateTime(2026, 12, d, 12);
      c.refresh();
      expect((c.dailySteps, steps(c, now)), (null, null));
    }
    expect(steps(c, DateTime(2026, 12, 10)), 5000);
  });

  test('изменение в первую минуту после полуночи не переносит вчерашние шаги в новый день', () async {
    now = DateTime(2026, 12, 10, 23, 59);
    final c = await make();
    c.updateHealth(steps: 7000);
    now = DateTime(2026, 12, 11, 0, 0, 20); // refresh ещё не сработал
    c.updateHealth(protein: 30);
    expect((c.dailySteps, c.proteinGrams), (null, 30));
    expect((steps(c, DateTime(2026, 12, 10)), steps(c, now)), (7000, null));
    expect(c.snapshotFor(DateTime(2026, 12, 10))!.protein, isNull);
  });

  group('повторяющиеся операции', () {
    Future<AppController> withRule() async {
      now = DateTime(2026, 12, 10, 12);
      final c = await make();
      c.updateWealth(netWorth: 100000);
      c.addRecurring(categoryId: 'housing', amount: 40000, dayOfMonth: 5);
      expect(c.transactions, isEmpty);
      return c;
    }

    test('созданные за не наступившие месяцы убираются, когда часы вернулись, и появляются в свой срок', () async {
      final c = await withRule();
      now = DateTime(2028, 12, 10, 12);
      c.refresh();
      expect((c.transactions.length, c.netWorth), (24, 100000 - 24 * 40000));
      final edited = c.transactions[3];
      c.updateTransaction(edited.id, categoryId: 'housing', amount: 41000, at: edited.at, note: 'с пеней', affectsNetWorth: true);

      now = DateTime(2026, 12, 10, 13);
      c.refresh();
      expect(c.transactions.single.note, 'с пеней'); // правленное человеком — его запись
      expect(c.netWorth, 100000 - 41000);
      expect([for (final x in c.snapshotsByDay.values) if (x.day.startsWith('2028')) x.netWorth], everyElement(isNull));

      now = DateTime(2027, 2, 5, 12);
      c.refresh();
      expect([for (final t in c.transactions) if (!t.at.isAfter(now)) (t.at.year, t.at.month)], [(2027, 1), (2027, 2)]);
      c.refresh();
      expect(c.transactions.length, 3);
    });

    test('часы сброшены в прошлое (разряженная батарея): настоящие операции остаются', () async {
      final c = await withRule();
      now = DateTime(2027, 3, 6, 12);
      c.refresh();
      now = DateTime(2027, 4, 6, 12);
      c.refresh();
      expect(c.transactions.length, 4);
      now = DateTime(2020, 1, 1);
      c.refresh();
      expect((c.transactions.length, c.netWorth), (4, 100000 - 4 * 40000));
      now = DateTime(2027, 4, 6, 13);
      c.refresh();
      expect(c.transactions.length, 4);
    });
  });

  test('исправление отметки дня после перевода часов назад остаётся последней версией и после перезапуска', () async {
    now = DateTime(2026, 12, 10, 20);
    final c = await make();
    c.setCheckIn(now, rating: 2);
    now = DateTime(2026, 12, 10, 19);
    c.setCheckIn(now, rating: 4);
    final again = AppData.fromJson(jsonDecode(c.exportBackup()) as Map<String, dynamic>, now: now, strict: true);
    expect([for (final x in again.checkIns) x.rating], [2, 4]);
  });

  test('копия «из будущего» не откладывает следующую; день вперёд — сдвиг пояса', () {
    final t = DateTime(2026, 11, 18, 9);
    expect(backupDue(DateTime(2028, 1, 1), t, 7), isTrue);
    expect(daysSinceBackup(DateTime(2028, 1, 1), t), isNull);
    expect(backupDue(DateTime(2026, 11, 19), t, 7), isFalse);
    expect(daysSinceBackup(DateTime(2026, 11, 19), t), 0);
  });
}
