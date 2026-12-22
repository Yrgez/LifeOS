import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/chart_text.dart';
import '../theme.dart';
import '../../state/app_controller.dart';
import '../painters/chart_painters.dart';
import 'chart_semantics.dart';
import 'form_dialog.dart';
import '../../l10n/l10n.dart';

/// Сравнение двух метрик на одном графике с коэффициентом корреляции.
class ComparisonCard extends StatefulWidget {
  final AppController controller;
  const ComparisonCard({super.key, required this.controller});

  @override
  State<ComparisonCard> createState() => _ComparisonCardState();
}

class _ComparisonCardState extends State<ComparisonCard> {
  static Map<String, String> get _metricNames => {
    'steps': tr.cmpSteps,
    'calories': tr.cmpCalories,
    'chest': tr.cmpChest,
    'quads': tr.cmpQuads,
    'graph': tr.cmpGraph,
  };
  static Map<String, String> get _metricUnits => {
    'steps': tr.stepsUnit,
    'calories': tr.kcalUnit,
    'chest': tr.kg,
    'quads': tr.kg,
    'graph': tr.nodesUnit,
  };
  static const Set<String> _weeklyMetrics = {'steps', 'calories', 'graph'};

  AppController get c => widget.controller;

  String _compareMetricA = 'steps';
  String _compareMetricB = 'calories';

  @override
  Widget build(BuildContext context) {
    // Ряды разной длины выравниваем по ХВОСТУ (последние n значений) — раньше брались первые n,
    // и точки не соответствовали друг другу по времени.
    final rawA = c.metricSeries(_compareMetricA);
    final rawB = c.metricSeries(_compareMetricB);
    final n = min(rawA.length, rawB.length);
    final seriesA = rawA.sublist(rawA.length - n);
    final seriesB = rawB.sublist(rawB.length - n);

    final bothWeekly = _weeklyMetrics.contains(_compareMetricA) && _weeklyMetrics.contains(_compareMetricB);
    final allDays = c.weekLabels;
    final labels = bothWeekly ? allDays.sublist(allDays.length - n) : List.generate(n, (i) => '${i + 1}');

    // Коэффициент корреляции по 7 точкам не говорит о связи ничего надёжного, поэтому число и вердикт не показываются:
    // только сами кривые и честное число точек, где известны оба значения.
    final pointsNote = tr.cmpTooFewPoints([for (var i = 0; i < n; i++) if (seriesA[i] != null && seriesB[i] != null) i].length);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: tileDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.compare_arrows, color: AppColors.text, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(tr.compareMetrics, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: LabeledDropdown(
                  label: tr.metricAWhite,
                  labelColor: AppColors.text,
                  value: _compareMetricA,
                  items: _metricNames,
                  onChanged: (v) => setState(() => _compareMetricA = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LabeledDropdown(
                  label: tr.metricBGrey,
                  labelColor: AppColors.muted,
                  value: _compareMetricB,
                  items: _metricNames,
                  onChanged: (v) => setState(() => _compareMetricB = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ChartSemantics(
            label: tr.comparisonChart(_metricNames[_compareMetricA], describeSeries(seriesA, labels: labels), _metricNames[_compareMetricB], describeSeries(seriesB, labels: labels)),
            child: SizedBox(
              height: 170,
              width: double.infinity,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: DualLineComparisonPainter(
                    dataA: seriesA,
                    dataB: seriesB,
                    labels: labels,
                    colorA: AppColors.text,
                    colorB: AppColors.muted,
                    unitA: _metricUnits[_compareMetricA] ?? '',
                    unitB: _metricUnits[_compareMetricB] ?? '',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(pointsNote, style: const TextStyle(color: AppColors.text, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(tr.cmpNormalized, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        ],
      ),
    );
  }
}
