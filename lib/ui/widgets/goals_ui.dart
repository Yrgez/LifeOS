import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/currency.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../core/workout_stats.dart';
import '../../models/life_event.dart';
import '../../models/models.dart';
import '../../state/app_controller.dart';
import '../screens/events_screen.dart';
import 'confirm_dialog.dart';
import 'form_dialog.dart';
import 'process_ui.dart' show knownSum;
import '../../l10n/l10n.dart';

/// Диалог создания цели.
Future<void> showNewGoalDialog(BuildContext context, AppController c) async {
  final r = await showFormDialog(
    context,
    title: tr.goalNewOkr,
    actionLabel: tr.create,
    accent: AppColors.accent,
    actionTextColor: Colors.black,
    fields: [
      FieldSpec('t', tr.goalWording),
      FieldSpec('c', tr.category, initial: tr.goalCategoryDefault),
      FieldSpec('dl', tr.deadlineField, help: tr.canBeEmpty),
      FieldSpec('cp', tr.checkpoints, help: tr.eachOnNewLine, lines: 4),
    ],
    validate: (v) => v['t']!.isNotEmpty && (v['dl']!.isEmpty || parseDate(v['dl']!) != null),
  );
  if (r == null) return;
  c.addGoal(r['t']!, r['c']!, r['cp']!.split('\n'), deadline: parseDate(r['dl']!));
}

Future<void> showEditGoalDialog(BuildContext context, AppController c, GlobalGoal g) async {
  final r = await showFormDialog(
    context,
    title: tr.goalEdit,
    actionLabel: tr.save,
    accent: AppColors.accent,
    actionTextColor: Colors.black,
    fields: [
      FieldSpec('t', tr.goalWording, initial: g.title),
      FieldSpec('c', tr.category, initial: g.category),
      FieldSpec('dl', tr.deadlineField, help: tr.emptyNoDeadline, initial: g.deadline == null ? '' : fmtDate(g.deadline!)),
    ],
    validate: (v) => v['t']!.isNotEmpty && (v['dl']!.isEmpty || parseDate(v['dl']!) != null),
  );
  if (r == null) return;
  c.updateGoal(g.id, title: r['t']!, category: r['c']!, deadline: parseDate(r['dl']!));
}

/// Часы плана для поля ввода: до сотых, чтобы сохранение без правки не меняло минуты (145 мин → 2,42 ч → 145 мин).
String _planHours(int minutes) => (minutes / 60).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '').replaceAll('.', isRussian ? ',' : '.');

/// План ресурсов цели: сколько часов и рублей вы готовы вложить. Пустое поле — не задано.
Future<void> showGoalPlanDialog(BuildContext context, AppController c, GlobalGoal g) async {
  final p = g.plan;
  bool ok(num? Function(String) parse, String s) => s.trim().isEmpty || (parse(s) ?? -1) > 0;
  final r = await showFormDialog(
    context,
    title: tr.goalPlan,
    actionLabel: tr.save,
    accent: AppColors.accent,
    actionTextColor: Colors.black,
    fields: [
      FieldSpec('h', tr.timeHours, help: tr.emptyNotSet, numeric: true, initial: p?.minutes == null ? '' : _planHours(p!.minutes!)),
      FieldSpec('m', tr.moneyCur(cur), help: tr.emptyNotSet, numeric: true, initial: p?.money?.toString() ?? ''),
    ],
    validate: (v) => ok((s) => ((parseNum(s) ?? 0) * 60).round(), v['h']!) && ok(parseAmount, v['m']!),
    invalidHint: tr.notSavedCheckAmount(fmtCur(1), fmtCur(kMaxAmount)),
  );
  if (r == null) return;
  final h = parseNum(r['h']!), m = parseAmount(r['m']!);
  c.setGoalPlan(g.id, GoalPlan(minutes: h == null ? null : (h * 60).round(), money: m));
}

/// Диалог добавления чекпоинта: ручной или привязанный к метрике (выполняется автоматически).
Future<void> showAddCheckpointDialog(BuildContext context, AppController c, GlobalGoal g) async {
  final muscleOptions = {for (final e in c.muscles.entries) e.key: e.value.name};
  // 1RM бывает дробным, деньги — целые
  double? target(Map<String, String> v) => v['k'] == MetricLink.oneRM ? parseNum(v['v']!) : parseAmount(v['v']!)?.toDouble();
  final r = await showFormDialog(
    context,
    title: tr.checkpointNew,
    actionLabel: tr.add,
    accent: AppColors.accent,
    actionTextColor: Colors.black,
    fields: [
      FieldSpec('k', tr.type, initial: 'manual', options: {
        'manual': tr.manually,
        MetricLink.oneRM: tr.autoOneRm,
        MetricLink.netWorth: tr.autoNetWorth,
        MetricLink.income: tr.autoIncome,
      }),
      FieldSpec('t', tr.name, help: tr.autoCanBeEmpty),
      FieldSpec('m', tr.muscle, help: tr.onlyFor1rm, initial: muscleOptions.keys.contains('chest') ? 'chest' : muscleOptions.keys.first, options: muscleOptions),
      FieldSpec('v', tr.targetValue, help: tr.targetValueHelp(cur), numeric: true),
    ],
    validate: (v) => v['k'] == 'manual' ? v['t']!.isNotEmpty : (target(v) ?? 0) > 0,
  );
  if (r == null) return;
  final kind = r['k']!;
  c.addCheckpoint(
    g.id,
    r['t']!,
    link: kind == 'manual'
        ? null
        : MetricLink(kind: kind, muscleId: kind == MetricLink.oneRM ? r['m'] : null, target: target(r)!),
  );
}

/// Закрыть цель: она остаётся в истории, причина — словами человека.
Future<void> showCloseGoalDialog(BuildContext context, AppController c, GlobalGoal g) async {
  final r = await showFormDialog(
    context,
    title: tr.goalClose,
    actionLabel: tr.close,
    accent: AppColors.accent,
    actionTextColor: Colors.black,
    fields: [FieldSpec('n', tr.why, help: tr.whyCloseHelp)],
  );
  if (r == null) return;
  c.closeGoal(g.id, note: r['n']!);
}

/// Удалить цель навсегда — только после подтверждения; закрыть — обычный путь.
Future<void> confirmRemoveGoal(BuildContext context, AppController c, GlobalGoal g) async {
  final ok = await confirmDialog(
    context,
    title: tr.goalDeleteForeverQ,
    message: tr.goalDeleteMsg(g.title),
    confirmLabel: tr.delete,
    danger: true,
  );
  if (ok) c.removeGoal(g.id);
}

/// Карточка цели: срок, прогресс, чекпоинты (ручные и автоматические).
class GoalCard extends StatelessWidget {
  final AppController controller;
  final GlobalGoal goal;
  const GoalCard({super.key, required this.controller, required this.goal});

  AppController get c => controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.tile),
          side: BorderSide(color: goal.isComplete ? AppColors.accent.withValues(alpha: 0.5) : AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Text(goal.category.toUpperCase(), overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.bold))),
                  Row(
                    children: [
                      // счёт, а не процент: «2 из 5» не прячет, из чего сложился прогресс
                      Text(
                        goal.checkpoints.isEmpty ? '—' : tr.ofCount(goal.checkpoints.where((x) => x.isCompleted).length, goal.checkpoints.length),
                        style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: AppColors.muted, size: 20),
                        color: AppColors.field,
                        onSelected: (v) {
                          switch (v) {
                            case 'edit':
                              unawaited(showEditGoalDialog(context, c, goal));
                            case 'add':
                              unawaited(showAddCheckpointDialog(context, c, goal));
                            case 'plan':
                              unawaited(showGoalPlanDialog(context, c, goal));
                            case 'close':
                              unawaited(showCloseGoalDialog(context, c, goal));
                            case 'delete':
                              unawaited(confirmRemoveGoal(context, c, goal));
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'edit', child: Text(tr.goalEditDeadline)),
                          PopupMenuItem(value: 'add', child: Text(tr.checkpointAdd)),
                          PopupMenuItem(value: 'plan', child: Text(tr.resourcePlan)),
                          PopupMenuItem(value: 'close', child: Text(tr.goalClose)),
                          PopupMenuItem(value: 'delete', child: Text(tr.deleteForever, style: const TextStyle(color: AppColors.red))),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(goal.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              if (goal.deadline != null) _deadline(),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: LinearProgressIndicator(
                  value: goal.progress,
                  backgroundColor: AppColors.track,
                  valueColor: AlwaysStoppedAnimation(goal.isComplete ? AppColors.accent : AppColors.muted),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(AppRadii.bar),
                ),
              ),
              const SizedBox(height: 4),
              if (goal.checkpoints.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(tr.noCheckpoints, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                ),
              for (int i = 0; i < goal.checkpoints.length; i++) _checkpointRow(i, goal.checkpoints[i]),
              GoalResources(controller: c, goal: goal),
            ],
          ),
        ),
      ),
    );
  }

  Widget _deadline() {
    final d = goal.deadline!;
    final left = dayIndex(d) - dayIndex(c.now);
    final text = goal.isComplete
        ? tr.deadlineOn(fmtDate(d))
        : left < 0
            ? tr.overdueByDaysDate(-left, fmtDate(d))
            : left == 0
                ? tr.deadlineToday
                : tr.daysLeftDate(left, fmtDate(d));
    // близкий или прошедший срок — белым, остальное серым: смысл несут слова, а не цвет
    final color = !goal.isComplete && left <= 7 ? AppColors.text : AppColors.muted;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(Icons.event, size: 13, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _checkpointRow(int index, GoalCheckpoint cp) {
    final link = cp.link;
    final current = link == null ? null : c.metricValue(link);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // название этапа — подпись галочки для программы чтения экрана
        Semantics(
          label: cp.title,
          hint: link == null ? null : tr.autoByMetric,
          child: Checkbox(
            value: cp.isCompleted,
            activeColor: AppColors.text,
            checkColor: Colors.black,
            // привязанные к метрике отмечаются сами
            onChanged: link == null ? (v) => c.toggleCheckpoint(goal.id, index, v ?? false) : null,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cp.title,
                  style: TextStyle(
                    fontSize: 13,
                    decoration: cp.isCompleted ? TextDecoration.lineThrough : null,
                    color: cp.isCompleted ? AppColors.muted : Colors.white,
                  ),
                ),
                if (cp.isCompleted && cp.at != null) Text(tr.doneOn(fmtDate(cp.at!)), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                if (link != null) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.bolt, size: 12, color: AppColors.muted),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          current == null ? _noData(link) : '${_best(link)} ${_fmt(link, current)} / ${_fmt(link, link.target)} ${link.unit}',
                          style: const TextStyle(color: AppColors.muted, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  if (current != null && !cp.isCompleted) ...[
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: (current / link.target).clamp(0.0, 1.0),
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(AppRadii.bar),
                      backgroundColor: AppColors.track,
                      valueColor: const AlwaysStoppedAnimation(AppColors.text),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close, color: AppColors.muted, size: 16),
          tooltip: tr.checkpointDelete,
          onPressed: () => c.removeCheckpoint(goal.id, index),
        ),
      ],
    );
  }

  /// Почему сравнивать не с чем: план дохода и неназванный капитал ничего не доказывают.
  String _noData(MetricLink l) => switch (l.kind) {
        MetricLink.netWorth => tr.metricNoNetWorth,
        MetricLink.income => tr.metricNoIncome,
        _ => c.muscles.containsKey(l.muscleId) ? tr.noWorkoutsYetLower : tr.metricUnavailable,
      };

  static String _fmt(MetricLink l, double v) => l.kind == MetricLink.oneRM ? fmtDec(v) : fmtMoney(v.round());

  /// Чекпоинт сверяется с лучшим значением в журналах, и подпись так и говорит.
  static String _best(MetricLink l) => switch (l.kind) {
        MetricLink.oneRM => tr.bestRecord,
        MetricLink.netWorth => tr.bestHighest,
        _ => tr.bestMonth,
      };
}

/// Закрытые цели: свёрнутым списком, с журналом изменений; можно открыть снова или удалить навсегда.
class ClosedGoals extends StatelessWidget {
  final AppController controller;
  const ClosedGoals({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final closed = [for (final g in controller.goals) if (g.isClosed) g]..sort((a, b) => b.closedAt!.compareTo(a.closedAt!));
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        key: const ValueKey('closed_goals'),
        tilePadding: EdgeInsets.zero,
        title: Text(tr.closedGoals(closed.length), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
        children: [
          for (final g in closed)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              decoration: tileDecoration(radius: AppRadii.card),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        Text(
                          [
                            tr.closedOn(fmtDate(g.closedAt!)),
                            if (g.checkpoints.isNotEmpty) tr.checkpointsOf(g.checkpoints.where((x) => x.isCompleted).length, g.checkpoints.length),
                            if (g.history.isNotEmpty) g.history.last.text, // запись о закрытии — с причиной, на языке записи
                          ].join(' · '),
                          style: const TextStyle(color: AppColors.muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: tr.goalActions,
                    icon: const Icon(Icons.more_vert, color: AppColors.muted, size: 20),
                    color: AppColors.field,
                    onSelected: (v) => v == 'open' ? controller.reopenGoal(g.id) : confirmRemoveGoal(context, controller, g),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'open', child: Text(tr.reopen)),
                      PopupMenuItem(value: 'delete', child: Text(tr.deleteForever, style: const TextStyle(color: AppColors.red))),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// План ↔ факт по цели. Факт — из событий (напрямую и через процессы цели). Без прогнозов и оценок:
/// только «вложено столько из запланированного» и где данных не хватает.
class GoalResources extends StatelessWidget {
  final AppController controller;
  final GlobalGoal goal;
  const GoalResources({super.key, required this.controller, required this.goal});

  @override
  Widget build(BuildContext context) {
    final f = controller.goalFactOf(goal.id);
    final r = f.resources;
    final plan = goal.plan;
    if (r.events == 0 && plan == null && f.processIds.isEmpty) return const SizedBox.shrink();
    final titles = {for (final p in controller.processes) p.id: p.title};
    return Padding(
      padding: const EdgeInsets.only(top: 8, right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(color: Colors.white10, height: 12),
          Text(
            tr.investedLine(r.events, r.events > 0 && f.viaProcess > 0 ? tr.directViaProcesses(f.direct, f.viaProcess) : ''),
            style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.6),
          ),
          if (f.dimensions.isNotEmpty)
            Text(tr.touches(f.dimensions.map((d) => LifeDimension.labels[d]).join(' + ')), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          if (f.processIds.isNotEmpty)
            Text(tr.processesList(f.processIds.map((id) => titles[id]).join(', ')), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          if (plan?.minutes != null || r.minutesKnown > 0)
            _PlanRow(
              label: tr.time,
              fact: knownSum(r, r.minutesKnown, fmtMinutes(r.minutes)) ?? tr.notSpecified,
              plan: plan?.minutes == null ? null : fmtMinutes(plan!.minutes!),
              ratio: plan?.minutes == null ? null : r.minutes / plan!.minutes!,
            ),
          if (plan?.money != null || r.moneyKnown > 0)
            _PlanRow(
              label: tr.money,
              fact: knownSum(r, r.moneyKnown, fmtCur(r.money)) ?? tr.notSpecified,
              plan: plan?.money == null ? null : fmtCur(plan!.money!),
              ratio: plan?.money == null ? null : r.money / plan!.money!,
            ),
          if (r.events > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: ValueKey('goal_events_${goal.id}'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => EventsScreen(controller: controller, goalId: goal.id))),
                child: Text(tr.goalEvents(r.events), style: const TextStyle(fontSize: 13)),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  final String label;
  final String fact;
  final String? plan;
  final double? ratio; // факт / план; null — плана нет
  const _PlanRow({required this.label, required this.fact, this.plan, this.ratio});

  @override
  Widget build(BuildContext context) {
    final over = (ratio ?? 0) > 1;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan == null ? '$label: $fact' : tr.planRow(label, fact, plan, over ? tr.morePlan : ''),
            style: const TextStyle(fontSize: 13),
          ),
          if (ratio != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: LinearProgressIndicator(
                value: ratio!.clamp(0.0, 1.0),
                minHeight: 6,
                borderRadius: BorderRadius.circular(AppRadii.bar),
                backgroundColor: Colors.white.withValues(alpha: 0.05),
                valueColor: const AlwaysStoppedAnimation(AppColors.text),
              ),
            ),
        ],
      ),
    );
  }
}
