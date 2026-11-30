import 'package:material_ui/material_ui.dart';

import '../core/utils.dart';
import '../models/day_snapshot.dart';
import '../models/models.dart';
import '../l10n/l10n.dart';

// Примеры данных («Примеры данных» на экране знакомства). Никогда не подставляются вместо данных человека:
// загрузка и импорт берут недостающее из чистого старта (AppData.blank).

/// Создаёт демо-мышцу. Время последней тренировки задаётся и как текущее ([lastTrainedAt]),
/// и как БАЗОВОЕ ([baseTrainedAt]): от базы отталкивается пересчёт после добавления/удаления подхода
/// (см. AppController._recomputeMuscle). Без базы удаление подхода «стирало» время тренировки,
/// а подход задним числом подменял его более старой датой.
MuscleGroup _m(
  DateTime base,
  String id,
  String name,
  int hoursAgo,
  double max,
  List<String> sets,
  List<double> hist,
) {
  final trainedAt = base.subtract(Duration(hours: hoursAgo));
  return MuscleGroup(
    id: id,
    name: name,
    recoveryHours: MuscleGroup.defaultRecoveryHours[id] ?? 48,
    lastTrainedAt: trainedAt,
    baseTrainedAt: trainedAt,
    maxWeight: max,
    lastSets: sets,
    history1RM: hist,
  );
}

/// [now] — «точка отсчёта» для времени последних тренировок (детерминированно в тестах).
Map<String, MuscleGroup> defaultMuscles({DateTime? now}) {
  final b = now ?? DateTime.now();
  return {
    'delts': _m(b, 'delts', tr.muscleDelts, 14, 36, [tr.demoSet1, tr.demoSet2], [28, 30, 32, 34, 36]),
    'chest': _m(b, 'chest', tr.muscleChest, 48, 120, [tr.demoSet3, tr.demoSet4], [95, 100, 107, 115, 120]),
    'abs': _m(b, 'abs', tr.muscleAbs, 72, 25, [tr.demoSet5], [15, 18, 20, 22, 25]),
    'biceps': _m(b, 'biceps', tr.muscleBiceps, 36, 45, [tr.demoSet6, tr.demoSet7], [35, 37, 40, 42, 45]),
    'forearms': _m(b, 'forearms', tr.muscleForearms, 120, 40, [tr.demoSet8], [30, 32, 35, 38, 40]),
    'quads': _m(b, 'quads', tr.muscleQuads, 30, 150, [tr.demoSet9, tr.demoSet10], [120, 130, 135, 142, 150]),
    'traps': _m(b, 'traps', tr.muscleTraps, 96, 110, [tr.demoSet11], [90, 95, 100, 105, 110]),
    'lats': _m(b, 'lats', tr.muscleLats, 16, 135, [tr.demoSet12], [110, 118, 125, 130, 135]),
    'triceps': _m(b, 'triceps', tr.muscleTriceps, 72, 50, [tr.demoSet13], [38, 40, 44, 47, 50]),
    'glutes': _m(b, 'glutes', tr.muscleGlutes, 40, 160, [tr.demoSet14], [130, 140, 145, 152, 160]),
    'hamstrings': _m(b, 'hamstrings', tr.muscleHamstrings, 24, 140, [tr.demoSet15], [115, 122, 128, 135, 140]),
    'calves': _m(b, 'calves', tr.muscleCalves, 80, 120, [tr.demoSet16], [95, 100, 108, 114, 120]),
  };
}

List<GlobalGoal> defaultGoals() => [
      GlobalGoal(
        id: 'g1',
        title: tr.demoGoal1,
        category: tr.demoGoal1Cat,
        checkpoints: [
          GoalCheckpoint(title: tr.demoCp1, isCompleted: true),
          GoalCheckpoint(title: tr.demoCp2, isCompleted: true),
          GoalCheckpoint(title: tr.demoCp3),
          GoalCheckpoint(title: tr.demoCp4),
        ],
      ),
      GlobalGoal(
        id: 'g2',
        title: tr.demoGoal2,
        category: tr.demoGoal2Cat,
        checkpoints: [
          GoalCheckpoint(title: tr.demoCp5, isCompleted: true),
          GoalCheckpoint(title: tr.demoCp6, isCompleted: true),
          GoalCheckpoint(title: tr.demoCp7),
          GoalCheckpoint(title: tr.demoCp8),
        ],
      ),
    ];

/// Снимки-примеры за последние 7 дней (последний — сегодня).
Map<String, DaySnapshot> defaultSnapshots({DateTime? now}) {
  final b = now ?? DateTime.now();
  const steps = [6800, 7400, 9200, 6100, 8900, 11400, 8420];
  const calories = [450, 490, 610, 380, 560, 710, 540];
  const nodes = [3, 4, 6, 7, 8, 8, 9];
  return {
    for (var i = 0; i < 7; i++)
      dayKey(DateTime(b.year, b.month, b.day - 6 + i)): DaySnapshot(
        day: dayKey(DateTime(b.year, b.month, b.day - 6 + i)),
        steps: steps[i],
        activeCalories: calories[i],
        graphNodes: nodes[i],
        netWorth: i == 6 ? 2450000 : null,
        protein: i == 6 ? 145 : null,
      ),
  };
}

List<SalaryStep> defaultSalary() => [
      const SalaryStep(year: '2023', role: 'Junior', salary: 90000),
      const SalaryStep(year: '2024', role: 'Middle', salary: 180000),
      const SalaryStep(year: '2025', role: 'Senior', salary: 280000),
      const SalaryStep(year: '2026', role: 'Lead', salary: 380000),
    ];

List<GraphNode> defaultGraphNodes() => [
      GraphNode(id: 'n_goal_salary', label: tr.demoNodeGoal500, category: 'mind', position: const Offset(0.22, 0.20)),
      GraphNode(id: 'n_salary', label: tr.catSalary, category: 'wealth', position: const Offset(0.53, 0.33)),
      GraphNode(id: 'n_capital', label: tr.netWorth, category: 'wealth', position: const Offset(0.78, 0.20)),
      GraphNode(id: 'n_cushion', label: tr.demoNodeCushion, category: 'wealth', position: const Offset(0.84, 0.46)),
      GraphNode(id: 'n_sleep', label: tr.demoNodeSleep, category: 'health', position: const Offset(0.53, 0.56)),
      GraphNode(id: 'n_goal_bench', label: tr.demoNodeBench, category: 'mind', position: const Offset(0.19, 0.75)),
      GraphNode(id: 'n_chest', label: tr.nodeChest, category: 'gym', position: const Offset(0.44, 0.86)),
      GraphNode(id: 'n_protein', label: tr.protein, category: 'health', position: const Offset(0.72, 0.74)),
      GraphNode(id: 'n_activity', label: tr.steps, category: 'health', position: const Offset(0.84, 0.90)),
    ];

List<GraphEdge> defaultGraphEdges() => [
      const GraphEdge('n_goal_salary', 'n_salary', kind: EdgeKind.supports, weight: 2),
      const GraphEdge('n_salary', 'n_capital', kind: EdgeKind.supports, weight: 3),
      const GraphEdge('n_capital', 'n_cushion', kind: EdgeKind.supports, weight: 2),
      const GraphEdge('n_goal_bench', 'n_chest', kind: EdgeKind.supports, weight: 2),
      const GraphEdge('n_chest', 'n_protein'),
      const GraphEdge('n_protein', 'n_activity'),
      const GraphEdge('n_sleep', 'n_chest', kind: EdgeKind.supports, weight: 2),
      const GraphEdge('n_sleep', 'n_salary', kind: EdgeKind.supports),
    ];

// ---------------- чистый старт (новая установка) ----------------

/// Мышцы без истории: 12 групп, ни одной тренировки, нулевые рекорды.
Map<String, MuscleGroup> blankMuscles() {
  final names = {
    'delts': tr.muscleDelts,
    'chest': tr.muscleChest,
    'abs': tr.muscleAbs,
    'biceps': tr.muscleBiceps,
    'forearms': tr.muscleForearms,
    'quads': tr.muscleQuads,
    'traps': tr.muscleTraps,
    'lats': tr.muscleLats,
    'triceps': tr.muscleTriceps,
    'glutes': tr.muscleGlutes,
    'hamstrings': tr.muscleHamstrings,
    'calves': tr.muscleCalves,
  };
  return {
    for (final e in names.entries)
      e.key: MuscleGroup(
        id: e.key,
        name: e.value,
        recoveryHours: MuscleGroup.defaultRecoveryHours[e.key] ?? 48,
        lastTrainedAt: null,
        baseTrainedAt: null,
        maxWeight: 0,
        lastSets: [],
        history1RM: [],
      ),
  };
}
