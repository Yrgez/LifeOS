import '../models/body.dart';
import '../models/day_snapshot.dart';
import '../models/life_event.dart';
import '../models/life_process.dart';
import '../models/models.dart';
import 'utils.dart';
import 'workout_stats.dart' show dayIndex;
import '../l10n/l10n.dart';

/// «В этот день»: доказательства пройденного пути. Сравнение «тогда → сейчас» только по фактам журналов:
/// замеры веса, рекорды 1RM из подходов, снимки дней, события и начала процессов того дня.
/// Горизонт — год назад, если данных за год нет — месяц. Никаких оценок: только было и стало.

class MemoryLine {
  final String text;
  const MemoryLine(this.text);
}

class Memory {
  final int daysAgo; // 365 или 30
  final DateTime day; // день в прошлом
  final List<MemoryLine> lines;
  const Memory(this.daysAgo, this.day, this.lines);
}

/// Ближайший к [day] замер в пределах [toleranceDays] дней календаря; из одинаково близких — последний ([ws] — по времени).
WeightEntry? _weightNear(List<WeightEntry> ws, DateTime day, int toleranceDays) {
  WeightEntry? best;
  var bestDiff = toleranceDays;
  for (final w in ws) {
    final d = (dayIndex(w.at) - dayIndex(day)).abs();
    if (d <= bestDiff) {
      best = w;
      bestDiff = d;
    }
  }
  return best;
}

Memory? memoryFor({
  required DateTime now,
  required List<WeightEntry> weights,
  required List<WorkoutSet> sets,
  required Map<String, MuscleGroup> muscles,
  required Map<String, DaySnapshot> snapshots,
  required List<LifeEvent> currentEvents,
  required List<LifeProcess> processes,
}) {
  // год назад — тот же день календаря, и после високосного года
  for (final (days, day) in [(365, DateTime(now.year - 1, now.month, now.day)), (30, DateTime(now.year, now.month, now.day - 30))]) {
    final lines = <MemoryLine>[];

    final wThen = _weightNear(weights, day, 7);
    final wNow = _weightNear(weights, DateTime(now.year, now.month, now.day), 7); // старый замер — не «сейчас»
    if (wThen != null && wNow != null && !identical(wThen, wNow)) {
      lines.add(MemoryLine(tr.memWeight(fmtKg(wThen.kg), fmtDate(wThen.at), fmtKg(wNow.kg), fmtDate(wNow.at))));
    }

    // рекорды 1RM: лучший до того дня и лучший сейчас — по группам, где они выросли (до двух строк)
    final end = DateTime(day.year, day.month, day.day + 1);
    final thenBest = <String, double>{}, nowBest = <String, double>{};
    for (final s in sets) {
      final v = oneRM(s.weight, s.reps);
      if (s.at.isBefore(end)) thenBest[s.muscleId] = v > (thenBest[s.muscleId] ?? 0) ? v : thenBest[s.muscleId]!;
      nowBest[s.muscleId] = v > (nowBest[s.muscleId] ?? 0) ? v : nowBest[s.muscleId]!;
    }
    final grown = [
      for (final e in thenBest.entries)
        if ((nowBest[e.key] ?? 0) > e.value + 0.5) (id: e.key, then: e.value, now: nowBest[e.key]!),
    ]..sort((a, b) => (b.now - b.then).compareTo(a.now - a.then));
    for (final g in grown.take(2)) {
      lines.add(MemoryLine(tr.memOneRm(muscles[g.id]?.name ?? g.id, fmtOneRm(g.then), fmtOneRm(g.now))));
    }

    final snap = snapshots[dayKey(day)];
    if (snap?.steps != null) lines.add(MemoryLine(tr.memSteps(fmtMoney(snap!.steps!))));

    for (final p in processes) {
      if (dayKey(p.startedAt) == dayKey(day)) lines.add(MemoryLine(tr.memProcessStarted(p.title)));
    }
    for (final e in currentEvents) {
      if (dayKey(e.at) == dayKey(day) && e.kind != LifeEventKind.review) lines.add(MemoryLine(e.title));
    }

    if (lines.isNotEmpty) return Memory(days, day, lines.take(5).toList());
  }
  return null;
}
