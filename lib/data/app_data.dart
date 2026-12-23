import 'dart:collection';

import '../core/app_log.dart';
import '../core/currency.dart';
import '../core/finance_categories.dart';
import '../core/sections.dart';
import '../core/statement_import.dart' show statementFingerprint;
import '../core/utils.dart';
import '../l10n/l10n.dart';
import '../models/bill.dart';
import '../models/body.dart';
import '../models/day_checkin.dart';
import '../models/day_snapshot.dart';
import '../models/experiment.dart';
import '../models/finance_rules.dart';
import '../models/life_task.dart';
import '../models/statement_import.dart';
import '../models/life_event.dart';
import '../models/life_process.dart';
import '../models/models.dart';
import 'default_data.dart';

/// Версия схемы сохранённых данных. Увеличивать при несовместимых изменениях
/// и добавлять шаг миграции в репозиторий.
/// 4 — журнал событий жизни (`events`). 5 — процессы (`processes`) и связь событий с ними.
/// 6 — дневные снимки (`snapshots`) вместо недельных массивов (старые массивы переносятся при чтении).
/// 7 — план ресурсов цели (`goals[].plan`). 8 — связь узла графа с процессом или целью (`graphNodes[].ref`).
/// 9 — основная валюта (`currency`).
/// 10 — тело: замеры веса (`weights`), рост (`heightCm`), цель по весу (`bodyGoal`).
/// 11 — вид события «обзор» (`review`): еженедельный обзор сохраняется как событие.
/// 12 — обычная длительность события процесса (`processes[].defMin`).
/// 13 — счета со снимками остатков (`accounts`), журнал изменений цели (`goals[].hist`, `ct`), точная дата достижения (`atMs`).
/// 14 — сон в дневном снимке (`snapshots[].sleep`), источник замера веса (`weights[].src`).
/// 15 — эксперименты (`experiments`), внимание в затратах события (`events[].cost.att`).
/// 16 — вечерние отметки дня (`checkins`): оценка 1–5, метки, заметка; правка — новая версия (`sup`).
/// 17 — ритм процесса с журналом изменений (`processes[].rh`).
/// 18 — скрытые разделы (`hiddenSections`).
/// 19 — импорт выписки: операции со ссылкой на импорт (`transactions[].imp`), журнал импортов (`imports`).
/// 20 — счета со сроком оплаты и историей оплат (`bills`).
/// 21 — свои категории операций (`categories`) и правила разбора выписки (`importRules`).
/// 22 — задачи (`tasks`) с журналом постановки, переносов и выполнения; ссылка события на задачу (`refs[].type: task`).
/// 23 — достижения стали событиями-вехами (`achievements` → `events`), закрытие цели (`goals[].closed`),
///      дата выполнения чекпоинта (`goals[].checkpoints[].at`), журнал правок операции (`transactions[].hist`).
/// 24 — язык интерфейса (`language`: 'en' | 'ru'; null — не выбран, английский).
/// 25 — начало и конец эксперимента (`experiments[].start`, `end`) и срок цели (`goals[].deadline` вместо `deadlineMs`) —
///      дни `yyyy-MM-dd`: мигом они сдвигались при смене часового пояса; отпечаток строки выписки у исправленной операции
///      (`transactions[].ik`) и у удалённых (`imports[].gone`) — повторная загрузка их узнаёт; удалённые замеры веса
///      Health Connect (`removedHealthWeights`).
/// 26 — отпечаток строки выписки у всех операций из неё (`transactions[].ik`): день из выписки не зависит от пояса телефона;
///      последний прогон повторяющейся операции (`recurring[].ran`, `pm`); исправления капитала прошедшего дня
///      (`snapshots[].nwFix`).
/// 27 — «не указано» вместо нуля и заводских чисел: капитал (`netWorth`), цель по шагам и норма белка бывают null;
///      переводы между своими счетами (категории `transfer_out`, `transfer_in`).
const int kSchemaVersion = 27;

/// Поля верхнего уровня, появившиеся после [kMinSchemaVersion]: в копии более старой схемы их нет законно.
const _fieldSince = {'language': 24, 'removedHealthWeights': 25};

/// Самая старая читаемая схема. Схемы до 22 писали только тестовые сборки LIFE OS — их данные не переносятся.
const int kMinSchemaVersion = 22;

/// Предел журналов в памяти: по достижении новые записи не принимаются, старые не вытесняются. Хранилище (SQLite)
/// пишет только изменения, но весь журнал пока загружается в память целиком — поэтому предел сохранён.
const int kMaxWorkoutSets = 50000;
const int kMaxTransactions = 50000;

/// Предел журнала событий. В отличие от подходов и операций старые события НЕ вытесняются
/// (это была бы потеря истории): по достижении предела новые события не принимаются.
const int kMaxLifeEvents = 50000;

/// Предел числа процессов (они хранятся в таблице малых данных и сравниваются целиком при сохранении).
const int kMaxProcesses = 1000;

/// Предел дневных снимков (сто лет). Старые снимки не вытесняются.
const int kMaxSnapshots = 36500;
/// Отметки дня: по одной в день плюс правки — с большим запасом на десятилетия.
const int kMaxCheckIns = 100000;
/// Задачи хранятся все, включая выполненные и отменённые: это история намерений.
const int kMaxTasks = 20000;

/// Весь сохраняемый срез состояния приложения (чистые данные, без UI и без Flutter-зависимостей логики).
class AppData {
  int? netWorth; // капитал, названный человеком, с учётом операций после; null — не назван
  int monthlyIncome;
  int monthlyExpense;
  int dailySteps;
  int activeCalories;
  int proteinGrams;
  String lastDay; // yyyy-MM-dd последнего открытия — для сдвига недельных историй
  Map<String, MuscleGroup> muscles;
  List<GlobalGoal> goals;
  List<SalaryStep> salaryHistory;
  List<GraphNode> graphNodes;
  List<GraphEdge> graphEdges;
  /// Дневные снимки по ключу дня (yyyy-MM-dd), по возрастанию дат.
  SplayTreeMap<String, DaySnapshot> snapshots;
  List<WorkoutSet> workoutSets; // журнал подходов, по возрастанию времени
  List<MoneyTx> transactions; // денежные операции, по возрастанию времени
  Map<String, int> budgets; // лимит расходов в месяц по категории, ₽
  List<RecurringTx> recurring; // правила повторяющихся операций
  List<LifeProcess> processes; // процессы жизни (длительные направления усилий)
  List<WeightEntry> weights; // замеры веса, по возрастанию времени
  List<Account> accounts; // счета; пусто — капитал указан вручную (netWorth)
  List<Experiment> experiments; // эксперименты: период до и после изменения
  List<DayCheckIn> checkIns; // отметки дня — все версии
  List<StatementImport> imports; // импорты выписок, включая отменённые
  List<Bill> bills; // счета со сроком оплаты
  List<CustomCategory> categories; // свои категории операций (включая архивные)
  List<ImportRule> importRules; // правила разбора выписки, по порядку применения
  List<LifeTask> tasks; // задачи — намерения; выполнение становится событием
  int? heightCm; // рост, см; null — не указан
  String? bodyGoal; // цель по весу (BodyGoal); null — не выбрана
  Set<String> hiddenSections; // скрытые разделы (Sections); данные не затрагиваются
  List<LifeEvent> events; // журнал событий жизни (все версии, включая отменённые), по возрастанию времени
  String userName; // как обращаться (пусто — без имени)
  int? stepsGoal; // цель шагов в день; null — человек её не ставил
  int? proteinGoal; // норма белка, г в день; null — не задана
  bool onboardingDone; // знакомство пройдено
  bool healthEnabled; // подключён Health Connect (автосинхронизация включена)
  String currency; // код основной валюты (RUB, USD…): только обозначение, суммы не пересчитываются
  String? language; // язык интерфейса ('en', 'ru'); null — не выбран (см. l10n.dart)
  int? lastHealthSyncMs;
  final Set<int> removedHealthWeights; // время (мс) замеров веса Health Connect, удалённых человеком: синхронизация их не вернёт

  /// Что при обычной загрузке оказалось повреждённым (поле целиком или пропущенные записи). Не сохраняется.
  /// Непустой список = запись запрещена: иначе подставленное значение затёрло бы настоящие данные в базе.
  final List<String> damaged = [];

  AppData({
    required this.netWorth,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.dailySteps,
    required this.activeCalories,
    required this.proteinGrams,
    required this.lastDay,
    required this.muscles,
    required this.goals,
    required this.salaryHistory,
    required this.graphNodes,
    required this.graphEdges,
    Map<String, DaySnapshot>? snapshots,
    List<WorkoutSet>? workoutSets,
    List<MoneyTx>? transactions,
    Map<String, int>? budgets,
    List<RecurringTx>? recurring,
    List<LifeEvent>? events,
    List<LifeProcess>? processes,
    List<WeightEntry>? weights,
    List<Account>? accounts,
    List<Experiment>? experiments,
    List<DayCheckIn>? checkIns,
    List<StatementImport>? imports,
    List<Bill>? bills,
    List<CustomCategory>? categories,
    List<ImportRule>? importRules,
    List<LifeTask>? tasks,
    this.heightCm,
    this.bodyGoal,
    Set<String>? hiddenSections,
    this.userName = '',
    this.stepsGoal,
    this.proteinGoal,
    this.onboardingDone = true,
    this.healthEnabled = false,
    this.currency = kDefaultCurrency,
    this.language,
    this.lastHealthSyncMs,
    Set<int>? removedHealthWeights,
  })  : removedHealthWeights = removedHealthWeights ?? <int>{},
        workoutSets = workoutSets ?? <WorkoutSet>[],
        transactions = transactions ?? <MoneyTx>[],
        budgets = budgets ?? <String, int>{},
        recurring = recurring ?? <RecurringTx>[],
        snapshots = SplayTreeMap.of(snapshots ?? const {}),
        events = events ?? <LifeEvent>[],
        processes = processes ?? <LifeProcess>[],
        weights = weights ?? <WeightEntry>[],
        accounts = accounts ?? <Account>[],
        experiments = experiments ?? <Experiment>[],
        hiddenSections = hiddenSections ?? <String>{},
        checkIns = checkIns ?? <DayCheckIn>[],
        imports = imports ?? <StatementImport>[],
        bills = bills ?? <Bill>[],
        categories = categories ?? <CustomCategory>[],
        importRules = importRules ?? <ImportRule>[],
        tasks = tasks ?? <LifeTask>[];

  factory AppData.defaults({DateTime? now}) => AppData(
        netWorth: 2450000,
        monthlyIncome: 380000,
        monthlyExpense: 160000,
        dailySteps: 8420,
        activeCalories: 540,
        proteinGrams: 145,
        lastDay: dayKey(now ?? DateTime.now()),
        muscles: defaultMuscles(now: now),
        goals: defaultGoals(),
        salaryHistory: defaultSalary(),
        graphNodes: defaultGraphNodes(),
        graphEdges: defaultGraphEdges(),
        snapshots: defaultSnapshots(now: now),
        workoutSets: <WorkoutSet>[],
        userName: tr.demoUserName,
        stepsGoal: 10000,
        proteinGoal: 140,
        onboardingDone: true,
      );

  /// Чистый старт для новой установки: нули, пустые журналы и цели, пустой граф (он собирается
  /// из процессов и целей — демонстрационных узлов с цифрами у нового пользователя нет).
  /// Знакомство ещё не пройдено ([onboardingDone] = false).
  factory AppData.blank({DateTime? now}) {
    return AppData(
      netWorth: null,
      monthlyIncome: 0,
      monthlyExpense: 0,
      dailySteps: 0,
      activeCalories: 0,
      proteinGrams: 0,
      lastDay: dayKey(now ?? DateTime.now()),
      muscles: blankMuscles(),
      goals: <GlobalGoal>[],
      salaryHistory: <SalaryStep>[],
      graphNodes: <GraphNode>[],
      graphEdges: <GraphEdge>[],
      onboardingDone: false,
    );
  }

  /// [includeLogs] = false пропускает журналы подходов и операций (самые крупные части):
  /// репозиторий сохраняет их точечно через [ChangeSet] и не должен сериализовать каждый раз.
  Map<String, dynamic> toJson({bool includeLogs = true}) => {
        'schemaVersion': kSchemaVersion,
        'netWorth': netWorth,
        'monthlyIncome': monthlyIncome,
        'monthlyExpense': monthlyExpense,
        'dailySteps': dailySteps,
        'activeCalories': activeCalories,
        'proteinGrams': proteinGrams,
        'lastDay': lastDay,
        'muscles': muscles.map((k, v) => MapEntry(k, v.toJson())),
        'goals': goals.map((g) => g.toJson()).toList(),
        'salaryHistory': salaryHistory.map((s) => s.toJson()).toList(),
        'graphNodes': graphNodes.map((n) => n.toJson()).toList(),
        'graphEdges': graphEdges.map((e) => e.toJson()).toList(),
        if (includeLogs) 'workoutSets': workoutSets.map((w) => w.toJson()).toList(),
        if (includeLogs) 'transactions': transactions.map((t) => t.toJson()).toList(),
        if (includeLogs) 'events': events.map((e) => e.toJson()).toList(),
        if (includeLogs) 'snapshots': snapshots.values.map((x) => x.toJson()).toList(),
        'budgets': budgets,
        'recurring': recurring.map((r) => r.toJson()).toList(),
        'processes': processes.map((p) => p.toJson()).toList(),
        'weights': weights.map((w) => w.toJson()).toList(),
        'accounts': accounts.map((a) => a.toJson()).toList(),
        'experiments': experiments.map((x) => x.toJson()).toList(),
        'checkins': checkIns.map((x) => x.toJson()).toList(),
        'imports': imports.map((x) => x.toJson()).toList(),
        'bills': bills.map((x) => x.toJson()).toList(),
        'categories': categories.map((x) => x.toJson()).toList(),
        'importRules': importRules.map((x) => x.toJson()).toList(),
        'tasks': tasks.map((x) => x.toJson()).toList(),
        'heightCm': heightCm,
        'bodyGoal': bodyGoal,
        'hiddenSections': (hiddenSections.toList()..sort()),
        'userName': userName,
        'stepsGoal': stepsGoal,
        'proteinGoal': proteinGoal,
        'onboardingDone': onboardingDone,
        'healthEnabled': healthEnabled,
        'currency': currency,
        'language': language,
        'lastHealthSyncMs': lastHealthSyncMs,
        'removedHealthWeights': removedHealthWeights.toList()..sort(),
      };

  /// Толерантный разбор: отсутствующее поле — пустое значение чистого старта (никогда не примеры: демо-данные
  /// нельзя выдавать за данные человека), повреждённое — тоже, с записью в [damaged] (запись запрещается).
  /// Остальные поля не страдают. Строгий режим (импорт копии) отвергает любое повреждение: пропавший раздел и любое
  /// значение, которое прочиталось бы не тем, что записано (см. [_requireExact]).
  factory AppData.fromJson(Map<String, dynamic> j, {DateTime? now, bool strict = false}) {
    final d = AppData.blank(now: now);
    final damaged = <String>[];
    final schema = j['schemaVersion'] is num ? (j['schemaVersion'] as num).toInt() : kSchemaVersion;
    if (schema < 25) j = _instantsToDays(j);
    if (schema < 26) j = _withImportKeys(j);
    if (schema < 27) j = _withoutUnnamedNetWorth(j);

    T pick<T>(String key, T Function(dynamic) parse, T fallback) {
      final v = j[key];
      if (v == null) {
        // отсутствие поля допустимо (поле новее копии), а явный null — только там, где «не указано» имеет смысл
        if (strict && j.containsKey(key) && !const {'lastHealthSyncMs', 'heightCm', 'bodyGoal', 'language', 'netWorth', 'stepsGoal', 'proteinGoal'}.contains(key)) {
          throw FormatException('AppData: field "$key" must not be null');
        }
        return fallback;
      }
      try {
        return parse(v);
      } catch (e, st) {
        if (strict) rethrow;
        AppLog.e('storage', 'field is damaged — writes will be blocked', e, st, {'field': key});
        damaged.add(key);
        return fallback;
      }
    }

    List<T> list<T>(dynamic v, T Function(Map<String, dynamic>) f) =>
        (v as List).map((e) => f(e as Map<String, dynamic>)).toList();

    List<T> uniqueCollection<T>(
      dynamic v,
      String field,
      T Function(Map<String, dynamic>) parse,
      String Function(T) keyOf,
    ) {
      final entries = list(v, parse);
      // в таблице docs ключ — (коллекция, id): повтор при импорте копии отвергаем, иначе записи молча слились бы
      if (strict) {
        final seen = <String>{};
        for (final entry in entries) {
          final key = keyOf(entry);
          if (!seen.add(key)) {
            throw FormatException(
              'AppData: field "$field" has a duplicate key "$key"',
            );
          }
        }
      }
      return entries;
    }
    List<T> boundedJournal<T>(
      dynamic v,
      int maxLength,
      String field,
      T Function(Map<String, dynamic>) parse, {
      String Function(T)? idOf,
    }) {
      final entries = v as List;
      // свои данные читаются как есть; импортированная копия обязана укладываться в те же пределы, что и правки
      if (strict && entries.length > maxLength) {
        throw FormatException(
          'AppData: field "$field" exceeds the allowed size ($maxLength)',
        );
      }
      final parsed = entries
          .map((e) => parse(e as Map<String, dynamic>))
          .toList();
      // id журнала — первичный ключ в SQLite: повтор в импортированной копии молча затёр бы строку.
      // Обычная загрузка терпима, строгий импорт повторы отвергает.
      if (strict && idOf != null) {
        final seenIds = <String>{};
        for (final entry in parsed) {
          final id = idOf(entry);
          if (!seenIds.add(id)) {
            throw FormatException(
              'AppData: field "$field" has a duplicate id "$id"',
            );
          }
        }
      }
      return parsed;
    }

    // раньше операций по правилам: правило может ссылаться на свою категорию из этих же данных
    final categories = pick<List<CustomCategory>>('categories', (v) {
      final list = uniqueCollection(v, 'categories', CustomCategory.fromJson, (entry) => entry.id);
      if (strict && list.length > 200) throw const FormatException('AppData: field "categories" exceeds the limit (200)');
      return list;
    }, <CustomCategory>[]);
    final categoryIds = {for (final c in kFinCategories) c.id, for (final c in categories) c.id};
    final goals = pick<List<GlobalGoal>>('goals', (v) => uniqueCollection(v, 'goals', GlobalGoal.fromJson, (entry) => entry.id), d.goals);
    var events = pick<List<LifeEvent>>('events', (v) => _parseEvents(v, strict: strict, damaged: damaged), <LifeEvent>[]);
    // схема 22: достижения — отдельный список; с 23 это события-вехи
    if (schema < 23 && j['achievements'] != null) {
      final ach = pick<List<LifeEvent>>('achievements', (v) => _achievementsToEvents(v, goals), <LifeEvent>[]);
      final ids = {for (final e in events) e.id};
      if (strict && ach.any((e) => ids.contains(e.id))) throw const FormatException('AppData: achievement id duplicates an event id');
      events = [...events, ...ach.where((e) => !ids.contains(e.id))]..sort(compareEvents);
    }

    final data = AppData(
      netWorth: pick<int?>('netWorth', (v) => (v as num).toInt(), d.netWorth),
      monthlyIncome: pick<int>('monthlyIncome', (v) => (v as num).toInt(), d.monthlyIncome),
      monthlyExpense: pick<int>('monthlyExpense', (v) => (v as num).toInt(), d.monthlyExpense),
      dailySteps: pick<int>('dailySteps', (v) => (v as num).toInt(), d.dailySteps),
      activeCalories: pick<int>('activeCalories', (v) => (v as num).toInt(), d.activeCalories),
      proteinGrams: pick<int>('proteinGrams', (v) => (v as num).toInt(), d.proteinGrams),
      lastDay: pick<String>('lastDay', (v) => v as String, d.lastDay),
      muscles: pick<Map<String, MuscleGroup>>(
        'muscles',
        (v) => (v as Map<String, dynamic>).map((k, x) => MapEntry(k, MuscleGroup.fromJson(x as Map<String, dynamic>))),
        d.muscles,
      ),
      goals: goals,
      salaryHistory: pick<List<SalaryStep>>('salaryHistory', (v) => list(v, SalaryStep.fromJson), d.salaryHistory),
      graphNodes: pick<List<GraphNode>>('graphNodes', (v) => uniqueCollection(v, 'graphNodes', GraphNode.fromJson, (entry) => entry.id), d.graphNodes),
      graphEdges: pick<List<GraphEdge>>('graphEdges', (v) => uniqueCollection(v, 'graphEdges', GraphEdge.fromJson, (entry) => entry.key), d.graphEdges),
      snapshots: pick<Map<String, DaySnapshot>>('snapshots', (v) => _parseSnapshots(v, strict: strict, damaged: damaged), {}),
      workoutSets: pick<List<WorkoutSet>>(
        'workoutSets',
        (v) => (boundedJournal(v, kMaxWorkoutSets, 'workoutSets', WorkoutSet.fromJson, idOf: (entry) => entry.id)..sort(compareSets)),
        d.workoutSets,
      ),
      transactions: pick<List<MoneyTx>>(
        'transactions',
        (v) => (boundedJournal(v, kMaxTransactions, 'transactions', MoneyTx.fromJson, idOf: (entry) => entry.id)..sort(compareTxs)),
        d.transactions,
      ),
      processes: pick<List<LifeProcess>>('processes', (v) {
        final list = uniqueCollection(v, 'processes', LifeProcess.fromJson, (entry) => entry.id);
        if (strict && list.length > kMaxProcesses) {
          throw const FormatException('AppData: field "processes" exceeds the limit ($kMaxProcesses)');
        }
        return list;
      }, <LifeProcess>[]),
      events: events,
      budgets: pick<Map<String, int>>(
        'budgets',
        (v) => (v as Map).map((k, x) => MapEntry(k as String, (x as num).toInt())),
        d.budgets,
      ),
      recurring: pick<List<RecurringTx>>(
        'recurring',
        (v) {
          final rules = uniqueCollection(v, 'recurring', RecurringTx.fromJson, (entry) => entry.id);
          if (strict) {
            for (final rule in rules) {
              if (!categoryIds.contains(rule.categoryId)) {
                throw FormatException('AppData: unknown category of a recurring transaction "${rule.categoryId}"');
              }
            }
          }
          return rules;
        },
        d.recurring,
      ),
      userName: pick<String>('userName', (v) => v as String, d.userName),
      stepsGoal: pick<int?>('stepsGoal', (v) => (v as num).toInt(), d.stepsGoal),
      proteinGoal: pick<int?>('proteinGoal', (v) => (v as num).toInt(), d.proteinGoal),
      onboardingDone: pick<bool>('onboardingDone', (v) => v as bool, d.onboardingDone),
      healthEnabled: pick<bool>('healthEnabled', (v) => v as bool, false),
      weights: pick<List<WeightEntry>>('weights', (v) {
        final list = uniqueCollection(v, 'weights', WeightEntry.fromJson, (entry) => entry.id);
        if (strict && list.length > kMaxSnapshots) {
          throw const FormatException('AppData: field "weights" exceeds the limit ($kMaxSnapshots)');
        }
        return list..sort(compareWeights);
      }, <WeightEntry>[]),
      accounts: pick<List<Account>>('accounts', (v) {
        final list = uniqueCollection(v, 'accounts', Account.fromJson, (entry) => entry.id);
        if (strict && list.length > 200) throw const FormatException('AppData: field "accounts" exceeds the limit (200)');
        return list;
      }, <Account>[]),
      experiments: pick<List<Experiment>>('experiments', (v) {
        final list = uniqueCollection(v, 'experiments', Experiment.fromJson, (entry) => entry.id);
        if (strict && list.length > 500) throw const FormatException('AppData: field "experiments" exceeds the limit (500)');
        return list;
      }, <Experiment>[]),
      checkIns: pick<List<DayCheckIn>>('checkins', (v) {
        final list = uniqueCollection(v, 'checkins', DayCheckIn.fromJson, (entry) => entry.id);
        if (strict && list.length > kMaxCheckIns) {
          throw const FormatException('AppData: field "checkins" exceeds the limit ($kMaxCheckIns)');
        }
        return list; // порядок записи, а не время: часы могли идти назад, а первая версия отметки остаётся первой
      }, <DayCheckIn>[]),
      imports: pick<List<StatementImport>>('imports', (v) {
        final list = uniqueCollection(v, 'imports', StatementImport.fromJson, (entry) => entry.id);
        if (strict && list.length > 5000) throw const FormatException('AppData: field "imports" exceeds the limit (5000)');
        return list;
      }, <StatementImport>[]),
      bills: pick<List<Bill>>('bills', (v) {
        final list = uniqueCollection(v, 'bills', Bill.fromJson, (entry) => entry.id);
        if (strict && list.length > 300) throw const FormatException('AppData: field "bills" exceeds the limit (300)');
        return list;
      }, <Bill>[]),
      categories: categories,
      importRules: pick<List<ImportRule>>('importRules', (v) {
        final list = uniqueCollection(v, 'importRules', ImportRule.fromJson, (entry) => entry.id);
        if (strict && list.length > 1000) throw const FormatException('AppData: field "importRules" exceeds the limit (1000)');
        return list;
      }, <ImportRule>[]),
      tasks: pick<List<LifeTask>>('tasks', (v) {
        final list = uniqueCollection(v, 'tasks', LifeTask.fromJson, (entry) => entry.id);
        if (strict && list.length > kMaxTasks) throw const FormatException('AppData: field "tasks" exceeds the limit ($kMaxTasks)');
        return list;
      }, <LifeTask>[]),
      heightCm: pick<int?>('heightCm', (v) {
        final h = (v as num).toInt();
        if (h < 50 || h > 272 || v != h) throw FormatException('AppData: invalid height $v');
        return h;
      }, null),
      hiddenSections: pick<Set<String>>('hiddenSections', (v) {
        final list = v as List;
        // неизвестный раздел (из более новой версии) не ошибка: просто не применяется
        if (list.any((x) => x is! String)) throw const FormatException('AppData: hiddenSections must be strings');
        return {for (final x in list.cast<String>()) if (Sections.isValid(x)) x};
      }, <String>{}),
      bodyGoal: pick<String?>('bodyGoal', (v) {
        if (v is! String || !BodyGoal.isValid(v)) throw FormatException('AppData: unknown weight goal "$v"');
        return v;
      }, null),
      language: pick<String?>('language', (v) {
        if (v is! String || !kLanguages.contains(v)) throw FormatException('AppData: unknown language "$v"');
        return v;
      }, null),
      currency: pick<String>('currency', (v) {
        if (v is! String || currencyByCode(v) == null) throw FormatException('AppData: unknown currency "$v"');
        return v;
      }, kDefaultCurrency),
      lastHealthSyncMs: pick<int?>('lastHealthSyncMs', (v) => (v as num).toInt(), null),
      removedHealthWeights: pick<Set<int>>('removedHealthWeights', (v) => {for (final x in v as List) x as int}, <int>{}),
    )..damaged.addAll(damaged);
    if (strict) _requireExact(j, data.toJson(), schema);
    return data;
  }

  /// Строгий импорт: прочитанное обязано в точности повторять копию. Разбор записей терпим (битое необязательное поле —
  /// значение по умолчанию, 1,5 → 1), и без этой сверки человек не узнал бы, что восстановлено не то, что сохранено.
  /// Свои копии проходят всегда: запись и чтение взаимно обратны (`test/history_integrity_test.dart`).
  static void _requireExact(Map<String, dynamic> was, Map<String, dynamic> now, int schema) {
    for (final k in now.keys) {
      if (!was.containsKey(k) && schema >= (_fieldSince[k] ?? kMinSchemaVersion)) throw FormatException('AppData: section "$k" is missing');
    }
    void same(Object? a, Object? b, String path) {
      if (a is Map && b is Map) {
        for (final k in {...a.keys, ...b.keys}) {
          // цвет узла, равный цвету его сферы, не хранится (схемы до 25 записывали его всегда)
          if (k == 'color' && a[k] is int && b[k] == null) continue;
          same(a[k], b[k], '$path.$k');
        }
      } else if (a is List && b is List) {
        // разделы при чтении сортируются — их записи сверяются по id (дни — по дню); вложенные списки — по порядку
        final top = !path.contains('[');
        String keyOf(Object? e, int i) => top && e is Map ? '${e['id'] ?? e['day'] ?? i}' : '$i';
        final byKey = {for (var i = 0; i < b.length; i++) keyOf(b[i], i): b[i]};
        if (a.length != b.length) throw FormatException('AppData: "$path" has ${a.length} records, only ${b.length} are readable');
        for (var i = 0; i < a.length; i++) {
          same(a[i], byKey[keyOf(a[i], i)], '$path[$i]');
        }
      } else if (a != b) {
        bool empty(Object? x) => x == null || x == '' || (x is Iterable && x.isEmpty) || (x is Map && x.isEmpty);
        if (!empty(a) || !empty(b)) throw FormatException('AppData: "$path" would be restored with a different value');
      }
    }

    for (final e in was.entries) {
      switch (e.key) {
        case 'schemaVersion' || 'hiddenSections': // раздел, которого больше нет, просто не применяется
          continue;
        case 'achievements' when schema < 24: // перенесены в события; в схеме 23 пустой остаток не читался
          continue;
        case 'events' when schema < 23: // к событиям добавлены вехи; сами события проверяет строгий разбор журнала
          continue;
        default:
          same(e.value, now[e.key], e.key);
      }
    }
  }

  /// Схемы до 26 хранили отпечаток строки выписки только у исправленных операций, а у остальных день читался из времени
  /// операции — в другом поясе он сдвигался. Пояс импорта неизвестен: берётся нынешний.
  static Map<String, dynamic> _withImportKeys(Map<String, dynamic> j) {
    final txs = j['transactions'];
    if (txs is! List) return j;
    return {
      ...j,
      'transactions': [
        for (final t in txs)
          if (t is Map<String, dynamic> && t['imp'] is String && t['ik'] == null && t['t'] is int && t['a'] is int && (t['t'] as int).abs() < 8640000000000000)
            {
              ...t,
              'ik': statementFingerprint(DateTime.fromMillisecondsSinceEpoch(t['t'] as int), t['in'] == true ? t['a'] as int : -(t['a'] as int), '${t['n'] ?? ''}'),
            }
          else
            t,
      ],
    };
  }

  /// Схемы до 27 не отличали капитал «0» от «не указан»: операции меняли и неназванный, и одна покупка давала «−350 ₽».
  /// Число, целиком сложенное из операций, человек не называл — его нет, а сами операции ничего не изменили.
  static Map<String, dynamic> _withoutUnnamedNetWorth(Map<String, dynamic> j) {
    final txs = j['transactions'] ?? const <Object?>[];
    if (j['netWorth'] is! int || txs is! List) return j;
    bool counted(Object? t) => t is Map<String, dynamic> && t['nw'] != false && t['a'] is int;
    final fromTxs = txs.where(counted).fold<int>(0, (a, t) => a + ((t as Map)['in'] == true ? t['a'] as int : -(t['a'] as int)));
    if (j['netWorth'] != fromTxs) return j;
    AppLog.i('storage', 'net worth was never named by the user: stored as unknown', {'transactions': txs.where(counted).length});
    return {
      ...j,
      'netWorth': null,
      if (j['transactions'] != null) 'transactions': [for (final t in txs) counted(t) ? {...t as Map<String, dynamic>, 'nw': false} : t],
    };
  }

  /// Схемы до 25 хранили дни эксперимента и срок цели мигом местной полуночи. Пояс, где они записаны, неизвестен:
  /// берётся день ближайшей полуночи — верно при сдвиге пояса меньше 12 часов. Битое остаётся как есть: его отвергнет разбор.
  static Map<String, dynamic> _instantsToDays(Map<String, dynamic> j) {
    Object? day(Object? ms, {Duration shift = const Duration(hours: 12)}) =>
        ms is int && ms.abs() < 8640000000000000 ~/ 2 ? dayKey(DateTime.fromMillisecondsSinceEpoch(ms).add(shift)) : ms;
    List<dynamic>? each(Object? list, Map<String, dynamic> Function(Map<String, dynamic>) f) =>
        list is List ? [for (final e in list) e is Map<String, dynamic> ? f({...e}) : e] : null;
    return {
      ...j,
      if (each(j['experiments'], (e) {
        final start = day(e['start']);
        e['start'] = start;
        if (e['end'] != null) {
          final end = day(e['end'], shift: Duration.zero); // завершение — время суток, а не полночь
          e['end'] = start is String && end is String && end.compareTo(start) < 0 ? start : end;
        }
        return e;
      })
          case final list?)
        'experiments': list,
      if (each(j['goals'], (g) {
        final ms = g.remove('deadlineMs');
        if (ms != null) g['deadline'] = day(ms);
        return g;
      })
          case final list?)
        'goals': list,
    };
  }

  static Map<String, DaySnapshot> _parseSnapshots(dynamic v, {required bool strict, required List<String> damaged}) {
    final raw = v as List;
    if (strict && raw.length > kMaxSnapshots) {
      throw const FormatException('AppData: field "snapshots" exceeds the limit ($kMaxSnapshots)');
    }
    final out = <String, DaySnapshot>{};
    for (var i = 0; i < raw.length; i++) {
      final e = raw[i];
      final s = e is Map ? DaySnapshot.tryFromJson(Map<String, dynamic>.from(e)) : null;
      if (s == null || out.containsKey(s.day)) {
        if (strict) throw FormatException('AppData: field "snapshots" — record #$i is damaged or repeats a day');
        AppLog.w('storage', 'day snapshot skipped: damaged or duplicate day', {'index': i});
        damaged.add('snapshots #$i');
        continue;
      }
      out[s.day] = s;
    }
    return out;
  }

  /// Схема 22 → 23: достижения становятся событиями-вехами. Измерение — по категории достижения (сама категория —
  /// в заметке, ничего не теряется), у достижения за цель — ссылка на цель. Если известен только месяц — событие
  /// ставится на первое число, и это сказано в заметке.
  static List<LifeEvent> _achievementsToEvents(dynamic v, List<GlobalGoal> goals) {
    final byId = {for (final g in goals) g.id: g};
    final out = <LifeEvent>[];
    final seen = <String>{};
    for (final raw in v as List) {
      final a = raw as Map<String, dynamic>;
      final id = a['id'], title = a['title'];
      if (id is! String || id.trim().isEmpty || title is! String || title.trim().isEmpty) {
        throw const FormatException('AppData: achievement without id or title');
      }
      if (!seen.add(id)) throw FormatException('AppData: duplicate achievement id "$id"');
      final ms = a['atMs'];
      final month = '${a['date'] ?? ''}';
      final at = ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : parseMonthYear(month);
      if (at == null) throw FormatException('AppData: achievement "$id" has no date');
      final category = '${a['category'] ?? ''}'.trim();
      final goalId = id.startsWith('goal_done_') ? id.substring('goal_done_'.length) : null;
      final goal = goalId == null ? null : byId[goalId];
      final note = [
        if (category.isNotEmpty) tr.noteCategory(category),
        if (ms is! int) tr.noteMonthOnly(month),
      ].join('\n');
      final e = LifeEvent(
        id: 'ev_ach_$id',
        at: at,
        recordedAt: at,
        dimensions: [LifeDimension.fromCategory(goal?.category ?? category)],
        kind: LifeEventKind.milestone,
        title: title.length > LifeEvent.maxTitle ? '${title.substring(0, LifeEvent.maxTitle - 1)}…' : title,
        note: note,
        goalIds: [if (goal != null) goal.id],
        source: goalId != null ? EventSource.auto : EventSource.manual,
      );
      if (!e.isValid) throw FormatException('AppData: achievement "$id" cannot be converted to an event');
      out.add(e);
    }
    return out;
  }

  /// Журнал событий. Строгий режим (импорт копии) отвергает копию при любой битой записи, повторе id,
  /// нарушении цепочек версий или превышении предела. Обычная загрузка пропускает только битые записи
  /// (с записью в журнал диагностики) — остальная история не теряется.
  static List<LifeEvent> _parseEvents(dynamic v, {required bool strict, required List<String> damaged}) {
    final raw = v as List;
    if (strict && raw.length > kMaxLifeEvents) {
      throw const FormatException('AppData: field "events" exceeds the limit ($kMaxLifeEvents)');
    }
    final out = <LifeEvent>[];
    final ids = <String>{};
    for (var i = 0; i < raw.length; i++) {
      final e = raw[i];
      final ev = e is Map ? LifeEvent.tryFromJson(Map<String, dynamic>.from(e)) : null;
      if (ev == null || !ids.add(ev.id)) {
        if (strict) throw FormatException('AppData: field "events" — record #$i is damaged or repeats an id');
        AppLog.w('storage', 'event skipped: damaged or duplicate id', {'index': i});
        damaged.add('events #$i');
        continue;
      }
      out.add(ev);
    }
    if (strict) {
      final problem = eventJournalProblem(out);
      if (problem != null) throw FormatException('AppData: field "events": $problem');
    }
    out.sort(compareEvents);
    return out;
  }
}

/// Порядок журнала событий: по времени события, затем по времени записи и id (полный порядок; время — до миллисекунды,
/// как хранится, — иначе порядок после перезапуска мог бы отличаться).
int compareEvents(LifeEvent a, LifeEvent b) {
  final c = a.at.millisecondsSinceEpoch.compareTo(b.at.millisecondsSinceEpoch);
  if (c != 0) return c;
  final r = a.recordedAt.millisecondsSinceEpoch.compareTo(b.recordedAt.millisecondsSinceEpoch);
  return r != 0 ? r : a.id.compareTo(b.id);
}

/// Порядок журналов подходов, операций и веса — см. [compareTimeThenId].
int compareSets(WorkoutSet a, WorkoutSet b) => compareTimeThenId(a.at, a.id, b.at, b.id);
int compareTxs(MoneyTx a, MoneyTx b) => compareTimeThenId(a.at, a.id, b.at, b.id);
int compareWeights(WeightEntry a, WeightEntry b) => compareTimeThenId(a.at, a.id, b.at, b.id);
