/// Экраны и окна приложения с данными — общий список для проверок крупного шрифта (`large_text_test.dart`)
/// и программы чтения экрана (`screen_reader_test.dart`). Новый экран или окно — сюда.
library;

import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/app.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/models/experiment.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/backup_storage.dart';
import 'package:catenna/data/reminder_scheduler.dart';
import 'package:catenna/data/sqlite_app_repository.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/security/app_lock.dart';
import 'package:catenna/security/auto_backup.dart';
import 'package:catenna/security/backup_cipher.dart';
import 'package:catenna/security/biometric_authenticator.dart';
import 'package:catenna/security/db_encryption.dart';
import 'package:catenna/security/key_store.dart';
import 'package:catenna/security/screen_security.dart';
import 'package:catenna/security/security_service.dart';
import 'package:catenna/security/security_settings.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/state/reminders.dart';
import 'package:catenna/ui/screens/bills_screen.dart';
import 'package:catenna/ui/screens/categories_screen.dart';
import 'package:catenna/ui/screens/checkin_screen.dart';
import 'package:catenna/ui/screens/chronicle_screen.dart';
import 'package:catenna/ui/screens/events_screen.dart';
import 'package:catenna/ui/screens/experiments_screen.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/ui/screens/finance_screen.dart';
import 'package:catenna/ui/screens/wealth_screen.dart';
import 'package:catenna/ui/screens/graph_screen.dart';
import 'package:catenna/ui/screens/journal_screen.dart';
import 'package:catenna/ui/screens/onboarding_screen.dart';
import 'package:catenna/ui/screens/processes_screen.dart';
import 'package:catenna/ui/screens/resources_screen.dart';
import 'package:catenna/ui/screens/review_screen.dart';
import 'package:catenna/ui/screens/search_screen.dart';
import 'package:catenna/ui/screens/settings_screen.dart';
import 'package:catenna/ui/screens/statement_import_screen.dart';
import 'package:catenna/ui/screens/tasks_screen.dart';
import 'package:catenna/ui/widgets/event_dialog.dart';
import 'package:catenna/ui/widgets/goals_ui.dart';
import 'package:catenna/ui/widgets/graph_panels.dart';
import 'package:catenna/ui/widgets/log_set_dialog.dart';
import 'package:catenna/ui/widgets/process_ui.dart';
import 'package:catenna/ui/widgets/task_ui.dart';

/// Шифрование, доступное на этом устройстве: настройки показывают все свои строки.
class _Encryption extends DbEncryptionManager {
  _Encryption() : super(open: (p, {String? password}) => throw UnimplementedError(), keys: MemoryKeyStore(), path: '/nonexistent', tables: SqliteAppRepository.tables);

  bool encrypted = false;

  @override
  Future<bool> isEncrypted() async => encrypted;

  @override
  Future<void> setEncrypted(bool enable) async => encrypted = enable;
}

Future<T> _run<T>(Future<T> Function() a) => a();

// настоящий шрифт приложения: с тестовым (каждая буква — квадрат) переносы были бы не те, что на телефоне
Future<void> loadInter(WidgetTester tester) => tester.runAsync(() async {
      final inter = FontLoader('Inter');
      for (final f in ['Inter-Regular.ttf', 'Inter-Medium.ttf']) {
        inter.addFont(Future.value(File('assets/fonts/$f').readAsBytesSync().buffer.asByteData()));
      }
      await inter.load();
    });

/// Дата закреплена: ширина дат зависит от чисел, и проверка не должна зависеть от дня запуска.
Future<(AppController, SecurityService)> bootScenes(WidgetTester tester, {double scale = 1, String language = 'ru', Size size = const Size(360, 780), DateTime? now, bool checkIn = true}) async {
  final today = now ?? DateTime(2026, 12, 20, 14);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await loadInter(tester);
  defaultLanguage = language;
  setLanguage(null);
  addTearDown(() {
    defaultLanguage = 'ru';
    setLanguage(null);
  });
  final c = AppController(MemoryAppRepository(), saveDelay: Duration.zero, clock: () => today, initialData: (n) => AppData.defaults(now: n)..snapshots[dayKey(daysBefore(n, 1))]!.netWorth = 12500000);
  await c.load();
  // данные, при которых экраны показывают свои блоки, а не пустые состояния
  final goal = c.goals.first.id;
  final p = c.addProcess(title: 'Изучение английского языка', dimensions: [LifeDimension.mind], goalIds: [goal], defaultMinutes: 45)!;
  c.addEvent(
    title: 'Занятие с преподавателем по разговорной практике',
    dimensions: [LifeDimension.mind, LifeDimension.material],
    processIds: [p],
    goalIds: [goal],
    note: 'Длинная заметка о событии, чтобы проверить перенос строк при крупном шрифте',
    cost: const ResourceCost(minutes: 90, money: 2500, energy: 3),
  );
  c.addEvent(title: 'Пробежка', dimensions: [LifeDimension.body], kind: LifeEventKind.milestone); // короткая строка: самая низкая область нажатия
  c.addTask(title: 'Подготовить презентацию для собеседования', dimensions: [LifeDimension.mind], processId: p, minutes: 60);
  c.addTask(title: 'Без даты: разобрать документы', dimensions: [LifeDimension.material], day: null);
  c.addBill(title: 'Интернет и мобильная связь', amount: 650, firstDue: c.now);
  c.addExperiment(title: 'Ранний отход ко сну', metric: ExperimentMetric.steps, startedAt: c.now.subtract(const Duration(days: 3)), days: 14);
  c.correctNetWorth(daysBefore(today, 1), 1250000);
  if (checkIn) c.setCheckIn(c.now, rating: 4, tags: ['спорт'], note: 'Хороший день');
  c.addTransaction(categoryId: 'food', amount: 1200, note: 'Продукты на неделю');
  c.updateTransaction(c.transactions.last.id, categoryId: 'food', amount: 1300, at: c.transactions.last.at, note: 'Продукты на неделю', affectsNetWorth: true);
  c.addGoal('Выучить испанский до уровня свободного разговора', 'Языки', ['Курс']);
  c.closeGoal(c.goals.last.id, note: 'больше не актуальна после переезда');
  c.addAccount('Наличные', 5000);
  c.addAccount('Накопительный счёт на отпуск', 1250000);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  const cipher = BackupCipher(iterations: 1000);
  final backup = AutoBackup(controller: c, storage: MemoryBackupStorage(), keys: MemoryKeyStore(), cipher: cipher, prefs: prefs, clock: () => today);
  await backup.init();
  final reminders = Reminders(controller: c, scheduler: MemoryReminderScheduler(allowed: true), prefs: prefs);
  await reminders.init();
  final security = SecurityService(
    lock: AppLock(authenticator: FakeAuthenticator(), settings: SecuritySettings(), screen: FakeScreenSecurity())..start(),
    encryption: _Encryption(),
    exclusive: _run,
    flushStorage: c.flush,
    onStorageReset: () async {},
    backupCipher: cipher,
    backup: backup,
    reminders: reminders,
  );
  await security.init();
  await tester.pumpWidget(CatennaApp(controller: c, security: security));
  await tester.pumpAndSettle();
  return (c, security);
}

final screens = <String, Widget Function(AppController, SecurityService)>{
  'Счета': (c, _) => BillsScreen(controller: c),
  'Категории': (c, _) => CategoriesScreen(controller: c),
  'Отметка дня': (c, _) => CheckInScreen(controller: c, day: c.now),
  'Хроника': (c, _) => ChronicleScreen(controller: c),
  'События': (c, _) => EventsScreen(controller: c),
  'События процесса': (c, _) => EventsScreen(controller: c, processId: c.processes.first.id),
  'События цели': (c, _) => EventsScreen(controller: c, goalId: c.goals.first.id),
  'Вехи': (c, _) => EventsScreen(controller: c, kind: LifeEventKind.milestone),
  'Эксперименты': (c, _) => ExperimentsScreen(controller: c),
  'Новый эксперимент': (c, _) => NewExperimentScreen(controller: c),
  'Эксперимент': (c, _) => ExperimentScreen(controller: c, id: c.experiments.first.id),
  'Финансы': (c, _) => FinanceScreen(controller: c),
  'Граф': (c, _) => GraphScreen(controller: c),
  'Журнал тренировок': (c, _) => JournalScreen(controller: c),
  'Знакомство': (c, _) => OnboardingScreen(controller: c),
  'Регулярные платежи': (c, _) => RecurringScreen(controller: c),
  'Процессы': (c, _) => ProcessesScreen(controller: c),
  'Ресурсы': (c, _) => ResourcesScreen(controller: c),
  'Обзор недели': (c, _) => ReviewScreen(controller: c),
  'Поиск': (c, _) => SearchScreen(controller: c),
  'Настройки': (c, security) => SettingsScreen(controller: c, security: security),
  'Импорт выписки': (c, _) => StatementImportScreen(controller: c),
  'Задачи': (c, _) => TasksScreen(controller: c),
};

/// Экран поверх вкладки; поиск и импорт — уже с введённым текстом: без него их блоков не видно.
Future<void> openScreen(WidgetTester tester, String name, AppController c, SecurityService security) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => screens[name]!(c, security)));
  await tester.pumpAndSettle();
  if (name == 'Поиск') {
    await tester.enterText(find.byKey(const ValueKey('search_field')), 'а');
    await tester.pumpAndSettle();
  }
  if (name == 'Импорт выписки') {
    // колонки, порядок в дате, предпросмотр и пропущенные строки видны только после вставки текста
    const csv = 'Date,Status,Amount,Currency,Description\n11/05/2026,OK,-450,RUB,Coffee\n11/06/2026,FAILED,-10,RUB,Shop\n11/07/2026,OK,-20,USD,Online';
    await tester.enterText(find.byKey(const ValueKey('import_text')), csv);
    await tester.pumpAndSettle();
  }
}

final dialogs = <String, void Function(BuildContext, AppController)>{
  'событие': showEventSheet,
  'правка события': (ctx, c) => showEventSheet(ctx, c, initial: c.allEvents.first),
  'процесс': showProcessSheet,
  'задача': showTaskSheet,
  'подход': (ctx, c) => showLogSetDialog(ctx, c, muscleId: 'chest'),
  'новая цель': showNewGoalDialog,
  'правка цели': (ctx, c) => showEditGoalDialog(ctx, c, c.goals.first),
  'план ресурсов цели': (ctx, c) => showGoalPlanDialog(ctx, c, c.goals.first),
  'чекпоинт': (ctx, c) => showAddCheckpointDialog(ctx, c, c.goals.first),
  'закрытие цели': (ctx, c) => showCloseGoalDialog(ctx, c, c.goals.first),
  'удаление цели': (ctx, c) => confirmRemoveGoal(ctx, c, c.goals.first),
  'правка операции': (ctx, c) => showTransactionDialog(ctx, c, existing: c.transactions.last),
  'операция': showTransactionDialog,
  'лимиты': showBudgetDialog,
  'капитал прошедшего дня': showNetWorthFixDialog,
  'регулярный платёж': showRecurringDialog,
  'правило выписки': showImportRuleDialog,
  'узел графа': showAddNodeDialog,
  'правка узла': (ctx, c) => showEditNodeDialog(ctx, c, c.graphNodes.first),
  'связь узлов': showAddEdgeDialog,
};

