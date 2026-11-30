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
String fmtCur(int v) => isRussian ? '${fmtMoney(v)} $cur' : '${v < 0 ? '-' : ''}$cur${cur.length > 1 ? ' ' : ''}${fmtMoney(v.abs())}';
