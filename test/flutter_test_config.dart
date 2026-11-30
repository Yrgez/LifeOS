import 'dart:async';

import 'package:catenna/l10n/l10n.dart';

/// Тесты написаны на русских текстах интерфейса: язык по умолчанию в них — русский.
/// Английский проверяется явно (setLanguage('en') или данные с language: 'en').
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  defaultLanguage = 'ru';
  setLanguage(null);
  await testMain();
}
