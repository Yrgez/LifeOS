/// Цвета, которые нужны данным (сфера узла графа), — числами ARGB, без Flutter. Тема интерфейса
/// (`lib/ui/theme.dart`) собирает из них `Color`; данные и расчёты о Flutter-цветах не знают.
const kBodyChartArgb = 0xFFD46E4E;
const kMindChartArgb = 0xFF6C85E6;
const kMaterialChartArgb = 0xFFA8863A;

/// Цвет узла графа по сфере (сфера — к какому измерению жизни узел относится).
int nodeArgbFor(String category) => switch (category) {
      'wealth' => kMaterialChartArgb,
      'gym' || 'health' => kBodyChartArgb,
      _ => kMindChartArgb,
    };
