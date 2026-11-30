/// Реестр разделов, которые можно скрыть. Чистая логика без Flutter.
///
/// Измерения (Тело, Разум, Материальное), события, процессы, цели и Хроника не скрываются — это ядро
/// концепции. Скрываются отдельные блоки, которые нужны не всем. Скрытие меняет только вид:
/// данные остаются, попадают в Хронику, экспорт и копию, Health Connect продолжает синхронизироваться.
library;

import '../l10n/l10n.dart';

class AppSection {
  final String id;
  final String title;
  final String where; // где находится — чтобы было понятно, что пропадёт
  const AppSection(this.id, this.title, this.where);
}

class Sections {
  static const weight = 'weight';
  static const workouts = 'workouts';
  static const steps = 'steps';
  static const salary = 'salary';
  static const graph = 'graph';
  static const experiments = 'experiments';
  static const checkIn = 'checkin';
  static const memory = 'memory';
  static const review = 'review';
  static const bills = 'bills';
  static const tasks = 'tasks';

  static List<AppSection> get all => [
    AppSection(workouts, tr.secWorkouts, tr.secWorkoutsHint),
    AppSection(weight, tr.secWeight, tr.secWeightHint),
    AppSection(steps, tr.secSteps, tr.secStepsHint),
    AppSection(tasks, tr.secTasks, tr.secTasksHint),
    AppSection(checkIn, tr.checkIn, tr.secCheckinHint),
    AppSection(review, tr.weekReview, tr.secReviewHint),
    AppSection(memory, tr.secOnThisDay, tr.secOnThisDayHint),
    AppSection(experiments, tr.secExperiments, tr.secExperimentsHint),
    AppSection(graph, tr.secGraph, tr.dimMind),
    AppSection(bills, tr.secBills, tr.secBillsHint),
    AppSection(salary, tr.secSalary, tr.secSalaryHint),
  ];

  static final ids = {for (final s in all) s.id};
  static bool isValid(String id) => ids.contains(id);
}
