import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:material_ui/material_ui.dart';
import 'package:catenna/app.dart';
import 'package:catenna/core/chronicle.dart';
import 'package:catenna/core/currency.dart';
import 'package:catenna/core/finance_categories.dart';
import 'package:catenna/core/finance_stats.dart';
import 'package:catenna/core/life_events.dart';
import 'package:catenna/core/open_export.dart';
import 'package:catenna/core/rhythm.dart';
import 'package:catenna/core/statement_import.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/data/health_source.dart';
import 'package:catenna/data/sqlite_app_repository.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/models/life_process.dart';
import 'package:catenna/models/models.dart';
import 'package:catenna/security/security_service.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/ui/screens/chronicle_screen.dart';
import 'package:catenna/ui/screens/events_screen.dart';
import 'package:catenna/ui/screens/finance_screen.dart';
import 'package:catenna/ui/screens/journal_screen.dart';
import 'package:catenna/ui/screens/resources_screen.dart';
import 'package:catenna/ui/widgets/health_actions.dart';
import 'package:catenna/ui/widgets/process_ui.dart';

/// Число на экране значит ровно то, что под ним написано: названы период, дата и источник, а чего человек не вводил —
/// того на экране нет. Каждая проверка — пример, на котором экран раньше говорил неправду.
void main() {
  late DateTime now;
  setUp(() => now = DateTime(2026, 11, 20, 12)); // пятница

  AppController make({HealthDataSource? health}) {
    final c = AppController(MemoryAppRepository(),
        clock: () => now, saveDelay: Duration.zero, health: health, initialData: (n) => AppData.blank(now: n)..onboardingDone = true);
    addTearDown(c.dispose);
    return c;
  }

  Future<AppController> boot(WidgetTester tester, void Function(AppController) fill, {Widget Function(AppController)? open}) async {
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = make();
    await c.load();
    fill(c);
    await tester.pumpWidget(CatennaApp(controller: c, security: SecurityService.disabled()));
    await tester.pumpAndSettle();
    if (open != null) {
      tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => open(c)));
      await tester.pumpAndSettle();
    }
    return c;
  }

  Future<void> tab(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  group('капитал: не назван — не число', () {
    test('покупка его не создаёт; названный позже не сдвинут на прежние траты', () {
      final c = make()..addTransaction(categoryId: 'food', amount: 350);
      expect((c.netWorth, c.snapshotFor(now)?.netWorth), (null, null));
      expect(c.netWorthMovedByTransactions, isFalse);

      c.updateWealth(netWorth: 1000);
      expect((c.netWorth, c.netWorthMovedByTransactions), (1000, false));
      c.addTransaction(categoryId: 'food', amount: 100);
      expect((c.netWorth, c.netWorthMovedByTransactions), (900, true));
      c.deleteTransaction(c.transactions.last.id);
      c.deleteTransaction(c.transactions.single.id); // прежняя трата капитала не меняла — и удаление не меняет
      expect(c.netWorth, 1000);
    });

    test('копия прежней версии: число, сложенное из одних операций, — «не указан»; названное остаётся', () {
      final c = make()
        ..updateWealth(netWorth: 1)
        ..addTransaction(categoryId: 'food', amount: 350);
      final j = jsonDecode(c.exportBackup()) as Map<String, dynamic>..['schemaVersion'] = 26;
      final guessed = AppData.fromJson({...j, 'netWorth': -350}, strict: true);
      expect((guessed.netWorth, guessed.transactions.single.affectsNetWorth), (null, false));
      final named = AppData.fromJson({...j, 'netWorth': 650}, strict: true);
      expect((named.netWorth, named.transactions.single.affectsNetWorth), (650, true));
      expect(AppData.fromJson({...j, 'schemaVersion': kSchemaVersion, 'netWorth': -350}, strict: true).netWorth, -350); // в новой схеме это уже слова человека
    });

    test('то же в базе телефона: операции лежат в своей таблице, а перевод их видит и записывает', () async {
      final db = await SqliteAppRepository.openDb(databaseFactoryFfi, inMemoryDatabasePath);
      addTearDown(db.close);
      SqliteAppRepository repo() => SqliteAppRepository(opener: () async => db);
      final old = make()
        ..updateWealth(netWorth: 0)
        ..addTransaction(categoryId: 'food', amount: 350);
      await repo().save(AppData.fromJson(jsonDecode(old.exportBackup()) as Map<String, dynamic>, strict: true));
      expect(await db.update('kv', {'v': '26'}, where: 'k = ?', whereArgs: ['schemaVersion']), 1);
      for (var i = 0; i < 2; i++) { // второй раз — уже из переписанной базы
        final d = (await repo().load())!;
        expect((d.netWorth, d.transactions.single.affectsNetWorth, d.damaged.length), (null, false, 0), reason: 'загрузка $i');
      }
    });

    test('в Хронике — в дни, когда стал другим, а не каждый день', () async {
      final c = make()..updateWealth(netWorth: 1000);
      for (var i = 0; i < 3; i++) {
        now = now.add(const Duration(days: 1));
        c.refresh();
      }
      c.updateWealth(netWorth: 1500);
      final days = [for (final m in groupChronicle(const [], snapshots: c.snapshotsByDay, includeQuietDays: true)) ...m.days];
      expect([for (final d in days) (d.day, d.netWorthChanged)], [('2026-11-23', true), ('2026-11-20', true)]);
    });
  });

  group('деньги', () {
    test('перевод между своими счетами — не доход, не расход, не капитал и не трата времени жизни', () {
      final c = make()..updateWealth(netWorth: 100000);
      c.addTransaction(categoryId: kTransferOut, amount: 50000);
      final out = c.transactions.single.id;
      c
        ..addTransaction(categoryId: kTransferIn, amount: 50000, at: now)
        ..addTransaction(categoryId: 'food', amount: 700);
      final m = monthTotals(c.transactions, 2026, 11);
      expect((m.income, m.expense, c.netWorth), (0, 700, 99300));
      expect([for (final e in expenseByCategory(c.transactions, 2026, 11)) e.key], ['food']);
      expect(c.resourceBreakdownFor(7).financeExpense, 700);
      expect(c.setBudget(kTransferOut, 1000), isFalse); // лимит — у расходов
      expect(transactionsCsv(c.transactions), contains('перевод'));

      // правкой расход становится переводом и обратно — капитал следует за этим
      expect(c.updateTransaction(out, categoryId: 'food', amount: 50000, at: now, note: '', affectsNetWorth: true), isTrue);
      expect(c.netWorth, 49300);
      expect(c.updateTransaction(out, categoryId: kTransferOut, amount: 50000, at: now, note: '', affectsNetWorth: true), isTrue);
      expect(c.netWorth, 99300);
    });

    test('правило разбора, сделавшее расход переводом, возвращает капитал', () {
      final c = make()..updateWealth(netWorth: 10000);
      c.importStatement('Дата;Сумма;Описание\n18.11.2026;-3000;На накопительный\n', detectMapping(['Дата', 'Сумма', 'Описание']), name: 'Банк', affectsNetWorth: true);
      expect(c.netWorth, 7000);
      c.addImportRule('накопительный', kTransferOut);
      expect(c.applyRulesToImported(), 1);
      expect(c.netWorth, 10000);
    });

    testWidgets('норма сбережений — за последний полный месяц и с его именем', (tester) async {
      final c = await boot(tester, (c) {
        c
          ..updateWealth(netWorth: 1000, income: 100000) // в плане только доход: «100 %» никто не обещал
          ..addTransaction(categoryId: 'salary', amount: 200000)
          ..addTransaction(categoryId: 'food', amount: 500);
      });
      await tab(tester, 'tab_material');
      expect(find.byKey(const ValueKey('savings_rate')), findsNothing); // начало месяца — не «99 %»
      c
        ..addTransaction(categoryId: 'salary', amount: 100000, at: DateTime(2026, 10, 5))
        ..addTransaction(categoryId: 'food', amount: 75000, at: DateTime(2026, 10, 9));
      await tester.pumpAndSettle();
      expect(text(tester, 'savings_rate'), allOf(contains('октябрь'), contains('25')));
      c.updateWealth(netWorth: 5000);
      c.addTransaction(categoryId: 'food', amount: 100);
      await tester.pumpAndSettle();
      expect(find.text(tr.netWorthManualMoved), findsOneWidget);
    });

    testWidgets('пустой месяц — «нет операций», а не «баланс +0 ₽»; полоса — только при лимите', (tester) async {
      final c = await boot(tester, (_) {}, open: (c) => FinanceScreen(controller: c));
      expect(find.textContaining('+0'), findsNothing);
      expect(find.text(tr.noTransactions), findsWidgets);
      c.addTransaction(categoryId: 'food', amount: 500);
      await tester.pumpAndSettle();
      expect(find.textContaining(tr.monthOngoing), findsWidgets);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      c.setBudget('food', 1000);
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    test('зарплата — по годам, а не в порядке ввода', () {
      final steps = [for (final y in ['2025', 'когда-то', '2021–2023', '2023']) SalaryStep(year: y, role: '', salary: 1)];
      expect(salaryOrder(steps), [2, 3, 0, 1]);
    });
  });

  group('тело', () {
    testWidgets('вес: изменение — с настоящей даты прошлого замера, у ИМТ — дата веса', (tester) async {
      await boot(tester, (c) {
        c
          ..addWeight(90, at: DateTime(2025, 12, 15))
          ..addWeight(80, at: DateTime(2026, 11, 19))
          ..setHeight(180);
      });
      await tab(tester, 'tab_body');
      expect(text(tester, 'weight_change'), 'с 15.12.2025: −10 кг');
      expect(find.text(tr.measuredOn('19.11.2026')), findsOneWidget);
      expect(find.text(tr.bmiMeasuredOn('19.11.2026')), findsOneWidget);
      expect(find.text(tr.weightRange(2, '80', '90 кг')), findsOneWidget); // график с числами
    });

    testWidgets('нет данных — прочерк; норм, которых человек не ставил, нет', (tester) async {
      final c = await boot(tester, (_) {});
      Finder steps(String s) => find.descendant(of: find.byKey(const ValueKey('steps_tile')), matching: find.textContaining(s));
      expect(steps('—'), findsOneWidget);
      expect(steps('Цель'), findsNothing);
      await tab(tester, 'tab_body');
      expect(find.textContaining(RegExp(r'10\s000|140')), findsNothing);
      expect(find.text('0 кг'), findsNothing);

      c
        ..updateHealth(steps: 0) // введённый человеком ноль — данные
        ..setStepsGoal(8000);
      await tab(tester, 'tab_today');
      expect(steps('0'), findsWidgets);
      expect(steps('Цель'), findsOneWidget);
      expect((c.dailySteps, c.snapshotFor(now)!.steps, c.activeCalories), (0, 0, null));
    });

    test('расчётный 1RM — целым и со знаком «примерно»', () {
      expect([fmtOneRm(82.9), fmtOneRm(0)], ['≈ 83 кг', '—']);
    });

    test('прогрессия 1RM называет свои даты; одна тренировка — сравнивать нечего', () {
      final c = make()..logWorkout('chest', 100, 5, daysAgo: 9);
      expect(c.progressionChange('chest'), isNull);
      c.logWorkout('chest', 80, 5);
      final x = c.progressionChange('chest')!;
      expect((dayKey(x.from), dayKey(x.to)), ('2026-11-11', '2026-11-20'));
      expect((x.was.round(), x.now.round()), (113, 90));
    });

    test('«дней назад» — по календарю, а не по суткам', () {
      final c = make();
      now = DateTime(2026, 11, 18, 21);
      c.logWorkout('chest', 80, 5);
      now = DateTime(2026, 11, 20, 8);
      expect(c.muscles['chest']!.lastTrainedOn(now), contains('2 '));
    });

    testWidgets('журнал: у старого подхода нет сегодняшнего восстановления, прогресс — с датами', (tester) async {
      await boot(tester, (c) {
        c
          ..logWorkout('chest', 100, 5, daysAgo: 9)
          ..logWorkout('chest', 80, 5);
      }, open: (c) => JournalScreen(controller: c));
      await tester.tap(find.text('Грудные мышцы').first); // фильтр по группе
      await tester.pumpAndSettle();
      expect(find.textContaining('11.11.2026 → 20.11.2026'), findsOneWidget);
      expect(find.textContaining('≈ 113 кг → ≈ 90 кг'), findsOneWidget);
    });

    test('время синхронизации — с датой, если это не сегодня', () async {
      final c = make(health: FakeHealthSource());
      await c.load();
      await c.connectHealth();
      expect(healthStatusLine(c), isNot(contains('20.11.2026')));
      now = DateTime(2026, 11, 22, 8);
      expect(healthStatusLine(c), contains('20.11.2026 12:00'));
    });
  });

  group('события, процессы, обзор', () {
    void addTwo(AppController c) => c
      ..addEvent(title: 'Бег', dimensions: [LifeDimension.body], at: DateTime(2026, 11, 13, 18), cost: const ResourceCost(minutes: 60))
      ..addEvent(title: 'Книга', dimensions: [LifeDimension.mind], at: DateTime(2026, 11, 14, 9), cost: const ResourceCost(minutes: 30));

    testWidgets('«7 дней» — одни и те же дни в Событиях и Ресурсах', (tester) async {
      final c = await boot(tester, addTwo, open: (c) => EventsScreen(controller: c));
      expect(c.resourceBreakdownFor(7).total.events, 1); // 13-е — уже восьмой день
      expect(find.text(tr.last7DaysEvents(1)), findsOneWidget);
      expect(find.textContaining('30 мин'), findsWidgets);
      expect(find.text(tr.timeLine('1 ч 30 мин')), findsNothing);
    });

    test('веха приложения и обзор недели — не вложенные события', () {
      final c = make();
      now = DateTime(2026, 9, 1, 12);
      c.addGoal('Доход', 'Карьера', []);
      now = DateTime(2026, 11, 20, 12);
      final id = c.goals.single.id;
      c.addCheckpoint(id, '', link: const MetricLink(kind: MetricLink.income, target: 1000));
      c.addTransaction(categoryId: 'salary', amount: 1000, at: DateTime(2026, 10, 5));
      final auto = c.milestones.single;
      expect((auto.source, auto.isSummary, dayKey(auto.at)), (EventSource.auto, true, '2026-10-05'));
      expect(auto.recordedAt, now); // случилось в октябре, а записано сейчас
      c.addEvent(title: 'Сам отметил', dimensions: [LifeDimension.mind], kind: LifeEventKind.milestone, goalIds: [id]);
      expect(c.events.last.isSummary, isFalse);
      expect(c.goalFactOf(id).resources.events, 1);
      expect(summarizeEvents(c.events).events, 1);
    });

    test('сумма без полных данных говорит, по скольким событиям она сложена', () {
      final s = summarizeEvents([
        for (final m in [30, null, null]) LifeEvent(id: 'e$m', at: now, recordedAt: now, kind: LifeEventKind.action, title: 'x', dimensions: const ['mind'], cost: ResourceCost(minutes: m, money: 700)),
      ]);
      expect(resourceLine(s), '3 события · 30 мин (указано в 1 из 3) · ${fmtCur(2100)}');
      expect(resourceLine(s, money: false), '3 события · 30 мин (указано в 1 из 3)');
    });

    test('энергия: сколько событий с какой оценкой, без среднего', () {
      expect(energyDistribution({2: 1, 4: 2}), '2 события на 4, 1 событие на 2');
    });

    test('ритм: пауза — с числом, неполная первая неделя — без нормы, дата — по языку', () {
      final c = make();
      final id = c.addProcess(title: 'Бег', dimensions: [LifeDimension.body], startedAt: DateTime(2026, 11, 19), rhythm: ProcessRhythm(at: now, times: 3))!;
      c.addEvent(title: 'Бег', dimensions: [LifeDimension.body], processIds: [id], at: DateTime(2026, 11, 19, 8));
      RhythmSpan current() => rhythmHistory(c.processById(id)!, c.events, now).first;
      expect((current().target, current().done), (null, 1)); // начат в четверг
      expect(rhythmNowLabel(c.processById(id)!.rhythm!, current()), 'на этой неделе 1 · ${tr.partialPeriod}');
      now = DateTime(2026, 11, 25, 12);
      expect(current().target, 3);
      c.setProcessStatus(id, ProcessStatus.paused);
      now = DateTime(2026, 12, 2, 12);
      c.addEvent(title: 'Пробежался', dimensions: [LifeDimension.body], processIds: [id]);
      expect(rhythmNowLabel(c.processById(id)!.rhythm!, current()), 'на этой неделе 1 · пауза');

      expect(shortDay(DateTime(2026, 12, 7)), '07.12');
      setLanguage('en');
      addTearDown(() => setLanguage(null));
      expect(shortDay(DateTime(2026, 12, 7)), '12/07');
    });

    testWidgets('у события видно, когда и откуда оно записано', (tester) async {
      await boot(tester, (c) {
        c.addEvent(title: 'Концерт', dimensions: [LifeDimension.mind], at: DateTime(2026, 11, 14, 19));
      }, open: (c) => EventsScreen(controller: c));
      expect(find.textContaining(tr.recordedOn('20.11.2026')), findsOneWidget);
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(tr.aboutRecord));
      await tester.pumpAndSettle();
      expect(find.textContaining(EventSource.labels[EventSource.manual]!), findsWidgets);
    });

    testWidgets('Хроника: у шагов — откуда они; Ресурсы: сегодня ещё идёт', (tester) async {
      final c = await boot(tester, (c) => c.updateHealth(steps: 4000), open: (c) => ChronicleScreen(controller: c));
      await tester.tap(find.text(tr.quietDays));
      await tester.pumpAndSettle();
      expect(find.textContaining(EventSource.labels[EventSource.manual]!), findsWidgets);
      tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => ResourcesScreen(controller: c)));
      await tester.pumpAndSettle();
      expect(find.textContaining(tr.todayOngoing), findsWidgets);
    });
  });
}
