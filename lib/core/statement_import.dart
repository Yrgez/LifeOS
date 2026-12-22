import 'currency.dart';
import 'utils.dart';
import '../l10n/l10n.dart';

/// Разбор банковской выписки в CSV. Чистая логика без Flutter.
///
/// Банки выгружают по-разному: разделитель «;» или «,», дата «18.11.2026» или «2026-11-18», сумма со знаком
/// или отдельными колонками «приход / расход», «1 234,56» или «1,234.56». Колонки распознаются по названиям,
/// а человек может их поправить. Ничего не угадывается молча: каждая нераспознанная строка — в списке
/// с причиной, а не выброшена.

class CsvTable {
  final List<String> header;
  final List<List<String>> rows;
  final int headerLine; // номер строки заголовка в файле (с 1)
  final List<int> rowLines; // номер строки файла для каждой из [rows]
  const CsvTable(this.header, this.rows, this.headerLine, [this.rowLines = const []]);
}

/// Какая колонка что значит. Сумма — либо [amount] со знаком, либо пара [income] / [expense].
class ColumnMapping {
  final int? date;
  final int? amount;
  final int? income;
  final int? expense;
  final int? note;

  /// Порядок в дате «11/05/2026»: true — месяц первым (США). К записи с точками не относится: там первым всегда день.
  final bool monthFirst;
  const ColumnMapping({this.date, this.amount, this.income, this.expense, this.note, this.monthFirst = false});

  /// Поправка человека; незаданное остаётся прежним, `() => null` — снять колонку.
  ColumnMapping copyWith({int? Function()? date, int? Function()? amount, int? Function()? income, int? Function()? expense, int? Function()? note, bool? monthFirst}) =>
      ColumnMapping(
        date: date == null ? this.date : date(),
        amount: amount == null ? this.amount : amount(),
        income: income == null ? this.income : income(),
        expense: expense == null ? this.expense : expense(),
        note: note == null ? this.note : note(),
        monthFirst: monthFirst ?? this.monthFirst,
      );

  /// Ключ для кэша предпросмотра.
  Object get key => (date, amount, income, expense, note, monthFirst);

  bool get isComplete => date != null && (amount != null || income != null || expense != null);
}

class StatementRow {
  final int line; // строка в файле (с 1)
  final DateTime at;
  final int signed; // > 0 — поступление, < 0 — списание; в целых единицах валюты
  final String note;
  const StatementRow(this.line, this.at, this.signed, this.note);

  /// Отпечаток для поиска уже загруженного: день, сумма со знаком, описание.
  String get fingerprint => statementFingerprint(at, signed, note);
}

String statementFingerprint(DateTime at, int signed, String note) => '${dayKey(at)}|$signed|${note.trim().toLowerCase()}';

class RejectedRow {
  final int line;
  final String reason;

  /// Причина кодом для журнала диагностики (date / future / amount / zero / declined / currency): в [reason] бывает текст ячейки.
  final String code;
  const RejectedRow(this.line, this.reason, this.code);
}

class ParsedStatement {
  final List<StatementRow> rows;
  final List<RejectedRow> rejected;
  const ParsedStatement(this.rows, this.rejected);
}

// ---------------- CSV ----------------

/// Разделитель — тот, при котором нашлась шапка с датой и суммой, а строки совпали с ней по числу колонок. Просто считать
/// знаки нельзя: запятых в описаниях и копейках бывает больше, чем настоящих разделителей.
String detectDelimiter(String text) {
  final sample = text.split('\n').take(20).join('\n');
  var best = ';';
  var bestScore = 0;
  for (final d in const [';', '\t', ',']) {
    final t = _tableOf(parseCsvRecords(sample, d));
    if (t.header.length < 2) continue;
    final m = detectMapping(t.header);
    final known = m.isComplete && m.date != m.amount;
    final score = 1 + (known ? 100 : 0) + t.rows.where((r) => r.length == t.header.length).length;
    if (score > bestScore) {
      best = d;
      bestScore = score;
    }
  }
  return best;
}

final _dateLike = RegExp(r'\d{1,4}[./-]\d{1,2}[./-]\d{2,4}');

/// Строка с позиции [from] похожа на новую запись выписки: дата и не меньше разделителей, чем в записи из [width] колонок.
bool _startsRecord(String s, int from, String delimiter, int width) {
  if (width < 2) return false;
  final end = s.indexOf('\n', from);
  final next = s.substring(from, end < 0 ? s.length : end);
  return delimiter.allMatches(next).length >= width - 1 && _dateLike.hasMatch(next);
}

/// Строки CSV: кавычки, «""» внутри кавычек, переносы строк внутри кавычек. Каждой записи — номер её первой строки.
/// Кавычка открывает поле, только если стоит в его начале; в середине («Труба 5" дюймов») — обычный знак. Открытая и
/// незакрытая — тоже: иначе она молча проглотила бы остаток файла.
List<(int, List<String>)> parseCsvRecords(String text, String delimiter) {
  final s = text.startsWith('\uFEFF') ? text.substring(1) : text;
  final out = <(int, List<String>)>[];
  var field = StringBuffer();
  var record = <String>[];
  var width = 0; // колонок в самой широкой записи
  var line = 1, recordLine = 1;
  int? open; // позиция открывшей кавычки; null — вне кавычек
  var openLine = 1;

  void endRecord() {
    record.add(field.toString());
    field = StringBuffer();
    if (record.any((f) => f.trim().isNotEmpty)) out.add((recordLine, record));
    if (record.length > width) width = record.length;
    record = <String>[];
  }

  var i = 0;
  while (true) {
    if (open != null && (i >= s.length || (s[i] == '\n' && _startsRecord(s, i + 1, delimiter, width)))) {
      i = open + 1; // пары нет — читаем заново с этой кавычки, как с обычного знака
      line = openLine;
      open = null;
      field = StringBuffer('"');
      continue;
    }
    if (i >= s.length) break;
    final ch = s[i++];
    if (open != null) {
      if (ch == '"') {
        if (i < s.length && s[i] == '"') {
          field.write('"');
          i++;
        } else {
          open = null;
        }
      } else {
        if (ch == '\n') line++;
        field.write(ch);
      }
    } else if (ch == '"' && field.toString().trim().isEmpty) {
      open = i - 1;
      openLine = line;
      field = StringBuffer();
    } else if (ch == delimiter) {
      record.add(field.toString());
      field = StringBuffer();
    } else if (ch == '\n' || ch == '\r') {
      if (ch == '\r' && i < s.length && s[i] == '\n') i++;
      endRecord();
      line++;
      recordLine = line;
    } else {
      field.write(ch);
    }
  }
  endRecord();
  return out;
}

const _dateNames = ['дата операции', 'дата проводки', 'дата', 'date', 'posted', 'transaction date'];
// сначала — сумма в валюте счёта: «сумма операции» у покупок за границей — в чужой валюте
const _amountNames = ['сумма в валюте счета', 'сумма платежа', 'сумма операции', 'сумма', 'amount'];
const _incomeNames = ['приход', 'поступление', 'зачисление', 'credit', 'кредит'];
const _expenseNames = ['расход', 'списание', 'debit', 'дебет'];
const _noteNames = ['описание', 'назначение', 'комментарий', 'получатель', 'контрагент', 'description', 'details', 'merchant', 'payee', 'категория', 'category'];

String _headerName(String s) => s.trim().toLowerCase().replaceAll('ё', 'е');

int? _find(List<String> header, List<String> names) {
  final h = [for (final x in header) _headerName(x)];
  for (final n in names) {
    for (var i = 0; i < h.length; i++) {
      if (h[i] == n) return i;
    }
  }
  for (final n in names) {
    for (var i = 0; i < h.length; i++) {
      if (h[i].contains(n)) return i;
    }
  }
  return null;
}

/// Таблица выписки: заголовок — первая из первых 20 строк, где нашлась колонка даты (у банков бывает
/// шапка с номером счета над таблицей). Не нашлась — первая строка.
CsvTable parseCsvTable(String text) => _tableOf(parseCsvRecords(text, detectDelimiter(text)));

CsvTable _tableOf(List<(int, List<String>)> records) {
  if (records.isEmpty) return const CsvTable([], [], 0);
  var h = 0;
  for (var i = 0; i < records.length && i < 20; i++) {
    if (_find(records[i].$2, _dateNames) != null) {
      h = i;
      break;
    }
  }
  final data = records.skip(h + 1);
  return CsvTable(records[h].$2.map((x) => x.trim()).toList(), [for (final r in data) r.$2], records[h].$1, [for (final r in data) r.$1]);
}

/// Колонка статуса операции: отклонённые банком строки — не траты.
int? _statusColumn(List<String> header) => _find(header, const ['статус', 'status']) ?? _indexOrNull(header, (h) => h == 'state');

int? _indexOrNull(List<String> header, bool Function(String) test) {
  final i = header.indexWhere((x) => test(_headerName(x)));
  return i < 0 ? null : i;
}

/// Колонка валюты суммы [amount]: следующая за ней либо единственная при единственной сумме. null — валюту суммы не узнать.
int? _currencyColumn(List<String> header, int? amount) {
  final h = [for (final x in header) _headerName(x)];
  bool isCurrency(String x) => x.startsWith('валюта') || x.contains('currency') || x == 'ccy';
  if (amount != null && amount + 1 < h.length && isCurrency(h[amount + 1])) {
    // «Сумма в валюте счета; Валюта операции» — это валюта другой суммы
    final other = h[amount + 1].contains('операци') && !h[amount].contains('операци') && h[amount] != 'сумма';
    return other ? null : amount + 1;
  }
  final sums = h.where((x) => x.contains('сумма') || x.contains('amount')).length;
  return sums <= 1 && h.where(isCurrency).length == 1 ? h.indexWhere(isCurrency) : null;
}

/// Порядок «месяц/день» по значениям колонки даты: число больше 12 решает однозначно; если все даты читаются двояко —
/// как принято в языке интерфейса (человек видит выбор и может поправить).
bool detectMonthFirst(Iterable<String> dates) {
  var second = false, any = false;
  for (final s in dates) {
    final m = _dmy.firstMatch(s.trim());
    if (m == null || m[2] == '.') continue;
    any = true;
    if (int.parse(m[1]!) > 12) return false;
    if (int.parse(m[3]!) > 12) second = true;
  }
  return second || (any && !isRussian);
}

/// Есть ли даты, где порядок дня и месяца надо знать («11/05/2026»).
bool hasOrderedDates(Iterable<String> dates) => dates.any((s) => (_dmy.firstMatch(s.trim())?[2] ?? '.') != '.');

/// Значения колонки [column] таблицы.
Iterable<String> columnValues(List<List<String>> rows, int? column) => [if (column != null) for (final r in rows) if (column < r.length) r[column]];

/// Колонки по названиям; [rows] — строки таблицы, по ним определяется порядок дня и месяца в дате.
ColumnMapping detectMapping(List<String> header, [List<List<String>> rows = const []]) {
  final amount = _find(header, _amountNames);
  final income = amount == null ? _find(header, _incomeNames) : null;
  final expense = amount == null ? _find(header, _expenseNames) : null;
  final used = {amount, income, expense};
  var note = _find(header, _noteNames);
  if (used.contains(note)) note = null;
  final date = _find(header, _dateNames);
  return ColumnMapping(date: date, amount: amount, income: income, expense: expense, note: note, monthFirst: detectMonthFirst(columnValues(rows, date)));
}

// ---------------- значения ----------------

final _dmy = RegExp(r'^(\d{1,2})([./-])(\d{1,2})[./-](\d{2,4})(?:[ T,]+(\d{1,2}):(\d{2})(?::(\d{2}))?)?$');
final _ymd = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:[ T]+(\d{1,2}):(\d{2})(?::(\d{2}))?)?');

/// Дата операции; без времени — полдень (чтобы сдвиг часового пояса не переносил операцию на другой день).
/// [monthFirst] — «месяц/день/год»; запись с точками — всегда день первым.
DateTime? parseStatementDate(String raw, {bool monthFirst = false}) {
  final s = raw.trim();
  int? i(String? x) => x == null ? null : int.tryParse(x);
  DateTime? build(int y, int m, int d, int? hh, int? mm, int? ss) {
    if (y < 100) y += 2000;
    final t = DateTime(y, m, d, hh ?? 12, mm ?? 0, ss ?? 0);
    if (t.year != y || t.month != m || t.day != d || (hh ?? 0) > 23 || (mm ?? 0) > 59) return null;
    return t;
  }

  final a = _dmy.firstMatch(s);
  if (a != null) {
    final swap = monthFirst && a[2] != '.';
    return build(i(a[4])!, i(a[swap ? 1 : 3])!, i(a[swap ? 3 : 1])!, i(a[5]), i(a[6]), i(a[7]));
  }
  final b = _ymd.firstMatch(s);
  if (b != null) return build(i(b[1])!, i(b[2])!, i(b[3])!, i(b[4]), i(b[5]), i(b[6]));
  return null;
}

// число в ячейке суммы: цифры с разделителями; точка перед ним — копейки («.50»), а не сокращение («руб.500»)
final _number = RegExp(r"(?:(?<=^|[-(+])[.,])?\d(?:[\d.,'’]*\d)?");

/// Сумма в целых единицах валюты (копейки округляются). «−1 234,56 ₽» → -1235; «1,234.56» → 1235; «500.00-» → -500.
/// null — не число или чисел несколько («10 USD (950 RUB)»): какое из них сумма, решать не нам.
int? parseStatementAmount(String raw) {
  final cell = raw.replaceAll(RegExp(r'[\s\u00A0\u202F\u2009]'), '').replaceAll(RegExp('[−–]'), '-');
  final numbers = _number.allMatches(cell).toList();
  if (numbers.length != 1) return null;
  final neg = cell.contains('-') || (cell.startsWith('(') && cell.endsWith(')'));
  var s = numbers.single[0]!.replaceAll(RegExp("['’]"), '');
  final lastComma = s.lastIndexOf(','), lastDot = s.lastIndexOf('.');
  if (lastComma >= 0 && lastDot >= 0) {
    // десятичный разделитель — последний из двух
    s = lastComma > lastDot ? s.replaceAll('.', '').replaceAll(',', '.') : s.replaceAll(',', '');
  } else if (lastComma >= 0) {
    final decimals = s.length - lastComma - 1;
    s = ','.allMatches(s).length == 1 && decimals <= 2 ? s.replaceAll(',', '.') : s.replaceAll(',', '');
  } else if (lastDot >= 0) {
    // как с запятой: одна точка и до двух знаков после — копейки; три знака или несколько точек — разряды тысяч
    final decimals = s.length - lastDot - 1;
    if ('.'.allMatches(s).length > 1 || decimals == 3) s = s.replaceAll('.', '');
  }
  final v = double.tryParse(s);
  if (v == null || !v.isFinite) return null;
  final r = v.round();
  return neg ? -r : r;
}

/// Код валюты, указанный в ячейке («RUB», «RUR», «$», «руб.»); null — не указана.
String? _currencyIn(String cell) {
  final code = RegExp('(?<![A-Z])[A-Z]{3}(?![A-Z])').firstMatch(cell.toUpperCase())?[0];
  if (code != null) return code == 'RUR' ? 'RUB' : code;
  if (cell.contains(cur)) return currentCurrency.code; // «$» и «¥» — у нескольких валют: своя первой
  if (cell.toLowerCase().contains('руб')) return currentCurrency.code == 'BYN' ? 'BYN' : 'RUB';
  return currencies.where((c) => c.symbol.length == 1 && cell.contains(c.symbol)).firstOrNull?.code;
}

// статусы строк, по которым деньги не ушли: FAILED, DECLINED, REVERTED, «Отклонена», «Отменена», «Не выполнена»…
final _declined = RegExp('fail|declin|reject|cancel|revers|revert|error|отклон|отказ|отмен|неусп|не усп|ошиб|не выполн|не исполн|аннулир', caseSensitive: false);

/// Строки выписки по [mapping]. Строки в будущем, без даты, без суммы, с нулевой суммой, отклонённые банком или в чужой
/// валюте (курс неизвестен) — в [ParsedStatement.rejected] с причиной.
ParsedStatement parseStatement(String text, ColumnMapping mapping, {required DateTime now}) {
  final t = parseCsvTable(text);
  final lines = t.rowLines;
  final rows = <StatementRow>[];
  final rejected = <RejectedRow>[];
  if (!mapping.isComplete) return ParsedStatement(rows, rejected);
  String cell(List<String> r, int? i) => i == null || i >= r.length ? '' : r[i];
  final status = _statusColumn(t.header), currency = _currencyColumn(t.header, mapping.amount);
  for (var k = 0; k < t.rows.length; k++) {
    final r = t.rows[k];
    final line = k < lines.length ? lines[k] : t.headerLine + k + 1;
    if (_declined.hasMatch(cell(r, status))) {
      rejected.add(RejectedRow(line, tr.rejDeclined(cell(r, status).trim()), 'declined'));
      continue;
    }
    final at = parseStatementDate(cell(r, mapping.date), monthFirst: mapping.monthFirst);
    if (at == null) {
      rejected.add(RejectedRow(line, tr.rejDate(cell(r, mapping.date).trim()), 'date'));
      continue;
    }
    if (at.isAfter(now.add(const Duration(days: 1)))) {
      rejected.add(RejectedRow(line, tr.rejFuture, 'future'));
      continue;
    }
    int? signed;
    if (mapping.amount != null) {
      signed = parseStatementAmount(cell(r, mapping.amount));
    } else {
      final inc = cell(r, mapping.income).trim().isEmpty ? null : parseStatementAmount(cell(r, mapping.income));
      final exp = cell(r, mapping.expense).trim().isEmpty ? null : parseStatementAmount(cell(r, mapping.expense));
      if (inc != null || exp != null) signed = (inc?.abs() ?? 0) - (exp?.abs() ?? 0);
    }
    if (signed == null) {
      rejected.add(RejectedRow(line, tr.rejAmount, 'amount'));
      continue;
    }
    if (signed == 0) {
      rejected.add(RejectedRow(line, tr.rejZero, 'zero'));
      continue;
    }
    final code = _currencyIn(cell(r, currency)) ?? _currencyIn([for (final i in [mapping.amount, mapping.income, mapping.expense]) cell(r, i)].join(' '));
    if (code != null && code != currentCurrency.code) {
      rejected.add(RejectedRow(line, tr.rejCurrency(code, currentCurrency.code), 'currency'));
      continue;
    }
    final note = cell(r, mapping.note).trim();
    rows.add(StatementRow(line, at, signed, note.length > 500 ? note.substring(0, 500) : note));
  }
  return ParsedStatement(rows, rejected);
}

/// Делит строки на новые и уже загруженные. [existing] — отпечатки операций из прежних импортов. Учитывается
/// количество: две одинаковые покупки кофе в один день — две операции, если раньше была загружена одна.
({List<StatementRow> fresh, List<StatementRow> duplicates}) splitDuplicates(List<StatementRow> rows, Iterable<String> existing) {
  final left = <String, int>{};
  for (final f in existing) {
    left[f] = (left[f] ?? 0) + 1;
  }
  final fresh = <StatementRow>[], dup = <StatementRow>[];
  for (final r in rows) {
    final n = left[r.fingerprint] ?? 0;
    if (n > 0) {
      left[r.fingerprint] = n - 1;
      dup.add(r);
    } else {
      fresh.add(r);
    }
  }
  return (fresh: fresh, duplicates: dup);
}
