import 'package:material_ui/material_ui.dart';

import '../../core/chart_text.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../core/workout_stats.dart';
import '../../models/models.dart';
import '../../state/app_controller.dart';
import '../painters/chart_painters.dart';
import '../widgets/chart_semantics.dart';
import '../widgets/log_set_dialog.dart';
import '../widgets/segment_pill.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/stat_tile.dart';
import '../../l10n/l10n.dart';

/// Журнал тренировок: история подходов, прогрессия и объём нагрузки.
/// Без упражнений, шаблонов и таймеров — только то, что нужно для отслеживания прогресса.
class JournalScreen extends StatefulWidget {
  final AppController controller;
  const JournalScreen({super.key, required this.controller});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  AppController get c => widget.controller;

  bool _weekly = false; // false — 7 дней, true — 8 недель
  String _muscleFilter = 'all';
  int _shown = 40;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr.workoutLog),
        backgroundColor: AppColors.panel,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text(tr.setWord, style: const TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => showLogSetDialog(context, c, muscleId: _muscleFilter == 'all' ? null : _muscleFilter),
      ),
      body: ListenableBuilder(listenable: c, builder: (context, _) => _content()),
    );
  }

  Widget _content() {
    final now = c.now;
    final all = c.sets;
    // если выбранной мышцы больше нет в журнале (удалили все подходы) — вернуться к «Все»
    final ids = all.map((s) => s.muscleId).toSet();
    final filter = (_muscleFilter == 'all' || ids.contains(_muscleFilter)) ? _muscleFilter : 'all';
    final sets = filter == 'all' ? all : all.where((s) => s.muscleId == filter).toList();

    final vol7 = volumeInWindow(sets, now, 7);
    final volPrev7 = volumeInWindow(sets, now, 7, offsetDays: 7);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        _muscleChips(ids, filter),
        const SizedBox(height: 12),
        AdaptivePair(
          spacing: 8,
          children: [
            StatTile(
              tr.volume7,
              tr.kgValue(fmtVolume(vol7)),
              // абсолютные числа обеих недель, без процента: «−80 %» после разгрузочной недели — не вывод
              sub: volPrev7 <= 0 ? tr.lastWeekNoSets : tr.lastWeekKg(fmtVolume(volPrev7)),
            ),
            StatTile(tr.sets7, '${setsInWindow(sets, now, 7)}', sub: tr.totalN(sets.length)),
            StatTile(tr.days28, '${trainingDaysInWindow(sets, now, 28)}', sub: tr.withSets),
          ],
        ),
        const SizedBox(height: 12),
        _volumeCard(sets, now),
        const SizedBox(height: 12),
        if (filter == 'all') _distributionCard(sets, now) else _progressionCard(filter, sets),
        const SizedBox(height: 16),
        Text(tr.setHistoryCaps, style: AppText.caption),
        const SizedBox(height: 8),
        ..._history(sets),
      ],
    );
  }

  Widget _muscleChips(Set<String> ids, String filter) {
    // порядок — как в списке мышц, только те, где есть записи
    final present = [for (final e in c.muscles.entries) if (ids.contains(e.key)) e];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chip('all', tr.all, filter),
          for (final e in present) _chip(e.key, e.value.name, filter),
        ],
      ),
    );
  }

  Widget _chip(String key, String label, String filter) {
    final active = filter == key;
    return GestureDetector(
      onTap: () => setState(() {
        _muscleFilter = key;
        _shown = 40;
      }),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.accent.withValues(alpha: 0.18) : AppColors.card,
          borderRadius: BorderRadius.circular(AppRadii.small),
          border: Border.all(color: active ? AppColors.accent : Colors.white12),
        ),
        child: Text(label, style: TextStyle(color: active ? AppColors.accent : AppColors.muted, fontSize: 11, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }

  /// Строка «мышца — полоса — объём». При крупном шрифте название над полосой, а объём без фиксированной ширины:
  /// иначе «Квадрицепсы» обрезаются, а «500 кг» рвётся на две строки.
  Widget _volumeRow(String name, String volume, double ratio) {
    final large = largeText(context);
    final value = Text(volume, textAlign: TextAlign.right, style: const TextStyle(color: AppColors.muted, fontSize: 11));
    final bar = Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            borderRadius: BorderRadius.circular(AppRadii.bar),
            backgroundColor: AppColors.track,
            valueColor: const AlwaysStoppedAnimation(AppColors.bodyChart),
          ),
        ),
        const SizedBox(width: 8),
        large ? value : SizedBox(width: 54, child: value),
      ],
    );
    final label = Text(name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13));
    if (large) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [label, const SizedBox(height: 4), bar]);
    return Row(children: [SizedBox(width: 110, child: label), Expanded(child: bar)]);
  }

  Widget _volumeCard(List<WorkoutSet> sets, DateTime now) {
    final values = _weekly ? volumeLastWeeks(sets, now, 8) : volumeLastDays(sets, now, 7);
    final labels = _weekly
        ? weekLabels(now, 8)
        : List.generate(7, (i) => dayNames[now.subtract(Duration(days: 6 - i)).weekday - 1]);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: tileDecoration(radius: AppRadii.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(tr.volumeCaps, style: AppText.caption)),
              const SizedBox(width: 8),
              SegmentPill<bool>(
                options: {false: tr.days7Short, true: tr.weeks8Short},
                value: _weekly,
                onChanged: (v) => setState(() => _weekly = v),
                activeColor: AppColors.accent,
                fontSize: 11,
                segmentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ChartSemantics(
            label: tr.volumeChart(_weekly ? tr.byWeeks : tr.byDays, describeSeries(values, labels: labels)),
            child: SizedBox(
              height: 130,
              width: double.infinity,
              child: CustomPaint(painter: VolumeBarsPainter(values: values, labels: labels, color: AppColors.bodyChart)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _distributionCard(List<WorkoutSet> sets, DateTime now) {
    final byMuscle = volumeByMuscle(sets, now, 7).take(6).toList();
    final total = byMuscle.fold(0.0, (a, e) => a + e.value);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: tileDecoration(radius: AppRadii.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr.volumeSplit7, style: AppText.caption),
          const SizedBox(height: 10),
          if (byMuscle.isEmpty)
            Text(tr.noSets7, style: const TextStyle(color: AppColors.muted, fontSize: 13))
          else
            for (final e in byMuscle)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _volumeRow(
                  c.muscles[e.key]?.name ?? e.key,
                  tr.kgValue(fmtVolume(e.value)),
                  total <= 0 ? 0 : e.value / byMuscle.first.value,
                ),
              ),
        ],
      ),
    );
  }

  Widget _progressionCard(String muscleId, List<WorkoutSet> sets) {
    final m = c.muscles[muscleId];
    final series = c.progression(muscleId);
    final days = dailyStats(sets);
    final bestDay = days.isEmpty ? null : days.reduce((a, b) => a.volume >= b.volume ? a : b);
    final delta = series.length > 1 ? series.last - series.first : 0.0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: tileDecoration(radius: AppRadii.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(tr.est1rmCaps((m?.name ?? '').toUpperCase()), style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.bold))),
              Text(tr.signedKg(delta >= 0 ? '+' : '−', trimNum(round1(delta.abs()))), style: TextStyle(color: delta >= 0 ? AppColors.green : AppColors.red, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ChartSemantics(
            label: tr.est1rmChart(describeSeries(series)),
            child: SizedBox(height: 70, width: double.infinity, child: CustomPaint(painter: MiniSparklinePainter(data: series, color: AppColors.bodyChart))),
          ),
          const SizedBox(height: 8),
          Text(
            tr.recordWithNote(trimNum(m?.maxWeight ?? 0), bestDay == null ? '' : tr.bestVolumeDay(fmtVolume(bestDay.volume), shortDate(bestDay.day))),
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  List<Widget> _history(List<WorkoutSet> sets) {
    if (sets.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(child: Text(tr.journalEmpty, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
        ),
      ];
    }
    final statsByDay = {for (final d in dailyStats(sets)) dayIndex(d.day): d};
    final recent = sets.reversed.take(_shown).toList();

    final out = <Widget>[];
    int? currentDay;
    for (final s in recent) {
      final di = dayIndex(s.at);
      if (di != currentDay) {
        currentDay = di;
        final st = statsByDay[di]!;
        out.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(shortDate(st.day), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text(tr.setsKgLine(st.sets, fmtVolume(st.volume)), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            ],
          ),
        ));
      }
      out.add(_setTile(s));
    }
    if (sets.length > _shown) {
      out.add(TextButton(onPressed: () => setState(() => _shown += 40), child: Text(tr.showMore(sets.length - _shown))));
    }
    return out;
  }

  Widget _setTile(WorkoutSet s) {
    final m = c.muscles[s.muscleId];
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: tileDecoration(radius: AppRadii.card),
      child: Row(
        children: [
          CircleAvatar(radius: 4, backgroundColor: m == null ? Colors.white24 : AppColors.recovery(m.recoveryAt(c.now))),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m?.name ?? s.muscleId, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(
                  tr.setRow(trimNum(s.weight), s.reps, fmtVolume(s.volume), trimNum(s.estimated1RM)),
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.muted, size: 18),
            tooltip: tr.setDelete,
            onPressed: () {
              final removed = c.deleteSet(s.id);
              if (removed == null) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(tr.setDeleted),
                  action: SnackBarAction(label: tr.undo, onPressed: () => c.restoreSet(removed)),
                ));
            },
          ),
        ],
      ),
    );
  }
}
