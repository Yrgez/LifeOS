import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Обёртка нарисованного графика: программа чтения экрана слышит [label] — название и данные графика
/// (см. `describeSeries` в `core/chart_text.dart`), а не пустое место.
class ChartSemantics extends StatelessWidget {
  final String label;
  final Widget child;
  const ChartSemantics({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final chart = Semantics(container: true, image: true, label: label, child: ExcludeSemantics(child: child));
    // подписи на холсте растут только до 130 % (`canvasTextScaler`): крупнее — те же данные ещё и текстом под графиком
    if (MediaQuery.textScalerOf(context).scale(10) <= 13) return chart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        chart,
        const SizedBox(height: 8),
        ExcludeSemantics(child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
      ],
    );
  }
}
