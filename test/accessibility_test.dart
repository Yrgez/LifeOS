import 'dart:ui' show Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/app.dart';
import 'package:catenna/core/chart_text.dart';
import 'package:catenna/ui/theme.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/ui/widgets/chart_semantics.dart';
import 'package:catenna/ui/widgets/confirm_dialog.dart';

/// Доступность: программа чтения экрана (TalkBack) и области нажатия.
/// Каждое нажимаемое место подписано, не меньше 48 × 48 px (рекомендация Android),
/// нарисованные графики и фигура описаны текстом, системные тексты — по-русски.
void main() {
  Future<AppController> boot(WidgetTester tester, {DateTime Function()? clock}) async {
    tester.view.physicalSize = const Size(360, 3000); // ширина телефона; высокая — все блоки без прокрутки
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = AppController(MemoryAppRepository(), saveDelay: Duration.zero, clock: clock, initialData: (n) => AppData.defaults(now: n));
    await c.load();
    await tester.pumpWidget(CatennaApp(controller: c));
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> shutdown(WidgetTester tester, AppController c) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  }

  Future<void> go(WidgetTester tester, List<Finder> path) async {
    for (final f in path) {
      await tester.tap(f.first);
      await tester.pumpAndSettle();
    }
  }

  ValueKey<String> k(String s) => ValueKey(s);
  final screens = <String, List<Finder>>{
    'Сегодня': [find.byKey(k('tab_today'))],
    'События': [find.byKey(k('tab_today')), find.byKey(k('open_events'))],
    'Задачи': [find.byKey(k('tab_today')), find.byKey(k('open_tasks'))],
    'Настройки': [find.byKey(k('tab_today')), find.byTooltip('Настройки')],
    'Тело': [find.byKey(k('tab_body'))],
    'Разум': [find.byKey(k('tab_mind'))],
    'Граф': [find.byKey(k('tab_mind')), find.byKey(k('open_graph'))],
    'Процессы': [find.byKey(k('tab_mind')), find.text('Процессы')],
    'Эксперименты': [find.byKey(k('tab_mind')), find.byKey(k('open_experiments'))],
    'Материальное': [find.byKey(k('tab_material'))],
    'Финансы': [find.byKey(k('tab_material')), find.byKey(k('open_finance'))],
    'Хроника': [find.byKey(k('tab_chronicle'))],
  };

  for (final e in screens.entries) {
    testWidgets('${e.key}: всё нажимаемое подписано и не меньше 48 px', (tester) async {
      final h = tester.ensureSemantics();
      final c = await boot(tester);
      await go(tester, e.value);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await shutdown(tester, c);
      h.dispose();
    });
  }

  // вечером на «Сегодня» — вопрос об оценке дня (кнопки 1–5); тест не зависит от того, когда его запускают
  testWidgets('Сегодня вечером: оценка дня подписана и не меньше 48 px', (tester) async {
    final h = tester.ensureSemantics();
    final evening = DateTime.now().copyWith(hour: 21, minute: 30);
    final c = await boot(tester, clock: () => evening);
    expect(c.checkInPromptDay, isNotNull);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    expect(find.semantics.byLabel('Оценка 3 из 5'), findsOne);
    await shutdown(tester, c);
    h.dispose();
  });

  // крупный системный шрифт (Android допускает до 200 %) на узком экране: ничего не вылезает за край
  for (final e in screens.entries) {
    testWidgets('${e.key}: шрифт 200 % на 360 px — без переполнения', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = await boot(tester);
      await go(tester, e.value);
      expect(tester.takeException(), isNull);
      await shutdown(tester, c);
    });
  }

  test('цвета контрастны: текст 4.5:1 на всех поверхностях, нарисованное 3:1 на плитке', () {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
    }

    const texts = {
      'text': AppColors.text,
      'muted': AppColors.muted,
      'green': AppColors.green,
      'red': AppColors.red,
      'body': AppColors.body,
      'mind': AppColors.mind,
      'material': AppColors.material,
    };
    const surfaces = {'background': AppColors.background, 'card': AppColors.card, 'raised': AppColors.raised, 'field': AppColors.field};
    for (final t in texts.entries) {
      for (final s in surfaces.entries) {
        expect(ratio(t.value, s.value), greaterThanOrEqualTo(4.5), reason: '${t.key} на ${s.key}');
      }
    }
    // заливки графиков и ступени восстановления мышц (WCAG 1.4.11)
    for (final g in [AppColors.bodyChart, AppColors.mindChart, AppColors.materialChart, AppColors.recoveryMid, AppColors.recoveryFull]) {
      expect(ratio(g, AppColors.card), greaterThanOrEqualTo(3.0), reason: '$g');
    }
  });

  test('контраст: подпись опасной кнопки 4.5:1, рамка поля и стрелки 3:1', () {
    double ratio(Color a, Color b) {
      final (la, lb) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
      return la > lb ? la / lb : lb / la;
    }

    expect(ratio(Colors.black, AppColors.red), greaterThanOrEqualTo(4.5));
    final border = buildAppTheme().inputDecorationTheme.enabledBorder!.borderSide.color;
    for (final s in [AppColors.background, AppColors.card, AppColors.raised, AppColors.field]) {
      expect(ratio(Color.alphaBlend(border, s), s), greaterThanOrEqualTo(3.0), reason: 'рамка поля на $s');
      expect(ratio(AppColors.muted, s), greaterThanOrEqualTo(3.0), reason: 'стрелка на $s');
    }
  });

  testWidgets('опасная кнопка: подпись чёрная — белая на красном не читается', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildAppTheme(), home: Builder(builder: (context) => TextButton(onPressed: () => confirmDialog(context, title: 'T', message: 'M', confirmLabel: 'Стереть', danger: true), child: const Text('открыть')))));
    await tester.tap(find.text('открыть'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('Стереть')).style!.color, Colors.black);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!.backgroundColor!.resolve({}), AppColors.red);
  });

  testWidgets('крупнее 130 % данные графика — ещё и текстом под ним: подписи на холсте дальше не растут', (tester) async {
    for (final (scale, shown) in [(1.3, 0), (1.5, 1)]) {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(data: MediaQueryData(textScaler: TextScaler.linear(scale)), child: const ChartSemantics(label: 'Шаги: пн 5 200', child: SizedBox(height: 40))),
      ));
      expect(find.text('Шаги: пн 5 200'), findsNWidgets(shown), reason: '$scale');
    }
  });

  test('описание ряда: короткий — все значения, длинный — края и размах, без выводов', () {
    expect(describeSeries([]), 'нет данных');
    expect(describeSeries([5200, 6100.0, 80.5], labels: ['пн', 'вт', 'ср']), 'пн ${fmtMoney(5200)}, вт ${fmtMoney(6100)}, ср 80,5');
    expect(describeSeries([1, 2, 3]), '1, 2, 3');
    // день без данных называется, а не читается нулём
    expect(describeSeries([0, null, 3], labels: ['пн', 'вт', 'ср']), 'пн 0, вт нет данных, ср 3');
    expect(describeSeries([null, null]), 'нет данных');
    expect(describeSeries([for (var i = 0; i < 30; i++) 80 + (i % 5)], maxListed: 12), 'точек: 30; первое 80, последнее 84, наименьшее 80, наибольшее 84');
    expect(speakNum(-1500), '−${fmtMoney(1500)}');
  });

  testWidgets('системные тексты — по-русски (их читает TalkBack)', (tester) async {
    final c = await boot(tester);
    await go(tester, screens['События']!);
    expect(find.byTooltip('Назад'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
    await shutdown(tester, c);
  });

  SemanticsNode node(Pattern label) => find.semantics.byLabel(label).evaluate().single;
  bool selected(Pattern label) => node(label).flagsCollection.isSelected == Tristate.isTrue;

  testWidgets('фигура тела: каждая мышца — подписанная кнопка, выбор с программой чтения экрана', (tester) async {
    final h = tester.ensureSemantics();
    final c = await boot(tester);
    await go(tester, screens['Тело']!);
    final chest = RegExp(r'^Грудные мышцы\. .*\(оценка\)$');
    expect(selected(chest), isTrue); // выбрана по умолчанию
    expect(node(chest).getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

    final delts = RegExp(r'^Дельтовидные\. ');
    tester.semantics.tap(find.semantics.byLabel(delts));
    await tester.pumpAndSettle();
    expect(find.text('Дельтовидные'), findsWidgets); // карточка выбранной мышцы
    expect(selected(delts), isTrue);
    expect(selected(chest), isFalse);

    // ракурс — переключатель с состоянием «выбрано»
    expect(selected('Сзади'), isFalse);
    tester.semantics.tap(find.semantics.byLabel('Сзади'));
    await tester.pumpAndSettle();
    expect(selected('Сзади'), isTrue);
    expect(find.semantics.byLabel(RegExp(r'^Широчайшие спины\. ')), findsOne);
    await shutdown(tester, c);
    h.dispose();
  });

  testWidgets('графики описаны данными: шаги за неделю, доход и расход', (tester) async {
    final h = tester.ensureSemantics();
    final c = await boot(tester);
    await tester.tap(find.byKey(const ValueKey('steps_tile')));
    await tester.pumpAndSettle();
    final steps = tr.stepsWeekChart(describeSeries(c.stepsWeekHistory, labels: c.weekLabels));
    expect(steps, contains('${c.weekLabels.last} ${speakNum(c.stepsWeekHistory.last!)}'));
    expect(find.semantics.byLabel(steps), findsOne);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    c.addTransaction(categoryId: 'food', amount: 500); // без операций вместо графика — «нет операций»
    await go(tester, screens['Финансы']!);
    expect(find.semantics.byLabel(RegExp(r'^Доход и расход за 6 месяцев: .*доход .*расход ')), findsOne);
    await shutdown(tester, c);
    h.dispose();
  });

  testWidgets('граф: узлы — подписанные кнопки, выбор узла без зрения', (tester) async {
    final h = tester.ensureSemantics();
    final c = await boot(tester);
    await go(tester, screens['Граф']!);
    final n = c.graphNodes.first;
    final label = RegExp('^${RegExp.escape(n.label)}\\. (Без связей|\\d+ (связь|связи|связей))\$');
    expect(selected(label), isFalse);
    tester.semantics.tap(find.semantics.byLabel(label));
    await tester.pumpAndSettle();
    expect(selected(label), isTrue);
    await shutdown(tester, c);
    h.dispose();
  });
}
