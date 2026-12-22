import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/ui/painters/chart_painters.dart';

void main() {
  List<List<Offset>> runs(List<double?> data) => seriesRuns(data, (i, norm) => Offset(i.toDouble(), norm));

  test('день без данных прерывает линию, а не рисуется нулём', () {
    expect(runs([null, 4000, 8000, null, null, 6000, null]), [
      [const Offset(1, 0), const Offset(2, 1)], // размах — по известным значениям: 4000 внизу
      [const Offset(5, 0.5)],
    ]);
  });

  test('ноль — это значение; ровный ряд — посередине; без данных — ничего', () {
    expect(runs([0, 10]), [
      [Offset.zero, const Offset(1, 1)],
    ]);
    expect(runs([5, 5]), [
      [const Offset(0, 0.5), const Offset(1, 0.5)],
    ]);
    expect(runs([null, null]), isEmpty);
    expect(runs([]), isEmpty);
  });
}
