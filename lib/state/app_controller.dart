import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import '../core/app_log.dart';
import '../core/currency.dart';
import '../core/bills.dart';
import '../core/body_stats.dart';
import '../core/chronicle.dart';
import '../core/finance_categories.dart';
import '../core/finance_stats.dart';
import '../core/import_rules.dart';
import '../core/goal_stats.dart';
import '../core/life_events.dart';
import '../core/experiments.dart';
import '../core/memories.dart';
import '../core/open_export.dart';
import '../core/review.dart';
import '../core/rhythm.dart';
import '../core/search.dart';
import '../core/sections.dart';
import '../core/statement_import.dart';
import '../core/recovery_stats.dart';
import '../core/resource_stats.dart';
import '../core/utils.dart';
import '../core/workout_stats.dart';
import '../data/app_data.dart';
import '../data/app_repository.dart';
import '../data/change_set.dart';
import '../data/health_source.dart';
import '../l10n/l10n.dart';
import '../models/bill.dart';
import '../models/body.dart';
import '../models/day_checkin.dart';
import '../models/day_snapshot.dart';
import '../models/experiment.dart';
import '../models/finance_rules.dart';
import '../models/statement_import.dart';
import '../models/life_event.dart';
import '../models/life_process.dart';
import '../models/life_task.dart';
import '../models/models.dart';

part 'ops/bill_ops.dart';
part 'ops/body_ops.dart';
part 'ops/category_ops.dart';
part 'ops/checkin_ops.dart';
part 'ops/goal_ops.dart';
part 'ops/event_ops.dart';
part 'ops/process_ops.dart';
part 'ops/section_ops.dart';
part 'ops/task_ops.dart';
part 'ops/finance_ops.dart';

/// Вся бизнес-логика и состояние. UI только читает геттеры и вызывает методы.
/// Не зависит от виджетов → полностью тестируется без устройства.
/// Фабрика данных для первого запуска (когда в хранилище ничего нет). По умолчанию — чистый старт.
typedef InitialData = AppData Function(DateTime now);

class AppController extends ChangeNotifier {
  AppController(
    this._repo, {
    DateTime Function()? clock,
    Random? random,
    HealthDataSource? health,
    InitialData? initialData,
    int maxWorkoutSets = kMaxWorkoutSets,
    int maxTransactions = kMaxTransactions,
    int maxEvents = kMaxLifeEvents,
    this.saveDelay = const Duration(milliseconds: 400),
  })  : _clock = clock ?? DateTime.now,
        _random = random ?? Random(),
        _health = health,
        _initialData = initialData ?? ((now) => AppData.blank(now: now)),
        _maxSets = maxWorkoutSets,
        _maxTx = maxTransactions,
        _maxEvents = maxEvents;

  final AppRepository _repo;
  final DateTime Function() _clock;
  final Random _random;
  final HealthDataSource? _health;
  final InitialData _initialData;
  final int _maxSets;
  final int _maxTx;
  final int _maxEvents;

  /// Изменения журналов с последнего успешного сохранения (репозиторий применяет их точечно).
  ChangeSet _pending = ChangeSet();
  final Duration saveDelay;

  late AppData _d = _initialData(_clock());
  bool _loaded = false;
  bool _disposed = false;
  bool _loadFailed = false;
  bool _writesBlocked = false;
  bool _syncing = false;
  bool _reportedUnsaved = false;
  String? _healthMessage;
  Timer? _saveTimer;

  /// Производные данные (актуальные события, хроника, ресурсы, факт целей…) считаются один раз после изменения,
  /// а не при каждой перерисовке: экраны читают их много раз за кадр, а раз в минуту перерисовываются без изменений.
  /// Сбрасываются в [_syncDerived] (любое изменение данных и смена суток). Внутри [_commit] — всегда заново.
  final Map<Object, Object?> _derived = {};
  bool _committing = false;

  T _memo<T>(Object key, T Function() compute) => _committing ? compute() : _derived.putIfAbsent(key, compute) as T;

  // ---------------- чтение ----------------

  /// false — данные не прочитаны (ошибка хранилища / схема новее). Пока false, запись отключена,
  /// чтобы не затереть сохранённое значениями по умолчанию.
  bool get loaded => _loaded;

  /// true — последняя попытка чтения хранилища провалилась (UI показывает предупреждение).
  bool get loadFailed => _loadFailed;

  /// Почему изменения не сохраняются — для баннера: причина и что делать. null — всё в порядке.
  String? get storageProblem => _loadFailed ? (_storageProblem ?? tr.storageUnavailableShort) : null;
  String? _storageProblem;

  /// Запрещает сохранение, если предварительная проверка целостности/миграции не завершилась.
  /// Снимается только созданием нового контроллера после успешного восстановления при запуске.
  /// [problem] — объяснение для человека (баннер); [reason] — для журнала диагностики.
  void blockWrites(String reason, {String? problem}) {
    _writesBlocked = true;
    _loadFailed = true;
    _storageProblem = problem ?? tr.storageCheckFailed;
    AppLog.e('storage', 'writes blocked: changes will not be saved', null, null, {'reason': reason});
    _notify();
  }

  // ---------------- отказы операций ----------------
  // Отказ — отклонение от сценария: человек нажал «Сохранить», а запись не сделана. В журнал — операция
  // и не выполненное условие (код проверки, без личных данных), вызывающему — «нет».

  void _logReject(String op, String reason) => AppLog.w('data', '$op rejected', {'check': reason});

  bool _reject(String op, String reason) {
    _logReject(op, reason);
    return false;
  }

  Null _rejectNull(String op, String reason) {
    _logReject(op, reason);
    return null;
  }

  LogResult _rejectSet(String op, String reason) {
    _logReject(op, reason);
    return LogResult.rejected;
  }

  int _rejectZero(String op, String reason) {
    _logReject(op, reason);
    return 0;
  }

  void _rejectVoid(String op, String reason) => _logReject(op, reason);

  /// Названия повреждённых при загрузке данных для человека: «цели, события».
  static String _damagedLabel(List<String> damaged) {
    final names = {
      'goals': tr.damagedGoals, 'events': tr.damagedEvents, 'transactions': tr.damagedTransactions, 'workoutSets': tr.damagedSets, 'snapshots': tr.damagedDays,
      'processes': tr.damagedProcesses, 'checkins': tr.damagedCheckins, 'tasks': tr.damagedTasks, 'weights': tr.damagedWeight, 'accounts': tr.damagedAccounts,
      'graphNodes': tr.damagedGraph, 'graphEdges': tr.damagedGraph, 'recurring': tr.damagedRecurring,
      'bills': tr.damagedBills, 'categories': tr.damagedCategories, 'importRules': tr.damagedImportRules, 'experiments': tr.damagedExperiments,
    };
    return {for (final d in damaged) names[d.split(' ').first] ?? tr.damagedSettings}.join(', ');
  }

  /// Капитал: сумма последних остатков счетов; пока счетов нет — значение, указанное вручную.
  int get netWorth => _d.accounts.isEmpty ? _d.netWorth : _d.accounts.fold(0, (a, x) => a + x.latest.amount);

  /// Капитал, указанный вручную. При счетах он скрыт и не меняется операциями — после удаления последнего счёта
  /// капитал снова равен ему (интерфейс предупреждает об этом заранее).
  int get manualNetWorth => _d.netWorth;

  /// true — капитал считается по счетам (у каждой цифры есть дата снимка).
  bool get netWorthFromAccounts => _d.accounts.isNotEmpty;

  /// Доход и расходы в месяц, указанные вручную, — это ПЛАН (ориентир), а не факт. Факт — журнал операций.
  int get monthlyIncome => _d.monthlyIncome;
  int get monthlyExpense => _d.monthlyExpense;

  int get dailySteps => _d.dailySteps;
  int get activeCalories => _d.activeCalories;
  int get proteinGrams => _d.proteinGrams;
  Map<String, MuscleGroup> get muscles => _d.muscles;
  List<GlobalGoal> get goals => _d.goals;
  List<SalaryStep> get salaryHistory => _d.salaryHistory;
  List<GraphNode> get graphNodes => _d.graphNodes;
  List<GraphEdge> get graphEdges => _d.graphEdges;
  /// Дневные снимки (по возрастанию дат). Дня без снимка нет в списке: данных за него нет.
  List<DaySnapshot> get snapshots => List.unmodifiable(_d.snapshots.values);
  DaySnapshot? snapshotFor(DateTime day) => _d.snapshots[dayKey(day)];

  Map<String, DaySnapshot> get snapshotsByDay => UnmodifiableMapView(_d.snapshots); // без копии: экраны читают её на каждой перерисовке

  /// Хроника: события (и вехи), смены статусов процессов, журналы целей — новые сверху.
  List<ChronicleEntry> get chronicle =>
      _memo('chronicle', () => List<ChronicleEntry>.unmodifiable(chronicleEntries(currentEvents: events, processes: _d.processes, goals: _d.goals)));

  /// Хроника по месяцам и дням для экрана: [dimension] — фильтр измерения, [quietDays] — показывать дни без записей.
  List<ChronicleMonth> chronicleMonths({String? dimension, bool quietDays = false}) => _memo(('months', dimension, quietDays), () {
        final entries = [for (final e in chronicle) if (dimension == null || e.dimensions.contains(dimension)) e];
        return groupChronicle(entries,
            snapshots: _d.snapshots, includeQuietDays: quietDays && dimension == null, checkIns: dimension == null ? checkInsByDay : const {});
      });

  /// Снимки последних [n] дней, заканчивая сегодняшним; null — данных за день нет.
  List<DaySnapshot?> lastDaysSnapshots(int n) {
    final t = _clock();
    return [for (var i = n - 1; i >= 0; i--) _d.snapshots[dayKey(DateTime(t.year, t.month, t.day - i))]];
  }

  // Ряды за 7 дней для мини-графиков. На графике «нет данных» рисуется нулём;
  // сами снимки различают ноль и отсутствие данных.
  List<double> get stepsWeekHistory => [for (final x in lastDaysSnapshots(7)) (x?.steps ?? 0).toDouble()];
  List<double> get caloriesWeekHistory => [for (final x in lastDaysSnapshots(7)) (x?.activeCalories ?? 0).toDouble()];

  /// Число узлов графа по дням: пропущенный день повторяет последнее известное значение
  /// (узлы между днями не исчезают), до первого известного — текущее число.
  List<double> get graphEvolutionHistory {
    final days = lastDaysSnapshots(7);
    var last = days.firstWhere((x) => x?.graphNodes != null, orElse: () => null)?.graphNodes ?? _d.graphNodes.length;
    return [
      for (final x in days) (last = x?.graphNodes ?? last).toDouble(),
    ];
  }

  /// Журнал подходов (по возрастанию времени). Не изменять напрямую — только через методы контроллера.
  List<WorkoutSet> get sets => List.unmodifiable(_d.workoutSets);

  DateTime get now => _clock();

  // --- настройки и знакомство ---
  String get userName => _d.userName;
  int get stepsGoal => _d.stepsGoal;
  int get proteinGoal => _d.proteinGoal;
  bool get onboardingDone => _d.onboardingDone;

  /// Нет ни журнала, ни операций, ни целей, ни капитала — приложение «пустое».
  bool get isBlank => _d.workoutSets.isEmpty && _d.transactions.isEmpty && _d.goals.isEmpty && netWorth == 0;

  /// Денежные операции (по возрастанию времени). Менять только через методы контроллера.
  List<MoneyTx> get transactions => List.unmodifiable(_d.transactions);

  // --- Health Connect ---
  bool get healthSupported => _health?.isSupported ?? false;
  bool get healthEnabled => _d.healthEnabled;
  bool get healthSyncing => _syncing;
  String? get healthMessage => _healthMessage;
  DateTime? get lastHealthSync => _d.lastHealthSyncMs == null ? null : DateTime.fromMillisecondsSinceEpoch(_d.lastHealthSyncMs!);

  /// Восстановление мышц по типовой оценке: сколько групп восстановлено, какие ещё нет и сколько им осталось.
  /// Заменяет прежний единый процент «готовности тела» (среднее оценок с точностью до процента).
  RecoveryOverview get recovery => recoveryOverview(_d.muscles, _clock());

  /// Подписи последних 7 дней, заканчивая сегодняшним.
  List<String> get weekLabels {
    final now = _clock();
    return List.generate(7, (i) => dayNames[now.subtract(Duration(days: 6 - i)).weekday - 1]);
  }

  GraphNode? nodeById(String? id) {
    if (id == null) return null;
    for (final n in _d.graphNodes) {
      if (n.id == id) return n;
    }
    return null;
  }

  List<double> metricSeries(String key) {
    switch (key) {
      case 'calories':
        return caloriesWeekHistory;
      case 'chest':
        return progression('chest');
      case 'quads':
        return progression('quads');
      case 'graph':
        return graphEvolutionHistory;
      default:
        return stepsWeekHistory;
    }
  }

  // ---------------- жизненный цикл ----------------

  Future<void> load() async {
    try {
      final data = await _repo.load();
      if (data != null) {
        _d = data;
        if (data.damaged.isNotEmpty) {
          blockWrites('damaged data: ${data.damaged.take(5).join(', ')}', problem: tr.damagedProblem(_damagedLabel(data.damaged)));
        }
      } else {
        _pending.markFull(); // в хранилище ничего нет: стартовые данные пишем целиком
      }
      _loaded = true;
      _loadFailed = _writesBlocked;
    } catch (e, st) {
      _loadFailed = true;
      _storageProblem = e is SchemaTooNewException
          ? tr.storageTooNew
          : tr.storageUnavailable;
      AppLog.e('storage', e is SchemaTooNewException ? 'data written by a newer app version — read-only' : 'loading failed — read-only so that nothing is overwritten', e, st);
    }
    _rollOverDays();
    _generateRecurring();
    _syncDerived();
    _notify();
    if (_loaded) _scheduleSave();
    _autoSyncHealth();
  }

  /// Вызывается только после успешного явного удаления старого хранилища.
  /// С этого момента допустимо создать новую пустую базу и снова сохранять данные.
  Future<void> onStorageReset() async {
    _writesBlocked = false;
    _loadFailed = false;
    _loaded = false;
    _pending = ChangeSet();
    await load();
  }

  /// Вызывать при возврате приложения на передний план: новый день, повторная попытка загрузки.
  Future<void> onResume() async {
    if (!_loaded) {
      await load();
      return;
    }
    _rollOverDays();
    _generateRecurring();
    _syncDerived();
    _notify();
    _scheduleSave();
    _autoSyncHealth();
  }

  /// Принудительно перерисовать подписчиков (например, раз в минуту — «восстановление» мышц зависит от времени).
  /// Периодический вызов UI (раз в минуту): «восстановление» мышц зависит от времени,
  /// а при смене суток нужно сдвинуть историю и создать наступившие повторяющиеся операции.
  void refresh() {
    if (_loaded && _d.lastDay != dayKey(_clock())) {
      _rollOverDays();
      _generateRecurring();
      _syncDerived();
      _scheduleSave();
    }
    _notify();
  }

  Future<void> flush() async {
    _saveTimer?.cancel();
    if (!_loaded || _writesBlocked) return;
    final changes = _pending;
    _pending = ChangeSet();
    try {
      await _repo.save(_d, changes: changes);
    } catch (e, st) {
      // Что именно не записалось — неизвестно, а параллельные записи могли уйти раньше: безопаснее
      // переписать журналы целиком при следующем сохранении.
      _pending.markFull();
      AppLog.e('storage', 'saving failed — the next save rewrites the logs in full', e, st, {'full': changes.full});
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    unawaited(flush());
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    if (_writesBlocked) return;
    _saveTimer = Timer(saveDelay, () => unawaited(flush())); // дебаунс: серия правок = одна запись
  }

  /// Единая точка мутации: изменить → пересчитать производное → уведомить → сохранить.
  void _commit(void Function() fn) {
    _committing = true;
    try {
      fn();
    } finally {
      _committing = false;
    }
    if ((!_loaded || _writesBlocked) && !_reportedUnsaved) {
      _reportedUnsaved = true; // один раз за сеанс: дальше то же самое
      AppLog.w('storage', 'a change was made but will not be saved: storage is read-only', {'loaded': _loaded, 'blocked': _writesBlocked});
    }
    _syncDerived();
    _notify();
    _scheduleSave();
  }

  // ---------------- день / производные данные ----------------

  /// Новый день: сдвигаем недельные истории и обнуляем дневные счётчики.
  void _rollOverDays() {
    final now = _clock();
    final today = DateTime.utc(now.year, now.month, now.day);
    DateTime last;
    try {
      final p = _d.lastDay.split('-').map(int.parse).toList();
      last = DateTime.utc(p[0], p[1], p[2]);
    } catch (_) {
      AppLog.w('data', 'last day key is unreadable — reset to today', {'lastDay': _d.lastDay});
      _d.lastDay = dayKey(now);
      return;
    }
    final diff = today.difference(last).inDays;
    if (diff < 0) AppLog.w('data', 'the device clock is behind the last recorded day — nothing is shifted', {'lastDay': _d.lastDay, 'days': diff});
    if (diff <= 0) return; // тот же день (или часы переведены назад) — ничего не трогаем
    AppLog.i('data', 'new day', {'daysPassed': diff});
    // снимок прошедшего дня уже записан; пропущенные дни остаются без снимков — «нет данных»
    _d.dailySteps = 0;
    _d.activeCalories = 0;
    _d.proteinGrams = 0;
    _d.lastDay = dayKey(now);
  }

  /// Подписи «системных» узлов графа и снимок текущего дня всегда отражают реальные цифры.
  void _syncDerived() {
    _derived.clear();
    currentCurrency = currencyByCode(_d.currency) ?? currencies.first;
    setLanguage(_d.language);
    setCustomFinCategories([for (final x in _d.categories) customFinCategory(x.id, x.name, x.isIncome, x.icon)],
        archived: {for (final x in _d.categories) if (x.archivedAt != null) x.id});
    for (final n in _d.graphNodes) {
      final r = n.ref;
      final title = r == null ? null : refTitle(r);
      if (title != null) n.label = title; // сущность удалена — узел хранит последнее название
    }

    _touchToday();
    _syncGoals();
    _derived.clear(); // посчитанное по ходу синхронизации могло опереться на ещё не обновлённое
  }

  // ---------------- дневные снимки ----------------

  /// Записывает снимок, если он изменился ([before] — подпись до изменения; null — снимка не было).
  void _putSnapshot(DaySnapshot x, String? before) {
    if (before == x.signature) return;
    if (before == null && _d.snapshots.length >= kMaxSnapshots) {
      AppLog.w('data', 'day snapshot limit reached — the new day is not recorded', {'limit': kMaxSnapshots});
      return;
    }
    _d.snapshots[x.day] = x;
    _pending.upsertSnapshot(x);
  }

  /// Снимок текущего дня = текущие значения. Нулевые шаги, калории и белок считаются «не введено»,
  /// пока за день не было ненулевого значения (после него ноль — это исправление пользователя).
  void _touchToday({String? activitySource}) {
    final key = dayKey(_clock());
    final existing = _d.snapshots[key];
    final x = existing ?? DaySnapshot(day: key);
    final before = existing?.signature;
    int? keep(int v, int? old) => v > 0 || old != null ? v : null;
    x
      ..steps = keep(_d.dailySteps, x.steps)
      ..activeCalories = keep(_d.activeCalories, x.activeCalories)
      ..protein = keep(_d.proteinGrams, x.protein)
      ..netWorth = netWorth
      ..graphNodes = _d.graphNodes.length;
    if (activitySource != null && (x.steps != null || x.activeCalories != null)) x.activitySource = activitySource;
    _putSnapshot(x, before);
  }

  /// Данные источника за прошедший день (Health Connect): дополняют снимок того дня.
  void _recordPastActivity(DateTime day, {int? steps, int? calories, int? sleep}) {
    if (steps == null && calories == null && sleep == null) return;
    final key = dayKey(day);
    final existing = _d.snapshots[key];
    final x = existing ?? DaySnapshot(day: key);
    final before = existing?.signature;
    if (steps != null) x.steps = steps;
    if (calories != null) x.activeCalories = calories;
    if (sleep != null) x.sleepMinutes = sleep;
    if (steps != null || calories != null) x.activitySource = 'health';
    _putSnapshot(x, before);
  }

  /// Чекпоинты, привязанные к метрикам, выполняются по лучшему значению в журналах (см. [GoalOps.metricValue]):
  /// колебания капитала или дохода не «отменяют» достигнутое. Когда цель выполнена, в журнал событий пишется веха;
  /// если цель снова не выполнена (изменились чекпоинты или исправлены данные), веха отменяется — пометкой, не удалением.
  /// Закрытые цели не пересчитываются.
  void _syncGoals() {
    for (final g in _d.goals) {
      if (g.isClosed) continue;
      for (final cp in g.checkpoints) {
        final link = cp.link;
        if (link == null) continue;
        final v = metricValue(link);
        final done = v != null && v >= link.target;
        if (done == cp.isCompleted) continue;
        cp.isCompleted = done;
        cp.at = done ? _clock() : null;
        AppLog.i('data', done ? 'checkpoint reached by data' : 'checkpoint no longer reached', {'goal': g.id, 'checkpoint': g.checkpoints.indexOf(cp), 'metric': link.kind});
      }
      if (g.isComplete && !g.celebrated) {
        g.celebrated = true;
        AppLog.i('data', 'goal achieved', {'goal': g.id});
        _addAutoMilestone(g);
        _logGoal(g, tr.logGoalAchieved);
      } else if (!g.isComplete && g.celebrated) {
        g.celebrated = false;
        AppLog.w('data', 'goal no longer achieved: milestone voided', {'goal': g.id});
        _voidAutoMilestone(g);
        _logGoal(g, tr.logGoalUndone);
      }
    }
  }

  /// Веха «Достигнута цель» — событие журнала (источник — приложение), связанное с целью. Без _commit:
  /// вызывается из [_syncDerived], которое уже внутри изменения.
  void _addAutoMilestone(GlobalGoal g) {
    if (_d.events.length >= _maxEvents) return AppLog.w('data', 'event log is full — goal milestone not recorded', {'goal': g.id});
    final now = _clock();
    final dims = goalFact(g.id, currentEvents(_d.events), _d.processes).dimensions;
    final title = tr.milestoneGoalAchieved(g.title);
    final e = LifeEvent(
      id: 'ev_${now.microsecondsSinceEpoch}_${_random.nextInt(1 << 20)}',
      at: now,
      recordedAt: now,
      dimensions: dims.isNotEmpty ? dims : [LifeDimension.fromCategory(g.category)],
      kind: LifeEventKind.milestone,
      title: title.length > LifeEvent.maxTitle ? '${title.substring(0, LifeEvent.maxTitle - 1)}…' : title,
      goalIds: [g.id],
      source: EventSource.auto,
    );
    if (!e.isValid) return AppLog.w('data', 'goal milestone invalid — not recorded', {'goal': g.id});
    _d.events
      ..add(e)
      ..sort(compareEvents);
    _pending.upsertEvent(e);
  }

  void _voidAutoMilestone(GlobalGoal g) {
    for (final e in currentEvents(_d.events)) {
      if (e.kind != LifeEventKind.milestone || e.source != EventSource.auto || e.isVoided || !e.goalIds.contains(g.id)) continue;
      final i = _d.events.indexWhere((x) => x.id == e.id);
      final voided = e.copyWith(voidedAt: _clock());
      _d.events[i] = voided;
      _pending.upsertEvent(voided);
    }
  }

  // ---------------- граф ----------------


  bool addNode(String title, String category) {
    final t = title.trim();
    if (t.isEmpty) return _reject('addNode', 't.isEmpty');
    _commit(() {
      _d.graphNodes.add(GraphNode(
        id: 'node_${_clock().microsecondsSinceEpoch}_${_random.nextInt(1 << 20)}',
        label: t,
        category: category,
        // небольшой разброс, чтобы новые узлы не слипались в одну точку
        position: Offset(0.5 + (_random.nextDouble() - 0.5) * 0.3, 0.5 + (_random.nextDouble() - 0.5) * 0.3),
        color: nodeColorFor(category),
      ));
    });
    return true;
  }

  bool addEdge(String a, String b, {String kind = EdgeKind.related, int weight = 1}) {
    if (a == b) return _reject('addEdge', 'a == b');
    if (nodeById(a) == null) return _reject('addEdge', 'nodeById(a) == null');
    if (nodeById(b) == null) return _reject('addEdge', 'nodeById(b) == null');
    if (!EdgeKind.isValid(kind)) return _reject('addEdge', '!EdgeKind.isValid(kind)');
    final exists = _d.graphEdges.any((e) => (e.fromId == a && e.toId == b) || (e.fromId == b && e.toId == a));
    if (exists) return _reject('addEdge', 'exists');
    _commit(() => _d.graphEdges.add(GraphEdge(a, b, kind: kind, weight: clampI(weight, 1, 3))));
    return true;
  }

  /// Меняет тип и/или силу связи. Направление (from→to) не меняется.
  bool updateEdge(String key, {String? kind, int? weight}) {
    final i = _d.graphEdges.indexWhere((e) => e.key == key);
    if (i < 0) return _reject('updateEdge', 'i < 0');
    if ((kind != null && !EdgeKind.isValid(kind))) return _reject('updateEdge', '(kind != null && !EdgeKind.isValid(kind))');
    _commit(() => _d.graphEdges[i] = _d.graphEdges[i].copyWith(kind: kind, weight: weight == null ? null : clampI(weight, 1, 3)));
    return true;
  }

  bool removeEdge(String key) {
    if (!_d.graphEdges.any((e) => e.key == key)) return _reject('removeEdge', '!_d.graphEdges.any((e) => e.key == key)');
    _commit(() => _d.graphEdges.removeWhere((e) => e.key == key));
    return true;
  }

  /// Переименовать узел / сменить сферу (цвет следует за сферой). Подпись связанного узла берётся из сущности.
  bool updateNode(String id, {String? label, String? category}) {
    final n = nodeById(id);
    if (n == null) return _reject('updateNode', 'n == null');
    final newLabel = label?.trim();
    if (newLabel != null && newLabel.isEmpty) return _reject('updateNode', 'newLabel != null && newLabel.isEmpty');
    _commit(() {
      // подпись связанного узла берётся из процесса или цели
      if (newLabel != null && !_refExists(n.ref)) n.label = newLabel;
      if (category != null && category != n.category) {
        n.category = category;
        n.color = nodeColorFor(category);
      }
    });
    return true;
  }

  // ---------------- граф: связь с процессами и целями ----------------

  bool _refExists(NodeRef? r) => r != null && refTitle(r) != null;

  /// Название процесса или цели по ссылке; null — сущность удалена (узел хранит последнее название).
  String? refTitle(NodeRef r) => switch (r.type) {
        NodeRef.process => processById(r.id)?.title,
        _ => _goal(r.id)?.title,
      };

  /// Узел, уже связанный с этой сущностью (одна сущность — один узел).
  GraphNode? nodeForRef(NodeRef r) {
    for (final n in _d.graphNodes) {
      if (n.ref == r) return n;
    }
    return null;
  }

  /// Сфера графа по измерению: тело → «gym», материальное → «wealth», разум → «mind».
  String _categoryFor(NodeRef r) {
    final dims = r.type == NodeRef.process ? (processById(r.id)?.dimensions ?? const []) : goalFactOf(r.id).dimensions;
    if (dims.isEmpty) return 'mind';
    return switch (dims.first) { LifeDimension.body => 'gym', LifeDimension.material => 'wealth', _ => 'mind' };
  }

  /// Связывает узел с процессом или целью ([ref] = null снимает связь).
  bool linkNode(String nodeId, NodeRef? ref) {
    final n = nodeById(nodeId);
    if (n == null) return _reject('linkNode', 'n == null');
    if (ref != null) {
      final title = refTitle(ref);
      final taken = nodeForRef(ref);
      if (title == null) return _reject('linkNode', 'title == null');
      if ((taken != null && taken.id != nodeId)) return _reject('linkNode', '(taken != null && taken.id != nodeId)');
    }
    _commit(() => n.ref = ref); // подпись подставит _syncDerived
    return true;
  }

  /// Новый узел для процесса или цели. Возвращает id узла (существующего, если уже есть) или null.
  String? addNodeFor(NodeRef ref) {
    final existing = nodeForRef(ref);
    if (existing != null) return existing.id;
    final title = refTitle(ref);
    if (title == null) return _rejectNull('addNodeFor', 'title == null');
    if (!addNode(title, _categoryFor(ref))) return _rejectNull('addNodeFor', '!addNode(title, _categoryFor(ref))');
    final n = _d.graphNodes.last;
    _commit(() => n.ref = ref);
    return n.id;
  }

  /// Собирает граф из того, что уже есть в жизни: узел на каждый процесс (кроме прекращённых) и цель,
  /// связь «процесс → цель», если процесс указан для цели. Уже нарисованное не трогает, дубликатов не создаёт.
  ({int nodes, int edges}) graphFromEntities() {
    final before = _d.graphNodes.length;
    for (final p in _d.processes) {
      if (p.status != ProcessStatus.stopped) addNodeFor(NodeRef(NodeRef.process, p.id));
    }
    for (final g in _d.goals) {
      addNodeFor(NodeRef(NodeRef.goal, g.id));
    }
    var edges = 0;
    for (final p in _d.processes) {
      final from = nodeForRef(NodeRef(NodeRef.process, p.id));
      if (from == null) continue;
      for (final gid in p.goalIds) {
        final to = nodeForRef(NodeRef(NodeRef.goal, gid));
        if (to != null && addEdge(from.id, to.id, kind: EdgeKind.supports)) edges++;
      }
    }
    return (nodes: _d.graphNodes.length - before, edges: edges);
  }

  /// Чем подтверждается связь в журналах — для связей между процессами и целями. null — узлы не связаны
  /// с сущностями (связь нарисована человеком, данных о ней нет).
  String? edgeEvidence(GraphEdge e) {
    final a = nodeById(e.fromId)?.ref, b = nodeById(e.toId)?.ref;
    if (a == null || b == null) return null;
    bool touches(LifeEvent ev, NodeRef r) => r.type == NodeRef.process ? ev.processIds.contains(r.id) : ev.goalIds.contains(r.id);
    final both = events.where((ev) => ev.kind != LifeEventKind.review && touches(ev, a) && touches(ev, b)).length;
    final parts = <String>[];
    final p = a.type == NodeRef.process ? a : (b.type == NodeRef.process ? b : null);
    final g = a.type == NodeRef.goal ? a : (b.type == NodeRef.goal ? b : null);
    if (p != null && g != null && (processById(p.id)?.goalIds.contains(g.id) ?? false)) parts.add(tr.linkProcessServesGoal);
    parts.add(both == 0 ? tr.linkNoSharedEvents : tr.linkSharedEvents(both));
    return parts.join(' · ');
  }

  void deleteNode(String id) => _commit(() {
        _d.graphNodes.removeWhere((n) => n.id == id);
        _d.graphEdges.removeWhere((e) => e.fromId == id || e.toId == id);
      });

  /// Перетаскивание: без записи на диск на каждый кадр — вызывайте [endMove] по окончании жеста.
  void moveNode(String id, Offset fractionalPos) {
    final n = nodeById(id);
    if (n == null) return _rejectVoid('moveNode', 'n == null');
    n.position = Offset(clampD(fractionalPos.dx, 0.05, 0.95), clampD(fractionalPos.dy, 0.05, 0.95));
    _notify();
  }

  void endMove() => _scheduleSave();

  void autoLayoutRadial() {
    if (_d.graphNodes.isEmpty) return;
    _commit(() {
      final n = _d.graphNodes.length;
      for (int i = 0; i < n; i++) {
        final angle = (2 * pi * i) / n - pi / 2;
        _d.graphNodes[i].position = Offset(0.5 + cos(angle) * 0.36, 0.5 + sin(angle) * 0.36);
      }
    });
  }

  // ---------------- здоровье: Health Connect ----------------

  /// Запрашивает разрешения и включает автосинхронизацию.
  Future<HealthSyncStatus> connectHealth() async {
    final h = _health;
    if (h == null || !h.isSupported) {
      AppLog.w('health', 'connect refused: Health Connect is not supported here');
      return HealthSyncStatus.unsupported;
    }
    if (_syncing) return HealthSyncStatus.busy;
    try {
      AppLog.i('health', 'connect: requesting permissions');
      final granted = await h.requestPermission();
      if (!granted) {
        AppLog.w('health', 'connect: permission denied by the user');
        _healthMessage = tr.healthDenied;
        _notify();
        return HealthSyncStatus.permissionDenied;
      }
    } catch (e, st) {
      AppLog.e('health', 'permission request failed (is Health Connect installed?)', e, st);
      _healthMessage = tr.healthRequestFailed;
      _notify();
      return HealthSyncStatus.failed;
    }
    _commit(() => _d.healthEnabled = true); // сохраняется сразу: даже если первая синхронизация не удастся
    return syncHealth();
  }

  /// Выключает автосинхронизацию (разрешение в системе остаётся; отозвать — в настройках Health Connect).
  void disconnectHealth() {
    AppLog.i('health', 'sync turned off by the user');
    _healthMessage = null;
    _commit(() => _d.healthEnabled = false);
  }

  /// Читает последние 7 дней из источника и обновляет шаги/калории (сегодня и историю).
  /// Белок источником не читается — он остаётся ручным вводом.
  Future<HealthSyncStatus> syncHealth() async {
    final h = _health;
    if (h == null || !h.isSupported) return HealthSyncStatus.unsupported;
    if (_syncing) return HealthSyncStatus.busy;
    _syncing = true;
    _healthMessage = null;
    _notify();
    final sw = Stopwatch()..start();
    try {
      if (!await h.hasPermission()) {
        AppLog.w('health', 'sync stopped: access was revoked — automatic sync turned off');
        _d.healthEnabled = false;
        _healthMessage = tr.healthNoAccess;
        _commit(() {});
        return HealthSyncStatus.permissionDenied;
      }
      final now = _clock();
      final today = dateOnly(now);
      final days = await h.readDays(DateTime(today.year, today.month, today.day - 6), today);

      _commit(() {
        _rollOverDays();
        for (final d in days) {
          final idx = 6 - (dayIndex(today) - dayIndex(d.day));
          if (idx < 0 || idx > 6) continue;
          if (idx < 6) {
            _recordPastActivity(d.day, steps: d.steps, calories: d.activeCalories, sleep: d.sleepMinutes);
          } else {
            if (d.steps != null) _d.dailySteps = d.steps!;
            if (d.activeCalories != null) _d.activeCalories = d.activeCalories!;
            final p = d.protein;
            if (p != null && p > 0) _d.proteinGrams = p;
            _touchToday(activitySource: 'health');
            if (d.sleepMinutes != null) _recordPastActivity(d.day, sleep: d.sleepMinutes);
          }
          if (d.weightKg != null) _recordHealthWeight(d.day, d.weightKg!);
        }
        _d.lastHealthSyncMs = now.millisecondsSinceEpoch;
      });
      AppLog.i('health', 'sync done', {
        'days': days.length,
        'daysWithSteps': days.where((d) => d.steps != null).length,
        'daysWithKcal': days.where((d) => d.activeCalories != null).length,
        'daysWithSleep': days.where((d) => d.sleepMinutes != null).length,
        'weights': days.where((d) => d.weightKg != null).length,
        'ms': sw.elapsedMilliseconds,
      });
      return HealthSyncStatus.ok;
    } catch (e, st) {
      AppLog.e('health', 'sync failed', e, st);
      _healthMessage = tr.healthReadFailed;
      return HealthSyncStatus.failed;
    } finally {
      _syncing = false;
      _notify();
    }
  }

  /// Тихая синхронизация при запуске и возврате в приложение (не чаще раза в 2 минуты).
  void _autoSyncHealth() {
    if (!_d.healthEnabled || !healthSupported) return;
    final last = _d.lastHealthSyncMs;
    if (last != null && _clock().millisecondsSinceEpoch - last < 120000) return;
    unawaited(syncHealth());
  }

  // ---------------- настройки и знакомство ----------------

  static String _cleanName(String s) {
    final t = s.trim().replaceAll(RegExp(r'\s+'), ' ');
    return t.length > 40 ? t.substring(0, 40).trim() : t;
  }

  /// Код основной валюты (RUB, USD…).
  String get currency => _d.currency;

  /// Язык интерфейса: выбранный человеком или язык по умолчанию (английский).
  String get language => currentLanguage;

  /// Выбрать язык интерфейса. Уже записанные тексты (журналы целей, правок) остаются на языке записи.
  bool setAppLanguage(String code) {
    if (!kLanguages.contains(code)) return _reject('setAppLanguage', '!kLanguages.contains(code)');
    AppLog.i('data', 'language changed', {'from': language, 'to': code});
    _commit(() => _d.language = code);
    return true;
  }

  /// Меняет обозначение валюты. Суммы НЕ пересчитываются: курс неизвестен, а выдумывать его нельзя.
  bool setCurrency(String code) {
    if (currencyByCode(code) == null) return _reject('setCurrency', 'currencyByCode(code) == null');
    AppLog.i('data', 'currency changed (amounts not converted)', {'from': _d.currency, 'to': code});
    _commit(() => _d.currency = code);
    return true;
  }

  /// Меняет настройки. false — значение недопустимо (ничего не изменено).
  bool updateSettings({String? userName, int? stepsGoal, int? proteinGoal}) {
    if (stepsGoal != null && (stepsGoal < 1 || stepsGoal > 100000)) return _reject('updateSettings', 'stepsGoal != null && (stepsGoal < 1 || stepsGoal > 100000)');
    if (proteinGoal != null && (proteinGoal < 1 || proteinGoal > 1000)) return _reject('updateSettings', 'proteinGoal != null && (proteinGoal < 1 || proteinGoal > 1000)');
    _commit(() {
      if (userName != null) _d.userName = _cleanName(userName);
      if (stepsGoal != null) _d.stepsGoal = stepsGoal;
      if (proteinGoal != null) _d.proteinGoal = proteinGoal;
    });
    return true;
  }

  /// Завершает знакомство. Необязательные значения применяются, только если заданы и допустимы.
  /// [demo] заменяет данные примерами (только для «пустого» приложения — иначе пользовательские данные не трогаются).
  void completeOnboarding({
    String userName = '',
    int? stepsGoal,
    int? proteinGoal,
    int? netWorth,
    int? income,
    int? expense,
    bool demo = false,
  }) {
    final ignored = [
      if (stepsGoal != null && (stepsGoal < 1 || stepsGoal > 100000)) 'stepsGoal',
      if (proteinGoal != null && (proteinGoal < 1 || proteinGoal > 1000)) 'proteinGoal',
      if (income != null && income < 0) 'income',
      if (expense != null && expense < 0) 'expense',
    ];
    if (ignored.isNotEmpty) AppLog.w('data', 'onboarding values out of range — ignored', {'fields': ignored});
    if (demo && !isBlank) AppLog.w('data', 'demo data not applied: the app already has data');
    AppLog.i('data', 'onboarding completed', {'demo': demo && isBlank});
    _commit(() {
      if (demo && isBlank) _replaceKeepingSettings(AppData.defaults(now: _clock()));
      _d.userName = _cleanName(userName);
      if (stepsGoal != null && stepsGoal >= 1 && stepsGoal <= 100000) _d.stepsGoal = stepsGoal;
      if (proteinGoal != null && proteinGoal >= 1 && proteinGoal <= 1000) _d.proteinGoal = proteinGoal;
      if (netWorth != null) _d.netWorth = netWorth;
      if (income != null && income >= 0) _d.monthlyIncome = income;
      if (expense != null && expense >= 0) _d.monthlyExpense = expense;
      _d.onboardingDone = true;
    });
  }

  /// Показать знакомство снова (данные не затрагиваются).
  void restartOnboarding() {
    AppLog.i('data', 'onboarding restarted');
    _commit(() => _d.onboardingDone = false);
  }

  /// Сбросить все данные: пустое состояние или примеры. Имя, цели дня и подключение Health Connect сохраняются.
  void resetAllData({bool demo = false}) {
    AppLog.w('data', 'all data reset by the user', {'demo': demo, 'events': _d.events.length, 'transactions': _d.transactions.length, 'goals': _d.goals.length});
    _commit(() => _replaceKeepingSettings(demo ? AppData.defaults(now: _clock()) : AppData.blank(now: _clock())));
  }

  void _replaceKeepingSettings(AppData fresh) {
    _pending.markFull();
    fresh
      ..userName = _d.userName
      ..stepsGoal = _d.stepsGoal
      ..proteinGoal = _d.proteinGoal
      ..healthEnabled = _d.healthEnabled
      ..currency = _d.currency
      ..language = _d.language
      ..heightCm = _d.heightCm
      ..bodyGoal = _d.bodyGoal
      ..lastHealthSyncMs = _d.lastHealthSyncMs
      ..onboardingDone = true;
    _d = fresh;
  }

  // ---------------- резервная копия ----------------

  /// Открытый экспорт: CSV-таблица по [kind] (events, transactions, days, weights, sets) или null — нет такого набора.
  String? exportCsv(String kind) => switch (kind) {
        'events' => eventsCsv(_d.events,
            goalTitles: {for (final g in _d.goals) g.id: g.title}, processTitles: {for (final p in _d.processes) p.id: p.title}),
        'transactions' => transactionsCsv(_d.transactions),
        'days' => snapshotsCsv(_d.snapshots.values),
        'weights' => weightsCsv(_d.weights),
        'sets' => setsCsv(_d.workoutSets, _d.muscles),
        'checkins' => checkInsCsv(_d.checkIns),
        _ => null,
      };

  /// Хроника в Markdown — читается без приложения.
  String exportChronicleMarkdown() => chronicleMarkdown(
        userName: _d.userName,
        now: _clock(),
        entries: chronicle,
        snapshots: _d.snapshots,
        currentEvents: events,
        processes: _d.processes,
        checkIns: checkInsByDay,
      );

  String exportBackup() => const JsonEncoder.withIndent('  ').convert(_d.toJson());

  /// Заменяет ВСЕ данные. false — текст не является корректной копией (данные не тронуты).
  bool importBackup(String raw) {
    try {
      final j = jsonDecode(raw);
      if (j is! Map<String, dynamic>) {
        AppLog.w('import', 'backup rejected: not a JSON object', {'chars': raw.length});
        return false;
      }
      final v = j['schemaVersion'];
      if (v is! int || v < kMinSchemaVersion || v > kSchemaVersion) {
        // старее — копии тестовых сборок LIFE OS
        AppLog.w('import', 'backup rejected: unsupported schema', {'schema': v, 'supported': '$kMinSchemaVersion..$kSchemaVersion'});
        return false;
      }
      _d = AppData.fromJson(j, now: _clock(), strict: true);
      _pending.markFull();
      _loaded = true; // пользователь явно задал данные — можно писать
      AppLog.i('import', 'backup restored: all data replaced', {
        'schema': v,
        'events': _d.events.length,
        'transactions': _d.transactions.length,
        'sets': _d.workoutSets.length,
        'goals': _d.goals.length,
      });
    } catch (e, st) {
      AppLog.e('import', 'backup rejected: invalid data (nothing changed)', e, st);
      return false;
    }
    _rollOverDays();
    _generateRecurring();
    _commit(() {});
    return true;
  }
}

/// Итог записи подхода.
class LogResult {
  final bool ok;
  final bool isRecord; // новый личный рекорд расчётного 1RM
  final double oneRm;
  const LogResult({required this.ok, required this.isRecord, required this.oneRm});
  static const rejected = LogResult(ok: false, isRecord: false, oneRm: 0);
}

enum HealthSyncStatus { ok, unsupported, permissionDenied, failed, busy }
