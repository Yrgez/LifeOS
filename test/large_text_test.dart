import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/security/app_lock.dart';
import 'package:catenna/security/biometric_authenticator.dart';
import 'package:catenna/security/security_service.dart';
import 'package:catenna/security/security_settings.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/ui/screens/bills_screen.dart';
import 'package:catenna/ui/screens/categories_screen.dart';
import 'package:catenna/ui/screens/graph_screen.dart';
import 'package:catenna/ui/screens/onboarding_screen.dart';
import 'package:catenna/ui/screens/settings_screen.dart';
import 'package:catenna/ui/screens/tasks_screen.dart';
import 'package:catenna/ui/widgets/health_card.dart';
import 'package:catenna/ui/widgets/lock_layer.dart';

import 'scenes.dart';

/// Системный шрифт от обычного до крупного (Android допускает до 200 %) на телефоне 360 × 780: каждый экран
/// и каждый диалог открывается и прокручивается до конца без переполнений и без слов, разорванных переносом
/// посередине («Груд|ные») и обрезанных подписей. 130 % — порог, с которого плитки и кнопки встают друг под другом (`AdaptivePair`).
/// Ошибка называет место в коде или разорванное слово.
void main() {
  // шаги размера шрифта в настройках Android
  for (final scale in [1.0, 1.15, 1.3, 1.5, 1.8, 2.0]) {
    group('шрифт ${(scale * 100).round()} %', () => _suite(scale));
  }
  // английский — основной язык: строки длиннее русских бывают редко, но переносы и ширина кнопок другие
  for (final scale in [1.0, 1.5, 2.0]) {
    group('English, font ${(scale * 100).round()} %', () => _suite(scale, language: 'en'));
  }
  // самый узкий телефон: «размер отображения» в настройках Android сужает экран так же, как крупный шрифт
  group('экран 320 px', () => _suite(1.0, width: 320));
}

void _suite(double scale, {String language = 'ru', double width = 360}) {
  late List<String> problems;
  late SecurityService security;

  /// Слова, разорванные переносом строки посередине («Груд|ные»): буква до и после переноса.
  void checkWordBreaks(WidgetTester tester, String where) {
    bool letter(int c) => RegExp(r'[A-Za-zА-Яа-яЁё0-9]').hasMatch(String.fromCharCode(c));
    for (final r in tester.allRenderObjects.whereType<RenderParagraph>()) {
      // обрезанное — это потерянный смысл: многоточием («прошлая неделя: нет…»), а в чипе и молча («доход 500 000 ₽ /»)
      if (r.hasSize && (r.didExceedMaxLines || (!r.softWrap && r.getMaxIntrinsicWidth(double.infinity) > r.size.width + 1) || r.textSize.height > r.size.height + 1)) {
        final p = 'обрезано: «${r.text.toPlainText()}»';
        if (!problems.contains(p)) problems.add(p);
      }
      if (r.maxLines == 1 || !r.hasSize) continue;
      final text = r.text.toPlainText(includeSemanticsLabels: false, includePlaceholders: false);
      for (var i = 1; i < text.length; i++) {
        if (!letter(text.codeUnitAt(i - 1)) || !letter(text.codeUnitAt(i))) continue;
        final up = r.getOffsetForCaret(TextPosition(offset: i, affinity: TextAffinity.upstream), Rect.zero);
        final down = r.getOffsetForCaret(TextPosition(offset: i), Rect.zero);
        if (down.dy > up.dy + 1) {
          final from = text.lastIndexOf(RegExp(r'[^A-Za-zА-Яа-яЁё0-9]'), i - 1) + 1;
          var to = text.indexOf(RegExp(r'[^A-Za-zА-Яа-яЁё0-9]'), i);
          if (to < 0) to = text.length;
          final p = 'слово разорвано: «${text.substring(from, i)}|${text.substring(i, to)}» в «${text.length > 50 ? '${text.substring(0, 50)}…' : text}»';
          if (!problems.contains(p)) problems.add(p);
          break;
        }
      }
    }
  }

  void Function(FlutterErrorDetails)? savedOnError;

  Future<AppController> boot(WidgetTester tester, {DateTime? now, bool checkIn = true}) async {
    problems = [];
    savedOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final where = RegExp(r'lib/ui/[^ :]+\.dart:\d+').allMatches(d.toString()).map((m) => m.group(0)).toSet();
      problems.add('${d.exceptionAsString().split('\n').first} ${where.join(', ')}');
    };
    final AppController c;
    (c, security) = await bootScenes(tester, scale: scale, language: language, size: Size(width, 780), now: now, checkIn: checkIn);
    return c;
  }

  Future<void> shutdown(WidgetTester tester, AppController c) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  }

  /// Прокрутка всех вертикальных списков до конца: ленивые элементы строятся только на экране.
  Future<void> scrollThrough(WidgetTester tester) async {
    checkWordBreaks(tester, 'начало');
    final lists = find.byWidgetPredicate((w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical);
    for (var i = 0; i < lists.evaluate().length; i++) {
      for (var step = 0; step < 40; step++) {
        final state = tester.state<ScrollableState>(lists.at(i));
        final pos = state.position;
        if (!pos.hasContentDimensions || pos.pixels >= pos.maxScrollExtent) break;
        pos.jumpTo((pos.pixels + 400).clamp(0, pos.maxScrollExtent));
        await tester.pumpAndSettle();
        checkWordBreaks(tester, 'прокрутка');
      }
    }
  }

  /// Обработчик ошибок возвращается до проверки: иначе тестовая среда не примет провал.
  void expectClean(String what) {
    FlutterError.onError = savedOnError;
    expect(problems, isEmpty, reason: '$what при шрифте ${(scale * 100).round()} %');
  }

  for (final tab in ['tab_today', 'tab_body', 'tab_mind', 'tab_material', 'tab_chronicle']) {
    testWidgets('вкладка $tab', (tester) async {
      final c = await boot(tester);
      await tester.tap(find.byKey(ValueKey(tab)));
      await tester.pumpAndSettle();
      await scrollThrough(tester);
      expectClean(tab);
      await shutdown(tester, c);
    });
  }

  for (final name in screens.keys) {
    testWidgets('экран «$name»', (tester) async {
      final c = await boot(tester);
      await openScreen(tester, name, c, security);
      await scrollThrough(tester);
      expectClean(name);
      await shutdown(tester, c);
    });
  }

  for (final e in dialogs.entries) {
    testWidgets('диалог «${e.key}»', (tester) async {
      final c = await boot(tester);
      e.value(tester.element(find.byType(Scaffold).first), c);
      await tester.pumpAndSettle();
      await scrollThrough(tester);
      expectClean(e.key);
      await shutdown(tester, c);
    });
  }

  // окна, которые открываются только с экрана: вкладка или экран → что нажать
  for (final (name, tab, screen, opener) in <(String, String, Widget Function(AppController)?, Finder Function())>[
    ('показатели дня', 'tab_body', (c) => Scaffold(body: ListView(padding: const EdgeInsets.all(16), children: [HealthCard(controller: c)])), () => find.byTooltip(tr.enterManually)),
    ('капитал, доход и траты', 'tab_material', null, () => find.byIcon(Icons.edit_outlined)),
    ('счёт', 'tab_material', null, () => find.text(tr.account)),
    ('зарплата', 'tab_material', null, () => find.byKey(const ValueKey('add_salary'))),
    ('счёт к оплате', 'tab_material', (c) => BillsScreen(controller: c), () => find.byType(FloatingActionButton)),
    ('категория', 'tab_material', (c) => CategoriesScreen(controller: c), () => find.byIcon(Icons.add)),
    ('копия с паролем', 'tab_today', (c) => SettingsScreen(controller: c, security: security), () => find.text(tr.backupExport)),
    ('сброс данных', 'tab_today', (c) => SettingsScreen(controller: c, security: security), () => find.text(tr.resetAllData)),
  ]) {
    testWidgets('окно «$name»', (tester) async {
      final c = await boot(tester);
      await tester.tap(find.byKey(ValueKey(tab)));
      await tester.pumpAndSettle();
      if (screen != null) {
        tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => screen(c)));
        await tester.pumpAndSettle();
      }
      try {
        for (var i = 0; i < 60 && opener().evaluate().isEmpty; i++) {
          await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -250));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(opener().first);
        await tester.pumpAndSettle();
        await tester.tap(opener().first);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
      } catch (_) {
        FlutterError.onError = savedOnError; // иначе провал теста подвесил бы весь файл
        rethrow;
      }
      await scrollThrough(tester);
      expectClean(name);
      await shutdown(tester, c);
    });
  }

  /// Прокрутить до места и нажать.
  Future<void> reach(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -250));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  testWidgets('настройки: блокировка и напоминания включены', (tester) async {
    final c = await boot(tester);
    tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => SettingsScreen(controller: c, security: security)));
    await tester.pumpAndSettle();
    try {
      for (final id in ['checkin', 'bills', 'review']) {
        await reach(tester, find.byKey(ValueKey('reminder_$id')));
      }
      await reach(tester, find.text(tr.appLock));
      await scrollThrough(tester); // вопрос о шифровании
      await tester.tap(find.text(tr.cancel));
      await tester.pumpAndSettle();
      expect(security.lock.settings.lockEnabled, isTrue);
    } catch (_) {
      FlutterError.onError = savedOnError;
      rethrow;
    }
    tester.state<ScrollableState>(find.byType(Scrollable).hitTestable().first).position.jumpTo(0);
    await tester.pumpAndSettle();
    await scrollThrough(tester);
    expectClean('настройки');
    await shutdown(tester, c);
  });

  testWidgets('знакомство: все страницы', (tester) async {
    final c = await boot(tester);
    tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => OnboardingScreen(controller: c)));
    await tester.pumpAndSettle();
    for (var page = 1; page < 4; page++) {
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();
      await scrollThrough(tester);
    }
    expectClean('знакомство');
    await shutdown(tester, c);
  });

  testWidgets('«Сегодня» вечером: вопрос об оценке дня', (tester) async {
    final c = await boot(tester, now: DateTime(2026, 12, 20, 21, 30), checkIn: false);
    final asked = c.checkInPromptDay != null;
    await scrollThrough(tester);
    expectClean('вечерняя отметка');
    expect(asked, isTrue);
    await shutdown(tester, c);
  });

  testWidgets('граф: панель выбранного узла', (tester) async {
    final h = tester.ensureSemantics();
    final c = await boot(tester);
    tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => GraphScreen(controller: c)));
    await tester.pumpAndSettle();
    tester.semantics.tap(find.semantics.byLabel(RegExp('^${RegExp.escape(c.graphNodes.first.label)}\\. ')));
    await tester.pumpAndSettle();
    await scrollThrough(tester);
    expectClean('панель узла');
    await shutdown(tester, c);
    h.dispose();
  });

  testWidgets('меню задачи и подтверждение', (tester) async {
    final c = await boot(tester);
    tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => TasksScreen(controller: c)));
    await tester.pumpAndSettle();
    final menu = find.byKey(ValueKey('task_menu_${c.tasks.first.id}'));
    // строку — к верху экрана: внизу её закрывает кнопка «+»
    await tester.runAsync(() => Scrollable.ensureVisible(tester.element(menu)));
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text(tr.taskCancel).last);
    await tester.pumpAndSettle();
    final dialogs = find.byType(AlertDialog).evaluate().length;
    expectClean('меню и подтверждение');
    expect(dialogs, 1);
    await shutdown(tester, c);
  });

  testWidgets('экран блокировки', (tester) async {
    tester.view.physicalSize = Size(width, 780);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final lock = AppLock(authenticator: FakeAuthenticator(nextOutcome: AuthOutcome.cancelled), settings: SecuritySettings());
    await tester.pumpWidget(MaterialApp(home: LockScreen(lock: lock)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    lock.dispose();
  });
}
