import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import '../core/app_log.dart';
import '../core/currency.dart';
import '../core/palette.dart';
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
part 'ops/graph_ops.dart';
part 'ops/health_ops.dart';
part 'ops/settings_ops.dart';
part 'ops/backup_ops.dart';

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
    this.saveRetryDelays = const [Duration(seconds: 2), Duration(seconds: 10), Duration(minutes: 1)],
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
  int _idSeq = 0;
  final HealthDataSource? _health;
  final InitialData _initialData;
  final int _maxSets;
  final int _maxTx;
  final int _maxEvents;

  /// Изменения журналов с последнего успешного сохранения (репозиторий применяет их точечно).
  ChangeSet _pending = ChangeSet();
  final Duration saveDelay;

  /// Паузы перед повтором неудавшегося сохранения; после последней — повтор с ней же, пока запись не пройдёт.
  final List<Duration> saveRetryDelays;

  late AppData _d = _initialData(_clock());
  bool _loaded = false;
  bool _disposed = false;
  bool _loadFailed = false;
  bool _writesBlocked = false;
  bool _restoreBlocked = false;
  bool _syncing = false;
  bool _reportedUnsaved = false;
  String? _healthMessage;
  Timer? _saveTimer;
  Timer? _retryTimer;
  int _saveFailures = 0; // неудачных сохранений подряд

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

  /// Часть записей повреждена и не прочитана: на экранах и в выгрузке их нет.
  bool get dataDamaged => _d.damaged.isNotEmpty;

  /// Последнее сохранение не удалось: изменения пока только в памяти (повтор идёт сам).
  bool get saveFailing => _saveFailures > 0;

  /// Почему изменения не сохраняются — для баннера: причина и что делать. null — всё в порядке.
  String? get storageProblem =>
      _loadFailed ? (_storageProblem ?? tr.storageUnavailableShort) : (saveFailing ? tr.saveFailing : null);
  String? _storageProblem;

  /// Восстановить копию сейчас нельзя: состояние файла базы неизвестно (сбой смены шифрования) или её записала более
  /// новая версия. Сначала — перезапуск, обновление или явный сброс хранилища; причина — в [storageProblem].
  bool get restoreBlocked => _restoreBlocked;

  /// Запрещает сохранение, если предварительная проверка целостности/миграции не завершилась или данные прочитаны не полностью.
  /// Снимается новым запуском, сбросом хранилища, а при [restorable] — и восстановлением из копии (она заменяет всё).
  /// [problem] — объяснение для человека (баннер); [reason] — для журнала диагностики.
  void blockWrites(String reason, {String? problem, bool restorable = false}) {
    final keepProblem = _restoreBlocked && restorable; // уже есть причина серьёзнее: совет «восстановите копию» был бы неверным
    _writesBlocked = true;
    _restoreBlocked = _restoreBlocked || !restorable;
    _loadFailed = true;
    if (!keepProblem) _storageProblem = problem ?? tr.storageCheckFailed;
    AppLog.e('storage', 'writes blocked: changes will not be saved', null, null, {'reason': reason});
    _notify();
  }

  // ---------------- отказы операций ----------------
  // Отказ — отклонение от сценария: человек нажал «Сохранить», а запись не сделана. В журнал — операция
  // и не выполненное условие (код проверки, без личных данных), вызывающему — «нет».

  /// Новый id: время создания (мкс), порядковый номер в этом запуске и случайный хвост. Журналы упорядочены
  /// по времени, а при равном — по id ([compareTimeThenId]); номер делает этот порядок порядком создания
  /// (и одинаковым до и после перезапуска), хвост — уникальность между запусками.
  String _newId(String prefix) =>
      '$prefix${prefix.endsWith('_') ? '' : '_'}${_clock().microsecondsSinceEpoch}_${(_idSeq++).toString().padLeft(9, '0')}_${_random.nextInt(1 << 20)}';

  void _logReject(String op, String reason) => AppLog.w('data', '$op rejected', {'check': reason});

  bool _reject(String op, String reason) {
    _logReject(op, reason);
    return false;
  }

  // ignore: prefer_void_to_null — Null подходит к любому T?: `return _rejectNull(...)` в методах, возвращающих T?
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
  /// null — человек его не называл и счетов не завёл: это «не указан», а не ноль, и операции его не создают.
  int? get netWorth => _d.accounts.isEmpty ? _d.netWorth : _d.accounts.fold<int>(0, (a, x) => a + x.latest.amount);

  /// Капитал, указанный вручную. При счетах он скрыт и не меняется операциями — после удаления последнего счёта
  /// капитал снова равен ему (интерфейс предупреждает об этом заранее). null — не указан.
  int? get manualNetWorth => _d.netWorth;

  /// Капитал — число, названное человеком (счетов нет): только его меняют операции. При счетах капитал — сумма их
  /// остатков, а ручное число скрыто; неназванный капитал операции не создают. В обоих случаях новая операция так и
  /// помечается (`affectsNetWorth` = false) — иначе названное позже число оказалось бы сдвинуто на прежние траты.
  bool get netWorthManual => _d.accounts.isEmpty && _d.netWorth != null;

  /// Менялся ли названный капитал операциями — подпись «с учётом операций».
  bool get netWorthMovedByTransactions => netWorthManual && _d.transactions.any((t) => t.affectsNetWorth);

  /// true — капитал считается по счетам (у каждой цифры есть дата снимка).
  bool get netWorthFromAccounts => _d.accounts.isNotEmpty;

  /// Доход и расходы в месяц, указанные вручную, — это ПЛАН (ориентир), а не факт. Факт — журнал операций.
  int get monthlyIncome => _d.monthlyIncome;
  int get monthlyExpense => _d.monthlyExpense;

  // Сегодня; null — не введено и не получено: «0 шагов» был бы выдумкой.
  int? get dailySteps => _d.dailySteps > 0 ? _d.dailySteps : _d.snapshots[_d.lastDay]?.steps;
  int? get activeCalories => _d.activeCalories > 0 ? _d.activeCalories : _d.snapshots[_d.lastDay]?.activeCalories;
  int? get proteinGrams => _d.proteinGrams > 0 ? _d.proteinGrams : _d.snapshots[_d.lastDay]?.protein;
  Map<String, MuscleGroup> get muscles => UnmodifiableMapView(_d.muscles);
  List<GlobalGoal> get goals => UnmodifiableListView(_d.goals);
  List<SalaryStep> get salaryHistory => UnmodifiableListView(_d.salaryHistory);
  List<GraphNode> get graphNodes => UnmodifiableListView(_d.graphNodes);
  List<GraphEdge> get graphEdges => UnmodifiableListView(_d.graphEdges);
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

  /// Шаги за 7 дней; null — нет данных за день.
  List<double?> get stepsWeekHistory => [for (final x in lastDaysSnapshots(7)) x?.steps?.toDouble()];

  /// Журнал подходов (по возрастанию времени). Не изменять напрямую — только через методы контроллера.
  List<WorkoutSet> get sets => List.unmodifiable(_d.workoutSets);

  DateTime get now => _clock();

  // --- настройки и знакомство ---
  String get userName => _d.userName;
  int? get stepsGoal => _d.stepsGoal; // null — человек цель не ставил
  int? get proteinGoal => _d.proteinGoal;
  bool get onboardingDone => _d.onboardingDone;

  /// Человек ещё ничего не записал — только тогда можно предложить примеры: они заменяют все записи.
  /// Новую коллекцию данных добавить сюда (сверяет `test/settings_test.dart`).
  bool get isBlank =>
      <Iterable<Object?>>[
        _d.events, _d.processes, _d.tasks, _d.goals, _d.experiments, _d.checkIns, _d.workoutSets, _d.weights, //
        _d.transactions, _d.recurring, _d.budgets.keys, _d.accounts, _d.bills, _d.categories, _d.importRules, _d.imports,
        _d.salaryHistory, _d.graphNodes, _d.graphEdges,
      ].every((x) => x.isEmpty) &&
      _d.netWorth == null &&
      _d.monthlyIncome == 0 &&
      _d.monthlyExpense == 0 &&
      _d.snapshots.values.every((s) => s.steps == null && s.activeCalories == null && s.protein == null && s.sleepMinutes == null);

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
    return List.generate(7, (i) => dayNames[daysBefore(now, 6 - i).weekday - 1]);
  }

  GraphNode? nodeById(String? id) {
    if (id == null) return null;
    for (final n in _d.graphNodes) {
      if (n.id == id) return n;
    }
    return null;
  }

  // ---------------- жизненный цикл ----------------

  Future<void> load() async {
    try {
      final data = await _repo.load();
      if (data != null) {
        _d = data;
        _syncRegistries();
        if (data.damaged.isNotEmpty) {
          blockWrites('damaged data: ${data.damaged.take(5).join(', ')}', problem: tr.damagedProblem(_damagedLabel(data.damaged)), restorable: true);
        }
      } else {
        _pending.markFull(); // в хранилище ничего нет: стартовые данные пишем целиком
      }
      _loaded = true;
      _loadFailed = _writesBlocked;
    } catch (e, st) {
      _loadFailed = true;
      _restoreBlocked = _restoreBlocked || e is SchemaTooNewException;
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
    _restoreBlocked = false;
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
      // переписать журналы целиком при следующем сохранении. Повтор — сам, с паузой; человек видит предупреждение.
      _pending.markFull();
      _saveFailures++;
      final delay = saveRetryDelays[min(_saveFailures, saveRetryDelays.length) - 1];
      AppLog.e('storage', 'saving failed — retrying with a full rewrite', e, st, {'full': changes.full, 'attempt': _saveFailures, 'retryIn': delay});
      _retryTimer?.cancel();
      if (!_disposed) _retryTimer = Timer(delay, () => unawaited(flush()));
      _notify();
      return;
    }
    if (_loadFailed) {
      _loadFailed = false; // после сбоя чтения данные заменены копией и записаны — хранилище снова в порядке
      AppLog.i('storage', 'storage works again: restored data saved');
      _notify();
    }
    // [_pending.full] при сбоях — другая запись, начатая раньше или позже этой, не удалась и ещё не переписана: успех этой
    // её изменений не содержит, поэтому предупреждение и повтор остаются
    if (_saveFailures > 0 && !_pending.full) {
      AppLog.i('storage', 'saving recovered', {'failedAttempts': _saveFailures});
      _saveFailures = 0;
      _retryTimer?.cancel();
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    _retryTimer?.cancel();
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
    // полночь прошла, а экран ещё не обновлялся ([refresh] — раз в минуту): сначала новый день, иначе вчерашние шаги
    // попали бы в него. Повторяющиеся операции — после [fn]: он мог запомнить место записи в журнале
    final newDay = _d.lastDay != dayKey(_clock());
    _committing = true;
    try {
      if (newDay) _rollOverDays();
      fn();
      if (newDay) _generateRecurring();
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

  /// Смена дня: дневные счётчики — всегда значения снимка наступившего дня. Обычно его ещё нет, и счёт идёт с нуля;
  /// если часы вернулись назад (перелёт на запад через полночь, сбой часов), день продолжается со своих записанных чисел,
  /// а не затирается числами «завтрашнего». Снимок ушедшего дня уже записан; пропущенные дни остаются без снимков.
  void _rollOverDays() {
    final today = dayKey(_clock());
    if (_d.lastDay == today) return;
    if (today.compareTo(_d.lastDay) < 0) {
      AppLog.w('data', 'the device clock is behind the last recorded day — continuing the earlier day', {'lastDay': _d.lastDay, 'today': today});
    } else {
      AppLog.i('data', 'new day', {'lastDay': _d.lastDay, 'today': today});
    }
    final x = _d.snapshots[today];
    _d.dailySteps = x?.steps ?? 0;
    _d.activeCalories = x?.activeCalories ?? 0;
    _d.proteinGrams = x?.protein ?? 0;
    _d.lastDay = today;
  }

  /// Общие справочники (валюта, язык, свои категории) — по данным. Сразу после замены [_d]: на них опираются и создание
  /// повторяющихся операций, и тексты предупреждений о загрузке.
  void _syncRegistries() {
    currentCurrency = currencyByCode(_d.currency) ?? currencies.first;
    setLanguage(_d.language);
    setCustomFinCategories([for (final x in _d.categories) customFinCategory(x.id, x.name, x.isIncome, x.icon)],
        archived: {for (final x in _d.categories) if (x.archivedAt != null) x.id});
  }

  /// Подписи «системных» узлов графа и снимок текущего дня всегда отражают реальные цифры.
  void _syncDerived() {
    _derived.clear();
    _syncRegistries();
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

  /// Снимок текущего дня = текущие значения. Нулевые шаги, калории и белок считаются «не введено», пока за день не было
  /// значения (после него ноль — исправление) и человек не ввёл ноль сам ([typed] — поля, которые он сейчас заполнил).
  /// [clear] — поля, которые он очистил: снова «не указано».
  void _touchToday({String? activitySource, Set<String> typed = const {}, Set<String> clear = const {}}) {
    final key = _d.lastDay; // день, которому принадлежат счётчики, а не показания часов
    final existing = _d.snapshots[key];
    final x = existing ?? DaySnapshot(day: key);
    final before = existing?.signature;
    int? keep(int v, int? old, String field) => !clear.contains(field) && (v > 0 || old != null || typed.contains(field)) ? v : null;
    x
      ..steps = keep(_d.dailySteps, x.steps, 'steps')
      ..activeCalories = keep(_d.activeCalories, x.activeCalories, 'calories')
      ..protein = keep(_d.proteinGrams, x.protein, 'protein')
      ..netWorth = netWorth
      ..graphNodes = _d.graphNodes.length;
    if (activitySource != null && (x.steps != null || x.activeCalories != null)) x.activitySource = activitySource;
    _putSnapshot(x, before);
  }

  /// Данные источника за прошедший день (Health Connect): дополняют снимок того дня.
  void _recordPastActivity(DateTime day, {int? steps, int? calories, int? protein, int? sleep}) {
    if (steps == null && calories == null && protein == null && sleep == null) return;
    final key = dayKey(day);
    final existing = _d.snapshots[key];
    final x = existing ?? DaySnapshot(day: key);
    final before = existing?.signature;
    if (steps != null) x.steps = steps;
    if (calories != null) x.activeCalories = calories;
    if (protein != null) x.protein = protein;
    if (sleep != null) x.sleepMinutes = sleep;
    if (steps != null || calories != null) x.activitySource = 'health';
    _putSnapshot(x, before);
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
