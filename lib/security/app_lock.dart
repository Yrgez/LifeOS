import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/app_log.dart';
import 'biometric_authenticator.dart';
import 'screen_security.dart';
import 'security_settings.dart';
import '../l10n/l10n.dart';

/// Блокировка приложения: запрос биометрии/PIN при запуске и возврате из фона, «шторка» над содержимым
/// в списке приложений. Чистая логика (без UI): жизненный цикл подаётся методом [onLifecycle].
class AppLock extends ChangeNotifier with WidgetsBindingObserver {
  AppLock({
    required this.authenticator,
    required this.settings,
    this.screen,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final BiometricAuthenticator authenticator;
  final SecuritySettings settings;
  final ScreenSecurity? screen;
  final DateTime Function() _clock;

  bool _locked = false;
  bool _shielded = false;
  bool _authenticating = false;
  DateTime? _backgroundAt;
  String? _message;

  bool get enabled => settings.lockEnabled;
  int get timeoutSec => settings.lockTimeoutSec;
  bool get screenProtection => settings.screenProtection;

  /// Приложение заблокировано: UI показывает экран разблокировки.
  bool get locked => enabled && _locked;

  /// Содержимое нужно скрыть (приложение уходит в фон): при «Скрывать содержимое» — всегда; при включённой
  /// блокировке — тоже, иначе до срока блокировки последний экран был бы виден в списке недавних без разблокировки.
  bool get shielded => (screenProtection || enabled) && _shielded && !locked;

  bool get authenticating => _authenticating;
  String? get message => _message;

  /// Холодный старт: если блокировка включена — приложение сразу заблокировано.
  void start() {
    _locked = settings.lockEnabled;
    unawaited(screen?.setSecure(settings.screenProtection));
    unawaited(screen?.setRecentsHidden(settings.lockEnabled));
  }

  void attach() => WidgetsBinding.instance.addObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => onLifecycle(state);

  void onLifecycle(AppLifecycleState state) {
    // Системный запрос биометрии сам переводит приложение в inactive/paused — на это не реагируем,
    // иначе разблокировка зацикливается.
    if (_authenticating) return;
    // жизненный цикл — в журнал: по нему видно, где сценарий прервался (свёрнуто, вернулось, заблокировано)
    if (state != AppLifecycleState.inactive) {
      final away = state == AppLifecycleState.resumed && _backgroundAt != null ? _clock().difference(_backgroundAt!) : null;
      AppLog.i('app', 'lifecycle ${state.name}', {if (away != null) 'awayFor': away, 'lockEnabled': enabled});
    }
    switch (state) {
      case AppLifecycleState.inactive:
        _shielded = true; // шторка: миниатюра в списке приложений снимается именно сейчас
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _shielded = true;
        _backgroundAt ??= _clock();
        if (enabled && timeoutSec == 0 && !_locked) {
          _locked = true;
          AppLog.i('lock', 'locked on leaving the app');
        }
      case AppLifecycleState.resumed:
        _shielded = false;
        final at = _backgroundAt;
        _backgroundAt = null;
        if (enabled && !_locked && at != null && _clock().difference(at).inSeconds >= timeoutSec) {
          _locked = true;
          AppLog.i('lock', 'locked after the background timeout', {'timeoutSec': timeoutSec});
        }
      case AppLifecycleState.detached:
        break;
    }
    notifyListeners();
  }

  /// Блокирует немедленно (кнопка «Заблокировать»).
  void lockNow() {
    if (!enabled) return;
    AppLog.i('lock', 'locked by the user');
    _locked = true;
    notifyListeners();
  }

  Future<AuthOutcome> _authenticate(String reason) async {
    _authenticating = true;
    notifyListeners();
    try {
      return await authenticator.authenticate(reason);
    } catch (e, st) {
      AppLog.e('lock', 'authentication request threw', e, st);
      return AuthOutcome.failed;
    } finally {
      _authenticating = false;
    }
  }

  /// Разблокировка. Если на устройстве больше нет защиты экрана, блокировку нечем обеспечить:
  /// приложение открывается, а блокировка отключается (иначе пользователь потерял бы доступ к своим данным).
  Future<AuthOutcome> unlock() async {
    if (!locked) return AuthOutcome.success;
    if (_authenticating) return AuthOutcome.cancelled;
    final out = await _authenticate(tr.lockUnlockReason);
    (out == AuthOutcome.success ? AppLog.i : AppLog.w)('lock', 'unlock ${out.name}');
    switch (out) {
      case AuthOutcome.success:
        _locked = false;
        _message = null;
        _backgroundAt = null;
      case AuthOutcome.notAvailable:
        _locked = false;
        settings.lockEnabled = false;
        await settings.save();
        _message = tr.lockNoScreenLock;
      case AuthOutcome.lockedOut:
        _message = tr.lockTooManyAttempts;
      case AuthOutcome.failed:
        _message = tr.lockAuthFailed;
      case AuthOutcome.cancelled:
        _message = null;
    }
    notifyListeners();
    return out;
  }

  /// Включает/выключает блокировку. В обе стороны требуется подтверждение личности: так включённую блокировку
  /// нельзя снять, просто взяв открытое приложение.
  Future<AuthOutcome> setEnabled(bool value) async {
    if (value == enabled) return AuthOutcome.success;
    if (!await authenticator.isAvailable()) {
      AppLog.w('lock', 'cannot ${value ? 'enable' : 'disable'} the lock: no device screen lock');
      _message = tr.lockSetupFirst;
      notifyListeners();
      return AuthOutcome.notAvailable;
    }
    final out = await _authenticate(value ? tr.lockConfirmEnable : tr.lockConfirmDisable);
    if (out != AuthOutcome.success) {
      AppLog.w('lock', '${value ? 'enabling' : 'disabling'} the lock not confirmed', {'outcome': out.name});
      notifyListeners();
      return out;
    }
    AppLog.i('lock', value ? 'lock enabled' : 'lock disabled', {'timeoutSec': timeoutSec});
    settings.lockEnabled = value;
    await settings.save();
    await screen?.setRecentsHidden(value);
    _locked = false;
    _backgroundAt = null;
    _message = null;
    notifyListeners();
    return AuthOutcome.success;
  }

  Future<void> setTimeout(int seconds) async {
    if (!SecuritySettings.timeoutOptions.contains(seconds)) return;
    settings.lockTimeoutSec = seconds;
    await settings.save();
    notifyListeners();
  }

  Future<void> setScreenProtection(bool value) async {
    settings.screenProtection = value;
    await settings.save();
    await screen?.setSecure(value);
    notifyListeners();
  }
}
