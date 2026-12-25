import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/app.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/data/health_source.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/security/security_service.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/core/currency.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/models/models.dart';
import 'package:catenna/core/statement_import.dart';
import 'package:catenna/models/experiment.dart';
import 'package:catenna/ui/screens/bills_screen.dart';
import 'package:catenna/ui/screens/categories_screen.dart';
import 'package:catenna/ui/screens/experiments_screen.dart';
import 'package:catenna/models/day_snapshot.dart';
import 'package:catenna/ui/screens/chronicle_screen.dart';
import 'package:catenna/ui/screens/finance_screen.dart';
import 'package:catenna/ui/screens/wealth_screen.dart';
import 'package:catenna/ui/screens/events_screen.dart';
import 'package:catenna/ui/painters/graph_painter.dart';
import 'package:catenna/ui/screens/graph_screen.dart';
import 'package:catenna/ui/screens/settings_screen.dart';
import 'package:catenna/ui/screens/tasks_screen.dart';
import 'package:catenna/ui/widgets/body_metrics.dart';
import 'package:catenna/ui/widgets/graph_panels.dart';
import 'package:catenna/ui/widgets/health_card.dart';

/// Сценарии интерфейса целиком: нажатие → диалог → ввод → данные изменились (через контроллер) → экран показал.
/// Дополняют проверки крупного шрифта и перевода: там экраны только открываются.
void main() {
  late DateTime now;
  setUp(() => now = DateTime(2026, 11, 20, 12));

  Future<AppController> boot(WidgetTester tester, {AppData Function(DateTime)? data, HealthDataSource? health, MemoryAppRepository? repo}) async {
    tester.view.physicalSize = const Size(420, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = AppController(repo ?? MemoryAppRepository(),
        clock: () => now, saveDelay: Duration.zero, health: health, initialData: (n) => (data ?? (n) => AppData.defaults(now: n))(n)..onboardingDone = true); // знакомство пройдено
    await c.load();
    await tester.pumpWidget(CatennaApp(controller: c, security: SecurityService.disabled()));
    await tester.pumpAndSettle();
    addTearDown(c.dispose);
    return c;
  }

  Future<void> push(WidgetTester tester, Widget screen) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => screen));
    await tester.pumpAndSettle();
  }

  /// Вкладка оболочки: экраны вкладок перестраивает оболочка, а не они сами.
  Future<void> tab(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
  }

  /// Список экрана — в начало (после действий со всплывающими сообщениями он мог прокрутиться).
  Future<void> top(WidgetTester tester) async {
    final lists = find.byWidgetPredicate((w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical);
    tester.state<ScrollableState>(lists.last).position.jumpTo(0);
    await tester.pumpAndSettle();
  }

  /// Элемент длинного списка ещё не построен — прокрутить к нему верхний вертикальный список (с начала вниз).
  Future<void> seek(WidgetTester tester, Finder f) async {
    if (f.evaluate().isNotEmpty) return;
    final lists = find.byWidgetPredicate((w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical);
    tester.state<ScrollableState>(lists.last).position.jumpTo(0);
    await tester.pumpAndSettle();
    if (f.evaluate().isEmpty) await tester.scrollUntilVisible(f, 300, scrollable: lists.last);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await seek(tester, f);
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  /// Экран с одной кнопкой, открывающей диалог-функцию (диалоги операций, лимитов, регулярных платежей).
  Future<void> launch(WidgetTester tester, Future<void> Function(BuildContext) open) async {
    await push(
        tester, Scaffold(body: Builder(builder: (ctx) => Center(child: TextButton(key: const ValueKey('launch'), onPressed: () => open(ctx), child: const Text('go'))))));
    await tap(tester, find.byKey(const ValueKey('launch')));
  }

  /// Поля диалога по порядку: текстовые и дни (день — кнопка, открывающая календарь).
  Finder dialogFields() => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byWidgetPredicate((w) => w is TextField || (w is InkWell && w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('date_'))));

  /// Кнопка строки списка: в подписи — действие и что именно («Удалить чекпоинт: 5 км»).
  Finder rowAction(String action) => find.byTooltip(RegExp('^${RegExp.escape(action)}: '));

  /// Заполняет поля открытого диалога по порядку (null — не трогать) и нажимает [action].
  /// День — как человек: открыть календарь, переключить на ввод, набрать дату.
  Future<void> submit(WidgetTester tester, List<String?> values, String action) async {
    for (var i = 0; i < values.length; i++) {
      final value = values[i], field = dialogFields().at(i);
      if (value == null) continue;
      if (tester.widget(field) is TextField) {
        await tester.enterText(field, value);
        continue;
      }
      if (value.isEmpty) {
        await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: rowAction(tr.clear)));
        continue;
      }
      await tester.tap(field);
      await tester.pumpAndSettle();
      final calendar = find.byType(DatePickerDialog);
      await tester.tap(find.descendant(of: calendar, matching: find.byIcon(Icons.edit_outlined)));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: calendar, matching: find.byType(TextField)), value);
      await tester.tap(find.descendant(of: calendar, matching: find.byType(TextButton)).last);
      await tester.pumpAndSettle();
      expect(calendar, findsNothing, reason: 'календарь не принял день $value');
    }
    await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(ElevatedButton, action)));
  }

  Future<void> menu(WidgetTester tester, Finder button, String item) async {
    await tap(tester, button);
    await tap(tester, find.text(item).last);
  }

  group('счета', () {
    testWidgets('новый, оплата с операцией и отмена, правка, архив, удаление', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      await push(tester, BillsScreen(controller: c));
      expect(find.text(tr.billsEmpty), findsOneWidget);

      await tap(tester, find.byKey(const ValueKey('add_bill')));
      await submit(tester, ['', '', null], tr.save); // пустое название — диалог не закрывается
      expect(find.byType(AlertDialog), findsOneWidget);
      await submit(tester, ['Internet', '30'], tr.save);
      expect(c.bills.single.title, 'Internet');
      final id = c.bills.single.id;

      await tap(tester, find.byKey(ValueKey('pay_$id'))); // сумма известна — без вопроса
      expect(c.bills.single.payments, hasLength(1));
      expect(c.transactions.single.amount, 30);

      await menu(tester, find.byIcon(Icons.more_vert), tr.billUndoLastPayment);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.billUndoPayment)));
      expect(c.bills.single.payments, isEmpty);

      await menu(tester, find.byIcon(Icons.more_vert), tr.edit);
      await submit(tester, ['Fiber', '35'], tr.save);
      expect(c.bills.single.title, 'Fiber');
      expect(c.bills.single.amount, 35);

      await menu(tester, find.byIcon(Icons.more_vert), tr.archive);
      expect(c.bills.single.archivedAt, isNotNull);
      expect(find.text(tr.archivedShort), findsOneWidget);
      await menu(tester, find.byIcon(Icons.more_vert), tr.unarchive);
      expect(c.bills.single.archivedAt, isNull);

      await menu(tester, find.byIcon(Icons.more_vert), tr.delete);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.delete)));
      expect(c.bills, isEmpty);
    });

    testWidgets('оплата без суммы — без операции', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      c.addBill(title: 'Rent', firstDue: c.now);
      await push(tester, BillsScreen(controller: c));
      await tap(tester, find.byKey(ValueKey('pay_${c.bills.single.id}')));
      await submit(tester, [''], tr.paid);
      expect(c.bills.single.payments, hasLength(1));
      expect(c.transactions, isEmpty);
    });
  });

  group('тело', () {
    testWidgets('вес: первый замер, история, удаление с отменой; рост; цель тела', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      await push(tester, Scaffold(body: ListenableBuilder(listenable: c, builder: (_, __) => ListView(children: [BodyMetrics(controller: c)]))));

      await tap(tester, find.byKey(const ValueKey('weight_tile'))); // замеров нет — сразу ввод
      await submit(tester, ['72.5'], tr.record);
      expect(c.weights.single.kg, 72.5);
      await tap(tester, find.byKey(const ValueKey('add_weight')));
      await submit(tester, ['72', fmtDate(c.now.subtract(const Duration(days: 3)))], tr.record);
      expect(c.weights, hasLength(2));

      await tap(tester, find.byKey(const ValueKey('weight_tile'))); // есть замеры — история
      expect(find.text(tr.weightMeasurements), findsOneWidget);
      await tap(tester, rowAction(tr.measurementDelete));
      expect(c.weights, hasLength(1));
      await tap(tester, find.text(tr.undo));
      expect(c.weights, hasLength(2));
      await back(tester);

      await tap(tester, find.byKey(const ValueKey('bmi_tile')));
      await submit(tester, ['10'], tr.save); // вне 50–272 — не принимается
      expect(find.byType(AlertDialog), findsOneWidget);
      await submit(tester, ['180'], tr.save);
      expect(c.heightCm, 180);
      expect(c.bodyMassIndex, isNotNull);

      final goal = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('goal_'));
      await tap(tester, goal);
      expect(c.bodyGoal, isNotNull);
      await tap(tester, goal);
      expect(c.bodyGoal, isNull);
    });
  });

  group('капитал', () {
    testWidgets('план, счёт: новый, остаток, переименование, удаление', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      await tab(tester, 'tab_material');

      await tap(tester, find.byTooltip(tr.editNetWorthIncome));
      await submit(tester, ['1000', '500', '300'], tr.save);
      expect((c.netWorth, c.monthlyIncome, c.monthlyExpense), (1000, 500, 300));

      await tap(tester, find.byKey(const ValueKey('add_account')));
      await submit(tester, ['Card', '200'], tr.add);
      final a = c.accounts.single;
      expect(a.latest.amount, 200);

      await tap(tester, find.text('Card'));
      await submit(tester, ['250', 'Debit card'], tr.save);
      expect(c.accounts.single.latest.amount, 250);
      expect(c.accounts.single.name, 'Debit card');
      expect(c.accounts.single.history, hasLength(2)); // прежний остаток не стёрт

      await menu(tester, find.byKey(ValueKey('account_menu_${a.id}')), tr.delete);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.delete)));
      expect(c.accounts, isEmpty);
    });
  });

  group('разум: цели и вехи', () {
    testWidgets('цель: создание, правка, контрольная точка по метрике, план, закрытие, возврат, удаление', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      await tab(tester, 'tab_mind');

      await tap(tester, find.byKey(const ValueKey('add_goal')));
      await submit(tester, ['Learn Spanish', null, fmtDate(c.now.add(const Duration(days: 30))), 'Lesson 1\nLesson 2'], tr.create);
      final g = c.goals.single;
      expect(g.checkpoints, hasLength(2));
      expect(find.text(tr.daysLeftDate(30, fmtDate(g.deadline!))), findsOneWidget);

      await menu(tester, find.byIcon(Icons.more_vert), tr.goalEditDeadline);
      await submit(tester, ['Learn Spanish B1', null, ''], tr.save);
      expect(c.goals.single.title, 'Learn Spanish B1');
      expect(c.goals.single.deadline, isNull);

      await menu(tester, find.byIcon(Icons.more_vert), tr.checkpointAdd);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.byType(DropdownButton<String>)).first);
      await tap(tester, find.text(tr.autoNetWorth).last);
      await submit(tester, ['5000', ''], tr.add);
      expect(c.goals.single.checkpoints.last.link?.kind, 'netWorth');

      await tap(tester, find.byType(Checkbox).first); // ручная точка — отмечается
      expect(c.goals.single.checkpoints.first.isCompleted, isTrue);

      await menu(tester, find.byIcon(Icons.more_vert), tr.resourcePlan);
      await submit(tester, ['10', '200'], tr.save);
      expect(c.goals.single.plan?.minutes, 600);

      await menu(tester, find.byIcon(Icons.more_vert), tr.goalClose);
      await submit(tester, ['Moved on'], tr.goalClose);
      expect(c.goals.single.isClosed, isTrue);

      await tap(tester, find.byKey(const ValueKey('closed_goals')));
      await menu(tester, rowAction(tr.actions), tr.reopen);
      expect(c.goals.single.isClosed, isFalse);

      await menu(tester, find.byIcon(Icons.more_vert), tr.deleteForever);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.delete)));
      expect(c.goals, isEmpty);
    });

    testWidgets('веха: запись и переход ко всем вехам', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      await tab(tester, 'tab_mind');
      await tap(tester, find.byKey(const ValueKey('add_milestone')));
      await tester.enterText(find.byKey(const ValueKey('event_title')), 'First talk');
      await tap(tester, find.byKey(const ValueKey('dim_mind')));
      await tap(tester, find.byKey(const ValueKey('event_save')));
      expect(c.milestones.single.title, 'First talk');
      expect(find.text('First talk'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('all_milestones')));
      expect(find.byType(EventsScreen), findsOneWidget);
    });
  });

  group('граф: панели', () {
    testWidgets('узел: правка, связь, переход к процессу, удаление; связь: тип, сила, удаление', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      final p = c.addProcess(title: 'Running', dimensions: [LifeDimension.body])!;
      c.addNode('Sleep', 'health');
      c.addNodeFor(NodeRef(NodeRef.process, p));
      final sleep = c.graphNodes.firstWhere((n) => n.label == 'Sleep');
      final run = c.graphNodes.firstWhere((n) => n.ref != null);
      var closed = 0;
      String? selected;

      await push(tester, Scaffold(body: ListenableBuilder(
        listenable: c,
        builder: (_, __) => ListView(children: [
          if (c.nodeById(sleep.id) case final n?) GraphNodePanel(controller: c, node: n, onClose: () => closed++, onSelectEdge: (k) => selected = k),
          if (c.nodeById(run.id) case final n?) GraphNodePanel(controller: c, node: n, onClose: () => closed++, onSelectEdge: (k) => selected = k),
          for (final e in c.graphEdges) GraphEdgePanel(controller: c, edge: e, onClose: () => closed++),
        ]),
      )));
      expect(find.text(tr.noLinks), findsNWidgets(2));

      await tap(tester, find.text(tr.edit));
      await submit(tester, ['Deep sleep'], tr.save);
      expect(c.nodeById(sleep.id)!.label, 'Deep sleep');

      await tap(tester, find.text(tr.link));
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.connect)));
      expect(c.graphEdges, hasLength(1));
      await tap(tester, find.text(tr.link));
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.connect)));
      expect(find.text(tr.nodesAlreadyLinked), findsOneWidget); // уже связаны — сказано, второй связи нет
      await tap(tester, find.text(tr.cancel));
      expect(c.graphEdges, hasLength(1));

      await tap(tester, find.byType(ActionChip));
      expect(selected, c.graphEdges.single.key);

      await tap(tester, find.text(EdgeKind.labels[EdgeKind.supports]!));
      expect(c.graphEdges.single.kind, EdgeKind.supports);
      await tap(tester, find.text(tr.strengthStrong));
      expect(c.graphEdges.single.weight, 3);
      await tap(tester, find.text(tr.linkDelete));
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.delete)));
      expect(c.graphEdges, isEmpty);
      expect(closed, 1);

      await tap(tester, find.byKey(const ValueKey('node_ref_open')));
      expect(find.byType(EventsScreen), findsOneWidget);
      await back(tester);

      await tap(tester, find.byKey(const ValueKey('graph_delete_node')));
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.delete)));
      expect(c.nodeById(sleep.id), isNull);
      expect(closed, 2);
    });

    testWidgets('экран: узел вручную и из процессов и целей', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      c.addProcess(title: 'Reading', dimensions: [LifeDimension.mind]);
      await push(tester, GraphScreen(controller: c));
      await menu(tester, find.byKey(const ValueKey('graph_menu')), tr.nodeAdd);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.byType(DropdownButton<String>)).at(1));
      await tap(tester, find.text(tr.sphereGym).last);
      await submit(tester, ['Gym'], tr.create);
      expect(c.graphNodes.single.category, 'gym');
      final gym = c.graphNodes.single.position;
      await menu(tester, find.byKey(const ValueKey('graph_menu')), tr.buildFromProcesses);
      expect(c.graphNodes, hasLength(2));
      expect(c.graphNodes.first.position, gym); // расставленное раньше остаётся на месте
      expect(find.text(tr.nodesAdded(1, 0)), findsOneWidget);
    });
  });

  group('здоровье', () {
    testWidgets('плитка шагов → карточка: подключение Health Connect, ручной ввод', (tester) async {
      final health = FakeHealthSource(grantOnRequest: true, data: {});
      final c = await boot(tester, health: health);
      await tap(tester, find.byKey(const ValueKey('steps_tile')));
      expect(find.byType(HealthCard), findsOneWidget);

      await tap(tester, find.byTooltip(tr.enterManually));
      await submit(tester, ['8000', '300', '90'], tr.save);
      expect((c.dailySteps, c.activeCalories, c.proteinGrams), (8000, 300, 90));

      await tap(tester, find.byTooltip(tr.healthConnect));
      expect(c.healthEnabled, isTrue);
      expect(find.text(tr.healthUpdated), findsOneWidget);

      await tap(tester, find.byTooltip(tr.enterManually)); // источник подключён — вручную только белок
      expect(dialogFields(), findsOneWidget);
      await submit(tester, ['120'], tr.save);
      expect(c.proteinGrams, 120);
    });
  });

  group('настройки', () {
    testWidgets('язык, валюта, цель по белку, журнал диагностики', (tester) async {
      final c = await boot(tester);
      await push(tester, SettingsScreen(controller: c, security: SecurityService.disabled()));

      await tap(tester, find.text(tr.currency));
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.byType(DropdownButton<String>)));
      await tap(tester, find.textContaining('€').last);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.save)));
      expect(c.currency, 'EUR');

      await tap(tester, find.text(tr.proteinG));
      await submit(tester, ['150'], tr.save);
      expect(c.proteinGoal, 150);

      await tap(tester, find.text(tr.language));
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.byType(DropdownButton<String>)));
      await tap(tester, find.text(kLanguageNames['en']!).last);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.save)));
      expect(c.language, 'en');
      expect(find.text('Settings'), findsWidgets);

      tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger).first).removeCurrentSnackBar(); // не заслоняет нижнюю плитку; дальше — уже по-английски
      await tester.pumpAndSettle();
      await tap(tester, find.text(tr.diagnosticLog));
      await tap(tester, find.text(tr.logClear));
      expect(find.text(tr.logCleared), findsOneWidget);
      c.setAppLanguage('ru');
    });
  });

  group('эксперименты', () {
    testWidgets('новый: название, гипотеза, мера — процесс, начало; запись в журнал', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      final p = c.addProcess(title: 'Reading', dimensions: [LifeDimension.mind])!;
      await push(tester, ExperimentsScreen(controller: c));
      expect(find.text(tr.experimentsEmpty), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('add_experiment')));
      await tester.enterText(find.byKey(const ValueKey('exp_title')), 'Evening reading');
      await tester.enterText(find.byKey(const ValueKey('exp_hypothesis')), 'Calmer evenings');
      await tap(tester, find.byKey(const ValueKey('metric_${ExperimentMetric.process}')));
      await tap(tester, find.text('Reading'));
      await tap(tester, find.byKey(const ValueKey('exp_save')));
      final x = c.experiments.single;
      expect((x.title, x.metric, x.processId), ('Evening reading', ExperimentMetric.process, p));
    });

    for (final metric in ExperimentMetric.all) {
      testWidgets('карточка «$metric»: до и после, вывод, завершение, удаление', (tester) async {
        final c = await boot(tester);
        final p = c.addProcess(title: 'P', dimensions: [LifeDimension.mind]);
        final id = c.addExperiment(
            title: 'X', hypothesis: 'H', metric: metric, processId: metric == ExperimentMetric.process ? p : null, startedAt: c.now.subtract(const Duration(days: 10)), days: 14)!;
        c.addEvent(title: 'E', dimensions: [LifeDimension.mind], processIds: [if (p != null) p], cost: const ResourceCost(minutes: 30, energy: 4), at: c.now.subtract(const Duration(days: 2)));
        c.setCheckIn(c.now.subtract(const Duration(days: 1)), rating: 4);
        await push(tester, ExperimentScreen(controller: c, id: id));
        expect(find.text(tr.expectation('H')), findsOneWidget);
        await tester.enterText(find.byKey(const ValueKey('exp_conclusion')), 'Worked');
        await tap(tester, find.byKey(const ValueKey('exp_save_conclusion')));
        expect(c.experiments.firstWhere((x) => x.id == id).conclusion, 'Worked');
        await tap(tester, find.byKey(const ValueKey('exp_end')));
        expect(c.experiments.firstWhere((x) => x.id == id).endedAt, isNotNull);
        await tap(tester, find.text(tr.undo)); // нажали случайно — возвращается
        expect(c.experiments.firstWhere((x) => x.id == id).endedAt, isNull);
        await tap(tester, find.byKey(const ValueKey('exp_end')));
        await tap(tester, find.byTooltip(tr.delete));
        await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.delete)));
        expect(c.experiments.where((x) => x.id == id), isEmpty);
        expect(find.byType(ExperimentScreen), findsNothing);
      });
    }
  });

  group('категории и правила', () {
    testWidgets('своя категория (повтор названия — отказ), правило, применение к загруженному, удаление правила', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      const csv = 'Date,Amount,Description\n01.11.2026,-500,Coffee House\n02.11.2026,-300,Coffee House\n';
      c.importStatement(csv, detectMapping(parseCsvTable(csv).header), name: 'Bank');
      await push(tester, CategoriesScreen(controller: c));

      await tap(tester, find.byKey(const ValueKey('add_category')));
      await submit(tester, ['Pets'], tr.save);
      expect(c.customCategories.single.name, 'Pets');
      await tap(tester, find.byKey(const ValueKey('add_category')));
      await submit(tester, ['Pets'], tr.save);
      expect(find.text(tr.categoryExists), findsOneWidget); // окно с введённым остаётся
      await tap(tester, find.text(tr.cancel));

      await tap(tester, find.byKey(const ValueKey('add_rule')));
      await submit(tester, ['coffee'], tr.save);
      final rule = c.importRules.single;
      expect(find.byKey(ValueKey('rule_${rule.id}')), findsOneWidget);

      await tap(tester, find.byKey(const ValueKey('apply_rules')));
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.apply)));
      expect(c.transactions.every((t) => t.categoryId == 'food'), isTrue);
      expect(find.text(tr.rulesApplied(2)), findsOneWidget);

      await tap(tester, rowAction(tr.ruleDelete));
      expect(c.importRules, isEmpty);
    });
  });

  group('события', () {
    testWidgets('повтор, новая версия, история версий, отмена, удаление навсегда, фильтр, «ещё»', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      for (var i = 0; i < 55; i++) {
        c.addEvent(title: 'Old $i', dimensions: [LifeDimension.body], at: c.now.subtract(Duration(days: 30 + i)));
      }
      c.addEvent(title: 'Walk', dimensions: [LifeDimension.body], at: c.now.subtract(const Duration(hours: 2)));
      await push(tester, EventsScreen(controller: c));
      final walk = find.ancestor(of: find.text('Walk'), matching: find.byType(Row)).first;
      Finder walkMenu() => find.descendant(of: find.ancestor(of: find.text('Walk'), matching: find.byType(Row)).first, matching: find.byIcon(Icons.more_vert));
      expect(walk, findsOneWidget);

      await menu(tester, walkMenu(), tr.repeatToday);
      expect(find.text(tr.repeatDone), findsOneWidget);
      expect(c.events.where((e) => e.title == 'Walk'), hasLength(2));

      await menu(tester, walkMenu(), tr.correctNewVersion);
      await tester.enterText(find.byKey(const ValueKey('event_title')), 'Long walk');
      await tap(tester, find.byKey(const ValueKey('event_save')));
      expect(find.text(tr.versionSaved), findsOneWidget);
      final long = c.events.firstWhere((e) => e.title == 'Long walk');
      expect(c.eventRevisions(long.id), hasLength(2));

      Finder longMenu() => find.descendant(of: find.ancestor(of: find.text('Long walk'), matching: find.byType(Row)).first, matching: find.byIcon(Icons.more_vert));
      await top(tester);
      await menu(tester, longMenu(), tr.aboutRecord);
      expect(find.text(tr.aboutRecord), findsWidgets);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.close)));

      await top(tester);
      await menu(tester, longMenu(), tr.voidAction);
      expect(c.events.where((e) => e.title == 'Long walk'), isEmpty);
      await tap(tester, find.text(tr.undo));
      expect(c.events.where((e) => e.title == 'Long walk'), hasLength(1));

      await top(tester);
      await menu(tester, longMenu(), tr.deleteForever);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.delete)));
      expect(c.eventRevisions(long.id), isEmpty);

      await tap(tester, find.widgetWithText(ChoiceChip, LifeDimension.labels[LifeDimension.mind]!));
      expect(find.text('Old 0'), findsNothing);
      await tap(tester, find.widgetWithText(ChoiceChip, tr.all));
      await tap(tester, find.textContaining(tr.showMore(1).split(' ').first));
      await seek(tester, find.text('Old 54'));
      expect(find.text('Old 54'), findsOneWidget);
    });
  });

  group('деньги: диалоги', () {
    testWidgets('операция: новая, правка даты и суммы (с журналом правок)', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      await launch(tester, (ctx) => showTransactionDialog(ctx, c));
      await submit(tester, ['40', null, 'Groceries'], tr.save);
      final tx = c.transactions.single;
      expect((tx.amount, tx.note), (40, 'Groceries'));

      await launch(tester, (ctx) => showTransactionDialog(ctx, c, existing: c.transactions.single));
      await submit(tester, ['45', fmtDate(c.now.subtract(const Duration(days: 2)))], tr.save);
      final edited = c.transactions.single;
      expect(edited.amount, 45);
      expect(edited.history, isNotEmpty);
      expect(edited.at.hour, 12); // новая дата — полдень, а не «сейчас»

      await launch(tester, (ctx) => showTransactionDialog(ctx, c, existing: c.transactions.single));
      expect(find.textContaining(edited.history.last.text), findsOneWidget); // журнал правок виден в диалоге
    });

    testWidgets('капитал прошедшего дня исправляется с экрана капитала и виден в Хронике', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n)
        ..netWorth = 150000
        ..snapshots[dayKey(daysBefore(n, 3))] = DaySnapshot(day: dayKey(daysBefore(n, 3)), netWorth: 1500000)
        ..snapshots[dayKey(daysBefore(n, 1))] = DaySnapshot(day: dayKey(daysBefore(n, 1)), netWorth: 150000));
      await push(tester, Scaffold(body: WealthScreen(controller: c)));
      await seek(tester, find.byKey(const ValueKey('fix_net_worth')));
      await tap(tester, find.byKey(const ValueKey('fix_net_worth')));
      expect(find.widgetWithText(TextField, '1500000'), findsOneWidget); // предложен день с наибольшим капиталом
      await submit(tester, [fmtDate(daysBefore(c.now, 2)), null], tr.save);
      expect(find.text(tr.netWorthNotRecorded), findsOneWidget); // в тот день капитал не записан
      await submit(tester, [fmtDate(daysBefore(c.now, 3)), '150 000'], tr.save);
      expect(c.snapshotFor(daysBefore(c.now, 3))!.netWorth, 150000);
      expect(c.snapshotFor(daysBefore(c.now, 3))!.netWorthFixes.single.was, 1500000);

      await push(tester, Scaffold(body: ChronicleScreen(controller: c)));
      await seek(tester, find.textContaining(tr.netWorthFixed(fmtCur(1500000)).trim()));
      expect(find.textContaining(tr.netWorthFixed(fmtCur(1500000)).trim()), findsOneWidget);
    });

    testWidgets('сумма меньше единицы: диалог не закрывается и называет причину', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      final reason = find.text(tr.rangeAllowed(fmtCur(1), fmtCur(kMaxAmount)));
      await launch(tester, (ctx) => showTransactionDialog(ctx, c));
      expect(reason, findsNothing);
      // меньше единицы, номер счёта вместо суммы; дату в будущем календарь не предлагает
      for (final v in [['0,4', null], ['40817810099910004312', null]]) {
        await submit(tester, v, tr.save);
        expect(reason, findsOneWidget);
        expect(c.transactions, isEmpty);
      }
      await submit(tester, ['0,5', fmtDate(c.now)], tr.save);
      expect(reason, findsNothing);
      expect(c.transactions.single.amount, 1);

      await launch(tester, (ctx) => showBudgetDialog(ctx, c));
      await submit(tester, ['5000'], tr.save);
      await launch(tester, (ctx) => showBudgetDialog(ctx, c));
      await submit(tester, ['0,4'], tr.save); // не «снять лимит»
      expect(reason, findsOneWidget);
      expect(c.budgets.values.single, 5000);
      await submit(tester, ['0'], tr.save);
      expect(c.budgets, isEmpty);

      await launch(tester, (ctx) => showRecurringDialog(ctx, c));
      await submit(tester, ['0,3'], tr.create);
      expect(reason, findsOneWidget);
      expect(c.recurring, isEmpty);
    });

    testWidgets('лимит на категорию; регулярный платёж: создание, правка, удаление', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      await launch(tester, (ctx) => showBudgetDialog(ctx, c));
      await submit(tester, ['5000'], tr.save);
      expect(c.budgets.values.single, 5000);

      await push(tester, RecurringScreen(controller: c));
      await tap(tester, find.byKey(const ValueKey('add_recurring')));
      await submit(tester, ['700', '5', 'Gym'], tr.create);
      expect(c.recurring.single.amount, 700);
      await tap(tester, find.textContaining('Gym'));
      await submit(tester, ['750'], tr.save);
      expect(c.recurring.single.amount, 750);
      await tap(tester, rowAction(tr.recurringDelete));
      expect(c.recurring, isEmpty);
      await tap(tester, find.text(tr.undo));
      expect(c.recurring.single.amount, 750);
    });
  });

  group('граф: холст', () {
    testWidgets('нажатие на узел и связь, перетаскивание узла, фильтр, раскладка, сброс масштаба', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      c.addNode('Sleep', 'health');
      c.addNode('Work', 'wealth');
      final a = c.graphNodes.first.id, b = c.graphNodes.last.id;
      c.moveNode(a, const Offset(0.25, 0.3));
      c.moveNode(b, const Offset(0.75, 0.7));
      c.endMove();
      c.addEdge(a, b);
      await push(tester, GraphScreen(controller: c));

      final canvas = find.byWidgetPredicate((w) => w is CustomPaint && w.painter is LifeGraphPainter);
      Offset at(Offset rel) {
        final box = tester.getRect(canvas);
        return box.topLeft + Offset(rel.dx * box.width, rel.dy * box.height);
      }

      await tester.tapAt(at(c.nodeById(a)!.position));
      await tester.pumpAndSettle();
      expect(find.byType(GraphNodePanel), findsOneWidget);

      await tester.tapAt(at(const Offset(0.5, 0.5))); // середина связи
      await tester.pumpAndSettle();
      expect(find.byType(GraphEdgePanel), findsOneWidget);

      await tester.tapAt(at(const Offset(0.9, 0.1))); // пустое место — выбор снят
      await tester.pumpAndSettle();
      expect(find.byType(GraphEdgePanel), findsNothing);

      final x0 = c.nodeById(a)!.position.dx;
      await tester.dragFrom(at(c.nodeById(a)!.position), const Offset(60, 0));
      await tester.pumpAndSettle();
      expect(c.nodeById(a)!.position.dx, greaterThan(x0));

      await tap(tester, find.byKey(const ValueKey('graph_filter_body')));
      await tap(tester, find.byKey(const ValueKey('graph_filter_all')));
      await tap(tester, find.byTooltip(tr.arrangeInCircle));
      await tap(tester, find.byTooltip(tr.resetZoom));
      expect(tester.takeException(), isNull);
    });
  });

  group('задачи', () {
    testWidgets('новая с процессом, на завтра, без даты, на сегодня, правка, сделано с отменой, отказ', (tester) async {
      final c = await boot(tester, data: (n) => AppData.blank(now: n));
      c.addProcess(title: 'Reading', dimensions: [LifeDimension.mind]);
      await push(tester, TasksScreen(controller: c));

      await tap(tester, find.byKey(const ValueKey('add_task')));
      await tester.enterText(find.byKey(const ValueKey('task_title')), 'Read chapter');
      await tap(tester, find.byKey(const ValueKey('task_day_tomorrow')));
      await tap(tester, find.byKey(const ValueKey('task_dim_mind')));
      await tap(tester, find.byKey(const ValueKey('task_save')));
      final id = c.tasks.single.id;
      expect(c.tasks.single.day, dayKey(c.now.add(const Duration(days: 1))));

      await menu(tester, find.byKey(ValueKey('task_menu_$id')), tr.noDateCap);
      expect(c.tasks.single.day, isNull);
      await menu(tester, find.byKey(ValueKey('task_menu_$id')), tr.forToday);
      expect(c.tasks.single.day, dayKey(c.now));

      await menu(tester, find.byKey(ValueKey('task_menu_$id')), tr.edit);
      await tester.enterText(find.byKey(const ValueKey('task_title')), 'Read two chapters');
      await tap(tester, find.byKey(const ValueKey('task_save')));
      expect(c.tasks.single.title, 'Read two chapters');

      await tap(tester, find.byKey(ValueKey('task_done_$id')));
      expect(c.tasks.single.isOpen, isFalse);
      expect(c.events.single.title, 'Read two chapters'); // «сделано» — событие журнала
      await tap(tester, find.text(tr.undo));
      expect(c.tasks.single.isOpen, isTrue);

      await menu(tester, find.byKey(ValueKey('task_menu_$id')), tr.taskCancel);
      await tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(tr.taskCancel)));
      expect(c.tasks.single.isOpen, isFalse);
    });
  });

  group('хранилище', () {
    testWidgets('запись не удалась — предупреждение на экране, повтор сам; прошла — предупреждение исчезает', (tester) async {
      final repo = MemoryAppRepository();
      final c = await boot(tester, data: (n) => AppData.blank(now: n), repo: repo);
      repo.failSaves = 1;
      c.addTransaction(categoryId: 'food', amount: 40);
      await c.flush();
      await tester.pump();
      expect(find.byKey(const ValueKey('storage_banner')), findsOneWidget);
      expect(find.text(tr.saveFailing), findsOneWidget);

      await tester.pump(const Duration(seconds: 3)); // первый повтор — через 2 с
      await tester.pump();
      expect(find.byKey(const ValueKey('storage_banner')), findsNothing);
      expect(repo.data!.transactions.single.amount, 40);
    });
  });

  testWidgets('новичок: чего нет в данных, того нет и на экране', (tester) async {
    final c = await boot(tester, data: (n) => AppData.blank(now: n));
    expect(find.text('тренировок пока нет'), findsOneWidget); // а не «12 из 12 групп»
    expect(c.snapshotFor(now)?.netWorth, isNull); // капитал не указан — в хронику не пишется
    await tab(tester, 'tab_material');
    expect(tester.widget<Text>(find.byKey(const ValueKey('net_worth'))).data, '—');
    expect(find.textContaining('не указан'), findsOneWidget);
    expect(find.textContaining('Норма сбережений'), findsNothing);

    c.updateWealth(netWorth: 1000, income: 100);
    await tester.pumpAndSettle();
    expect(find.textContaining('Норма сбережений'), findsNothing); // «100 %» без расходов в плане — выдумка
    c.updateWealth(expense: 100);
    c.logWorkout('chest', 60, 5);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const ValueKey('net_worth'))).data, contains('1'));
    expect(find.textContaining('Норма сбережений'), findsOneWidget);
    await tab(tester, 'tab_today');
    expect(find.textContaining('0 из 1 тренированных'), findsOneWidget); // про остальные 11 групп сказать нечего
  });
}
