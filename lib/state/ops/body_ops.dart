part of '../app_controller.dart';

/// Тело: подходы, восстановление, вес, рост и цель по весу.
/// Расширение того же library: работает с состоянием контроллера напрямую, мутации — только через `_commit`.
extension BodyOps on AppController {
  // ---------------- тело ----------------

  /// Прогрессия 1RM по мышце: базовая история (до журнала, без дат) + лучший результат за каждый тренировочный день.
  /// Последние 8 точек; пусто — подходов ещё не было.
  List<double> progression(String muscleId) => _memo(('progression', muscleId), () => List<double>.unmodifiable([for (final x in _progressionDays(muscleId)) x.kg]));

  /// Первая и последняя точка [progression] с датами; null — сравнивать нечего (тренировка была одна).
  ({DateTime from, double was, DateTime to, double now})? progressionChange(String muscleId) {
    final dated = [for (final x in _progressionDays(muscleId)) if (x.day != null) x];
    if (dated.length < 2) return null;
    return (from: dated.first.day!, was: dated.first.kg, to: dated.last.day!, now: dated.last.kg);
  }

  List<({DateTime? day, double kg})> _progressionDays(String muscleId) => _memo(('progressionDays', muscleId), () {
        final all = [
          for (final v in _d.muscles[muscleId]?.history1RM ?? const <double>[]) if (v > 0) (day: null, kg: v),
          for (final d in dailyStats(_d.workoutSets.where((s) => s.muscleId == muscleId))) (day: d.day, kg: d.best1RM),
        ];
        return all.length > 8 ? all.sublist(all.length - 8) : all;
      });

  /// Последний записанный подход по мышце (для подстановки веса/повторов в форму).
  WorkoutSet? lastSetFor(String muscleId) {
    for (int i = _d.workoutSets.length - 1; i >= 0; i--) {
      if (_d.workoutSets[i].muscleId == muscleId) return _d.workoutSets[i];
    }
    return null;
  }

  /// Записывает подход в журнал. [daysAgo] — задним числом (0 = сейчас).
  LogResult logWorkout(String muscleId, double weight, int reps, {int daysAgo = 0}) {
    final m = _d.muscles[muscleId];
    if (m == null) return _rejectSet('logWorkout', 'm == null');
    if (weight <= 0) return _rejectSet('logWorkout', 'weight <= 0');
    if (weight > WorkoutSet.maxWeight) return _rejectSet('logWorkout', 'weight > WorkoutSet.maxWeight');
    if (reps <= 0) return _rejectSet('logWorkout', 'reps <= 0');
    if (reps > WorkoutSet.maxReps) return _rejectSet('logWorkout', 'reps > WorkoutSet.maxReps');
    if (daysAgo < 0) return _rejectSet('logWorkout', 'daysAgo < 0');
    if (setsFull) return _rejectSet('logWorkout', 'setsFull');

    final at = daysBefore(_clock(), daysAgo);
    final set = WorkoutSet(
      id: _newId('set_'),
      muscleId: muscleId,
      at: at,
      weight: weight,
      reps: reps,
    );
    // в первый тренировочный день сравнивать не с чем: каждый подход был бы «новым рекордом»
    final hadBefore = m.baseMax > 0 || _d.workoutSets.any((s) => s.muscleId == muscleId && dayIndex(s.at) != dayIndex(at));
    final isRecord = hadBefore && set.estimated1RM > m.maxWeight + 1e-9;
    _commit(() => _insertSet(set));
    return LogResult(ok: true, isRecord: isRecord, oneRm: set.estimated1RM);
  }

  /// Удаляет подход. Возвращает удалённую запись (для «Отменить») или null.
  WorkoutSet? deleteSet(String id) {
    final i = _d.workoutSets.indexWhere((s) => s.id == id);
    if (i < 0) return _rejectNull('deleteSet', 'i < 0');
    late WorkoutSet removed;
    _commit(() {
      removed = _d.workoutSets.removeAt(i);
      _pending.deleteSet(removed.id);
      _recomputeMuscle(removed.muscleId);
    });
    AppLog.i('data', 'set deleted (undo offered)', {'id': id, 'muscle': removed.muscleId});
    return removed;
  }

  /// Возвращает ранее удалённый подход (кнопка «Отменить»).
  void restoreSet(WorkoutSet s) {
    if (setsFull) return _rejectVoid('restoreSet', 'setsFull');
    if (_d.muscles[s.muscleId] == null) return _rejectVoid('restoreSet', '_d.muscles[s.muscleId] == null');
    if (_d.workoutSets.any((x) => x.id == s.id)) return _rejectVoid('restoreSet', '_d.workoutSets.any((x) => x.id == s.id)');
    _commit(() => _insertSet(s));
  }

  /// Журнал подходов заполнен: новые не принимаются, старые не вытесняются.
  bool get setsFull => _d.workoutSets.length >= _maxSets;

  void _insertSet(WorkoutSet s) {
    assert(!setsFull, 'set log is full');
    insertSorted(_d.workoutSets, s, compareSets);
    _pending.upsertSet(s);
    _recomputeMuscle(s.muscleId);
  }

  /// Производные поля мышцы = базовое состояние + журнал. Одна функция для добавления и удаления —
  /// поэтому состояние всегда согласовано.
  void _recomputeMuscle(String id) {
    final m = _d.muscles[id];
    if (m == null) return;
    final own = _d.workoutSets.where((s) => s.muscleId == id).toList(); // по возрастанию времени
    double best = m.baseMax;
    for (final s in own) {
      best = max(best, s.estimated1RM);
    }
    m.maxWeight = best;

    final base = m.baseTrainedAt;
    final last = own.isEmpty ? null : own.last.at;
    m.lastTrainedAt = (base != null && last != null) ? (base.isAfter(last) ? base : last) : (last ?? base);

    m.lastSets = [...own.reversed.take(6).map((s) => s.label), ...m.baseSets].take(6).toList();
  }

  /// Числа за сегодня вручную. null — не менять; [clear] ('steps', 'calories', 'protein') — снова «не указано».
  bool updateHealth({int? steps, int? calories, int? protein, Set<String> clear = const {}}) {
    if ((steps ?? 0) < 0 || (steps ?? 0) > DaySnapshot.maxSteps) return _reject('updateHealth', 'steps out of range');
    if ((calories ?? 0) < 0 || (calories ?? 0) > DaySnapshot.maxCalories) return _reject('updateHealth', 'calories out of range');
    if ((protein ?? 0) < 0 || (protein ?? 0) > DaySnapshot.maxProtein) return _reject('updateHealth', 'protein out of range');
    _commit(() {
      if (steps != null || clear.contains('steps')) _d.dailySteps = steps ?? 0;
      if (calories != null || clear.contains('calories')) _d.activeCalories = calories ?? 0;
      if (protein != null || clear.contains('protein')) _d.proteinGrams = protein ?? 0;
      _touchToday(
        activitySource: steps != null || calories != null ? 'manual' : null,
        typed: {if (steps != null) 'steps', if (calories != null) 'calories', if (protein != null) 'protein'},
        clear: clear,
      );
    });
    return true;
  }

  // ---------------- тело: вес, рост, цель ----------------

  /// Замеры веса по возрастанию времени.
  List<WeightEntry> get weights => List.unmodifiable(_d.weights);
  WeightEntry? get latestWeightEntry => latestWeight(_d.weights);
  int? get heightCm => _d.heightCm;
  String? get bodyGoal => _d.bodyGoal;

  /// ИМТ по последнему замеру и росту; null — нет веса или роста.
  double? get bodyMassIndex => bmi(latestWeightEntry?.kg, _d.heightCm);

  /// Вес из Health Connect за день: один замер с источником «health» на день (обновляется новым значением
  /// источника). Ручные замеры не трогаются — видны оба. Замер, который человек удалил, не возвращается.
  void _recordHealthWeight(DateTime at, double kg) {
    if (_d.removedHealthWeights.contains(at.millisecondsSinceEpoch)) return;
    final key = dayKey(at);
    final i = _d.weights.indexWhere((w) => w.source == 'health' && dayKey(w.at) == key);
    final v = round1(kg);
    if (i >= 0 && _d.weights[i].kg == v && _d.weights[i].at.isAtSameMomentAs(at)) return;
    final e = WeightEntry(id: i >= 0 ? _d.weights[i].id : 'w_hc_$key', at: at, kg: v, source: 'health');
    if (!e.isValid) return AppLog.w('health', 'weight record is out of range — skipped');
    if (i >= 0) _d.weights.removeAt(i);
    insertSorted(_d.weights, e, compareWeights);
  }

  /// Записывает замер веса. [at] — когда взвешивались (не в будущем). Возвращает id или null.
  String? addWeight(double kg, {DateTime? at}) {
    final now = _clock();
    final when = at ?? now;
    if (when.isAfter(now.add(const Duration(minutes: 5)))) return _rejectNull('addWeight', 'when.isAfter(now.add(const Duration(minutes: 5)))');
    if (_d.weights.length >= kMaxSnapshots) return _rejectNull('addWeight', '_d.weights.length >= kMaxSnapshots');
    final e = WeightEntry(id: _newId('w_'), at: when, kg: round1(kg));
    if (!e.isValid) return _rejectNull('addWeight', '!e.isValid');
    _commit(() => insertSorted(_d.weights, e, compareWeights));
    return e.id;
  }

  /// Удаляет ошибочный замер (явное действие). Возвращает удалённый — для «Отменить».
  WeightEntry? removeWeight(String id) {
    final i = _d.weights.indexWhere((w) => w.id == id);
    if (i < 0) return _rejectNull('removeWeight', 'i < 0');
    late WeightEntry removed;
    _commit(() {
      removed = _d.weights.removeAt(i);
      if (removed.source == 'health') {
        // источник читается за неделю — более старые пометки уже не нужны
        _d.removedHealthWeights
          ..removeWhere((ms) => ms < daysBefore(_clock(), 30).millisecondsSinceEpoch)
          ..add(removed.at.millisecondsSinceEpoch);
      }
    });
    AppLog.i('data', 'weight entry deleted (undo offered)', {'id': id, 'source': removed.source});
    return removed;
  }

  void restoreWeight(WeightEntry e) {
    if (_d.weights.any((w) => w.id == e.id)) return _rejectVoid('restoreWeight', '_d.weights.any((w) => w.id == e.id)');
    if (!e.isValid) return _rejectVoid('restoreWeight', '!e.isValid');
    _commit(() {
      insertSorted(_d.weights, e, compareWeights);
      _d.removedHealthWeights.remove(e.at.millisecondsSinceEpoch);
    });
  }

  /// Рост в см (50–272); null снимает.
  bool setHeight(int? cm) {
    if (cm != null && (cm < 50 || cm > 272)) return _reject('setHeight', 'cm != null && (cm < 50 || cm > 272)');
    _commit(() => _d.heightCm = cm);
    return true;
  }

  /// Цель по весу; null снимает.
  bool setBodyGoal(String? goal) {
    if (goal != null && !BodyGoal.isValid(goal)) return _reject('setBodyGoal', 'goal != null && !BodyGoal.isValid(goal)');
    _commit(() => _d.bodyGoal = goal);
    return true;
  }
}
