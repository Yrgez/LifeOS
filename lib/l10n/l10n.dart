import 'package:flutter/foundation.dart' show ValueNotifier;
import 'dart:ui' show Locale;

import 'app_localizations.dart';

export 'app_localizations.dart' show AppLocalizations, lookupAppLocalizations;

// Язык интерфейса. Тексты — в lib/l10n/app_en.arb (шаблон, основной язык) и app_ru.arb; классы создаёт gen-l10n.
// Текущий язык — глобальный, как валюта: тексты нужны и ядру (хроника, экспорт, обзор), где нет BuildContext.
// Контроллер выставляет его из данных в _syncDerived; интерфейс перерисовывается вместе с данными.

/// Языки приложения в порядке выбора.
const kLanguages = ['en', 'ru'];
const kLanguageNames = {'en': 'English', 'ru': 'Русский'};

/// Язык, если человек его не выбирал. Английский; тесты, написанные на русских текстах, ставят 'ru'
/// в test/flutter_test_config.dart.
String defaultLanguage = 'en';

String _language = 'en';
AppLocalizations _tr = lookupAppLocalizations(const Locale('en'));

/// Тексты интерфейса на текущем языке.
AppLocalizations get tr => _tr;

/// Код текущего языка ('en' или 'ru').
String get currentLanguage => _language;

/// Смена языка — для MaterialApp: системные тексты (календарь, «Назад», TalkBack) следуют за языком приложения.
final languageListenable = ValueNotifier<String>('en');

bool get isRussian => _language == 'ru';

/// Текст в кавычках языка: «…» / “…”.
String quoted(Object? s) => isRussian ? '«$s»' : '“$s”';

/// Имя кнопки вместе с тем, к чему она относится: «Удалить: Жим 90 кг». Иначе в списке программа чтения экрана называет ряд
/// одинаковых «Удалить».
String named(String action, String object) => '$action: $object';

/// [code] = null — язык не выбран: [defaultLanguage]. Неизвестный код — тоже язык по умолчанию.
void setLanguage(String? code) {
  final c = kLanguages.contains(code) ? code! : defaultLanguage;
  if (c == _language) return;
  _language = c;
  _tr = lookupAppLocalizations(Locale(c));
  languageListenable.value = c;
}
