import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/models/models.dart';
import 'package:catenna/state/app_controller.dart';

void main() {
  late DateTime now;
  late MemoryAppRepository repo;

  AppController make({AppData? data, Object? loadError}) {
    repo = MemoryAppRepository(data: data, loadError: loadError);
    return AppController(repo, clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.defaults(now: n));
  }

  setUp(() => now = DateTime(2026, 10, 24, 12));

  group('смена дня', () {
    test('прошло 2 дня: история сдвигается, дневные счётчики обнуляются', () async {
      final data = AppData.defaults(now: DateTime(2026, 10, 22));
      final c = make(data: data);
      await c.load();
      expect(c.stepsWeekHistory.length, 7);
      expect(c.stepsWeekHistory.last, isNull); // нет данных ≠ 0
      expect(c.stepsWeekHistory[5], isNull);
      expect((c.dailySteps, c.proteinGrams), (null, null)); // за сегодня не введено — не «0»
    });

    test('тот же день: ничего не меняется', () async {
      final c = make(data: AppData.defaults(now: now));
      await c.load();
      expect(c.dailySteps, 8420);
    });

    test('пропуск больше недели не выходит за 7 точек', () async {
      final c = make(data: AppData.defaults(now: DateTime(2026, 1, 1)));
      await c.load();
      expect(c.stepsWeekHistory.length, 7);
      expect(c.stepsWeekHistory.every((v) => v == null), isTrue);
    });

    test('подписи недели заканчиваются сегодняшним днём (24.10.2026 — суббота)', () async {
      final c = make();
      await c.load();
      expect(c.weekLabels.last, 'Сб');
      expect(c.weekLabels.length, 7);
    });
  });

  test('производные данные считаются один раз и пересчитываются после любого изменения', () async {
    final c = make();
    await c.load();
    final months = c.chronicleMonths();
    final prog = c.progression('chest');
    expect(identical(c.chronicleMonths(), months), isTrue);
    expect(identical(c.progression('chest'), prog), isTrue);

    c.addEvent(title: 'Новое событие', dimensions: [LifeDimension.mind]);
    expect(identical(c.chronicleMonths(), months), isFalse);
    expect(c.chronicleMonths().expand((m) => m.days).expand((d) => d.entries).any((e) => e.title == 'Новое событие'), isTrue);

    c.logWorkout('chest', 300, 1); // заведомо новый рекорд
    expect(c.progression('chest').last, greaterThan(prog.last));
    expect(c.unrecordedSets(c.now), isNotEmpty);
  });

  group('журнал подходов', () {
    test('подход попадает в журнал и обновляет мышцу', () async {
      final c = make();
      await c.load();
      final res = c.logWorkout('chest', 100, 5);
      expect(res.ok, isTrue);
      expect(c.sets.length, 1);
      final m = c.muscles['chest']!;
      expect(m.lastTrainedAt, now);
      expect(m.lastSets.first, '100 кг × 5');
      expect(m.lastSets.length, lessThanOrEqualTo(6));
    });

    test('рекорд определяется относительно базы и журнала', () async {
      final c = make();
      await c.load();
      expect(c.logWorkout('chest', 50, 5).isRecord, isFalse); // база 120
      expect(c.logWorkout('chest', 200, 1).isRecord, isTrue);
      expect(c.muscles['chest']!.maxWeight, 200);
      expect(c.logWorkout('chest', 150, 1).isRecord, isFalse);
      expect(c.muscles['chest']!.maxWeight, 200);
    });

    test('прогрессия = база + лучший 1RM за каждый день журнала', () async {
      final c = make();
      await c.load();
      final base = c.progression('abs').length; // 5 базовых точек
      c.logWorkout('abs', 20, 10);
      c.logWorkout('abs', 40, 10); // тот же день — одна точка (лучшая)
      c.logWorkout('abs', 10, 10, daysAgo: 1); // вчера — отдельная точка
      final p = c.progression('abs');
      expect(p.length, base + 2 > 8 ? 8 : base + 2);
      expect(p.last, closeTo(53.3, 0.1)); // сегодня: 40 × 10
      expect(p[p.length - 2], closeTo(13.3, 0.1)); // вчера: 10 × 10
    });

    test('подход задним числом не «омолаживает» мышцу', () async {
      final c = make();
      await c.load();
      final before = c.muscles['chest']!.lastTrainedAt; // 48 ч назад (база)
      c.logWorkout('chest', 60, 5, daysAgo: 5);
      expect(c.muscles['chest']!.lastTrainedAt, before);
    });

    test('журнал отсортирован по времени, даже если вводили вразнобой', () async {
      final c = make();
      await c.load();
      c.logWorkout('chest', 60, 5);
      c.logWorkout('chest', 60, 5, daysAgo: 3);
      c.logWorkout('chest', 60, 5, daysAgo: 1);
      final times = c.sets.map((s) => s.at).toList();
      expect([...times]..sort(), times);
    });

    test('удаление подхода откатывает рекорд, время и последние подходы', () async {
      final c = make();
      await c.load();
      final baseMax = c.muscles['chest']!.maxWeight;
      final baseTrained = c.muscles['chest']!.lastTrainedAt;
      final baseSets = List<String>.of(c.muscles['chest']!.lastSets);
      c.logWorkout('chest', 300, 1); // «опечатка»
      expect(c.muscles['chest']!.maxWeight, 300);
      final removed = c.deleteSet(c.sets.single.id);
      expect(removed, isNotNull);
      final m = c.muscles['chest']!;
      expect(m.maxWeight, baseMax);
      expect(m.lastTrainedAt, baseTrained);
      expect(m.lastSets, baseSets);
      expect(c.sets, isEmpty);
    });

    test('«Отменить» возвращает удалённый подход', () async {
      final c = make();
      await c.load();
      c.logWorkout('chest', 100, 5);
      final removed = c.deleteSet(c.sets.single.id)!;
      c.restoreSet(removed);
      c.restoreSet(removed); // повторный вызов не создаёт дубль
      expect(c.sets.length, 1);
      expect(c.muscles['chest']!.lastSets.first, '100 кг × 5');
    });

    test('миллион килограммов — опечатка', () async {
      final c = make();
      await c.load();
      expect(c.logWorkout('chest', WorkoutSet.maxWeight + 1, 1).ok, isFalse);
      expect(c.logWorkout('chest', 100, WorkoutSet.maxReps + 1).ok, isFalse);
      expect(c.sets, isEmpty);
    });

    test('некорректный ввод и неизвестная мышца отклоняются', () async {
      final c = make();
      await c.load();
      expect(c.logWorkout('chest', 0, 5).ok, isFalse);
      expect(c.logWorkout('chest', 50, 0).ok, isFalse);
      expect(c.logWorkout('chest', 50, 5, daysAgo: -1).ok, isFalse);
      expect(c.logWorkout('нет такой', 50, 5).ok, isFalse);
      expect(c.sets, isEmpty);
    });

    test('lastSetFor возвращает последний подход по мышце', () async {
      final c = make();
      await c.load();
      expect(c.lastSetFor('chest'), isNull);
      c.logWorkout('chest', 80, 8);
      c.logWorkout('abs', 10, 20);
      c.logWorkout('chest', 90, 6);
      expect(c.lastSetFor('chest')!.weight, 90);
    });

    test('после подхода мышца «красная» и попадает в восстанавливающиеся', () async {
      final c = make();
      await c.load();
      c.logWorkout('chest', 100, 5);
      expect(c.muscles['chest']!.recoveryAt(now), closeTo(0.15, 1e-9));
      expect(c.recovery.recovering.map((m) => m.id), contains('chest'));
      final chest = c.recovery.recovering.firstWhere((m) => m.id == 'chest');
      expect(chest.hoursLeft, c.muscles['chest']!.recoveryHours.ceil());
    });

    test('журнал переживает сохранение и загрузку', () async {
      final c = make();
      await c.load();
      c.logWorkout('chest', 100, 5);
      c.logWorkout('abs', 20, 15, daysAgo: 2);
      await c.flush();
      final c2 = AppController(repo, clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.defaults(now: n));
      await c2.load();
      expect(c2.sets.length, 2);
      expect(c2.sets.last.muscleId, 'chest');
      expect(c2.muscles['chest']!.lastSets.first, '100 кг × 5');
    });

    test('журнал ограничен kMaxWorkoutSets: сверх предела подход не принимается, старые на месте', () async {
      final data = AppData.defaults(now: now);
      for (int i = 0; i < kMaxWorkoutSets; i++) {
        data.workoutSets.add(WorkoutSet(id: 's$i', muscleId: 'abs', at: now.subtract(Duration(days: 30, minutes: kMaxWorkoutSets - i)), weight: 10, reps: 10));
      }
      final c = make(data: data);
      await c.load();
      expect(c.logWorkout('abs', 20, 10).ok, isFalse);
      expect(c.sets.length, kMaxWorkoutSets);
      expect(c.sets.any((s) => s.id == 's0'), isTrue);
      expect(c.sets.last.weight, 10);
    });
  });

  group('цели', () {
    test('веха за выполненную цель — одна, сколько ни переключай', () async {
      final c = make();
      await c.load();
      final goal = c.goals.first;
      for (int i = 0; i < goal.checkpoints.length; i++) {
        c.toggleCheckpoint(goal.id, i, true);
      }
      // переключаем туда-сюда
      c.toggleCheckpoint(goal.id, 0, false);
      c.toggleCheckpoint(goal.id, 0, true);
      expect(c.milestones.where((e) => e.goalIds.contains(goal.id)).length, 1);
      // снятая галочка отменила прежнюю веху пометкой — запись осталась в журнале
      expect(c.allEvents.where((e) => e.goalIds.contains(goal.id) && e.kind == LifeEventKind.milestone && e.isVoided).length, 1);
    });

    test('addGoal разбирает чекпоинты и пропускает пустые строки', () async {
      final c = make();
      await c.load();
      c.addGoal('Цель', '', ['  один ', '', 'два']);
      final g = c.goals.last;
      expect(g.checkpoints.map((e) => e.title), ['один', 'два']);
      expect(g.category, 'Стратегия');
    });

    test('списки изменяемы (раньше const-списки падали на insert/add)', () async {
      final c = make();
      await c.load();
      expect(() => c.addSalaryStep('2027', 'CTO', 500000), returnsNormally);
    });
  });

  group('граф', () {
    test('удаление узла удаляет его связи', () async {
      final c = make();
      await c.load();
      c.deleteNode('n_sleep');
      expect(c.nodeById('n_sleep'), isNull);
      expect(c.graphEdges.any((e) => e.fromId == 'n_sleep' || e.toId == 'n_sleep'), isFalse);
    });

    test('addEdge: без петель, дублей (в обе стороны) и несуществующих узлов', () async {
      final c = make();
      await c.load();
      expect(c.addEdge('n_salary', 'n_salary'), isFalse);
      expect(c.addEdge('n_salary', 'n_capital'), isFalse);
      expect(c.addEdge('n_capital', 'n_salary'), isFalse);
      expect(c.addEdge('n_salary', 'нет'), isFalse);
      expect(c.addEdge('n_goal_salary', 'n_cushion'), isTrue);
    });

    test('moveNode зажимает позицию в границах холста', () async {
      final c = make();
      await c.load();
      c.moveNode('n_salary', const Offset(5, -5));
      expect(c.nodeById('n_salary')!.position, const Offset(0.95, 0.05));
    });

    test('подписи узлов не подменяются данными (граф — о связях, числа — на своих экранах)', () async {
      final c = make();
      await c.load();
      c.updateWealth(netWorth: 3000000, income: 450000);
      expect(c.nodeById('n_capital')!.label, 'Капитал');
      expect(c.nodeById('n_salary')!.label, 'Зарплата');
    });

    test('addNode: пустое имя отклоняется, история роста узлов обновляется', () async {
      final c = make();
      await c.load();
      expect(c.addNode('   ', 'mind'), isFalse);
      final n = c.graphNodes.length;
      expect(c.addNode('Новый', 'gym'), isTrue);
      expect(c.snapshotFor(c.now)!.graphNodes, n + 1);
    });
  });

  group('сохранение', () {
    test('flush пишет данные в репозиторий', () async {
      final c = make();
      await c.load();
      c.updateWealth(netWorth: 42);
      await c.flush();
      expect(repo.data!.netWorth, 42);
    });

    test('если загрузка не удалась — НИЧЕГО не записывается (данные пользователя в безопасности)', () async {
      final c = make(loadError: StateError('диск недоступен'));
      await c.load();
      expect(c.loaded, isFalse);
      expect(c.loadFailed, isTrue);
      expect(c.storageProblem, contains('Хранилище недоступно'));
      c.updateWealth(netWorth: 1);
      await c.flush();
      expect(repo.saveCalls, 0);
    });

    test('повреждённые данные — только чтение: подставленное не затирает настоящее в базе', () async {
      final damaged = AppData.fromJson({...AppData.blank(now: now).toJson(), 'goals': 'не список'}, now: now);
      final c = make(data: damaged);
      await c.load();
      expect(c.loaded, isTrue);
      expect(c.loadFailed, isTrue); // баннер «изменения не сохраняются»
      expect(c.storageProblem, allOf(contains('Повреждены: цели'), contains('из резервной копии')));
      c.updateWealth(netWorth: 1);
      await c.flush();
      expect(repo.saveCalls, 0);
    });

    test('схема новее — запись тоже отключена', () async {
      final c = make(loadError: const SchemaTooNewException(99));
      await c.load();
      expect(c.storageProblem, contains('более новой версией'));
      await c.flush();
      expect(repo.saveCalls, 0);
    });

    test('ошибка восстановления шифрования блокирует сохранение даже после успешного чтения', () async {
      final c = make(data: AppData.defaults(now: now));
      c.blockWrites('recover failed');
      await c.load();
      expect(c.loaded, isTrue);
      expect(c.loadFailed, isTrue);

      c.updateWealth(netWorth: 999);
      await c.flush();
      expect(repo.saveCalls, 0);

      // файл базы в неизвестном состоянии: копия не «восстанавливается» только на вид — сначала сброс хранилища
      final backup = c.exportBackup();
      expect(c.restoreBlocked, isTrue);
      expect(c.importBackup(backup), isFalse);
      await c.flush();
      expect(repo.saveCalls, 0);
      await c.onStorageReset();
      expect(c.importBackup(backup), isTrue);
    });

    test('восстановление из копии при повреждённых данных записывается и снимает предупреждение', () async {
      final good = make();
      await good.load();
      good.updateWealth(netWorth: 777);
      final backup = good.exportBackup();

      final c = make(data: AppData.fromJson({...AppData.blank(now: now).toJson(), 'goals': 'не список'}, now: now));
      await c.load();
      expect((c.loadFailed, c.restoreBlocked), (true, false));
      expect(c.importBackup(backup), isTrue);
      await c.flush();
      expect(repo.data!.netWorth, 777);
      expect((c.loadFailed, c.storageProblem), (false, null));
    });

    test('восстановление после сбоя чтения: предупреждение уходит, только когда копия записана', () async {
      final c = make(loadError: StateError('busy'));
      await c.load();
      final backup = (AppData.blank(now: now)..netWorth = 5).toJson();
      expect(c.importBackup(jsonEncode(backup)), isTrue);
      repo.failSaves = 1;
      await c.flush();
      expect(c.loadFailed, isTrue);
      await c.flush();
      expect((c.loadFailed, c.storageProblem, repo.data!.netWorth), (false, null, 5));
    });

    test('данные более новой версии копией не затираются', () async {
      final c = make(loadError: const SchemaTooNewException(99));
      await c.load();
      expect(c.importBackup(jsonEncode(AppData.blank(now: now).toJson())), isFalse);
      await c.flush();
      expect(repo.saveCalls, 0);
    });

    test('успешный сброс хранилища снимает блокировку и разрешает запись в новую базу', () async {
      final c = make(data: AppData.defaults(now: now));
      c.blockWrites('recover failed');
      await c.load();
      expect(c.loadFailed, isTrue);
      expect(repo.saveCalls, 0);

      // Сброс удаляет прежнюю БД; имитируем пустое хранилище перед повторной загрузкой.
      repo.data = null;
      await c.onStorageReset();
      expect(c.loaded, isTrue);
      expect(c.loadFailed, isFalse);
      c.updateWealth(netWorth: 123);
      await c.flush();
      expect(repo.saveCalls, 1);
      expect(repo.data!.netWorth, 123);
    });

    test('первый запуск (данных нет) — запись разрешена', () async {
      final c = make();
      await c.load();
      expect(c.loaded, isTrue);
    });
  });

  group('резервная копия', () {
    test('экспорт → импорт восстанавливает данные', () async {
      final c = make();
      await c.load();
      c.updateWealth(netWorth: 123456);
      final backup = c.exportBackup();

      final c2 = make();
      await c2.load();
      expect(c2.importBackup(backup), isTrue);
      expect(c2.netWorth, 123456);
    });

    test('мусор и чужой JSON отклоняются, данные не тронуты', () async {
      final c = make();
      await c.load();
      final before = c.netWorth;
      expect(c.importBackup('это не json'), isFalse);
      expect(c.importBackup('[1,2,3]'), isFalse);
      expect(c.importBackup('{"netWorth": 1}'), isFalse); // нет schemaVersion
      expect(c.importBackup('{"schemaVersion": 999}'), isFalse);
      expect(c.netWorth, before);
    });

    test('некорректная версия схемы резервной копии отклоняется', () async {
      final c = make();
      await c.load();
      c.updateWealth(netWorth: 654321);
      final backup = jsonDecode(c.exportBackup()) as Map<String, dynamic>;

      for (final invalidVersion in [-1, 0, 3.5, '3']) {
        backup['schemaVersion'] = invalidVersion;
        expect(c.importBackup(jsonEncode(backup)), isFalse, reason: 'schemaVersion=$invalidVersion');
        expect(c.netWorth, 654321);
      }
    });

    test('повреждённое поле резервной копии отклоняется без замены текущих данных', () async {
      final c = make();
      await c.load();
      c.updateWealth(netWorth: 765432);
      final backup = jsonDecode(c.exportBackup()) as Map<String, dynamic>;
      backup['netWorth'] = 'not-a-number';

      expect(c.importBackup(jsonEncode(backup)), isFalse);
      expect(c.netWorth, 765432);

      backup['netWorth'] = null; // «не указан» — законное значение, а не повреждение
      expect(c.importBackup(jsonEncode(backup)), isTrue);
      expect(c.netWorth, isNull);
    });
  });

  test('слушатели уведомляются об изменениях', () async {
    final c = make();
    await c.load();
    int calls = 0;
    c.addListener(() => calls++);
    c.updateHealth(steps: 100);
    expect(calls, 1);
  });

  test('импорт отклоняет правило повторения с неизвестной категорией', () async {
    final sourceData = AppData.defaults(now: now);
    sourceData.recurring.add(RecurringTx(
      id: 'rec_unknown_category',
      categoryId: 'missing_category',
      amount: 100,
      dayOfMonth: now.day,
      start: DateTime(now.year, now.month, now.day),
    ));
    final source = make(data: sourceData);
    await source.load();
    final backup = source.exportBackup();

    final target = make(data: AppData.defaults(now: now));
    await target.load();
    final before = target.netWorth;

    expect(target.importBackup(backup), isFalse);
    expect(target.netWorth, before);
    expect(target.recurring, isEmpty);
  });

}
