part of '../app_controller.dart';

/// Health Connect: подключение, синхронизация шагов, калорий, сна и веса за прошедшие дни, автосинхронизация.
extension HealthOps on AppController {
  /// Запрашивает разрешения и включает автосинхронизацию.
  Future<HealthSyncStatus> connectHealth() async {
    final h = _health;
    if (h == null || !h.isSupported) {
      AppLog.w('health', 'connect refused: Health Connect is not supported here');
      return HealthSyncStatus.unsupported;
    }
    if (_syncing) return HealthSyncStatus.busy;
    try {
      AppLog.i('health', 'connect: requesting permissions');
      final granted = await h.requestPermission();
      if (!granted) {
        AppLog.w('health', 'connect: permission denied by the user');
        _healthMessage = tr.healthDenied;
        _notify();
        return HealthSyncStatus.permissionDenied;
      }
    } catch (e, st) {
      AppLog.e('health', 'permission request failed (is Health Connect installed?)', e, st);
      _healthMessage = tr.healthRequestFailed;
      _notify();
      return HealthSyncStatus.failed;
    }
    _commit(() => _d.healthEnabled = true); // сохраняется сразу: даже если первая синхронизация не удастся
    return syncHealth();
  }

  /// Выключает автосинхронизацию (разрешение в системе остаётся; отозвать — в настройках Health Connect).
  void disconnectHealth() {
    AppLog.i('health', 'sync turned off by the user');
    _healthMessage = null;
    _commit(() => _d.healthEnabled = false);
  }

  /// Читает последние 7 дней из источника: шаги и калории (сегодня и прошлые дни), сон, вес; белок —
  /// только если источник дал больше нуля (иначе остаётся ручной ввод).
  Future<HealthSyncStatus> syncHealth() async {
    final h = _health;
    if (h == null || !h.isSupported) return HealthSyncStatus.unsupported;
    if (_syncing) return HealthSyncStatus.busy;
    _syncing = true;
    _healthMessage = null;
    _notify();
    final sw = Stopwatch()..start();
    try {
      if (!await h.hasPermission()) {
        AppLog.w('health', 'sync stopped: access was revoked — automatic sync turned off');
        _d.healthEnabled = false;
        _healthMessage = tr.healthNoAccess;
        _commit(() {});
        return HealthSyncStatus.permissionDenied;
      }
      final now = _clock();
      final today = dateOnly(now);
      final days = await h.readDays(DateTime(today.year, today.month, today.day - 6), today);

      _commit(() {
        for (final d in days) {
          if (d.day.isAfter(today) || dayIndex(today) - dayIndex(d.day) > 6) continue;
          final protein = (d.protein ?? 0) > 0 ? d.protein : null;
          // «сегодня» — день счётчиков сейчас, а не когда началось чтение: за это время могла пройти полночь
          if (dayKey(d.day) != _d.lastDay) {
            _recordPastActivity(d.day, steps: d.steps, calories: d.activeCalories, protein: protein, sleep: d.sleepMinutes);
          } else {
            if (d.steps != null) _d.dailySteps = d.steps!;
            if (d.activeCalories != null) _d.activeCalories = d.activeCalories!;
            if (protein != null) _d.proteinGrams = protein;
            _touchToday(activitySource: d.steps != null || d.activeCalories != null ? 'health' : null); // иначе числа — прежние, ручные
            if (d.sleepMinutes != null) _recordPastActivity(d.day, sleep: d.sleepMinutes);
          }
          if (d.weight case final w?) _recordHealthWeight(w.at, w.kg);
        }
        _d.lastHealthSyncMs = now.millisecondsSinceEpoch;
      });
      AppLog.i('health', 'sync done', {
        'days': days.length,
        'daysWithSteps': days.where((d) => d.steps != null).length,
        'daysWithKcal': days.where((d) => d.activeCalories != null).length,
        'daysWithSleep': days.where((d) => d.sleepMinutes != null).length,
        'weights': days.where((d) => d.weight != null).length,
        'ms': sw.elapsedMilliseconds,
      });
      return HealthSyncStatus.ok;
    } catch (e, st) {
      AppLog.e('health', 'sync failed', e, st);
      _healthMessage = tr.healthReadFailed;
      return HealthSyncStatus.failed;
    } finally {
      _syncing = false;
      _notify();
    }
  }

  /// Тихая синхронизация при запуске и возврате в приложение (не чаще раза в 2 минуты).
  void _autoSyncHealth() {
    if (!_d.healthEnabled || !healthSupported) return;
    final last = _d.lastHealthSyncMs;
    final ago = last == null ? null : _clock().millisecondsSinceEpoch - last;
    if (ago != null && ago >= 0 && ago < 120000) return; // отметка «из будущего» (часы переводили) — не повод ждать
    unawaited(syncHealth());
  }
}
