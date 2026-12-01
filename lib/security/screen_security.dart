import 'package:flutter/services.dart';

import '../core/app_log.dart';

/// Защита от скриншотов и записи экрана (Android FLAG_SECURE). Нужен нативный код (docs/SECURITY_SETUP.md).
abstract class ScreenSecurity {
  Future<void> setSecure(bool secure);

  /// Без миниатюры в списке недавних (Android 13+), скриншоты при этом не запрещаются. Раньше Android 13 — ничего:
  /// там миниатюру закрывает шторка приложения.
  Future<void> setRecentsHidden(bool hidden);
}

class MethodChannelScreenSecurity implements ScreenSecurity {
  static const _channel = MethodChannel('catenna/screen_security');

  @override
  Future<void> setSecure(bool secure) async {
    try {
      await _channel.invokeMethod<void>('setSecure', secure);
    } on MissingPluginException {
      AppLog.w('lock', 'screen protection unavailable: native part is not connected', {'secure': secure});
    } on PlatformException catch (e, st) {
      AppLog.e('lock', 'screen protection call failed', e, st, {'code': e.code, 'secure': secure});
    }
  }

  @override
  Future<void> setRecentsHidden(bool hidden) async {
    try {
      await _channel.invokeMethod<void>('setRecentsHidden', hidden);
    } on MissingPluginException {
      AppLog.w('lock', 'recents thumbnail control unavailable: native part is not connected', {'hidden': hidden});
    } on PlatformException catch (e, st) {
      AppLog.e('lock', 'recents thumbnail call failed', e, st, {'code': e.code, 'hidden': hidden});
    }
  }
}

class FakeScreenSecurity implements ScreenSecurity {
  bool secure = false;
  bool recentsHidden = false;
  int calls = 0;

  @override
  Future<void> setSecure(bool value) async {
    calls++;
    secure = value;
  }

  @override
  Future<void> setRecentsHidden(bool hidden) async => recentsHidden = hidden;
}
