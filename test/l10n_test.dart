import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/app.dart';
import 'package:catenna/core/currency.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/models/experiment.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/security/security_service.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/ui/screens/bills_screen.dart';
import 'package:catenna/ui/screens/categories_screen.dart';
import 'package:catenna/ui/screens/checkin_screen.dart';
import 'package:catenna/ui/screens/chronicle_screen.dart';
import 'package:catenna/ui/screens/events_screen.dart';
import 'package:catenna/ui/screens/experiments_screen.dart';
import 'package:catenna/ui/screens/finance_screen.dart';
import 'package:catenna/ui/screens/graph_screen.dart';
import 'package:catenna/ui/screens/journal_screen.dart';
import 'package:catenna/ui/screens/onboarding_screen.dart';
import 'package:catenna/ui/screens/processes_screen.dart';
import 'package:catenna/ui/screens/resources_screen.dart';
import 'package:catenna/ui/screens/review_screen.dart';
import 'package:catenna/ui/screens/settings_screen.dart';
import 'package:catenna/ui/screens/statement_import_screen.dart';
import 'package:catenna/ui/screens/tasks_screen.dart';

/// Локализация: английский — основной язык, русский — перевод. Ключи и подстановки совпадают, в английском
/// нет кириллицы, а приложение на английском не показывает ни одного русского текста интерфейса.
void main() {
  final cyrillic = RegExp('[А-Яа-яЁё]');
  final en = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map<String, dynamic>;
  final ru = jsonDecode(File('lib/l10n/app_ru.arb').readAsStringSync()) as Map<String, dynamic>;
  Set<String> keys(Map<String, dynamic> m) => {for (final k in m.keys) if (!k.startsWith('@')) k};
  Set<String> placeholders(String s) => {for (final m in RegExp(r'\{(p\d+|n)[,}]').allMatches(s)) m.group(1)!};

  group('ARB', () {
    test('одинаковые ключи в английском и русском', () {
      expect(keys(ru).difference(keys(en)), isEmpty, reason: 'лишние в app_ru.arb');
      expect(keys(en).difference(keys(ru)), isEmpty, reason: 'нет перевода в app_ru.arb');
    });

    test('подстановки совпадают; в английском нет кириллицы', () {
      for (final k in keys(en)) {
        final e = en[k] as String, r = ru[k] as String;
        expect(placeholders(r), placeholders(e), reason: k);
        expect(cyrillic.hasMatch(e), isFalse, reason: '$k: $e');
      }
    });

    test('пробелы по краям одинаковы: такие тексты приклеиваются к соседним («1 h» + « 40 min»)', () {
      String edges(String s) => '${s.startsWith(' ')}/${s.endsWith(' ')}';
      for (final k in keys(en)) {
        expect(edges(en[k] as String), edges(ru[k] as String), reason: k);
      }
    });

    test('число не пропадает: по-русски форма «один» — это и 21, и 31', () {
      for (final k in keys(ru)) {
        for (final m in RegExp(r'\bone\{((?:[^{}]|\{[^{}]*\})*)\}').allMatches(ru[k] as String)) {
          expect(m[1], contains('{n}'), reason: '$k: ${ru[k]}');
        }
      }
      setLanguage('ru');
      addTearDown(() => setLanguage(null));
      expect([tr.remBillsDueTodayN(1), tr.remBillsDueTodayN(21), tr.remBillsOverdueN(2)], ['1 счёт к оплате сегодня', '21 счёт к оплате сегодня', '2 счёта просрочены']);
    });

    test('каждый текст где-то показывается', () {
      final code = [
        for (final f in Directory('lib').listSync(recursive: true))
          if (f is File && f.path.endsWith('.dart') && !f.path.contains('app_localizations')) f.readAsStringSync(),
      ].join();
      final used = {for (final m in RegExp(r'\w+').allMatches(code)) m[0]};
      expect(keys(en).difference(used), isEmpty);
    });

    test('английский — американский, как и даты в нём', () {
      final british = RegExp(r'cancelled|judgement|\bgrey|colour|favourite|organis|recognis|labelled|behaviour', caseSensitive: false);
      expect([for (final k in keys(en)) if (british.hasMatch(en[k] as String)) '$k: ${en[k]}'], isEmpty);
    });

    test('вопрос «Отменить …?»: отказ — «Нет», а не вторая «Отмена»', () {
      final calls = [
        for (final f in Directory('lib/ui').listSync(recursive: true))
          if (f is File && f.path.endsWith('.dart')) ...RegExp(r'confirmDialog\((?:[^;]|\n)*?;').allMatches(f.readAsStringSync()).map((m) => m[0]!),
      ];
      expect(calls.length, greaterThan(10));
      for (final call in calls) {
        final confirm = RegExp(r'confirmLabel: tr\.(\w+)').firstMatch(call)?[1];
        if (confirm != null && (ru[confirm] as String).startsWith('Отменить')) expect(call, contains('cancelLabel: tr.no'), reason: call);
      }
    });
  });

  group('форматы по языку', () {
    tearDown(() => setLanguage(null));

    test('даты, числа и деньги', () {
      final d = DateTime(2026, 10, 24);
      setLanguage('en');
      expect(fmtDate(d), '10/24/2026');
      expect(parseDate('10/24/2026'), d);
      expect(parseDate('24/10/2026'), isNull); // месяца 24 нет
      expect(fmtMoney(1234567), '1,234,567');
      expect(fmtCur(-500), '-₽500');
      expect(fmtCompact(1500), '1.5k');
      expect(monthYear(d), 'October 2026');
      expect(tr.timesCount(3), '3 times');
      setLanguage('ru');
      expect(fmtDate(d), '24.10.2026');
      expect(parseDate('24.10.2026'), d);
      expect(fmtMoney(1234567), '1 234 567');
      expect(fmtCompact(1500), '1,5к');
      expect(tr.timesCount(3), '3 раза');
      expect(tr.timesCount(5), '5 раз');
    });
  });

  group('приложение на английском', () {
    setUp(() {
      defaultLanguage = 'en';
      setLanguage(null);
    });
    tearDown(() {
      defaultLanguage = 'ru';
      setLanguage(null);
    });

    Future<AppController> boot(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = AppController(MemoryAppRepository(), saveDelay: Duration.zero, initialData: (n) => AppData.defaults(now: n));
      await c.load();
      final goal = c.goals.first.id;
      final p = c.addProcess(title: 'Learning Spanish', dimensions: [LifeDimension.mind], goalIds: [goal], defaultMinutes: 45)!;
      c.addEvent(title: 'Lesson', dimensions: [LifeDimension.mind], processIds: [p], goalIds: [goal], cost: const ResourceCost(minutes: 60, money: 20, energy: 3));
      c.addTask(title: 'Prepare slides', dimensions: [LifeDimension.mind], processId: p, minutes: 30);
      c.addBill(title: 'Internet', amount: 30, firstDue: c.now);
      c.addExperiment(title: 'Earlier bedtime', metric: ExperimentMetric.steps, startedAt: c.now.subtract(const Duration(days: 3)), days: 14);
      c.setCheckIn(c.now, rating: 4, tags: ['walk'], note: 'Good day');
      c.addTransaction(categoryId: 'food', amount: 40, note: 'Groceries');
      c.addAccount('Card', 1000);
      await tester.pumpWidget(CatennaApp(controller: c, security: SecurityService.disabled()));
      await tester.pumpAndSettle();
      return c;
    }

    /// Все тексты на экране, включая прокрученные списки; кириллица — пропущенный перевод.
    Future<List<String>> russianTexts(WidgetTester tester) async {
      final found = <String>{};
      void collect() {
        for (final w in tester.widgetList<Text>(find.byType(Text))) {
          final t = w.data ?? w.textSpan?.toPlainText() ?? '';
          if (cyrillic.hasMatch(t) && !kLanguageNames.containsValue(t)) found.add(t); // «Русский» — название языка
        }
        for (final w in tester.widgetList<RichText>(find.byType(RichText))) {
          final t = w.text.toPlainText();
          if (cyrillic.hasMatch(t) && !kLanguageNames.containsValue(t)) found.add(t);
        }
      }

      collect();
      final lists = find.byWidgetPredicate((w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical);
      for (var i = 0; i < lists.evaluate().length; i++) {
        for (var step = 0; step < 30; step++) {
          final pos = tester.state<ScrollableState>(lists.at(i)).position;
          if (!pos.hasContentDimensions || pos.pixels >= pos.maxScrollExtent) break;
          pos.jumpTo((pos.pixels + 500).clamp(0, pos.maxScrollExtent));
          await tester.pumpAndSettle();
          collect();
        }
      }
      return found.toList();
    }

    testWidgets('вкладки', (tester) async {
      final c = await boot(tester);
      for (final tab in ['tab_today', 'tab_body', 'tab_mind', 'tab_material', 'tab_chronicle']) {
        await tester.tap(find.byKey(ValueKey(tab)));
        await tester.pumpAndSettle();
        expect(await russianTexts(tester), isEmpty, reason: tab);
      }
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });

    final screens = <String, Widget Function(AppController)>{
      'bills': (c) => BillsScreen(controller: c),
      'categories': (c) => CategoriesScreen(controller: c),
      'checkin': (c) => CheckInScreen(controller: c, day: c.now),
      'chronicle': (c) => ChronicleScreen(controller: c),
      'events': (c) => EventsScreen(controller: c),
      'process': (c) => EventsScreen(controller: c, processId: c.processes.first.id),
      'milestones': (c) => EventsScreen(controller: c, kind: LifeEventKind.milestone),
      'experiments': (c) => ExperimentsScreen(controller: c),
      'new experiment': (c) => NewExperimentScreen(controller: c),
      'experiment': (c) => ExperimentScreen(controller: c, id: c.experiments.first.id),
      'finance': (c) => FinanceScreen(controller: c),
      'graph': (c) => GraphScreen(controller: c),
      'journal': (c) => JournalScreen(controller: c),
      'onboarding': (c) => OnboardingScreen(controller: c),
      'processes': (c) => ProcessesScreen(controller: c),
      'resources': (c) => ResourcesScreen(controller: c),
      'review': (c) => ReviewScreen(controller: c),
      'settings': (c) => SettingsScreen(controller: c, security: SecurityService.disabled()),
      'statement import': (c) => StatementImportScreen(controller: c),
      'tasks': (c) => TasksScreen(controller: c),
    };
    for (final e in screens.entries) {
      testWidgets('экран «${e.key}»', (tester) async {
        final c = await boot(tester);
        tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => e.value(c)));
        await tester.pumpAndSettle();
        expect(await russianTexts(tester), isEmpty, reason: e.key);
        await tester.pumpWidget(const SizedBox());
        c.dispose();
      });
    }

    testWidgets('язык переключается в настройках, записанное остаётся на языке записи', (tester) async {
      final c = await boot(tester);
      expect(c.language, 'en');
      expect(c.setAppLanguage('ru'), isTrue);
      await tester.pumpAndSettle();
      expect(tr.settings, 'Настройки');
      expect(c.goals.first.title, isNot(matches(cyrillic))); // примеры записаны по-английски — так и остаются
      expect(c.setAppLanguage('de'), isFalse);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });
  });
}
