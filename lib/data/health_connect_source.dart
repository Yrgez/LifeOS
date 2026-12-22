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

  @override
  Future<bool> hasPermission() async {
    await _ensureConfigured();
    return await _health.hasPermissions(_types, permissions: _access) ?? false;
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

    // Запросы друг от друга не зависят — идут параллельно, а не по очереди.
    Future<Map<DateTime, double>> readKcal() async {
      // Калории — одним запросом на весь период, затем раскладываем по дням и приложениям. Приложения считают одну и ту же
      // активность каждое само: складывать их нельзя — берётся то, у которого за день записано больше.
      final byApp = <DateTime, Map<String, double>>{};
      try {
        var points = await _health.getHealthDataFromTypes(
          types: const [HealthDataType.ACTIVE_ENERGY_BURNED],
          startTime: days.first,
          endTime: now,
        );
        points = _health.removeDuplicates(points);
        for (final p in points) {
          final v = p.value;
          if (v is NumericHealthValue) {
            final key = DateTime(p.dateFrom.year, p.dateFrom.month, p.dateFrom.day);
            final day = byApp[key] ??= {};
            day[p.sourceId] = (day[p.sourceId] ?? 0) + v.numericValue.toDouble();
          }
        }
        // Диагностика: видно, отдаёт ли источник активные калории вообще.
        if (points.isEmpty) {
          AppLog.w('health', 'no active calorie records — the source app (e.g. Samsung Health) does not share them with Health Connect',
              {'days': days.length});
        } else {
          AppLog.i('health', 'active calories read', {'records': points.length, 'days': byApp.length, 'sources': points.map((p) => p.sourceName).toSet()});
        }
      } catch (e, st) {
        AppLog.e('health', 'reading active calories failed', e, st);
      }
      return {for (final e in byApp.entries) e.key: e.value.values.reduce(max)};
    }

    Future<Map<DateTime, double>> readProtein() async {
      // Белок — сумма по записям питания за день. Читаем только если доступ выдан.
      final proteinByDay = <DateTime, double>{};
      try {
        final granted = await _health.hasPermissions(_nutrition, permissions: _nutritionAccess) ?? false;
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
              if (g != null && g.isFinite) {
                final key = DateTime(p.dateFrom.year, p.dateFrom.month, p.dateFrom.day);
                proteinByDay[key] = (proteinByDay[key] ?? 0) + g;
              }
            }
          }
          AppLog.i('health', 'nutrition read', {'records': meals.length, 'daysWithProtein': proteinByDay.length});
        }
      } catch (e, st) {
        AppLog.e('health', 'reading nutrition (protein) failed', e, st);
      }
      return proteinByDay;
    }

    Future<({Map<DateTime, int> sleep, Map<DateTime, ({DateTime at, double kg})> weight})> readBody() async {
      // Сон — сеансы, отнесённые к дню пробуждения; вес — последний замер дня. Читаем, только если доступ выдан.
      var sleepByDay = <DateTime, int>{};
      final weightByDay = <DateTime, ({DateTime at, double kg})>{};
      try {
        final granted = await _health.hasPermissions(_body, permissions: _bodyAccess) ?? false;
        if (!granted) AppLog.i('health', 'sleep and weight skipped: no permission');
        if (granted) {
          var sleeps = await _health.getHealthDataFromTypes(
            types: const [HealthDataType.SLEEP_SESSION],
            startTime: days.first.subtract(const Duration(days: 1)), // ночь накануне первого дня
            endTime: now,
          );
          sleeps = _health.removeDuplicates(sleeps);
          sleepByDay = sleepByWakeDay([for (final p in sleeps) (from: p.dateFrom, to: p.dateTo)])..removeWhere((day, _) => day.isBefore(days.first));
          var ws = await _health.getHealthDataFromTypes(types: const [HealthDataType.WEIGHT], startTime: days.first, endTime: now);
          ws = _health.removeDuplicates(ws);
          for (final p in ws) {
            final v = p.value;
            if (v is NumericHealthValue) {
              final key = DateTime(p.dateFrom.year, p.dateFrom.month, p.dateFrom.day);
              final prev = weightByDay[key];
              if (prev == null || p.dateFrom.isAfter(prev.at)) weightByDay[key] = (at: p.dateFrom, kg: v.numericValue.toDouble());
            }
          }
          AppLog.i('health', 'sleep and weight read', {'sleepSessions': sleeps.length, 'sleepDays': sleepByDay.length, 'weightRecords': ws.length});
        }
      } catch (e, st) {
        AppLog.e('health', 'reading sleep and weight failed', e, st);
      }
      return (sleep: sleepByDay, weight: weightByDay);
    }

    // Шаги — агрегат платформы (корректно объединяет источники) отдельно на каждый день.
    Future<int?> readSteps(DateTime d) async {
      final interval = stepsDayInterval(d); // полные сутки, иначе запись Samsung Health на весь день делится пропорционально
      try {
        return await _health.getTotalStepsInInterval(interval.start, interval.end);
      } catch (e, st) {
        AppLog.e('health', 'reading steps failed', e, st, {'day': '${d.year}-${d.month}-${d.day}'});
        return null;
      }
    }

    final kcalF = readKcal(), proteinF = readProtein(), bodyF = readBody();
    final stepsF = Future.wait([for (final d in days) readSteps(d)]);
    final kcalByDay = await kcalF, proteinByDay = await proteinF, body = await bodyF, steps = await stepsF;
    final missing = steps.where((x) => x == null).length;
    AppLog.i('health', 'steps read', {'days': days.length, 'failedDays': missing});
    if (kDebugMode) await _logStepsDiagnostics(days.last, now, steps.last);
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
