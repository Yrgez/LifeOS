part of '../app_controller.dart';

/// Цели и достижения, план ресурсов цели и журнал её изменений.
/// Расширение того же library: работает с состоянием контроллера напрямую, мутации — только через `_commit`.
extension GoalOps on AppController {
  // ---------------- цели ----------------

  /// Лучшее значение метрики в журналах — по нему выполняется привязанный чекпоинт. Цель, однажды достигнутая,
  /// не «отменяется» от того, что капитал потом снизился: достижение — факт прошлого. Откатывается чекпоинт,
  /// только если исправлены сами данные (удалён ошибочный подход). null — данных для метрики нет.
  double? metricValue(MetricLink link) {
    switch (link.kind) {
      case MetricLink.oneRM:
        final best = _d.muscles[link.muscleId]?.maxWeight ?? 0; // рекорд — уже лучшее значение из журнала подходов
        return best > 0 ? best : null;
      case MetricLink.netWorth:
        return _memo('peakNetWorth', () => [netWorth, for (final x in _d.snapshots.values) x.netWorth].nonNulls.fold<int?>(null, (a, v) => a == null || v > a ? v : a))?.toDouble();
      case MetricLink.income:
        return incomeEvidence?.toDouble();
      default:
        return null;
    }
  }

  /// Доход для автоматических чекпоинтов: лучший полный месяц по журналу операций. План — намерение, а не доход:
  /// он ничего не доказывает. null — полного месяца с доходом в журнале нет.
  int? get incomeEvidence => _memo('incomeEvidence', () {
        final now = _clock();
        final current = now.year * 12 + now.month;
        final byMonth = <int, int>{};
        for (final t in _d.transactions) {
          final m = t.at.year * 12 + t.at.month;
          if (t.isEarning && m < current) byMonth[m] = (byMonth[m] ?? 0) + t.amount; // текущий месяц ещё не полный
        }
        return byMonth.isEmpty ? null : byMonth.values.reduce(max);
      });

  /// Когда метрика впервые дошла до цели — по самим журналам, а не по тому, когда это заметило приложение: подход,
  /// дневной снимок, поступление, с которым месяц набрал сумму. Факта с датой нет (рекорд до журнала) — сейчас.
  DateTime _factDate(MetricLink link) {
    final now = _clock();
    DateTime? at;
    switch (link.kind) {
      case MetricLink.oneRM:
        at = _d.workoutSets.where((s) => s.muscleId == link.muscleId && s.estimated1RM >= link.target).firstOrNull?.at;
      case MetricLink.netWorth:
        final day = _d.snapshots.values.where((x) => x.day.compareTo(_d.lastDay) < 0 && x.netWorth != null && x.netWorth! >= link.target).firstOrNull;
        if (day != null) at = dayFromKey(day.day);
      case MetricLink.income:
        final byMonth = <int, int>{};
        for (final t in _d.transactions.where((t) => t.isEarning)) {
          final m = t.at.year * 12 + t.at.month;
          byMonth[m] = (byMonth[m] ?? 0) + t.amount;
          if (byMonth[m]! >= link.target) {
            at = t.at;
            break;
          }
        }
    }
    return at == null || at.isAfter(now) ? now : at;
  }

  String _linkTitle(MetricLink l) {
    switch (l.kind) {
      case MetricLink.oneRM:
        return tr.cpOneRm(_d.muscles[l.muscleId]?.name ?? l.muscleId ?? '', fmtDec(l.target));
      case MetricLink.netWorth:
        return tr.cpNetWorth(fmtCur(l.target.round()));
      default:
        return tr.cpIncome(fmtCur(l.target.round()));
    }
  }

  GlobalGoal? _goal(String id) => _d.goals.where((g) => g.id == id).firstOrNull;

  /// Цели для выбора в событиях, процессах, задачах и узлах графа: открытые и уже выбранные ([keep]) —
  /// закрытая цель не предлагается заново, но и не теряется у записи, которая к ней вела.
  List<GlobalGoal> goalChoices([Iterable<String?> keep = const []]) {
    final k = keep.toSet();
    return [for (final g in _d.goals) if (!g.isClosed || k.contains(g.id)) g];
  }

  bool addGoal(String title, String category, List<String> checkpoints, {DateTime? deadline}) {
    final t = title.trim();
    if (t.isEmpty) return _reject('addGoal', 't.isEmpty');
    _commit(() {
      _d.goals.add(GlobalGoal(
        id: _newId('goal_'),
        createdAt: _clock(),
        history: [ChangeNote(_clock(), tr.logGoalSet)],
        title: t,
        category: category.trim().isEmpty ? tr.goalCategoryDefault : category.trim(),
        deadline: deadline == null ? null : dateOnly(deadline),
        checkpoints: [
          for (final c in checkpoints)
            if (c.trim().isNotEmpty) GoalCheckpoint(title: c.trim()),
        ],
      ));
    });
    return true;
  }

  /// Изменить цель. [deadline] = null снимает срок.
  bool updateGoal(String goalId, {required String title, required String category, DateTime? deadline}) {
    final g = _goal(goalId);
    final t = title.trim();
    if (g == null) return _reject('updateGoal', 'g == null');
    if (t.isEmpty) return _reject('updateGoal', 't.isEmpty');
    final cat = category.trim().isEmpty ? tr.goalCategoryDefault : category.trim();
    final dl = deadline == null ? null : dateOnly(deadline);
    String d(DateTime? x) => x == null ? tr.noDeadline : fmtDate(x);
    _commit(() {
      if (g.title != t) _logGoal(g, tr.logGoalWording(g.title, t));
      if (g.deadline != dl) _logGoal(g, tr.logGoalDeadline(d(g.deadline), d(dl)));
      if (g.category != cat) _logGoal(g, tr.logGoalCategory(g.category, cat));
      g.title = t;
      g.category = cat;
      g.deadline = dl;
    });
    return true;
  }

  /// Запись в журнал изменений цели (время — по часам контроллера, порядок не нарушается).
  void _logGoal(GlobalGoal g, String text) => ChangeNote.append(g.history, _clock(), text);

  static String _planText(GoalPlan? p) => p == null
      ? tr.planNotSet
      : [if (p.minutes != null) fmtMinutes(p.minutes!), if (p.money != null) fmtCur(p.money!)].join(', ');

  /// План ресурсов цели (минуты, рубли); null или пустой план снимает его. Значения должны быть > 0.
  bool setGoalPlan(String goalId, GoalPlan? plan) {
    final g = _goal(goalId);
    if (g == null) return _reject('setGoalPlan', 'g == null');
    if (plan != null && !plan.isValid) return _reject('setGoalPlan', 'plan != null && !plan.isValid');
    final next = plan == null || plan.isEmpty ? null : plan;
    _commit(() {
      if (g.plan?.minutes != next?.minutes || g.plan?.money != next?.money) _logGoal(g, tr.logGoalPlan(_planText(g.plan), _planText(next)));
      g.plan = next;
    });
    return true;
  }

  /// Закрыть цель: она больше не ведётся (оставлена, не актуальна или завершена). Цель и её журнал остаются
  /// в истории; [note] — почему, словами человека.
  bool closeGoal(String goalId, {String note = ''}) {
    final g = _goal(goalId);
    if (g == null) return _reject('closeGoal', 'g == null');
    if (g.isClosed) return _reject('closeGoal', 'g.isClosed');
    final why = note.trim();
    _commit(() {
      g.closedAt = _clock();
      _logGoal(g, why.isEmpty ? tr.logGoalClosed : tr.logGoalClosedWhy(why));
    });
    return true;
  }

  bool reopenGoal(String goalId) {
    final g = _goal(goalId);
    if (g == null) return _reject('reopenGoal', 'g == null');
    if (!g.isClosed) return _reject('reopenGoal', '!g.isClosed');
    _commit(() {
      g.closedAt = null;
      _logGoal(g, tr.logGoalReopened);
    });
    return true;
  }

  /// Удалить цель НАВСЕГДА вместе с журналом изменений — только по явному решению (с подтверждением в интерфейсе).
  /// События, которые к ней вели, остаются с пометкой «цель удалена».
  bool removeGoal(String goalId) {
    final i = _d.goals.indexWhere((g) => g.id == goalId);
    if (i < 0) return _reject('removeGoal', 'i < 0');
    AppLog.i('data', 'goal deleted forever by the user', {'id': goalId, 'historyEntries': _d.goals[i].history.length});
    _commit(() => _d.goals.removeAt(i));
    return true;
  }

  /// Добавить чекпоинт. С [link] он будет выполняться автоматически; пустое название генерируется из метрики.
  bool addCheckpoint(String goalId, String title, {MetricLink? link}) {
    final g = _goal(goalId);
    if (g == null) return _reject('addCheckpoint', 'g == null');
    if (link != null) {
      if (link.target <= 0) return _reject('addCheckpoint', 'link.target <= 0');
      if (link.kind == MetricLink.oneRM && _d.muscles[link.muscleId] == null) return _reject('addCheckpoint', 'link.kind == MetricLink.oneRM && _d.muscles[link.muscleId] == null');
    }
    final t = title.trim().isNotEmpty ? title.trim() : (link != null ? _linkTitle(link) : '');
    if (t.isEmpty) return _reject('addCheckpoint', 't.isEmpty');
    _commit(() {
      g.checkpoints.add(GoalCheckpoint(title: t, link: link));
      _logGoal(g, tr.logCpAdded(t));
    });
    return true;
  }

  /// Убирает чекпоинт и возвращает его (для «Отменить»).
  GoalCheckpoint? removeCheckpoint(String goalId, int index) {
    final g = _goal(goalId);
    if (g == null) return _rejectNull('removeCheckpoint', 'g == null');
    if (index < 0) return _rejectNull('removeCheckpoint', 'index < 0');
    if (index >= g.checkpoints.length) return _rejectNull('removeCheckpoint', 'index >= g.checkpoints.length');
    late GoalCheckpoint removed;
    _commit(() {
      removed = g.checkpoints.removeAt(index);
      _logGoal(g, tr.logCpRemoved(removed.title));
    });
    return removed;
  }

  /// Возвращает убранный чекпоинт на прежнее место; в журнале цели остаются обе записи.
  void restoreCheckpoint(String goalId, int index, GoalCheckpoint cp) {
    final g = _goal(goalId);
    if (g == null) return _rejectVoid('restoreCheckpoint', 'g == null');
    if (g.checkpoints.contains(cp)) return _rejectVoid('restoreCheckpoint', 'the checkpoint is already in the goal');
    _commit(() {
      g.checkpoints.insert(clampI(index, 0, g.checkpoints.length), cp);
      _logGoal(g, tr.logCpRestored(cp.title));
    });
  }

  /// Ручное переключение. Привязанные к метрике чекпоинты вручную не переключаются.
  void toggleCheckpoint(String goalId, int index, bool value) {
    final g = _goal(goalId);
    if (g == null) return _rejectVoid('toggleCheckpoint', 'g == null');
    if (index < 0) return _rejectVoid('toggleCheckpoint', 'index < 0');
    if (index >= g.checkpoints.length) return _rejectVoid('toggleCheckpoint', 'index >= g.checkpoints.length');
    final cp = g.checkpoints[index];
    if (cp.link != null) return _rejectVoid('toggleCheckpoint', 'cp.link != null');
    if (cp.isCompleted == value) return;
    _commit(() {
      cp.isCompleted = value;
      cp.at = value ? _clock() : null;
      _logGoal(g, value ? tr.logCpDone(cp.title) : tr.logCpUndone(cp.title));
    });
  }

  // ---------------- вехи ----------------

  /// Вехи — события вида «веха» (неотменённые), новые сверху. Отдельного журнала достижений нет.
  List<LifeEvent> get milestones => _memo('milestones', () => List<LifeEvent>.unmodifiable([
        for (final e in events.reversed)
          if (e.kind == LifeEventKind.milestone && !e.isVoided) e,
      ]));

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
        cp.at = done ? _factDate(link) : null;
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
  /// Время вехи — когда выполнен последний чекпоинт, но не раньше постановки цели; время записи — сейчас.
  void _addAutoMilestone(GlobalGoal g) {
    if (_d.events.length >= _maxEvents) return AppLog.w('data', 'event log is full — goal milestone not recorded', {'goal': g.id});
    final now = _clock();
    final dates = [g.createdAt, for (final cp in g.checkpoints) cp.at].nonNulls;
    final reached = dates.isEmpty ? now : dates.reduce((a, b) => b.isAfter(a) ? b : a);
    final dims = goalFact(g.id, currentEvents(_d.events), _d.processes).dimensions;
    final title = tr.milestoneGoalAchieved(g.title);
    final e = LifeEvent(
      id: _newId('ev_'),
      at: reached.isAfter(now) ? now : reached,
      recordedAt: now,
      dimensions: dims.isNotEmpty ? dims : [LifeDimension.fromCategory(g.category)],
      kind: LifeEventKind.milestone,
      title: title.length > LifeEvent.maxTitle ? '${title.substring(0, LifeEvent.maxTitle - 1)}…' : title,
      goalIds: [g.id],
      source: EventSource.auto,
    );
    if (!e.isValid) return AppLog.w('data', 'goal milestone invalid — not recorded', {'goal': g.id});
    insertSorted(_d.events, e, compareEvents);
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
}
