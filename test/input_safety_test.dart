import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:catenna/app.dart';
import 'package:catenna/core/currency.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/models/experiment.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/models/models.dart';
import 'package:catenna/security/security_service.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/ui/screens/bills_screen.dart';
import 'package:catenna/ui/screens/checkin_screen.dart';
import 'package:catenna/ui/screens/events_screen.dart';
import 'package:catenna/ui/screens/experiments_screen.dart';
import 'package:catenna/ui/screens/finance_screen.dart';
import 'package:catenna/ui/screens/graph_screen.dart';
import 'package:catenna/ui/screens/review_screen.dart';
import 'package:catenna/ui/screens/settings_screen.dart';
import 'package:catenna/ui/screens/statement_import_screen.dart';
import 'package:catenna/ui/widgets/event_dialog.dart';
import 'package:catenna/ui/widgets/goals_ui.dart';
import 'package:catenna/ui/widgets/health_card.dart';
import 'package:catenna/ui/widgets/input_sheet.dart';
import 'package:catenna/ui/widgets/process_ui.dart';
import 'package:catenna/ui/widgets/task_ui.dart';

/// Ввод человека не теряется и не меняется молча: вопрос перед закрытием, причина отказа у поля, «Отменить» после удаления,
/// «Назад» на шаг, а не вон из приложения. Экран — как у Galaxy S10 (360 × 760).
void main() {
  final now = DateTime(2026, 11, 20, 12);

  Future<AppController> boot(WidgetTester tester, {bool demo = false, bool onboarded = true, MemoryAppRepository? repo, Size size = const Size(360, 760)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = AppController(repo ?? MemoryAppRepository(),
        clock: () => now, saveDelay: Duration.zero, initialData: (n) => (demo ? AppData.defaults(now: n) : AppData.blank(now: n))..onboardingDone = onboarded);
    await c.load();
    addTearDown(c.dispose);
    await tester.pumpWidget(CatennaApp(controller: c, security: SecurityService.disabled()));
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> push(WidgetTester tester, Widget screen) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => screen));
    await tester.pumpAndSettle();
  }

  /// Открыть окно или лист поверх «Сегодня».
  Future<void> open(WidgetTester tester, void Function(BuildContext) show) async {
    show(tester.element(find.byType(Scaffold).first));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  /// Системный «Назад» (кнопка или жест Android).
  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  final question = find.text(tr.discardQ);

  group('незаконченный ввод', () {
    testWidgets('окно: касание мимо спрашивает, только если что-то введено', (tester) async {
      final c = await boot(tester);
      await open(tester, (ctx) => showNewGoalDialog(ctx, c));
      await tester.tapAt(const Offset(180, 4));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing); // пусто — закрылось без вопросов

      await open(tester, (ctx) => showNewGoalDialog(ctx, c));
      await tester.enterText(find.byType(TextField).first, 'Marathon');
      await tester.tapAt(const Offset(180, 4));
      await tester.pumpAndSettle();
      expect(question, findsOneWidget);
      await tap(tester, find.text(tr.cancel).last);
      expect(question, findsNothing);
      expect(find.text('Marathon'), findsOneWidget); // введённое на месте

      await systemBack(tester);
      expect(question, findsOneWidget);
      await tap(tester, find.text(tr.close));
      expect(find.byType(AlertDialog), findsNothing);
      expect(c.goals, isEmpty);
    });

    for (final (name, show) in <(String, void Function(BuildContext, AppController))>[
      ('событие', showEventSheet),
      ('задача', showTaskSheet),
      ('процесс', showProcessSheet),
    ]) {
      testWidgets('лист «$name»: «Назад», крестик и касание мимо спрашивают', (tester) async {
        final c = await boot(tester);
        await open(tester, (ctx) => show(ctx, c));
        await systemBack(tester);
        expect(find.byType(InputSheet), findsNothing);

        await open(tester, (ctx) => show(ctx, c));
        await tester.enterText(find.byType(TextField).first, 'Draft');
        await systemBack(tester);
        expect(question, findsOneWidget);
        await tap(tester, find.text(tr.cancel).last);
        await tap(tester, find.byTooltip(tr.close));
        expect(question, findsOneWidget);
        await tap(tester, find.text(tr.cancel).last);
        expect(find.text('Draft'), findsOneWidget);
        await systemBack(tester);
        await tap(tester, find.text(tr.close));
        expect(find.byType(InputSheet), findsNothing);
      });
    }

    for (final (name, screen, field) in <(String, Widget Function(AppController), int)>[
      ('отметка дня', (c) => CheckInScreen(controller: c, day: c.now), 1),
      ('обзор недели', (c) => ReviewScreen(controller: c), 0),
      ('новый эксперимент', (c) => NewExperimentScreen(controller: c), 0),
      ('вывод эксперимента', (c) => ExperimentScreen(controller: c, id: c.addExperiment(title: 'X', metric: ExperimentMetric.steps, startedAt: c.now, days: 7)!), 0),
      ('импорт выписки', (c) => StatementImportScreen(controller: c), 0),
    ]) {
      testWidgets('экран «$name»: «Назад» спрашивает о введённом', (tester) async {
        final c = await boot(tester);
        final w = screen(c);
        await push(tester, w);
        await systemBack(tester);
        expect(find.byWidget(w), findsNothing); // ничего не введено

        final again = screen(c);
        await push(tester, again);
        await tester.enterText(find.byType(TextField).at(field), 'Draft');
        await systemBack(tester);
        expect(question, findsOneWidget);
        await tap(tester, find.text(tr.close));
        expect(find.byWidget(again), findsNothing);
      });
    }
  });

  group('кнопка сохранения называет, чего не хватает', () {
    testWidgets('событие: нет измерения; сумма с копейками округляется, как в операциях', (tester) async {
      final c = await boot(tester);
      await open(tester, (ctx) => showEventSheet(ctx, c));
      final save = find.byKey(const ValueKey('event_save'));
      expect(tester.getRect(save).bottom, lessThanOrEqualTo(760)); // кнопка закреплена: видна без прокрутки
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text(tr.fillIn), findsOneWidget);
      expect(find.text(tr.chooseDimension), findsOneWidget);
      expect(c.events, isEmpty);
      await tester.enterText(find.byKey(const ValueKey('event_title')), 'Dentist');
      await tap(tester, find.byKey(const ValueKey('dim_body')));
      expect(find.text(tr.chooseDimension), findsNothing);
      await tester.enterText(find.widgetWithText(TextField, tr.moneyCur(cur)), '1500,50');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(c.events.single.cost.money, 1501);
      expect(find.byType(InputSheet), findsNothing);
    });

    testWidgets('эксперимент без названия и без процесса', (tester) async {
      final c = await boot(tester);
      c.addProcess(title: 'Reading', dimensions: [LifeDimension.mind]);
      await push(tester, NewExperimentScreen(controller: c));
      await tap(tester, find.byKey(const ValueKey('metric_${ExperimentMetric.process}')));
      await tap(tester, find.byKey(const ValueKey('exp_save')));
      expect(find.text(tr.fillIn), findsOneWidget);
      expect(find.text(tr.chooseProcess), findsOneWidget);
      expect(c.experiments, isEmpty);
    });

    testWidgets('отметка дня без оценки, метки и заметки', (tester) async {
      final c = await boot(tester);
      await push(tester, CheckInScreen(controller: c, day: c.now));
      await tap(tester, find.byKey(const ValueKey('checkin_save')));
      expect(find.text(tr.checkinNothing), findsOneWidget);
      expect(c.checkInFor(c.now), isNull);
    });

    testWidgets('под клавиатурой: причина у поля видна, окно с введённым остаётся', (tester) async {
      final c = await boot(tester);
      await open(tester, (ctx) => showTransactionDialog(ctx, c));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, tr.amountCur(cur)), 'много');
      await tap(tester, find.widgetWithText(ElevatedButton, tr.save));
      final reason = find.text(tr.numberNeeded(fmtMoney(1500)));
      expect(reason, findsOneWidget);
      expect(tester.getRect(reason).bottom, lessThanOrEqualTo(460));
      expect(tester.getRect(reason).top, greaterThanOrEqualTo(0));
      expect(c.transactions, isEmpty);
    });

    testWidgets('телефон набок с клавиатурой: видно поле, в которое вводят', (tester) async {
      final c = await boot(tester, size: const Size(760, 360));
      for (final show in <void Function(BuildContext)>[(ctx) => showNewGoalDialog(ctx, c), (ctx) => showEventSheet(ctx, c)]) {
        await open(tester, show);
        tester.view.viewInsets = const FakeViewPadding(bottom: 200);
        await tester.pumpAndSettle();
        final field = find.byType(TextField).first;
        await tester.showKeyboard(field);
        await tester.pumpAndSettle();
        final caret = find.descendant(of: field, matching: find.byType(EditableText));
        expect(tester.getRect(caret).bottom, lessThanOrEqualTo(160));
        expect(tester.getRect(caret).top, greaterThanOrEqualTo(0));
        tester.view.viewInsets = FakeViewPadding.zero;
        await systemBack(tester);
      }
    });
  });

  group('показатели дня', () {
    testWidgets('слово вместо числа — причина; пустое поле — «не указано», а не ноль', (tester) async {
      final c = await boot(tester);
      c.updateHealth(steps: 5000, calories: 300, protein: 80);
      await push(tester, Scaffold(body: ListenableBuilder(listenable: c, builder: (_, __) => ListView(children: [HealthCard(controller: c)]))));
      await tap(tester, find.byTooltip(tr.enterManually));
      final fields = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));
      for (final bad in ['8 тыс', '-5', '99999999']) {
        await tester.enterText(fields.first, bad);
        await tap(tester, find.widgetWithText(ElevatedButton, tr.save));
        expect(find.byType(AlertDialog), findsOneWidget, reason: bad);
        expect(c.dailySteps, 5000);
      }
      await tester.enterText(fields.first, '');
      await tap(tester, find.widgetWithText(ElevatedButton, tr.save));
      expect((c.dailySteps, c.activeCalories, c.proteinGrams), (null, 300, 80));
      expect(c.snapshotFor(now)!.steps, isNull);
    });
  });

  group('повтор и отмена', () {
    testWidgets('два быстрых «Оплачено» оплачивают один срок', (tester) async {
      final c = await boot(tester);
      c.addBill(title: 'Internet', amount: 650, firstDue: now);
      await push(tester, BillsScreen(controller: c));
      final pay = tester.getCenter(find.byKey(ValueKey('pay_${c.bills.single.id}')));
      await tester.tapAt(pay);
      await tester.pump(const Duration(milliseconds: 100)); // экран уже показывает следующий срок
      await tester.tapAt(pay);
      await tester.pumpAndSettle();
      expect(c.bills.single.payments, hasLength(1));
      expect(c.transactions, hasLength(1));
      await tap(tester, find.text(tr.undo));
      expect(c.bills.single.payments, isEmpty);
      expect(c.transactions, isEmpty);
      // то же в операции контроллера: срок, которого уже нет на экране, не оплачивается
      final id = c.bills.single.id;
      expect(c.payBill(id, amount: 650, expected: now), isNotNull);
      expect(c.payBill(id, amount: 650, expected: now), isNull);
      expect(c.bills.single.payments, hasLength(1));
    });

    testWidgets('чекпоинт удаляется с «Отменить»; полоса исчезает сама и не копится', (tester) async {
      final c = await boot(tester);
      c.addGoal('Marathon', 'Sport', ['5 km', '10 km']);
      await tester.tap(find.byKey(const ValueKey('tab_mind')));
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip(RegExp('^${tr.checkpointDelete}: ')));
      expect([for (final x in c.goals.single.checkpoints) x.title], ['10 km']);
      await tap(tester, find.text(tr.undo));
      expect([for (final x in c.goals.single.checkpoints) x.title], ['5 km', '10 km']); // на прежнем месте

      await tap(tester, find.byTooltip(RegExp('^${tr.checkpointDelete}: ')));
      await tap(tester, find.byTooltip(RegExp('^${tr.checkpointDelete}: ')));
      expect(find.byType(SnackBar), findsOneWidget); // вторая сменила первую
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('«Назад» и новые записи', () {
    testWidgets('с любой вкладки — на «Сегодня», с «Сегодня» — из приложения', (tester) async {
      await boot(tester);
      final exits = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') exits.add(call);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await tester.tap(find.byKey(const ValueKey('tab_material')));
      await tester.pumpAndSettle();
      await systemBack(tester);
      expect(find.byKey(const ValueKey('today_date')), findsOneWidget);
      expect(exits, isEmpty);
      await systemBack(tester);
      expect(exits, hasLength(1));
    });

    testWidgets('«+» на «Сегодня»: событие, задача, операция, подход', (tester) async {
      final c = await boot(tester);
      for (final (id, opened) in [('event', tr.eventNew), ('task', tr.taskNew), ('tx', tr.txNew), ('set', tr.logSet)]) {
        await tap(tester, find.byKey(const ValueKey('quick_add')));
        await tap(tester, find.byKey(ValueKey('quick_$id')));
        expect(find.text(opened), findsOneWidget, reason: id);
        await systemBack(tester);
      }
      c.setSectionShown('workouts', false);
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('quick_add')));
      expect(find.byKey(const ValueKey('quick_set')), findsNothing); // скрытый раздел не предлагается
    });

    testWidgets('нажатие на событие в списке и в Хронике открывает запись', (tester) async {
      final c = await boot(tester);
      final id = c.addEvent(title: 'Walk', dimensions: [LifeDimension.body])!;
      await push(tester, EventsScreen(controller: c));
      await tap(tester, find.byKey(ValueKey('event_$id')));
      expect(find.widgetWithText(TextField, 'Walk'), findsOneWidget);
      await systemBack(tester);
      await systemBack(tester);
      await tester.tap(find.byKey(const ValueKey('tab_chronicle')));
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(ValueKey('chronicle_$id')));
      expect(find.widgetWithText(TextField, 'Walk'), findsOneWidget);
    });
  });

  group('знакомство', () {
    testWidgets('непонятое число видно сразу, «Назад» — на шаг, «Пропустить» сохраняет введённое', (tester) async {
      final c = await boot(tester, onboarded: false);
      await tap(tester, find.text(tr.next));
      await tester.enterText(find.widgetWithText(TextField, tr.stepsPerDay), '10 тыс');
      await tester.pumpAndSettle();
      expect(find.text(tr.numberNeeded('10')), findsOneWidget);
      await tap(tester, find.text(tr.next));
      expect(find.text(tr.dailyGoals), findsOneWidget); // дальше не пускает
      await tester.enterText(find.widgetWithText(TextField, tr.stepsPerDay), '9000');
      await tap(tester, find.text(tr.next));
      expect(find.text(tr.moneyOptional), findsOneWidget);
      await systemBack(tester);
      expect(find.text(tr.dailyGoals), findsOneWidget);
      expect(c.onboardingDone, isFalse);
      await tap(tester, find.text(tr.skip));
      expect((c.onboardingDone, c.stepsGoal), (true, 9000));
    });
  });

  testWidgets('сбой хранилища виден на любом экране, а открытый экран остаётся', (tester) async {
    final repo = MemoryAppRepository();
    final c = await boot(tester, repo: repo);
    await push(tester, FinanceScreen(controller: c));
    repo.failSaves = 1;
    c.addTransaction(categoryId: 'food', amount: 40);
    await c.flush();
    await tester.pump();
    expect(find.byKey(const ValueKey('storage_banner')), findsOneWidget);
    expect(find.byType(FinanceScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('storage_banner')), findsNothing);
    expect(find.byType(FinanceScreen), findsOneWidget);
  });

  testWidgets('второе касание «Сохранить» не нажимает то, что под закрывшимся окном или экраном', (tester) async {
    final c = await boot(tester, demo: true);
    var under = 0;
    await push(tester, Scaffold(body: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => under++, child: const SizedBox.expand())));
    // ещё раз по тому же месту через 60 и 180 мс — окно сначала закрывается, потом закрыто
    Future<void> twiceMore(Offset at) async {
      for (final ms in [60, 120]) {
        await tester.pump(Duration(milliseconds: ms));
        await tester.tapAt(at);
      }
      await tester.pumpAndSettle();
      expect(under, 0);
    }

    final n = c.transactions.length;
    unawaited(showTransactionDialog(tester.element(find.byType(Scaffold).last), c));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, tr.amountCur(cur)), '100');
    var at = tester.getCenter(find.widgetWithText(ElevatedButton, tr.save));
    await tester.tapAt(at);
    await twiceMore(at);
    expect(c.transactions.length, n + 1);

    await push(tester, CheckInScreen(controller: c, day: c.now));
    await tester.enterText(find.byType(TextField).at(1), 'Draft');
    final save = find.byKey(const ValueKey('checkin_save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    at = tester.getCenter(save);
    await tester.tapAt(at);
    await twiceMore(at);
    expect(find.byType(CheckInScreen), findsNothing);

    await tester.tapAt(at); // обычное касание потом проходит
    expect(under, 1);
  });

  testWidgets('длинное имя: причина у поля, а не обрезка', (tester) async {
    final c = await boot(tester);
    await push(tester, SettingsScreen(controller: c, security: SecurityService.disabled()));
    await tap(tester, find.text(tr.personName));
    await tester.enterText(find.byType(TextField), 'И' * 60);
    await tap(tester, find.widgetWithText(ElevatedButton, tr.save));
    expect(find.text(tr.textTooLong(40, 60)), findsOneWidget);
    expect(c.userName, '');
    await tester.enterText(find.byType(TextField), 'И' * 40);
    await tap(tester, find.widgetWithText(ElevatedButton, tr.save));
    expect(c.userName, 'И' * 40);
  });

  testWidgets('граф: «по кругу» возвращается «Отменить», узел, добавленный после, не двигается', (tester) async {
    final c = await boot(tester, demo: true);
    c.moveNode(c.graphNodes.first.id, const Offset(0.11, 0.13));
    c.endMove();
    final before = {for (final n in c.graphNodes) n.id: n.position};
    await push(tester, GraphScreen(controller: c));
    await tester.tap(find.byTooltip(tr.arrangeInCircle));
    await tester.pump(const Duration(milliseconds: 600));
    expect(c.graphNodes.first.position, isNot(before[c.graphNodes.first.id]));
    c.addNode('New', 'mind');
    final added = c.graphNodes.last.position;
    await tap(tester, find.text(tr.undo));
    expect({for (final n in c.graphNodes.take(before.length)) n.id: n.position}, before);
    expect(c.graphNodes.last.position, added);
  });

  testWidgets('граф: без процессов и целей сказано, что собирать нечего; иначе узлы не лежат кучей', (tester) async {
    final c = await boot(tester);
    await push(tester, GraphScreen(controller: c));
    await tap(tester, find.widgetWithText(FilledButton, tr.buildFromProcesses));
    expect(find.text(tr.graphNothingToBuild), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      c.addProcess(title: 'P$i', dimensions: [LifeDimension.mind]);
    }
    c.graphFromEntities();
    final at = [for (final n in c.graphNodes) n.position];
    for (var i = 0; i < at.length; i++) {
      for (var j = i + 1; j < at.length; j++) {
        expect((at[i] - at[j]).distance, greaterThan(0.15));
      }
    }
  });

  testWidgets('поля только по делу: чекпоинт вручную — без мышцы, копия без шифрования — без пароля', (tester) async {
    final c = await boot(tester, size: const Size(360, 2600));
    c.addGoal('Marathon', 'Sport', []);
    await open(tester, (ctx) => showAddCheckpointDialog(ctx, c, c.goals.single));
    expect(find.text(tr.muscle), findsNothing);
    expect(find.text(tr.targetKg), findsNothing);
    await systemBack(tester);

    await push(tester, SettingsScreen(controller: c, security: SecurityService.disabled()));
    await tap(tester, find.text(tr.backupExport));
    expect(find.text(tr.repeatPassword), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Без шифрования').last);
    await tester.pumpAndSettle();
    expect(find.text(tr.repeatPassword), findsNothing);
  });

  test('отмена возвращает удалённое на место, а дубля не создаёт', () async {
    final c = AppController(MemoryAppRepository(), clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    await c.load();
    addTearDown(c.dispose);
    c
      ..addRecurring(categoryId: 'housing', amount: 30000, dayOfMonth: 1)
      ..addRecurring(categoryId: 'food', amount: 5000, dayOfMonth: 2);
    final RecurringTx rent = c.removeRecurring(c.recurring.first.id)!;
    c.restoreRecurring(0, rent);
    c.restoreRecurring(0, rent); // второе «Отменить» — ничего
    expect([for (final r in c.recurring) r.amount], [30000, 5000]);

    final x = c.addExperiment(title: 'X', metric: ExperimentMetric.steps, startedAt: daysBefore(now, 3), days: 14)!;
    expect(c.endExperiment(x), isTrue);
    c.resumeExperiment(x);
    expect(c.experimentById(x)!.endedAt, isNull);

    c.updateWealth(netWorth: 1000);
    c.updateWealth(clearNetWorth: true);
    expect(c.netWorth, isNull);
  });
}
