import '../l10n/l10n.dart';

double clampD(double v, double lo, double hi) => v < lo ? lo : (v > hi ? hi : v);

/// Поддержка запятой как десятичного разделителя (русская клавиатура).
double? parseNum(String s) => double.tryParse(s.trim().replaceAll(',', '.').replaceAll(' ', ''));
int? parseInt(String s) => int.tryParse(s.trim().replaceAll(' ', ''));
double round1(double v) => (v * 10).round() / 10;

/// Число до десятых для показа и полей ввода, разделитель — по языку: «80», «80,5» / «80.5». Обратно читает [parseNum].
String fmtDec(double v) {
  final s = v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
  return isRussian ? s.replaceAll('.', ',') : s;
}

/// «80,5 кг» / «80.5 kg».
String fmtKg(double v) => tr.kgValue(fmtDec(round1(v)));

/// Расчётный 1RM: «≈ 83 кг», «—» — данных нет. Это оценка по формуле, десятые в ней не имеют смысла.
String fmtOneRm(double v) => v <= 0 ? '—' : tr.oneRmApprox(v.round());

/// Целое с разделителем тысяч по языку: «12 400» (неразрывный пробел) / «12,400».
String fmtMoney(int v) {
  final s = v.abs().toString();
  final sep = isRussian ? '\u00A0' : ',';
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(sep);
    b.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}$b';
}

/// Короткая запись числа для подписей на графиках и узлах: 850, «1,5к» / «1.5k», «380к», «1,25М».
/// Меньше тысячи — как есть (не «0к»); дробная часть — по языку, без лишних нулей.
String fmtCompact(num v) {
  final a = v.abs();
  final sign = v < 0 ? '−' : '';
  String dec(double x, int digits) {
    var s = x.toStringAsFixed(digits);
    if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    return isRussian ? s.replaceAll('.', ',') : s;
  }

  final kSuffix = isRussian ? 'к' : 'k';
  final mSuffix = isRussian ? 'М' : 'M';
  if (a.round() < 1000) return '$sign${a.round()}';
  final k = a / 1000;
  final kText = k < 10 ? dec(k, 1) : '${k.round()}';
  // 999 600 → не «1000к», а «1М»
  if (k.round() < 1000 && kText != '1000') return '$sign$kText$kSuffix';
  final m = a / 1000000;
  return '$sign${dec(m, m < 10 ? 2 : (m < 100 ? 1 : 0))}$mSuffix';
}

const _monthNamesRu = ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'];
const _monthNamesEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const _dayNamesRu = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
const _dayNamesEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Названия месяцев и дней недели (с понедельника) на текущем языке.
List<String> get monthNames => isRussian ? _monthNamesRu : _monthNamesEn;
List<String> get dayNames => isRussian ? _dayNamesRu : _dayNamesEn;
String monthYear(DateTime d) => '${monthNames[d.month - 1]} ${d.year}';

/// «Октябрь 2026» → 1 октября 2026 (по-русски: так записаны даты достижений схемы 22); null — не распознано.
DateTime? parseMonthYear(String s) {
  final parts = s.trim().split(RegExp(r'\s+'));
  if (parts.length != 2) return null;
  final m = _monthNamesRu.indexWhere((n) => n.toLowerCase() == parts[0].toLowerCase());
  final y = int.tryParse(parts[1]);
  if (m < 0 || y == null || y < 1900 || y > 3000) return null;
  return DateTime(y, m + 1);
}

/// Месяц (1–12) по названию на русском или английском в любой форме («мая», «Sept», «ноябрь»): по первым трём буквам.
/// null — не месяц.
int? monthByName(String name) {
  final n = name.trim().toLowerCase();
  if (n.length < 3) return null;
  final key = n == 'май' ? 'мая' : n.substring(0, 3);
  for (final names in const [_monthShortRu, _monthShortEn]) {
    final i = names.indexWhere((x) => x.toLowerCase() == key);
    if (i >= 0) return i + 1;
  }
  return null;
}

/// «21 ноября» (родительный падеж) / «November 21».
String dayMonth(DateTime d) => isRussian
    ? '${d.day} ${const ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'][d.month - 1]}'
    : '${_monthNamesEn[d.month - 1]} ${d.day}';
/// Тот же час [n] дней назад по календарю: вычитание суток ошибается на день при переходе на летнее время.
DateTime daysBefore(DateTime t, int n) => DateTime(t.year, t.month, t.day - n, t.hour, t.minute, t.second, t.millisecond, t.microsecond);
String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Формула 1RM: Бжицки до 10 повторов, Эпли дальше (Бжицки при больших повторах неточна).
double oneRM(double weight, int reps) {
  if (reps <= 1) return weight;
  if (reps <= 10) return weight * (36 / (37 - reps));
  return weight * (1 + reps / 30.0);
}

/// Объём нагрузки для подписей: 850 → «850», 12 400 → «12,4 т» / «12.4 t».
String fmtVolume(double v) => v >= 10000 ? isRussian ? '${(v / 1000).toStringAsFixed(1).replaceAll('.', ',')} т' : '${(v / 1000).toStringAsFixed(1)} t' : fmtMoney(v.round());

const _monthShortRu = ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];
const _monthShortEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// «Сб, 24 окт» / «Sat, Oct 24»
String shortDate(DateTime d) =>
    isRussian ? '${dayNames[d.weekday - 1]}, ${d.day} ${_monthShortRu[d.month - 1]}' : '${dayNames[d.weekday - 1]}, ${_monthShortEn[d.month - 1]} ${d.day}';

String _two(int v) => v.toString().padLeft(2, '0');

/// «24.10.2026» / «10/24/2026»
String fmtDate(DateTime d) => isRussian ? '${_two(d.day)}.${_two(d.month)}.${d.year}' : '${_two(d.month)}/${_two(d.day)}/${d.year}';

/// «24.10» / «10/24» — день и месяц для узких подписей.
String shortDay(DateTime d) => isRussian ? '${_two(d.day)}.${_two(d.month)}' : '${_two(d.month)}/${_two(d.day)}';

/// Подсказка формата даты для полей ввода: «дд.мм.гггг» / «MM/DD/YYYY».
String get dateFormatHint => isRussian ? 'дд.мм.гггг' : 'MM/DD/YYYY';

/// Разбор даты в формате языка: «дд.мм.гггг» / «MM/DD/YYYY» (разделители «.», «/», «-», «,» допустимы).
/// null — не удалось или такой даты нет (31.02).
DateTime? parseDate(String s) {
  final m = RegExp(r'^\s*(\d{1,2})[./\-,](\d{1,2})[./\-,](\d{4})\s*$').firstMatch(s);
  if (m == null) return null;
  final a = int.parse(m.group(1)!), b = int.parse(m.group(2)!), y = int.parse(m.group(3)!);
  final d = isRussian ? a : b, mo = isRussian ? b : a;
  final dt = DateTime(y, mo, d);
  return (dt.year == y && dt.month == mo && dt.day == d) ? dt : null;
}

/// «окт» / «Oct» для месяца 1..12.
String monthShortName(int month) => (isRussian ? _monthShortRu : _monthShortEn)[month - 1];

/// «45 мин», «1 ч 40 мин» / «45 min», «1 h 40 min».
String fmtMinutes(int m) => m < 60 ? tr.minutesValue(m) : tr.hoursMinutes(m ~/ 60, m % 60 == 0 ? '' : tr.minutesSuffix(m % 60));

/// «14:05»
String fmtTime(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Ограничение целого числа без неоднозначной типизации `num.clamp`.
int clampI(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

/// Вставка в отсортированный список после всех равных: O(log n) сравнений вместо сортировки всего журнала.
void insertSorted<T>(List<T> list, T x, int Function(T a, T b) compare) {
  var lo = 0, hi = list.length;
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (compare(list[mid], x) <= 0) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  list.insert(lo, x);
}

/// Полный порядок записей журнала: время до миллисекунды (как хранится в базе: ORDER BY ts, id), затем id.
/// Так порядок в памяти совпадает с порядком после перезапуска, даже у записей с одинаковым временем.
int compareTimeThenId(DateTime a, String aId, DateTime b, String bId) {
  final c = a.millisecondsSinceEpoch.compareTo(b.millisecondsSinceEpoch);
  return c != 0 ? c : aId.compareTo(bId);
}
