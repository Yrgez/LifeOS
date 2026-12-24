import 'dart:async';

import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter/widgets.dart';

import '../core/app_log.dart';
import 'biometric_authenticator.dart';
import 'device_uptime.dart';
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
    Duration Function()? uptime,
  }) : _uptime = uptime ?? deviceUptime;

  final BiometricAuthenticator authenticator;
  final SecuritySettings settings;
  final ScreenSecurity? screen;

  /// Сколько приложение было в фоне, считается не по часам: их можно перевести назад и открыть приложение без запроса.
  final Duration Function() _uptime;

  bool _locked = false;
  bool _shielded = false;
  bool _authenticating = false;
  bool _expiredDuringAuth = false; // пока был открыт системный запрос, приложение пробыло в фоне дольше срока
  Duration? _backgroundAt;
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

  /// Системное «Назад» под блокировкой — выход из приложения, а не закрытие экранов под слоем блокировки
  /// (вместе с несохранённым вводом). Спрашивают раньше навигатора: [attach] вызывается до построения интерфейса.
  @override
  Future<bool> didPopRoute() async {
    if (!locked) return false;
    await SystemNavigator.pop();
    return true;
  }

  Duration? _awayFor() => _backgroundAt == null ? null : _uptime() - _backgroundAt!;

  bool _tooLong(Duration? away) => enabled && away != null && away.inSeconds >= timeoutSec;

  void onLifecycle(AppLifecycleState state) {
    // Системный запрос биометрии сам переводит приложение в inactive/paused — блокировать из-за этого нельзя:
    // разблокировка зациклилась бы. Но время в фоне считается: иначе с открытым запросом приложение можно было бы
    // оставить на часы, отменить запрос и попасть внутрь (см. [_authenticate]).
    if (_authenticating) {
      if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) _backgroundAt ??= _uptime();
      if (state == AppLifecycleState.resumed) {
        _expiredDuringAuth |= _tooLong(_awayFor());
        _backgroundAt = null;
      }
      return;
    }
    final away = _awayFor();
    // жизненный цикл — в журнал: по нему видно, где сценарий прервался (свёрнуто, вернулось, заблокировано)
    if (state != AppLifecycleState.inactive) {
      AppLog.i('app', 'lifecycle ${state.name}', {if (state == AppLifecycleState.resumed && away != null) 'awayFor': away, 'lockEnabled': enabled});
    }
    switch (state) {
      case AppLifecycleState.inactive:
        _shielded = true; // шторка: миниатюра в списке приложений снимается именно сейчас
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _shielded = true;
        _backgroundAt ??= _uptime();
        if (enabled && timeoutSec == 0 && !_locked) {
          _locked = true;
          AppLog.i('lock', 'locked on leaving the app');
        }
      case AppLifecycleState.resumed:
        _shielded = false;
        _backgroundAt = null;
        if (!_locked && _tooLong(away)) {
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
    _expiredDuringAuth = false;
    notifyListeners();
    var out = AuthOutcome.failed;
    try {
      out = await authenticator.authenticate(reason);
    } catch (e, st) {
      AppLog.e('lock', 'authentication request threw', e, st);
    }
    _authenticating = false;
    if (out != AuthOutcome.success && _expiredDuringAuth && !_locked) {
      _locked = true;
      AppLog.i('lock', 'locked: the background timeout passed while the request was open', {'timeoutSec': timeoutSec});
    }
    return out;
  }

  /// Подтверждение личности перед тем, что выносит данные из приложения или ослабляет защиту: блокировка, пройденная
  /// один раз, не должна давать это любому, кто взял открытое приложение. Блокировка выключена — не спрашивается.
  Future<AuthOutcome> confirm(String reason) async {
    if (!enabled) return AuthOutcome.success;
    if (_authenticating) return AuthOutcome.cancelled;
    final out = await _authenticate(reason);
    (out == AuthOutcome.success ? AppLog.i : AppLog.w)('lock', 'protected action ${out.name}');
    notifyListeners();
    // защиты экрана на телефоне больше нет: блокировку всё равно нечем обеспечить (см. [unlock]), а данные — человека
    return out == AuthOutcome.notAvailable ? AuthOutcome.success : out;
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
    settings.lockEnabled = value;
    if (!await settings.save()) {
      settings.lockEnabled = !value; // на экране — то, что будет после перезапуска
      _message = tr.lockNotSaved;
      notifyListeners();
      return AuthOutcome.notAvailable;
    }
    AppLog.i('lock', value ? 'lock enabled' : 'lock disabled', {'timeoutSec': timeoutSec});
    await screen?.setRecentsHidden(value);
    _locked = false;
    _backgroundAt = null;
    _message = null;
    notifyListeners();
    return AuthOutcome.success;
  }

  /// false — не записано, действует прежний срок.
  Future<bool> setTimeout(int seconds) async {
    if (!SecuritySettings.timeoutOptions.contains(seconds)) return false;
    final was = settings.lockTimeoutSec;
    settings.lockTimeoutSec = seconds;
    final ok = await settings.save();
    if (!ok) settings.lockTimeoutSec = was;
    notifyListeners();
    return ok;
  }

  /// false — не записано, действует прежнее.
  Future<bool> setScreenProtection(bool value) async {
    settings.screenProtection = value;
    final ok = await settings.save();
    if (!ok) settings.screenProtection = !value;
    await screen?.setSecure(settings.screenProtection);
    notifyListeners();
    return ok;
  }
}
