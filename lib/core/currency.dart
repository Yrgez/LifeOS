import '../l10n/l10n.dart';
import 'utils.dart';

/// Основная валюта приложения. Одна на все данные: смена валюты меняет только обозначение,
/// суммы НЕ пересчитываются (курс неизвестен — приложение ничего не запрашивает из сети).
class Currency {
  final String code;
  final String symbol;
  final String _nameRu;
  final String _nameEn;
  const Currency(this.code, this.symbol, this._nameRu, this._nameEn);

  /// Название на текущем языке.
  String get name => isRussian ? _nameRu : _nameEn;
}

const currencies = [
  Currency('RUB', '₽', 'Российский рубль', 'Russian ruble'),
  Currency('USD', '\$', 'Доллар США', 'US dollar'),
  Currency('EUR', '€', 'Евро', 'Euro'),
  Currency('GBP', '£', 'Фунт стерлингов', 'Pound sterling'),
  Currency('CNY', '¥', 'Китайский юань', 'Chinese yuan'),
  Currency('KZT', '₸', 'Казахстанский тенге', 'Kazakhstani tenge'),
  Currency('BYN', 'Br', 'Белорусский рубль', 'Belarusian ruble'),
  Currency('UAH', '₴', 'Украинская гривна', 'Ukrainian hryvnia'),
  Currency('GEL', '₾', 'Грузинский лари', 'Georgian lari'),
  Currency('AMD', '֏', 'Армянский драм', 'Armenian dram'),
  Currency('TRY', '₺', 'Турецкая лира', 'Turkish lira'),
  Currency('AED', 'AED', 'Дирхам ОАЭ', 'UAE dirham'),
];

const kDefaultCurrency = 'RUB';

Currency? currencyByCode(String code) {
  for (final c in currencies) {
    if (c.code == code) return c;
  }
  return null;
}

/// Текущая валюта для форматирования. Устанавливает контроллер ([AppController]) при загрузке и смене;
/// так формат не нужно протаскивать через каждый виджет.
Currency _current = currencies.first;
Currency get currentCurrency => _current;
set currentCurrency(Currency c) => _current = c;

/// Обозначение текущей валюты: «₽», «$»…
String get cur => _current.symbol;

/// Сумма с обозначением валюты: «1 000 ₽» по-русски, «₽1,000» / «-$500» по-английски.
/// Пробелы неразрывные: знак валюты не уходит на отдельную строку.
String fmtCur(int v) => isRussian ? '${fmtMoney(v)}\u00A0$cur' : '${v < 0 ? '-' : ''}$cur${cur.length > 1 ? '\u00A0' : ''}${fmtMoney(v.abs())}';

/// Предел одной суммы — триллион. Больше бывает только ошибка (номер счёта в колонке суммы), а сложение таких чисел
/// переполнило бы итоги.
const int kMaxAmount = 1000000000000;

// число в ячейке суммы: цифры с разделителями; точка перед ним — копейки («.50»), а не сокращение («руб.500»)
final _number = RegExp(r"(?:(?<=^|[-(+])[.,])?\d(?:[\d.,'’]*\d)?");

/// Сумма в целых единицах валюты (копейки округляются). «−1 234,56 ₽» → -1235; «1,234.56» → 1235; «500.00-» → -500.
/// null — не число, больше [kMaxAmount] или чисел несколько («10 USD (950 RUB)»): какое из них сумма, решать не нам.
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
  if (v == null || v > kMaxAmount) return null;
  final r = v.round();
  return neg ? -r : r;
}

/// Сумма из поля ввода — разбор как в выписке («1,234» по-английски — 1234, а не 1), но с буквами («3к») не угадываем: null.
int? parseAmount(String raw) => RegExp(r'\p{L}', unicode: true).hasMatch(raw) ? null : parseStatementAmount(raw);
