import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import '../theme.dart';
import '../../models/models.dart';
import 'anatomy_geometry.dart';

class AnatomicalSilhouettePainter extends CustomPainter {
  final Map<String, MuscleGroup> muscles;
  final DateTime now; // часы контроллера: цвет мышцы — оценка восстановления на этот момент
  final bool isFront;
  final String? selectedMuscleId;

  /// Подписи мышц для программы чтения экрана: «Грудь, восстановлена (оценка)». Каждая мышца — отдельная кнопка,
  /// потому что фигура только нарисована и иначе для TalkBack пуста.
  final Map<String, String> semanticLabels;
  final ValueChanged<String>? onSelect;

  AnatomicalSilhouettePainter({
    required this.muscles,
    required this.now,
    required this.isFront,
    this.selectedMuscleId,
    this.semanticLabels = const {},
    this.onSelect,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = min(size.width / AnatomicalGeometry.baseWidth, size.height / AnatomicalGeometry.baseHeight);
    final dx = (size.width - AnatomicalGeometry.baseWidth * scale) / 2;
    final dy = (size.height - AnatomicalGeometry.baseHeight * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    _paintMannequinBody(canvas);

    for (final entry in AnatomicalGeometry.pathsFor(isFront).entries) {
      final key = entry.key;
      final path = entry.value;
      final isSelected = key == selectedMuscleId;
      final m = muscles[key];
      final color = m?.lastTrainedAt == null ? AppColors.muted : AppColors.recovery(m!.recoveryAt(now));

      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: isSelected ? 0.55 : 0.22)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, isSelected ? 12 : 6),
      );

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            colors: [color.withValues(alpha: isSelected ? 0.85 : 0.50), color.withValues(alpha: isSelected ? 0.40 : 0.15)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(path.getBounds()),
      );

      canvas.drawPath(
        path,
        Paint()
          ..color = isSelected ? Colors.white : color
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 2.2 : 1.2,
      );
    }

    canvas.restore();
  }

  void _paintMannequinBody(Canvas canvas) {
    final framePaint = Paint()..color = AppColors.card..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = Colors.white10..style = PaintingStyle.stroke..strokeWidth = 1.0;

    const headRect = Rect.fromLTWH(135, 12, 30, 38);
    canvas.drawOval(headRect, framePaint);
    canvas.drawOval(headRect, strokePaint);
    canvas.drawRect(const Rect.fromLTWH(143, 48, 14, 18), framePaint);

    canvas.drawCircle(const Offset(72, 250), 6, framePaint);
    canvas.drawCircle(const Offset(228, 250), 6, framePaint);

    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(112, 436, 18, 16), const Radius.circular(4)), framePaint);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(170, 436, 18, 16), const Radius.circular(4)), framePaint);

    canvas.drawCircle(const Offset(124, 335), 4, strokePaint);
    canvas.drawCircle(const Offset(176, 335), 4, strokePaint);
    canvas.drawCircle(const Offset(84, 175), 3, strokePaint);
    canvas.drawCircle(const Offset(216, 175), 3, strokePaint);
  }

  // Карта muscles — та же ссылка, мутируется на месте, поэтому сравнение по ссылке
  // (как было раньше) НЕ перерисовывало силуэт после записи подхода.
  @override
  bool shouldRepaint(covariant AnatomicalSilhouettePainter old) => true;

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
        final scale = min(size.width / AnatomicalGeometry.baseWidth, size.height / AnatomicalGeometry.baseHeight);
        final dx = (size.width - AnatomicalGeometry.baseWidth * scale) / 2;
        final dy = (size.height - AnatomicalGeometry.baseHeight * scale) / 2;
        final paths = AnatomicalGeometry.pathsFor(isFront).entries.toList()
          // порядок чтения — сверху вниз, слева направо
          ..sort((a, b) {
            final ra = a.value.getBounds(), rb = b.value.getBounds();
            final byTop = ra.top.compareTo(rb.top);
            return byTop != 0 ? byTop : ra.left.compareTo(rb.left);
          });
        return [
          for (final e in paths)
            if (semanticLabels[e.key] != null)
              CustomPainterSemantics(
                key: ValueKey('muscle_sem_${e.key}'),
                rect: _focusRect(Rect.fromLTRB(
                  dx + e.value.getBounds().left * scale,
                  dy + e.value.getBounds().top * scale,
                  dx + e.value.getBounds().right * scale,
                  dy + e.value.getBounds().bottom * scale,
                )),
                properties: SemanticsProperties(
                  label: semanticLabels[e.key],
                  button: true,
                  selected: e.key == selectedMuscleId,
                  textDirection: TextDirection.ltr,
                  onTap: onSelect == null ? null : () => onSelect!(e.key),
                ),
              ),
        ];
      };

  /// Область фокуса программы чтения экрана — не меньше 48 × 48 px, даже если мышца на рисунке мельче.
  static Rect _focusRect(Rect r) => Rect.fromCenter(center: r.center, width: max(r.width, 48), height: max(r.height, 48));

  @override
  bool shouldRebuildSemantics(covariant AnatomicalSilhouettePainter oldDelegate) =>
      oldDelegate.isFront != isFront || oldDelegate.selectedMuscleId != selectedMuscleId || !mapEquals(oldDelegate.semanticLabels, semanticLabels);
}
