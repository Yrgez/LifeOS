/// Текстовое описание графиков для программы чтения экрана (TalkBack).
///
/// График нарисован на холсте и сам по себе для неё пуст. Описание — только сами данные:
/// значения, а для длинного ряда — первое, последнее, наименьшее и наибольшее. Без «тренда»
/// и оценок: выводы человек делает сам.
library;

import 'utils.dart';
import '../l10n/l10n.dart';

/// Число для озвучки: целые — с разрядами («12 500»), дробные — с одним знаком.
String speakNum(num v) {
  final d = v.toDouble();
  if (d == d.roundToDouble()) return '${d < 0 ? '−' : ''}${fmtMoney(d.round().abs())}';
  return fmtDec(d);
}

/// «пн 5 200, вт 6 100, …» для короткого ряда (не длиннее [maxListed]);
/// «точек: 30; первое 82, последнее 80,5, наименьшее 79, наибольшее 83» — для длинного.
/// null — нет данных за эту точку: так и говорится, а не «0». [labels] — подписи точек (дни, месяцы), той же длины, что [values]; [fmt] — формат значения.
String describeSeries(List<num?> values, {List<String>? labels, String Function(num)? fmt, int maxListed = 12}) {
  final known = [for (final v in values) if (v != null) v];
  if (known.isEmpty) return tr.noData;
  String f(num? v) => v == null ? tr.noData : (fmt ?? speakNum)(v);
  final named = labels != null && labels.length == values.length;
  if (values.length <= maxListed) {
    return [for (var i = 0; i < values.length; i++) named ? '${labels[i]} ${f(values[i])}' : f(values[i])].join(', ');
  }
  var lo = known.first, hi = known.first;
  for (final v in known) {
    if (v < lo) lo = v;
    if (v > hi) hi = v;
  }
  return tr.chartSummary(known.length, f(known.first), f(known.last), f(lo), f(hi));
}
