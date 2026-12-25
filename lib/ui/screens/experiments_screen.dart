import 'package:material_ui/material_ui.dart';

import '../../core/chart_text.dart';
import '../../core/experiments.dart';
import '../../core/life_events.dart' show energyDistribution;
import '../theme.dart';
import '../../core/utils.dart';
import '../../core/workout_stats.dart' show dayIndex;
import '../../models/day_checkin.dart';
import '../../models/experiment.dart';
import '../../models/life_process.dart';
import '../../state/app_controller.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/chart_semantics.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_dialog.dart';
import '../widgets/input_sheet.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';
import '../widgets/section_header.dart';

/// Эксперименты: «что будет, если я поменяю X» — период до и период после рядом, без вердиктов.
class ExperimentsScreen extends StatelessWidget {
  final AppController controller;
  const ExperimentsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(tr.secExperiments), backgroundColor: AppColors.panel, elevation: 0),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add_experiment'),
        tooltip: tr.experimentNew,
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NewExperimentScreen(controller: c))),
        icon: const Icon(Icons.add),
        label: Text(tr.experiment, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final list = c.experiments;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Text(
                tr.experimentsIntro,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(tr.experimentsEmpty, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
                ),
              for (final x in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: AppColors.card,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.tile), side: const BorderSide(color: AppColors.border)),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: ValueKey('exp_${x.id}'),
                      title: Text(x.title),
                      subtitle: Text('${ExperimentMetric.labels[x.metric]} · ${experimentStage(x, c.now)}', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ExperimentScreen(controller: c, id: x.id))),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// «Начнётся 12.11», «день 3 из 14», «завершён 20.11».
String experimentStage(Experiment x, DateTime now) {
  if (now.isBefore(x.startedAt)) return tr.startsOn(fmtDate(x.startedAt));
  if (x.isFinished(now)) return tr.endedOn(fmtDate(x.end.subtract(const Duration(hours: 12))));
  final day = dayIndex(now) - dayIndex(x.startedAt) + 1;
  return tr.dayOfDays(day.clamp(1, x.days), x.days);
}

String fmtExperimentValue(String metric, num v) => switch (metric) {
      ExperimentMetric.steps => fmtMoney(v.round()),
      ExperimentMetric.sleep => fmtMinutes(v.round()),
      ExperimentMetric.protein => tr.gramsValue(v.round()),
      ExperimentMetric.calories => tr.kcalValue(v.round()),
      ExperimentMetric.weight => fmtKg(v.toDouble()),
      _ => fmtDec(v.toDouble()),
    };

// ---------------- создание ----------------

class NewExperimentScreen extends StatefulWidget {
  final AppController controller;
  const NewExperimentScreen({super.key, required this.controller});

  @override
  State<NewExperimentScreen> createState() => _NewExperimentScreenState();
}

class _NewExperimentScreenState extends State<NewExperimentScreen> with InputErrors {
  final _title = TextEditingController();
  final _hypothesis = TextEditingController();
  String _metric = ExperimentMetric.sleep;
  String? _processId;
  int _days = 14;
  late DateTime _start;

  @override
  void initState() {
    super.initState();
    final n = widget.controller.now;
    _start = DateTime(n.year, n.month, n.day);
  }

  @override
  void dispose() {
    _title.dispose();
    _hypothesis.dispose();
    super.dispose();
  }

  bool get _dirty => _title.text.trim().isNotEmpty || _hypothesis.text.trim().isNotEmpty;

  Future<void> _pickStart() async {
    final n = widget.controller.now;
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(n.year, n.month, n.day - Experiment.maxDays),
      lastDate: DateTime(n.year, n.month, n.day + 30),
    );
    if (d != null) setState(() => _start = d);
  }

  void _save() {
    if (!passes({
      'title': checkFilled(_title.text.trim()),
      'process': _metric == ExperimentMetric.process && _processId == null ? tr.chooseProcess : null,
    })) {
      return;
    }
    final id = widget.controller.addExperiment(
      title: _title.text,
      hypothesis: _hypothesis.text,
      metric: _metric,
      processId: _processId,
      startedAt: _start,
      days: _days,
    );
    if (id == null) {
      showToast(context, tr.experimentNotSaved);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final processes = [for (final p in widget.controller.processes) if (p.status != ProcessStatus.stopped) p];
    return UnsavedGuard(
      dirty: () => _dirty,
      child: Scaffold(
      appBar: AppBar(title: ScreenTitle(tr.experimentNew), backgroundColor: AppColors.panel, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KeyedSubtree(
            key: anchor('title'),
            child: LabeledField(
              tr.experimentChange,
              (label) => TextField(
                enableIMEPersonalizedLearning: false,
                key: const ValueKey('exp_title'),
                controller: _title,
                autofocus: true,
                maxLength: Experiment.maxText,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: label, helperText: tr.experimentChangeHint, errorText: errors['title']),
                onChanged: (_) => fixing('title'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          LabeledField(
            tr.experimentExpect,
            (label) => TextField(
              enableIMEPersonalizedLearning: false,
              key: const ValueKey('exp_hypothesis'),
              controller: _hypothesis,
              maxLength: Experiment.maxText,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: label, helperText: tr.experimentExpectHint),
            ),
          ),
          const SizedBox(height: 16),
          Heading(tr.whatToTrack),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final m in ExperimentMetric.all)
                TitleChip(
                  ExperimentMetric.labels[m]!,
                  key: ValueKey('metric_$m'),
                                    selected: _metric == m,
                  onSelected: (_) => setState(() => _metric = m),
                ),
            ],
          ),
          if (_metric == ExperimentMetric.process) ...[
            const SizedBox(height: 8),
            if (processes.isEmpty)
              Text(tr.noProcessesYet, style: const TextStyle(color: AppColors.muted, fontSize: 13))
            else
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final p in processes)
                    TitleChip(
                      p.title,
                                            selected: _processId == p.id,
                      onSelected: (_) {
                        _processId = p.id;
                        fixing('process');
                      },
                    ),
                ],
              ),
            FieldError(errors['process'], key: anchor('process')),
          ],
          const SizedBox(height: 16),
          Heading(tr.datesCaption),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: _pickStart,
            icon: const Icon(Icons.event, size: 16),
            label: Text(tr.startOn(fmtDate(_start))),
          ),
          const SizedBox(height: 12),
          LabeledDropdown(
            label: tr.duration,
            value: '$_days',
            items: {for (final d in const [7, 14, 21, 30, 60, 90]) '$d': tr.daysCount(d)},
            onChanged: (v) => setState(() => _days = int.parse(v)),
          ),
          const SizedBox(height: 6),
          Text(
            tr.experimentCompareHelp(_days, fmtDate(_start)),
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('exp_save'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.black),
            onPressed: _save,
            child: Text(tr.start),
          ),
        ],
      ),
      ),
    );
  }
}


// ---------------- карточка эксперимента ----------------

class ExperimentScreen extends StatefulWidget {
  final AppController controller;
  final String id;
  const ExperimentScreen({super.key, required this.controller, required this.id});

  @override
  State<ExperimentScreen> createState() => _ExperimentScreenState();
}

class _ExperimentScreenState extends State<ExperimentScreen> {
  AppController get c => widget.controller;
  late final TextEditingController _conclusion = TextEditingController(text: c.experimentById(widget.id)?.conclusion ?? '');

  @override
  void dispose() {
    _conclusion.dispose();
    super.dispose();
  }

  Future<void> _remove() async {
    final ok = await confirmDialog(context,
        title: tr.experimentDeleteQ, message: tr.experimentDeleteMsg, confirmLabel: tr.delete, danger: true);
    if (!ok || !mounted) return;
    c.removeExperiment(widget.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final x = c.experimentById(widget.id);
        if (x == null) return const Scaffold(body: SizedBox.shrink());
        final r = c.experimentResultOf(x);
        final now = c.now;
        return UnsavedGuard(
          dirty: () => _conclusion.text.trim() != (c.experimentById(widget.id)?.conclusion ?? '').trim(),
          child: Scaffold(
          appBar: AppBar(
            title: ScreenTitle(tr.experiment),
            backgroundColor: AppColors.panel,
            elevation: 0,
            actions: [IconButton(tooltip: tr.delete, icon: const Icon(Icons.delete_outline), onPressed: _remove)],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Heading(x.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              if (x.hypothesis.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(tr.expectation(x.hypothesis), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
              const SizedBox(height: 4),
              Text(
                '${ExperimentMetric.labels[x.metric]}'
                '${x.processId == null ? '' : ' ${quoted(c.processById(x.processId!)?.title ?? tr.processDeleted)}'} · ${experimentStage(x, now)}',
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              _comparison(x, r),
              const SizedBox(height: 16),
              Heading(tr.yourConclusion),
              TextField(
                enableIMEPersonalizedLearning: false,
                key: const ValueKey('exp_conclusion'),
                controller: _conclusion,
                maxLines: null,
                maxLength: 2000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: tr.conclusionHint),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton(
                    key: const ValueKey('exp_save_conclusion'),
                    onPressed: () {
                      if (c.updateExperimentText(x.id, conclusion: _conclusion.text)) showToast(context, tr.conclusionSaved);
                    },
                    child: Text(tr.saveConclusion),
                  ),
                  if (!x.isFinished(now) && !now.isBefore(x.startedAt))
                    TextButton(
                      key: const ValueKey('exp_end'),
                      onPressed: () {
                        if (c.endExperiment(x.id)) showToast(context, tr.experimentEnded, action: tr.undo, onAction: () => c.resumeExperiment(x.id));
                      },
                      child: Text(tr.endToday),
                    ),
                ],
              ),
            ],
          ),
          ),
        );
      },
    );
  }

  Widget _comparison(Experiment x, ExperimentResult r) {
    final sides = [(tr.before, r.before), if (r.after != null) (tr.after, r.after!)];
    final daily = ExperimentMetric.isDaily(x.metric);
    final thin = (daily && sides.any((s) => s.$2.values.length < kExperimentMinDays)) ||
        (x.metric == ExperimentMetric.dayRating && sides.any((s) => s.$2.ratedDays < kExperimentMinDays));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: tileDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdaptivePair(
            children: [
              for (final s in sides) MergeSemantics(child: _side(x, s.$1, s.$2)), // стороны рядом: иначе «До, После», потом числа вперемешку
              if (r.after == null) Text(tr.afterStarts(fmtDate(x.startedAt)), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ],
          ),
          if (daily && sides.any((s) => s.$2.values.isNotEmpty)) ...[
            const SizedBox(height: 12),
            ChartSemantics(
              label: tr.valuesByDay([for (final s in sides) '${s.$1}: ${describeSeries(s.$2.values)}'].join('. ')),
              child: SizedBox(
                height: 18.0 * sides.length + 8,
                child: CustomPaint(painter: _StripPainter([for (final s in sides) s.$2.values])),
              ),
            ),
            Text(tr.eachPointDay, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ],
          if (sides.any((s) => s.$2.skipsToday)) ...[
            const SizedBox(height: 8),
            Text(tr.experimentTodayLater, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
          if (thin) ...[
            const SizedBox(height: 8),
            Text(
              tr.tooFewDays(kExperimentMinDays),
              style: const TextStyle(color: AppColors.text, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _side(Experiment x, String label, ExperimentSide s) {
    const muted = TextStyle(color: AppColors.muted, fontSize: 13);
    // первый день ещё идёт — полных дней нет, и периода пока нет
    final range = s.days == 0 ? fmtDate(s.from) : '${fmtDate(s.from)} – ${fmtDate(s.to.subtract(const Duration(hours: 12)))}';
    if (ExperimentMetric.isDaily(x.metric)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption),
          Text(range, style: muted),
          const SizedBox(height: 6),
          Text(s.median == null ? '—' : fmtExperimentValue(x.metric, s.median!), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          Text(tr.medianByDay, style: muted),
          if (s.min != null && s.min != s.max) Text(tr.fromTo(fmtExperimentValue(x.metric, s.min!), fmtExperimentValue(x.metric, s.max!)), style: muted),
          Text(tr.daysWithData(s.values.length, s.days), style: muted),
        ],
      );
    }
    if (x.metric == ExperimentMetric.dayRating) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption),
          Text(range, style: muted),
          const SizedBox(height: 6),
          Text(s.ratedDays == 0 ? '—' : ratingDistribution(s.ratings!), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Text(tr.daysRated(s.ratedDays, s.days), style: muted),
        ],
      );
    }
    final e = s.events!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption),
        Text(range, style: muted),
        const SizedBox(height: 6),
        if (x.metric == ExperimentMetric.energy) ...[
          Text(e.energyKnown == 0 ? '—' : energyDistribution(e.energy),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Text(tr.ratingsOfEvents(e.energyKnown, e.events), style: muted),
        ] else ...[
          Text(tr.eventsCount(e.events), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          Text(tr.daysWithEvents(s.daysWithEvents, s.days), style: muted),
          if (e.minutesKnown > 0) Text(tr.timeWithSpec(fmtMinutes(e.minutes), e.minutesKnown == e.events ? '' : tr.specifiedIn(e.minutesKnown)), style: muted),
        ],
      ],
    );
  }
}

/// Точки значений по дням: строка на период, общая шкала. Подписи — в тексте выше.
class _StripPainter extends CustomPainter {
  final List<List<num>> rows;
  _StripPainter(this.rows);

  @override
  void paint(Canvas canvas, Size size) {
    final all = [for (final r in rows) ...r];
    if (all.isEmpty) return;
    final lo = all.reduce((a, b) => a < b ? a : b).toDouble(), hi = all.reduce((a, b) => a > b ? a : b).toDouble();
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    final line = Paint()..color = AppColors.border;
    for (var i = 0; i < rows.length; i++) {
      final y = 9.0 + i * 18;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
      final dot = Paint()..color = (i == 0 ? AppColors.muted : AppColors.text).withValues(alpha: 0.75);
      for (final v in rows[i]) {
        canvas.drawCircle(Offset(4 + (v - lo) / span * (size.width - 8), y), 3.5, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) => old.rows != rows;
}
