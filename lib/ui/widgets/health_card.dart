import 'package:material_ui/material_ui.dart';

import '../../core/chart_text.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/day_snapshot.dart';
import '../../state/app_controller.dart';
import '../painters/chart_painters.dart';
import 'adaptive_pair.dart';
import 'chart_semantics.dart';
import 'form_dialog.dart';
import 'health_actions.dart';
import '../../l10n/l10n.dart';
import 'section_header.dart';

/// Карточка здоровья: шаги, калории и белок за сегодня, шаги за неделю, Health Connect.
class HealthCard extends StatefulWidget {
  final AppController controller;
  const HealthCard({super.key, required this.controller});

  @override
  State<HealthCard> createState() => _HealthCardState();
}

class _HealthCardState extends State<HealthCard> {
  AppController get c => widget.controller;

  /// Пустое поле — «не указано»: ошибочно введённое число можно убрать, а не заменить нулём.
  Future<void> _editHealthMetricsDialog() async {
    // при подключённом Health Connect шаги и калории приходят из источника — вручную правится только белок
    final auto = c.healthEnabled;
    await showFormDialog(
      context,
      title: auto ? tr.proteinToday : tr.activitySummary,
      actionLabel: tr.save,
      footer: tr.emptyNotSet,
      fields: [
        if (!auto) ...[
          FieldSpec('s', tr.steps, initial: '${c.dailySteps ?? ''}', numeric: true, check: checkInt(0, DaySnapshot.maxSteps, optional: true)),
          FieldSpec('c', tr.activeCaloriesKcal, initial: '${c.activeCalories ?? ''}', numeric: true, check: checkInt(0, DaySnapshot.maxCalories, optional: true)),
        ],
        FieldSpec('p', tr.proteinGParen, initial: '${c.proteinGrams ?? ''}', numeric: true, check: checkInt(0, DaySnapshot.maxProtein, optional: true)),
      ],
      onSubmit: (v) => c.updateHealth(
        steps: parseInt(v['s'] ?? ''),
        calories: parseInt(v['c'] ?? ''),
        protein: parseInt(v['p']!),
        clear: {if (v['s'] == '') 'steps', if (v['c'] == '') 'calories', if (v['p'] == '') 'protein'},
      )
          ? null
          : tr.notSavedCheckFields,
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = c.stepsWeekHistory;
    final metrics = [
      _MetricCol(tr.steps, c.dailySteps == null ? '—' : fmtMoney(c.dailySteps!), c.stepsGoal == null ? null : tr.goalValue(fmtMoney(c.stepsGoal!))),
      _MetricCol(tr.calories, c.activeCalories == null ? '—' : tr.kcalValue(c.activeCalories), tr.caloriesActive),
      _MetricCol(tr.protein, c.proteinGrams == null ? '—' : tr.gramsCompact(c.proteinGrams), c.proteinGoal == null ? null : tr.goalValue(tr.gramsCompact(c.proteinGoal))),
    ];
    return HeadedBlock(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Heading(tr.tabToday.toUpperCase())),
                if (c.healthSyncing)
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent))
                else if (c.healthSupported)
                  IconButton(
                    icon: const Icon(Icons.sync, color: AppColors.accent, size: 20),
                    tooltip: c.healthEnabled ? tr.sync : tr.healthConnect,
                    onPressed: () => syncHealthWithToast(context, c),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                IconButton(
                  icon: const Icon(Icons.edit, color: AppColors.muted, size: 18),
                  tooltip: tr.enterManually,
                  onPressed: _editHealthMetricsDialog,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    healthStatusLine(c),
                    style: TextStyle(color: c.healthMessage != null ? AppColors.text : AppColors.muted, fontSize: 11),
                  ),
                ),
                if (c.healthEnabled)
                  TextButton(
                    onPressed: c.disconnectHealth,
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 24)),
                    child: Text(tr.turnOff, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // при крупном шрифте — друг под другом: в трети экрана слова рвались бы посередине
            if (tightLayout(context))
              for (final m in metrics) Padding(padding: const EdgeInsets.only(bottom: 10), child: m)
            else
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final m in metrics) Expanded(child: m)]),
            const SizedBox(height: 14),
            if (c.snapshotFor(c.now)?.sleepMinutes != null) ...[
              Text(
                tr.sleepLastNight(fmtMinutes(c.snapshotFor(c.now)!.sleepMinutes!)),
                key: const ValueKey('sleep_line'),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 10),
            ],
            Heading(tr.stepsWeekCaps),
            const SizedBox(height: 6),
            if (steps.every((x) => x == null))
              Text(tr.noData, style: const TextStyle(color: AppColors.muted, fontSize: 13))
            else
              ChartSemantics(
                label: tr.stepsWeekChart(describeSeries(steps, labels: c.weekLabels)),
                child: SizedBox(
                  height: 90,
                  width: double.infinity,
                  child: CustomPaint(painter: ValueBarsPainter(values: steps, labels: c.weekLabels, color: AppColors.bodyChart, fmt: fmtCompact)),
                ),
              ),
            if (steps.last != null) Text(tr.todayOngoing, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _MetricCol extends StatelessWidget {
  final String title;
  final String val;
  final String? sub; // null — человек цель не ставил
  const _MetricCol(this.title, this.val, this.sub);

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 4),
        Text(val, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.body)),
        if (sub != null) ...[
          const SizedBox(height: 2),
          Text(sub!, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        ],
      ],
    ));
  }
}
