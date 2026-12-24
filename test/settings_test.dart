
import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/state/app_controller.dart';

void main() {
  late DateTime now;
  late MemoryAppRepository repo;

  Future<AppController> make({bool blank = false, AppData? data}) async {
    repo = MemoryAppRepository(data: data);
    final c = AppController(
      repo,
      clock: () => now,
      saveDelay: Duration.zero,
      initialData: blank ? (n) => AppData.blank(now: n) : (n) => AppData.defaults(now: n),
    );
    await c.load();
    return c;
  }

  setUp(() => now = DateTime(2026, 10, 24, 12));

  group('чистый старт', () {
    test('новая установка: пусто, знакомство не пройдено', () async {
      final c = await make(blank: true);
      expect(c.onboardingDone, isFalse);
      expect(c.isBlank, isTrue);
      expect(c.netWorth, isNull); // не указан — не ноль
      expect((c.stepsGoal, c.proteinGoal), (null, null)); // заводских норм нет
      expect((c.dailySteps, c.activeCalories, c.proteinGrams), (null, null, null));
      expect(c.goals, isEmpty);
      expect(c.milestones, isEmpty);
      expect(c.salaryHistory, isEmpty);
      expect(c.transactions, isEmpty);
      expect(c.sets, isEmpty);
      expect(c.muscles.length, 12);
      expect(c.userName, '');
    });

    test('любая запись человека — уже не «пусто»: примеры её не затирают', () async {
      final writes = <String, void Function(AppController)>{
        'событие': (c) => c.addEvent(title: 'Прогулка', dimensions: ['body']),
        'процесс': (c) => c.addProcess(title: 'Английский', dimensions: ['mind']),
        'задача': (c) => c.addTask(title: 'Врач', dimensions: ['body']),
        'цель': (c) => c.addGoal('Цель', 'x', const []),
        'эксперимент': (c) => c.addExperiment(title: 'Сон', metric: 'sleep', startedAt: now, days: 7),
        'отметка дня': (c) => c.setCheckIn(now, rating: 4),
        'подход': (c) => c.logWorkout('chest', 50, 5),
        'вес': (c) => c.addWeight(80),
        'операция': (c) => c.addTransaction(categoryId: 'food', amount: 10),
        'повторяющаяся': (c) => c.addRecurring(categoryId: 'food', amount: 10, dayOfMonth: 28),
        'бюджет': (c) => c.setBudget('food', 100),
        'счёт': (c) => c.addAccount('Карта', 100),
        'счёт к оплате': (c) => c.addBill(title: 'Интернет', amount: 10, firstDue: now),
        'категория': (c) => c.addCategory('Кот', isIncome: false),
        'правило': (c) => c.addImportRule('Кофейня', 'food'),
        'узел': (c) => c.addNode('Идея', 'mind'),
        'шаги': (c) => c.updateHealth(steps: 5000),
        'капитал': (c) => c.updateWealth(netWorth: 1),
        'план дохода': (c) => c.updateWealth(income: 1),
      };
      for (final e in writes.entries) {
        final c = await make(blank: true);
        e.value(c);
        expect(c.isBlank, isFalse, reason: e.key);
        final before = c.exportBackup();
        c.restartOnboarding();
        c.completeOnboarding(demo: true);
        expect(c.exportBackup().replaceAll('"onboardingDone": true', '"onboardingDone": false'), before, reason: e.key);
      }
    });

    test('мышцы без истории: о восстановлении сказать нечего, рекорда нет, прогрессия начинается с журнала', () async {
      final c = await make(blank: true);
      expect((c.recovery.recovered, c.recovery.total), (0, 0)); // ни одной тренировки — ни одной «восстановленной» группы
      expect(c.muscles['chest']!.maxWeight, 0);
      expect(c.progression('chest'), isEmpty); // нет данных
      c.logWorkout('chest', 100, 5);
      expect(c.progression('chest'), [112.5]); // без «нулевой» базовой точки
      expect((c.recovery.recovered, c.recovery.total), (0, 1)); // остальные группы не считаются
      // в первый день сравнивать не с чем: и второй подход, и более тяжёлый — не «новый рекорд»
      expect([c.logWorkout('abs', 20, 10).isRecord, c.logWorkout('abs', 30, 10).isRecord], [false, false]);
      now = now.add(const Duration(days: 1));
      expect([c.logWorkout('abs', 30, 10).isRecord, c.logWorkout('abs', 31, 10).isRecord], [false, true]);
    });

    test('стартовый граф пуст — без демонстрационных узлов; списки изменяемы', () async {
      final c = await make(blank: true);
      expect(c.graphNodes, isEmpty);
      expect(c.graphEdges, isEmpty);
      expect(() => c.addNode('Идея', 'mind'), returnsNormally);
      expect(() => c.updateHealth(steps: 5000), returnsNormally); // недельные истории не фиксированной длины
      c.refresh();
      expect(c.stepsWeekHistory.length, 7);
    });

    test('узлы примеров — обычные узлы: подписи без чисел, данные их не подменяют, переименовать можно', () async {
      final c = await make();
      c.updateWealth(netWorth: 1500000, income: 200000);
      expect(c.nodeById('n_capital')!.label, 'Капитал');
      expect(c.updateNode('n_capital', label: 'Сбережения'), isTrue);
      expect(c.nodeById('n_capital')!.label, 'Сбережения');
    });

    test('чистое состояние сохраняется и читается', () async {
      final c = await make(blank: true);
      await c.flush();
      final c2 = AppController(repo, clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.defaults(now: n));
      await c2.load();
      expect(c2.onboardingDone, isFalse);
      expect(c2.muscles.length, 12);
      expect(c2.goals, isEmpty);
    });
  });

  group('существующие данные', () {
    test('сохранение без полей настроек — значения чистого старта, а не примеров', () {
      final d = AppData.fromJson({'netWorth': 5});
      expect(d.onboardingDone, isFalse);
      expect(d.userName, '');
      expect((d.stepsGoal, d.proteinGoal), (null, null));
    });

    test('демо-данные по умолчанию — «как у существующего пользователя»', () async {
      final c = await make();
      expect(c.onboardingDone, isTrue);
      expect(c.userName, 'Александр');
      expect(c.isBlank, isFalse);
    });
  });

  group('настройки', () {
    test('имя очищается: пробелы, переносы, длина', () async {
      final c = await make();
      c.setUserName('   Мария   Иванова \n');
      expect(c.userName, 'Мария Иванова');
      expect(c.setUserName('А' * 41), isFalse); // не обрезается молча: прежнее остаётся, окно называет причину
      expect(c.userName, 'Мария Иванова');
      expect(c.setUserName('А' * 40), isTrue);
      c.setUserName('   ');
      expect(c.userName, '');
    });

    test('цели дня: допустимые значения применяются, недопустимые отклоняются, null снимает', () async {
      final c = await make();
      expect((c.setStepsGoal(12000), c.setProteinGoal(150)), (true, true));
      expect((c.stepsGoal, c.proteinGoal), (12000, 150));

      expect([c.setStepsGoal(0), c.setStepsGoal(100001), c.setProteinGoal(0), c.setProteinGoal(1001)], everyElement(isFalse));
      expect((c.stepsGoal, c.proteinGoal), (12000, 150));

      expect((c.setStepsGoal(null), c.setProteinGoal(null)), (true, true));
      await c.flush();
      final c2 = AppController(repo, clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.defaults(now: n));
      await c2.load();
      expect((c2.stepsGoal, c2.proteinGoal), (null, null)); // снятая цель не возвращается после перезапуска
    });

    test('настройки переживают сохранение', () async {
      final c = await make();
      c
        ..setUserName('Мария')
        ..setStepsGoal(8000)
        ..setProteinGoal(120);
      await c.flush();
      final c2 = AppController(repo, clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.defaults(now: n));
      await c2.load();
      expect(c2.userName, 'Мария');
      expect(c2.stepsGoal, 8000);
      expect(c2.proteinGoal, 120);
    });
  });

  group('знакомство', () {
    test('завершение применяет имя, цели и деньги', () async {
      final c = await make(blank: true);
      c.completeOnboarding(userName: ' Мария ', stepsGoal: 9000, proteinGoal: 110, netWorth: 250000, income: 90000, expense: 60000);
      expect(c.onboardingDone, isTrue);
      expect(c.userName, 'Мария');
      expect(c.stepsGoal, 9000);
      expect(c.proteinGoal, 110);
      expect(c.netWorth, 250000);
      expect(c.monthlyIncome, 90000);
      expect(c.monthlyExpense, 60000);
      expect(c.isBlank, isFalse); // капитал указан
    });

    test('пустые и недопустимые значения ничего не выдумывают', () async {
      final c = await make(blank: true);
      c.completeOnboarding(userName: '', stepsGoal: 0, proteinGoal: 5000, income: -1, expense: -1);
      expect(c.onboardingDone, isTrue);
      expect((c.stepsGoal, c.proteinGoal, c.netWorth), (null, null, null));
      expect(c.monthlyIncome, 0);
      expect(c.monthlyExpense, 0);
    });

    test('«примеры данных» заполняют пустое приложение, настройки сохраняются', () async {
      final c = await make(blank: true);
      c.completeOnboarding(userName: 'Мария', stepsGoal: 9000, demo: true);
      expect(c.goals, isNotEmpty);
      expect(c.muscles['chest']!.maxWeight, 120);
      expect(c.userName, 'Мария');
      expect(c.stepsGoal, 9000);
      expect(c.onboardingDone, isTrue);
    });

    test('«примеры данных» НЕ затирают реальные данные при повторном знакомстве', () async {
      final c = await make(blank: true);
      c.completeOnboarding(userName: 'Мария');
      c.logWorkout('chest', 100, 5);
      c.addTransaction(categoryId: 'food', amount: 700);
      c.restartOnboarding();
      expect(c.onboardingDone, isFalse);
      c.completeOnboarding(userName: 'Мария', demo: true);
      expect(c.sets.length, 1);
      expect(c.transactions.length, 1);
      expect(c.goals, isEmpty);
    });

    test('restartOnboarding не меняет данные', () async {
      final c = await make();
      final w = c.netWorth;
      c.restartOnboarding();
      expect(c.onboardingDone, isFalse);
      expect(c.netWorth, w);
      expect(c.goals, isNotEmpty);
    });

    test('состояние знакомства переживает перезапуск', () async {
      final c = await make(blank: true);
      c.completeOnboarding(userName: 'Мария');
      await c.flush();
      final c2 = AppController(repo, clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
      await c2.load();
      expect(c2.onboardingDone, isTrue);
      expect(c2.userName, 'Мария');
    });
  });

  group('сброс данных', () {
    test('чистый сброс: данные очищены, имя/цели/Health Connect сохранены', () async {
      final c = await make();
      c
        ..setUserName('Мария')
        ..setStepsGoal(8000)
        ..setProteinGoal(120);
      c.logWorkout('chest', 100, 5);
      c.addTransaction(categoryId: 'food', amount: 700);
      c.addRecurring(categoryId: 'subs', amount: 500, dayOfMonth: 24);
      c.setBudget('food', 1000);
      c.resetAllData();
      expect(c.isBlank, isTrue);
      expect(c.sets, isEmpty);
      expect(c.transactions, isEmpty);
      expect(c.recurring, isEmpty);
      expect(c.budgets, isEmpty);
      expect(c.goals, isEmpty);
      expect(c.userName, 'Мария');
      expect(c.stepsGoal, 8000);
      expect(c.proteinGoal, 120);
      expect(c.onboardingDone, isTrue); // знакомство повторно не запускается
    });

    test('сброс с примерами', () async {
      final c = await make(blank: true);
      c.completeOnboarding(userName: 'Мария');
      c.resetAllData(demo: true);
      expect(c.goals, isNotEmpty);
      expect(c.userName, 'Мария');
    });

    test('сброс доходит до хранилища (строки удаляются)', () async {
      final c = await make();
      c.logWorkout('chest', 100, 5);
      await c.flush();
      expect(repo.data!.workoutSets, isNotEmpty);
      c.resetAllData();
      await c.flush();
      expect(repo.data!.workoutSets, isEmpty);
      expect(repo.data!.goals, isEmpty);
    });
  });

  test('AppData.blank: круг JSON', () {
    final d = AppData.blank(now: DateTime(2026, 10, 24));
    final back = AppData.fromJson(d.toJson());
    expect(back.onboardingDone, isFalse);
    expect(back.muscles.length, 12);
    expect(back.graphNodes, isEmpty);
    expect(back.userName, '');
    expect(back.lastDay, '2026-10-24');
  });
}
