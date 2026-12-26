import 'package:flutter/services.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import '../core/app_log.dart';
import 'biometric_authenticator.dart';

/// Единственный файл, который знает о плагине `local_auth` (pubspec: `local_auth: ^2.3.0`).
class LocalAuthAuthenticator implements BiometricAuthenticator {
  /// [auth] — для тестов (подделка плагина); в приложении — настоящий.
  LocalAuthAuthenticator({LocalAuthentication? auth}) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (e, st) {
      AppLog.e('lock', 'could not check device support for authentication', e, st);
      return false;
    }
  }

  Future<bool> _protectionGone() async {
    try {
      return !await _auth.isDeviceSupported();
    } catch (e, st) {
      AppLog.e('lock', 'could not check device support for authentication', e, st);
      return false; // не узнали — значит, не открываем
    }
  }

  @override
  Future<AuthOutcome> authenticate(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // свои подписи плагина — по-английски («Authentication required»): в окне остаются название приложения и причина запроса
        authMessages: const [AndroidAuthMessages(signInTitle: 'Catenna', biometricHint: '')],
        // biometricOnly: false — допускается PIN/пароль устройства: иначе без биометрии вход невозможен
        // useErrorDialogs: false — вместо английского окна плагина код ошибки, который приложение объясняет само
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true, useErrorDialogs: false),
      );
      return ok ? AuthOutcome.success : AuthOutcome.cancelled;
    } on PlatformException catch (e, st) {
      switch (e.code) {
        case auth_error.notAvailable:
        case auth_error.notEnrolled:
        case auth_error.passcodeNotSet:
          // Тот же код приходит и при временном сбое датчика. «Защиты нет» снимает блокировку, поэтому ответ
          // перепроверяется: пока на телефоне есть PIN или биометрия, это отказ, и приложение остаётся закрытым.
          final gone = await _protectionGone();
          AppLog.w('lock', 'authentication not available on the device', {'code': e.code, 'deviceProtected': !gone});
          return gone ? AuthOutcome.notAvailable : AuthOutcome.failed;
        case auth_error.lockedOut:
        case auth_error.permanentlyLockedOut:
          AppLog.w('lock', 'authentication locked out by the system', {'code': e.code});
          return AuthOutcome.lockedOut;
        default:
          AppLog.e('lock', 'authentication error', e, st, {'code': e.code});
          return AuthOutcome.failed;
      }
    } catch (e, st) {
      AppLog.e('lock', 'unexpected authentication error', e, st);
      return AuthOutcome.failed;
    }
  }
}
