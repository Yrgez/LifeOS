import 'dart:io' show Platform;
import 'dart:math' show max;

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:health/health.dart';

import '../core/app_log.dart';
import 'health_source.dart';

/// Единственное место, которое знает о плагине `health` (pubspec: `health: ^12.0.0`).
/// Читает шаги, активные калории и белок (из записей питания) из Health Connect
/// (Samsung Health, Google Fit, часы и другие приложения пишут туда же).
/// Если API плагина изменится в новой мажорной версии — правится только этот файл.
///
/// Особенности плагина на Android, на которых легко ошибиться (HealthPlugin.kt):
/// - `sourceId` всегда пустой — приложение-источник называет только `sourceName` (имя пакета);
/// - день без записей шагов приходит нулём, а не «нет данных»;
/// - сбой чтения записей плагин глотает и отдаёт пустой список — от «записей нет» его не отличить.
class HealthConnectSource implements HealthDataSource {
  /// [health] — для тестов (подделка плагина); в приложении — настоящий.
  HealthConnectSource({Health? health}) : _health = health ?? Health();

  final Health _health;
  bool _configured = false;

  static const _types = [HealthDataType.STEPS, HealthDataType.ACTIVE_ENERGY_BURNED];
  static const _access = [HealthDataAccess.READ, HealthDataAccess.READ];

  // Питание запрашивается отдельно и необязательно: отказ не ломает шаги и калории.
  static const _nutrition = [HealthDataType.NUTRITION];
  static const _nutritionAccess = [HealthDataAccess.READ];

  // Сон и вес — тоже отдельно и необязательно (нужны READ_SLEEP и READ_WEIGHT в манифесте, см. docs/HEALTH_SETUP.md).
  static const _body = [HealthDataType.SLEEP_SESSION, HealthDataType.WEIGHT];
  static const _bodyAccess = [HealthDataAccess.READ, HealthDataAccess.READ];

  // Только Android: на iOS чтение разрешений скрыто системой, там нужна отдельная логика.
  @override
  bool get isSupported => !kIsWeb && Platform.isAndroid;

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  Future<bool> _granted(List<HealthDataType> types) async =>
      await _health.hasPermissions(types, permissions: [for (final _ in types) HealthDataAccess.READ]) ?? false;

  /// Достаточно шагов или калорий: читается то, что человек разрешил.
  @override
  Future<bool> hasPermission() async {
    await _ensureConfigured();
    for (final t in _types) {
      if (await _granted([t])) return true;
    }
    return false;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureConfigured();
    final ok = await _health.requestAuthorization(_types, permissions: _access);
    if (!ok) AppLog.w('health', 'activity permission (steps, calories) not granted by the user');
    if (ok) {
      // Второй запрос — доступ к питанию (белок). Результат не важен для подключения.
      try {
        final n = await _health.requestAuthorization(_nutrition, permissions: _nutritionAccess);
        if (!n) AppLog.w('health', 'nutrition permission (protein) not granted');
      } catch (e, st) {
        AppLog.e('health', 'nutrition permission request failed', e, st);
      }
      try {
        final b = await _health.requestAuthorization(_body, permissions: _bodyAccess);
        if (!b) AppLog.w('health', 'sleep and weight permission not granted');
      } catch (e, st) {
        AppLog.e('health', 'sleep and weight permission request failed', e, st);
      }
    }
    return ok;
  }

  @override
  Future<List<HealthDay>> readDays(DateTime from, DateTime to) async {
    await _ensureConfigured();
    final now = DateTime.now();
    final days = <DateTime>[
      for (var d = DateTime(from.year, from.month, from.day); !d.isAfter(to); d = DateTime(d.year, d.month, d.day + 1)) d,
    ];

    var stepFailures = 0;

    // Приложения записывают одно и то же каждое само (активность, приём пищи): складывать их нельзя — за день берётся
    // то приложение, у которого записано больше.
    void addTo(Map<DateTime, Map<String, double>> byApp, HealthDataPoint p, double v) {
      final day = byApp[DateTime(p.dateFrom.year, p.dateFrom.month, p.dateFrom.day)] ??= {};
      day[p.sourceName] = (day[p.sourceName] ?? 0) + v;
    }

    Map<DateTime, double> fullest(Map<DateTime, Map<String, double>> byApp) => {for (final e in byApp.entries) e.key: e.value.values.reduce(max)};

    // Запросы друг от друга не зависят — идут параллельно, а не по очереди.
    Future<Map<DateTime, double>> readKcal() async {
      // Калории — одним запросом на весь период, затем раскладываем по дням и приложениям.
      final byApp = <DateTime, Map<String, double>>{};
      try {
        if (!await _granted(const [HealthDataType.ACTIVE_ENERGY_BURNED])) {
          AppLog.i('health', 'active calories skipped: no permission');
          return const {};
        }
        var points = await _health.getHealthDataFromTypes(
          types: const [HealthDataType.ACTIVE_ENERGY_BURNED],
          startTime: days.first,
          endTime: now,
        );
        points = _health.removeDuplicates(points);
        for (final p in points) {
          final v = p.value;
          if (v is NumericHealthValue) addTo(byApp, p, v.numericValue.toDouble());
        }
        // Диагностика: видно, отдаёт ли источник активные калории вообще.
        if (points.isEmpty) {
          AppLog.w('health', 'no active calorie records: no app shares them with Health Connect, or the plugin failed to read them (it hides the error)',
              {'days': days.length});
        } else {
          AppLog.i('health', 'active calories read', {'records': points.length, 'days': byApp.length, 'sources': points.map((p) => p.sourceName).toSet()});
        }
      } catch (e, st) {
        AppLog.e('health', 'reading active calories failed', e, st);
      }
      return fullest(byApp);
    }

    Future<Map<DateTime, double>> readProtein() async {
      // Белок — по записям питания за день. Читаем только если доступ выдан.
      final byApp = <DateTime, Map<String, double>>{};
      try {
        final granted = await _granted(_nutrition);
        if (!granted) AppLog.i('health', 'protein skipped: no nutrition permission');
        if (granted) {
          var meals = await _health.getHealthDataFromTypes(
            types: const [HealthDataType.NUTRITION],
            startTime: days.first,
            endTime: now,
          );
          meals = _health.removeDuplicates(meals);
          for (final p in meals) {
            final v = p.value;
            if (v is NutritionHealthValue) {
              final g = v.protein;
              if (g != null && g.isFinite) addTo(byApp, p, g);
            }
          }
          AppLog.i('health', 'nutrition read', {'records': meals.length, 'daysWithProtein': byApp.length});
        }
      } catch (e, st) {
        AppLog.e('health', 'reading nutrition (protein) failed', e, st);
      }
      return fullest(byApp);
    }

    Future<({Map<DateTime, int> sleep, Map<DateTime, ({DateTime at, double kg})> weight})> readBody() async {
      // Сон — сеансы, отнесённые к дню пробуждения; вес — последний замер дня. Читаем, только если доступ выдан.
      var sleepByDay = <DateTime, int>{};
      final weightByDay = <DateTime, ({DateTime at, double kg})>{};
      try {
        // сон и вес разрешаются по отдельности: отказ в одном не отменяет другое
        final sleepOk = await _granted(const [HealthDataType.SLEEP_SESSION]), weightOk = await _granted(const [HealthDataType.WEIGHT]);
        if (!sleepOk || !weightOk) AppLog.i('health', 'sleep or weight skipped: no permission', {'sleep': sleepOk, 'weight': weightOk});
        var sleeps = const <HealthDataPoint>[], ws = const <HealthDataPoint>[];
        if (sleepOk) {
          sleeps = await _health.getHealthDataFromTypes(
            types: const [HealthDataType.SLEEP_SESSION],
            startTime: days.first.subtract(const Duration(days: 1)), // ночь накануне первого дня
            endTime: now,
          );
          sleeps = _health.removeDuplicates(sleeps);
          sleepByDay = sleepByWakeDay([for (final p in sleeps) (from: p.dateFrom, to: p.dateTo)])..removeWhere((day, _) => day.isBefore(days.first));
        }
        if (weightOk) {
          ws = await _health.getHealthDataFromTypes(types: const [HealthDataType.WEIGHT], startTime: days.first, endTime: now);
          ws = _health.removeDuplicates(ws);
          for (final p in ws) {
            final v = p.value;
            if (v is NumericHealthValue) {
              final key = DateTime(p.dateFrom.year, p.dateFrom.month, p.dateFrom.day);
              final prev = weightByDay[key];
              if (prev == null || p.dateFrom.isAfter(prev.at)) weightByDay[key] = (at: p.dateFrom, kg: v.numericValue.toDouble());
            }
          }
        }
        if (sleepOk || weightOk) {
          AppLog.i('health', 'sleep and weight read', {'sleepSessions': sleeps.length, 'sleepDays': sleepByDay.length, 'weightRecords': ws.length});
        }
      } catch (e, st) {
        AppLog.e('health', 'reading sleep and weight failed', e, st);
      }
      return (sleep: sleepByDay, weight: weightByDay);
    }

    // Шаги — агрегат платформы (корректно объединяет источники) отдельно на каждый день. Ноль — «записей нет»: запись
    // шагов в Health Connect — не меньше одного шага. Нулём нельзя затирать введённое вручную.
    Future<int?> readSteps(DateTime d) async {
      final interval = stepsDayInterval(d); // полные сутки, иначе запись Samsung Health на весь день делится пропорционально
      try {
        final n = await _health.getTotalStepsInInterval(interval.start, interval.end);
        if (n == null) stepFailures++;
        return n == 0 ? null : n;
      } catch (e, st) {
        stepFailures++;
        AppLog.e('health', 'reading steps failed', e, st, {'day': '${d.year}-${d.month}-${d.day}'});
        return null;
      }
    }

    final kcalF = readKcal(), proteinF = readProtein(), bodyF = readBody();
    final stepsGranted = await _granted(const [HealthDataType.STEPS]);
    if (!stepsGranted) AppLog.i('health', 'steps skipped: no permission');
    final stepsF = Future.wait([for (final d in days) stepsGranted ? readSteps(d) : Future<int?>.value()]);
    final kcalByDay = await kcalF, proteinByDay = await proteinF, body = await bodyF, steps = await stepsF;
    if (stepsGranted) AppLog.i('health', 'steps read', {'days': days.length, 'daysWithoutRecords': steps.where((x) => x == null).length - stepFailures, 'failedDays': stepFailures});
    if (kDebugMode && stepsGranted) await _logStepsDiagnostics(days.last, now, steps.last);
    return [
      for (final (i, d) in days.indexed)
        HealthDay(d,
            steps: steps[i],
            activeCalories: kcalByDay[d]?.round(),
            protein: proteinByDay[d]?.round(),
            sleepMinutes: body.sleep[d],
            weight: body.weight[d]),
    ];
  }

  /// Сверка шагов за сегодня: агрегат платформы против суммы отдельных записей (с источниками).
  /// Только в отладочной сборке: это лишний запрос всех записей шагов за день.
  Future<void> _logStepsDiagnostics(DateTime day, DateTime now, int? aggregate) async {
    try {
      var pts = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.STEPS],
        startTime: day,
        endTime: now,
      );
      pts = _health.removeDuplicates(pts);
      double sum = 0;
      final bySource = <String, double>{};
      for (final p in pts) {
        final v = p.value;
        if (v is NumericHealthValue) {
          sum += v.numericValue.toDouble();
          bySource[p.sourceName] = (bySource[p.sourceName] ?? 0) + v.numericValue.toDouble();
        }
      }
      AppLog.i('health', 'steps today: platform aggregate vs sum of records',
          {'aggregate': aggregate, 'sum': sum.round(), 'records': pts.length, 'bySource': bySource.entries.map((e) => '${e.key}:${e.value.round()}')});
    } catch (e, st) {
      AppLog.e('health', 'steps cross-check failed', e, st);
    }
  }
}
