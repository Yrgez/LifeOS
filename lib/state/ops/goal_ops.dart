part of '../app_controller.dart';

/// Цели и достижения, план ресурсов цели и журнал её изменений.
/// Расширение того же library: работает с состоянием контроллера напрямую, мутации — только через `_commit`.
extension GoalOps on AppController {
  // ---------------- цели ----------------

  /// Лучшее значение метрики в журналах — по нему выполняется привязанный чекпоинт. Цель, однажды достигнутая,
  /// не «отменяется» от того, что капитал потом снизился: достижение — факт прошлого. Откатывается чекпоинт,
  /// только если исправлены сами данные (удалён ошибочный подход). null — метрика недоступна (мышцы нет).
  double? metricValue(MetricLink link) {
    switch (link.kind) {
      case MetricLink.oneRM:
        return _d.muscles[link.muscleId]?.maxWeight; // рекорд — уже лучшее значение из журнала подходов
      case MetricLink.netWorth:
        return _memo('peakNetWorth', () {
          var best = netWorth;
          for (final x in _d.snapshots.values) {
            if (x.netWorth != null && x.netWorth! > best) best = x.netWorth!;
          }
          return best;
        }).toDouble();
      case MetricLink.income:
        return incomeEvidence.toDouble();
      default:
        return null;
    }
  }

  /// Доход для автоматических чекпоинтов: лучший полный месяц по журналу операций, если доходы там есть;
  /// иначе — плановый (указанный вручную и так подписанный).
  int get incomeEvidence => _memo('incomeEvidence', () {
        if (!_d.transactions.any((t) => t.isIncome)) return _d.monthlyIncome;
        final now = _clock();
        final current = now.year * 12 + now.month;
        final byMonth = <int, int>{};
        for (final t in _d.transactions) {
          final m = t.at.year * 12 + t.at.month;
          if (t.isIncome && m < current) byMonth[m] = (byMonth[m] ?? 0) + t.amount; // текущий месяц ещё не полный
        }
        return byMonth.values.fold(0, (a, b) => a > b ? a : b);
      });

  String _linkTitle(MetricLink l) {
    switch (l.kind) {
      case MetricLink.oneRM:
        return 'Расчётный 1RM «${_d.muscles[l.muscleId]?.name ?? l.muscleId}» ≥ ${trimNum(l.target)} кг';
      case MetricLink.netWorth:
        return 'Капитал ≥ ${fmtCur(l.target.round())}';
      default:
        return 'Доход ≥ ${fmtCur(l.target.round())} / мес';
    }
  }

  GlobalGoal? _goal(String id) => _d.goals.where((g) => g.id == id).firstOrNull;

  /// Цели для выбора в событиях, процессах, задачах и узлах графа: открытые и уже выбранные ([keep]) —
  /// закрытая цель не предлагается заново, но и не теряется у записи, которая к ней вела.
  List<GlobalGoal> goalChoices([Iterable<String?> keep = const []]) {
    final k = keep.toSet();
    return [for (final g in _d.goals) if (!g.isClosed || k.contains(g.id)) g];
  }

  void addGoal(String title, String category, List<String> checkpoints, {DateTime? deadline}) {
    final t = title.trim();
    if (t.isEmpty) return;
    _commit(() {
      _d.goals.add(GlobalGoal(
        id: 'goal_${_clock().microsecondsSinceEpoch}',
        createdAt: _clock(),
        history: [ChangeNote(_clock(), 'Цель поставлена')],
        title: t,
        category: category.trim().isEmpty ? 'Стратегия' : category.trim(),
        deadline: deadline == null ? null : dateOnly(deadline),
        checkpoints: [
          for (final c in checkpoints)
            if (c.trim().isNotEmpty) GoalCheckpoint(title: c.trim()),
        ],
      ));
    });
  }

  /// Изменить цель. [deadline] = null снимает срок.
  bool updateGoal(String goalId, {required String title, required String category, DateTime? deadline}) {
    final g = _goal(goalId);
    final t = title.trim();
    if (g == null || t.isEmpty) return false;
    final cat = category.trim().isEmpty ? 'Стратегия' : category.trim();
    final dl = deadline == null ? null : dateOnly(deadline);
    String d(DateTime? x) => x == null ? 'без срока' : fmtDate(x);
    _commit(() {
      if (g.title != t) _logGoal(g, 'Формулировка: «${g.title}» → «$t»');
      if (g.deadline != dl) _logGoal(g, 'Срок: ${d(g.deadline)} → ${d(dl)}');
      if (g.category != cat) _logGoal(g, 'Категория: ${g.category} → $cat');
      g.title = t;
      g.category = cat;
      g.deadline = dl;
    });
    return true;
  }

  /// Запись в журнал изменений цели (время — по часам контроллера, порядок не нарушается).
  void _logGoal(GlobalGoal g, String text) => ChangeNote.append(g.history, _clock(), text);

  static String _planText(GoalPlan? p) => p == null
      ? 'не задан'
      : [if (p.minutes != null) '${(p.minutes! / 60).round()} ч', if (p.money != null) fmtCur(p.money!)].join(', ');

  /// План ресурсов цели (минуты, рубли); null или пустой план снимает его. Значения должны быть > 0.
  bool setGoalPlan(String goalId, GoalPlan? plan) {
    final g = _goal(goalId);
    if (g == null || (plan != null && !plan.isValid)) return false;
    final next = plan == null || plan.isEmpty ? null : plan;
    _commit(() {
      if (_planText(g.plan) != _planText(next)) _logGoal(g, 'План ресурсов: ${_planText(g.plan)} → ${_planText(next)}');
      g.plan = next;
    });
    return true;
  }

  /// Закрыть цель: она больше не ведётся (оставлена, не актуальна или завершена). Цель и её журнал остаются
  /// в истории; [note] — почему, словами человека.
  bool closeGoal(String goalId, {String note = ''}) {
    final g = _goal(goalId);
    if (g == null || g.isClosed) return false;
    final why = note.trim();
    _commit(() {
      g.closedAt = _clock();
      _logGoal(g, why.isEmpty ? 'Цель закрыта' : 'Цель закрыта: $why');
    });
    return true;
  }

  bool reopenGoal(String goalId) {
    final g = _goal(goalId);
    if (g == null || !g.isClosed) return false;
    _commit(() {
      g.closedAt = null;
      _logGoal(g, 'Цель снова открыта');
    });
    return true;
  }

  /// Удалить цель НАВСЕГДА вместе с журналом изменений — только по явному решению (с подтверждением в интерфейсе).
  /// События, которые к ней вели, остаются с пометкой «цель удалена».
  bool removeGoal(String goalId) {
    final i = _d.goals.indexWhere((g) => g.id == goalId);
    if (i < 0) return false;
    _commit(() => _d.goals.removeAt(i));
    return true;
  }

  /// Добавить чекпоинт. С [link] он будет выполняться автоматически; пустое название генерируется из метрики.
  bool addCheckpoint(String goalId, String title, {MetricLink? link}) {
    final g = _goal(goalId);
    if (g == null) return false;
    if (link != null) {
      if (link.target <= 0) return false;
      if (link.kind == MetricLink.oneRM && _d.muscles[link.muscleId] == null) return false;
    }
    final t = title.trim().isNotEmpty ? title.trim() : (link != null ? _linkTitle(link) : '');
    if (t.isEmpty) return false;
    _commit(() {
      g.checkpoints.add(GoalCheckpoint(title: t, link: link));
      _logGoal(g, 'Чекпоинт добавлен: «$t»');
    });
    return true;
  }

  void removeCheckpoint(String goalId, int index) {
    final g = _goal(goalId);
    if (g == null || index < 0 || index >= g.checkpoints.length) return;
    _commit(() => _logGoal(g, 'Чекпоинт удалён: «${g.checkpoints.removeAt(index).title}»'));
  }

  /// Ручное переключение. Привязанные к метрике чекпоинты вручную не переключаются.
  void toggleCheckpoint(String goalId, int index, bool value) {
    final g = _goal(goalId);
    if (g == null || index < 0 || index >= g.checkpoints.length) return;
    final cp = g.checkpoints[index];
    if (cp.link != null || cp.isCompleted == value) return;
    _commit(() {
      cp.isCompleted = value;
      cp.at = value ? _clock() : null;
      _logGoal(g, value ? 'Чекпоинт выполнен: «${cp.title}»' : 'Чекпоинт снова не выполнен: «${cp.title}»');
    });
  }

  // ---------------- вехи ----------------

  /// Вехи — события вида «веха» (неотменённые), новые сверху. Отдельного журнала достижений нет.
  List<LifeEvent> get milestones => _memo('milestones', () => List<LifeEvent>.unmodifiable([
        for (final e in events.reversed)
          if (e.kind == LifeEventKind.milestone && !e.isVoided) e,
      ]));
}
