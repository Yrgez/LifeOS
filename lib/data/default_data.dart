import 'package:material_ui/material_ui.dart';

import '../core/utils.dart';
import '../models/day_snapshot.dart';
import '../models/models.dart';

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
    'delts': _m(b, 'delts', 'Дельтовидные', 14, 36, ['14кг × 15', '16кг × 12'], [28, 30, 32, 34, 36]),
    'chest': _m(b, 'chest', 'Грудные мышцы', 48, 120, ['80кг × 12', '100кг × 6'], [95, 100, 107, 115, 120]),
    'abs': _m(b, 'abs', 'Пресс и Кор', 72, 25, ['Скручивания +15кг × 20'], [15, 18, 20, 22, 25]),
    'biceps': _m(b, 'biceps', 'Бицепс', 36, 45, ['35кг × 10', '40кг × 8'], [35, 37, 40, 42, 45]),
    'forearms': _m(b, 'forearms', 'Предплечья', 120, 40, ['Хват 40кг × 40с'], [30, 32, 35, 38, 40]),
    'quads': _m(b, 'quads', 'Квадрицепсы', 30, 150, ['100кг × 10', '120кг × 8'], [120, 130, 135, 142, 150]),
    'traps': _m(b, 'traps', 'Трапеции', 96, 110, ['Шраги 90кг × 12'], [90, 95, 100, 105, 110]),
    'lats': _m(b, 'lats', 'Широчайшие спины', 16, 135, ['Подтягивания +20кг × 6'], [110, 118, 125, 130, 135]),
    'triceps': _m(b, 'triceps', 'Трицепс', 72, 50, ['Французский жим 45кг × 8'], [38, 40, 44, 47, 50]),
    'glutes': _m(b, 'glutes', 'Ягодичные', 40, 160, ['Мостик 140кг × 10'], [130, 140, 145, 152, 160]),
    'hamstrings': _m(b, 'hamstrings', 'Бицепс бедра', 24, 140, ['Мертвая тяга 120кг × 8'], [115, 122, 128, 135, 140]),
    'calves': _m(b, 'calves', 'Икроножные', 80, 120, ['Подъемы 100кг × 15'], [95, 100, 108, 114, 120]),
  };
}

List<GlobalGoal> defaultGoals() => [
      GlobalGoal(
        id: 'g1',
        title: 'Карьерный левел-ап: доход 500 000 ₽ / мес',
        category: 'Карьера и Финансы',
        checkpoints: [
          GoalCheckpoint(title: 'Пройти аудит навыков и System Design', isCompleted: true),
          GoalCheckpoint(title: 'Грейд Lead / Head (ЗП 380 000 ₽)', isCompleted: true),
          GoalCheckpoint(title: 'Запустить 2-й поток дохода (консалтинг)'),
          GoalCheckpoint(title: 'Оффер на 500к+ с бонусами'),
        ],
      ),
      GlobalGoal(
        id: 'g2',
        title: 'Спорт: Жим 100 кг и Полумарафон',
        category: 'Спорт и Тело',
        checkpoints: [
          GoalCheckpoint(title: 'Жим 90 кг на 5 повторов', isCompleted: true),
          GoalCheckpoint(title: 'Пробежать 10 км без остановки', isCompleted: true),
          GoalCheckpoint(title: 'Жим 100 кг на 1 раз'),
          GoalCheckpoint(title: 'Финиш полумарафона (21.1 км)'),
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
      GraphNode(id: 'n_goal_salary', label: 'Цель: 500к', category: 'mind', position: const Offset(0.22, 0.20)),
      GraphNode(id: 'n_salary', label: 'Зарплата', category: 'wealth', position: const Offset(0.53, 0.33)),
      GraphNode(id: 'n_capital', label: 'Капитал', category: 'wealth', position: const Offset(0.78, 0.20)),
      GraphNode(id: 'n_cushion', label: 'Подушка 1М', category: 'wealth', position: const Offset(0.84, 0.46)),
      GraphNode(id: 'n_sleep', label: 'Сон / Отдых', category: 'health', position: const Offset(0.53, 0.56)),
      GraphNode(id: 'n_goal_bench', label: 'Цель: Жим 100', category: 'mind', position: const Offset(0.19, 0.75)),
      GraphNode(id: 'n_chest', label: 'Грудь', category: 'gym', position: const Offset(0.44, 0.86)),
      GraphNode(id: 'n_protein', label: 'Белок', category: 'health', position: const Offset(0.72, 0.74)),
      GraphNode(id: 'n_activity', label: 'Шаги', category: 'health', position: const Offset(0.84, 0.90)),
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
  const names = {
    'delts': 'Дельтовидные',
    'chest': 'Грудные мышцы',
    'abs': 'Пресс и Кор',
    'biceps': 'Бицепс',
    'forearms': 'Предплечья',
    'quads': 'Квадрицепсы',
    'traps': 'Трапеции',
    'lats': 'Широчайшие спины',
    'triceps': 'Трицепс',
    'glutes': 'Ягодичные',
    'hamstrings': 'Бицепс бедра',
    'calves': 'Икроножные',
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
