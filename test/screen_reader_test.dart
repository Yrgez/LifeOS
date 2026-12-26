import 'dart:async' show unawaited;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/currency.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/security/security_service.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/ui/screens/finance_screen.dart';
import 'package:catenna/ui/screens/onboarding_screen.dart';
import 'package:catenna/ui/widgets/event_dialog.dart';
import 'package:catenna/ui/widgets/form_dialog.dart';

import 'scenes.dart';

/// Программа чтения экрана (TalkBack) на каждом экране, в каждом окне и меню: нажимаемое подписано и не меньше 48 px,
/// кнопки строк названы («Удалить: Жим 90 кг»), у экрана есть заголовок, заголовок звучит раньше содержимого своего блока.
/// Дерево — то, что Flutter отдаёт Android; как это звучит, слышно только на телефоне.
void main() {
  late AppController c;
  late SecurityService security;
  late SemanticsHandle semantics;

  Future<void> boot(WidgetTester tester, {String language = 'ru', double height = 3000}) async {
    semantics = tester.ensureSemantics();
    (c, security) = await bootScenes(tester, language: language, size: Size(360, height)); // высокий экран — все блоки без прокрутки
  }

  Future<void> shutdown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
    semantics.dispose();
  }

  List<SemanticsNode> nodes(WidgetTester tester) {
    final out = <SemanticsNode>[];
    bool visit(SemanticsNode n) {
      if (!n.isInvisible && !n.isMergedIntoParent) out.add(n);
      n.visitChildren(visit);
      return true;
    }

    visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return out;
  }

  String name(SemanticsNode n) {
    final d = n.getSemanticsData();
    return [d.label, d.value, d.tooltip].where((x) => x.isNotEmpty).join(' | ');
  }

  Future<void> check(WidgetTester tester, {bool screen = false}) async {
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    final all = nodes(tester);
    final headings = [for (final n in all) if (n.getSemanticsData().headingLevel > 0) n];
    if (screen) expect([for (final h in headings) if (h.getSemanticsData().headingLevel == 1) name(h)], hasLength(1), reason: 'у экрана одно название');

    // кнопка-значок в каждой строке списка: по названию понятно, чья она
    final tips = <String, int>{};
    for (final n in all) {
      final d = n.getSemanticsData();
      if (d.hasAction(SemanticsAction.tap) && d.tooltip.isNotEmpty) tips[d.tooltip] = (tips[d.tooltip] ?? 0) + 1;
    }
    expect({for (final e in tips.entries) if (e.value > 1) e.key: e.value}, isEmpty, reason: 'одинаковые кнопки');

    // узел с собственным текстом читается раньше вложенных: заголовок внутри него прозвучал бы после текста, который озаглавливает
    for (final h in headings) {
      for (var p = h.parent; p != null; p = p.parent) {
        if (!p.flagsCollection.namesRoute) expect(p.label, isEmpty, reason: 'заголовок «${name(h)}» звучит после своего текста');
      }
    }
  }

  for (final tab in ['tab_today', 'tab_body', 'tab_mind', 'tab_material', 'tab_chronicle']) {
    testWidgets('вкладка $tab', (tester) async {
      await boot(tester);
      await tester.tap(find.byKey(ValueKey(tab)));
      await tester.pumpAndSettle();
      await check(tester, screen: true);
      await shutdown(tester);
    });
  }

  for (final name in screens.keys) {
    testWidgets('экран «$name»', (tester) async {
      await boot(tester);
      await openScreen(tester, name, c, security);
      await check(tester, screen: name != 'Поиск'); // у поиска вместо названия — поле ввода
      await shutdown(tester);
    });
  }

  for (final e in dialogs.entries) {
    testWidgets('окно «${e.key}»', (tester) async {
      await boot(tester);
      e.value(tester.element(find.byType(Scaffold).first), c);
      await tester.pumpAndSettle();
      await check(tester);
      await shutdown(tester);
    });
  }

  Finder key(String prefix) => find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith(prefix));

  for (final (name, screen, button) in <(String, String, Finder Function())>[
    ('операции', 'Финансы', () => key('tx_menu_')),
    ('учёта', 'Финансы', () => key('finance_menu')),
    ('события', 'События', () => find.byType(PopupMenuButton<String>)),
    ('задачи', 'Задачи', () => key('task_menu_')),
    ('процесса', 'События процесса', () => key('process_menu')),
    ('графа', 'Граф', () => key('graph_menu')),
    ('счёта к оплате', 'Счета', () => find.byType(PopupMenuButton<String>)),
  ]) {
    testWidgets('меню $name', (tester) async {
      await boot(tester);
      await openScreen(tester, screen, c, security);
      await tester.tap(button().first);
      await tester.pumpAndSettle();
      expect(find.byWidgetPredicate((w) => w is PopupMenuEntry), findsWidgets);
      await check(tester);
      await shutdown(tester);
    });
  }

  testWidgets('настройки со всеми строками и журнал диагностики', (tester) async {
    await boot(tester, height: 4000);
    await openScreen(tester, 'Настройки', c, security);
    for (final f in [for (final id in ['checkin', 'bills', 'review']) find.byKey(ValueKey('reminder_$id')), find.text(tr.appLock)]) {
      await tester.tap(f);
      await tester.pumpAndSettle();
    }
    expect(security.lock.enabled, isTrue);
    await check(tester); // вопрос о шифровании
    await tester.tap(find.text(tr.cancel));
    await tester.pumpAndSettle();
    await check(tester, screen: true);
    await tester.tap(find.text(tr.diagnosticLog));
    await tester.pumpAndSettle();
    await check(tester);
    await shutdown(tester);
  });

  testWidgets('знакомство: на каждой странице нет пустых кнопок, есть заголовок', (tester) async {
    await boot(tester);
    tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => OnboardingScreen(controller: c)));
    await tester.pumpAndSettle();
    for (var page = 1; page < 4; page++) {
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();
      await check(tester, screen: true);
    }
    await shutdown(tester);
  });

  testWidgets('поле даты открывает календарь действием программы чтения экрана', (tester) async {
    await boot(tester, height: 780);
    unawaited(showTransactionDialog(tester.element(find.byType(Scaffold).first), c));
    await tester.pumpAndSettle();
    final date = nodes(tester).where((n) => name(n).contains(tr.date) && n.getSemanticsData().hasAction(SemanticsAction.tap)).single;
    expect(date.flagsCollection.isButton, isTrue);
    tester.binding.performSemanticsAction(SemanticsActionEvent(type: SemanticsAction.tap, nodeId: date.id, viewId: tester.view.viewId));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await shutdown(tester);
  });

  testWidgets('«Материальное»: доход и траты — каждый одной фразой', (tester) async {
    await boot(tester);
    await tester.tap(find.byKey(const ValueKey('tab_material')));
    await tester.pumpAndSettle();
    final labels = [for (final n in nodes(tester)) n.getSemanticsData().label];
    for (final (title, plan) in [(tr.income, c.monthlyIncome), (tr.spending, c.monthlyExpense)]) {
      expect(labels.where((l) => l.startsWith(title) && l.contains(fmtCur(plan))), hasLength(1), reason: title);
    }
    await shutdown(tester);
  });

  testWidgets('энергия события называется, а не читается голой цифрой', (tester) async {
    await boot(tester);
    unawaited(showEventSheet(tester.element(find.byType(Scaffold).first), c));
    await tester.pumpAndSettle();
    final labels = [for (final n in nodes(tester)) n.getSemanticsData().label];
    for (var i = 1; i <= 5; i++) {
      expect(labels, contains(tr.energyOf(i, 5)));
      expect(labels, isNot(contains('$i')));
    }
    await shutdown(tester);
  });

  testWidgets('время выбирается так же, как показывается: 24 часа и по-английски', (tester) async {
    await boot(tester, language: 'en');
    tester.platformDispatcher.alwaysUse24HourFormatTestValue = false; // в телефоне — 12-часовой формат
    addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
    unawaited(pickTime(tester.element(find.byType(Scaffold).first), const TimeOfDay(hour: 14, minute: 0)));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    expect(find.text('PM'), findsNothing);
    expect(find.text('14'), findsWidgets);
    await shutdown(tester);
  });
}
