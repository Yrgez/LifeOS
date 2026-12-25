import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/chart_text.dart';
import '../../core/recovery_stats.dart';
import '../../core/utils.dart';
import '../theme.dart';
import '../../state/app_controller.dart';
import '../painters/anatomy_geometry.dart';
import '../painters/body_painter.dart';
import '../painters/chart_painters.dart';
import 'adaptive_pair.dart';
import 'chart_semantics.dart';
import 'log_set_dialog.dart';
import 'section_header.dart';
import 'segment_pill.dart';
import '../../l10n/l10n.dart';

/// Выбор на карте тела: ракурс и выбранная мышца. Хранится в оболочке и переживает переключение вкладок.
class BodyMapSelection extends ChangeNotifier {
  bool showFront = true;
  String? muscleId = 'chest';

  void select(String id) {
    muscleId = id;
    notifyListeners();
  }

  void setFront(bool front) {
    showFront = front;
    muscleId = front ? 'chest' : 'lats';
    notifyListeners();
  }
}

/// Силуэт с группами мышц, готовностью и прогрессией выбранной мышцы.
class BodyMapCard extends StatelessWidget {
  final AppController controller;
  final BodyMapSelection selection;
  const BodyMapCard({super.key, required this.controller, required this.selection});

  AppController get c => controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: selection, builder: (context, _) => _buildVectorBodyCard(context));
  }

  Widget _buildVectorBodyCard(BuildContext context) {
    final activeMuscle = c.muscles[selection.muscleId];
    final info = activeMuscle == null
        ? const SizedBox()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(activeMuscle.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 2),
              Text(
                _recoveryText(muscleRecovery(activeMuscle, controller.now), activeMuscle.lastTrainedOn(controller.now)),
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
          );
    final addSet = ElevatedButton.icon(
      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 14)),
      onPressed: activeMuscle == null ? null : () => showLogSetDialog(context, c, muscleId: activeMuscle.id),
      icon: const Icon(Icons.add, size: 18),
      label: Text(tr.setWord),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: tileDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Wrap: при крупном системном шрифте переключатель уходит на следующую строку, а не за край
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 4,
            children: [
              Heading(tr.muscles, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              // переключатель ракурса — «таблетка» из двух сегментов
              SegmentPill<bool>(
                options: {true: tr.front, false: tr.back2},
                value: selection.showFront,
                onChanged: selection.setFront,
                keyPrefix: 'body_front_',
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 380,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                final size = Size(constraints.maxWidth, 380);
                return Semantics(
                  container: true,
                  label: tr.figureChooseMuscle(selection.showFront ? tr.frontLower : tr.backLower),
                  child: GestureDetector(
                    // для программы чтения экрана нажатие — по мышцам из semanticsBuilder, а не по фигуре целиком
                    excludeFromSemantics: true,
                    onTapUp: (d) => _handleAnatomicalTap(d.localPosition, size),
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: size,
                        painter: AnatomicalSilhouettePainter(
                          muscles: c.muscles,
                          now: c.now,
                          isFront: selection.showFront,
                          selectedMuscleId: selection.muscleId,
                          semanticLabels: {
                            for (final id in AnatomicalGeometry.pathsFor(selection.showFront).keys)
                              if (c.muscles[id] case final m?) id: '${m.name}. ${_recoveryText(muscleRecovery(m, c.now), m.lastTrainedOn(c.now))}',
                          },
                          onSelect: selection.select,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (activeMuscle != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: tileDecoration(radius: AppRadii.card, color: AppColors.field),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // при крупном шрифте кнопка уходит под название: в узкой колонке слова рвались бы посередине
                  if (tightLayout(context))
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [info, const SizedBox(height: 8), addSet])
                  else
                    Row(children: [Expanded(child: info), const SizedBox(width: 8), addSet]),
                  if (activeMuscle.lastTrainedAt != null) ...[ // подходов нет — и оценивать нечего
                    const SizedBox(height: 14),
                    LeadTrailing(
                      lead: Text(tr.est1rm, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      // настоящий максимум, а не последний подход
                      trailing: Text(fmtOneRm(activeMuscle.maxWeight), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 8),
                    ChartSemantics(
                      label: tr.est1rmChart(describeSeries(c.progression(activeMuscle.id), fmt: (v) => '${v.round()}')),
                      child: SizedBox(
                        height: 42,
                        width: double.infinity,
                        child: CustomPaint(painter: MiniSparklinePainter(data: c.progression(activeMuscle.id), color: AppColors.text)),
                      ),
                    ),
                    if (c.progressionChange(activeMuscle.id) case final x?)
                      Text(progressionLine(x), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _handleAnatomicalTap(Offset localPos, Size size) {
    final scale = min(size.width / AnatomicalGeometry.baseWidth, size.height / AnatomicalGeometry.baseHeight);
    final dx = (size.width - AnatomicalGeometry.baseWidth * scale) / 2;
    final dy = (size.height - AnatomicalGeometry.baseHeight * scale) / 2;
    final touch = Offset((localPos.dx - dx) / scale, (localPos.dy - dy) / scale);

    for (final entry in AnatomicalGeometry.pathsFor(selection.showFront).entries) {
      if (entry.value.contains(touch)) {
        selection.select(entry.key);
        return;
      }
    }
  }
}

/// «17.10.2026 → 19.11.2026: ≈ 82 кг → ≈ 83 кг» — что и когда на графике 1RM. Без знака и цвета: оценка не вывод.
String progressionLine(({DateTime from, double was, DateTime to, double now}) x) =>
    tr.progressionLine(fmtDate(x.from), fmtDate(x.to), fmtOneRm(x.was), fmtOneRm(x.now));

/// «Тренировка 2 дн. назад · ещё ≈ 20 ч (оценка)» — без процента «готовности».
String _recoveryText(MuscleRecovery r, String lastTrained) {
  if (r.lastTrainedAt == null) return lastTrained;
  return tr.workoutRecovery(lastTrained.toLowerCase(), r.recovered ? tr.recoveredLower : tr.leftValue(fmtHoursLeft(r.hoursLeft)));
}
