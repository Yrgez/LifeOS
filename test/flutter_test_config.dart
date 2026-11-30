import 'dart:async';

import 'package:catenna/core/app_log.dart';
import 'package:catenna/l10n/l10n.dart';

/// Тесты написаны на русских текстах интерфейса: язык по умолчанию в них — русский.
/// Английский проверяется явно (setLanguage('en') или данные с language: 'en').
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  defaultLanguage = 'ru';
  AppLog.echo = false; // журнал диагностики проверяется через AppLog.export(), а не по консоли
  setLanguage(null);
  await testMain();
}
