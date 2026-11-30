import 'package:flutter/services.dart';

import '../core/app_log.dart';

/// Защита от скриншотов и записи экрана (Android FLAG_SECURE). Нужен нативный код (docs/SECURITY_SETUP.md).
abstract class ScreenSecurity {
  Future<void> setSecure(bool secure);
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
}

class FakeScreenSecurity implements ScreenSecurity {
  bool secure = false;
  int calls = 0;

  @override
  Future<void> setSecure(bool value) async {
    calls++;
    secure = value;
  }
}
