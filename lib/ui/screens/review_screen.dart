import 'package:material_ui/material_ui.dart';

import '../../core/review.dart';
import '../../core/rhythm.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/day_checkin.dart';
import '../../models/life_event.dart';
import '../../models/life_process.dart';
import '../../state/app_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/event_dialog.dart';
import '../widgets/process_ui.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';
import '../widgets/section_header.dart';

/// Обзор недели: факты за 7 дней, решения по процессам и три вопроса. Приложение ничего не оценивает —
/// выводы делает человек, а обзор сохраняется событием и виден в хронике.
class ReviewScreen extends StatefulWidget {
  final AppController controller;
  const ReviewScreen({super.key, required this.controller});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  AppController get c => widget.controller;
  final _answers = [for (final _ in reviewQuestions) TextEditingController()];
  final _decisions = <String, String>{}; // процесс → новый статус; нет записи — «оставить как есть»

  @override
  void dispose() {
    for (final a in _answers) {
      a.dispose();
    }
    super.dispose();
  }

  void _save() {
    final id = c.saveWeekReview([for (final a in _answers) a.text], processDecisions: _decisions);
    if (id == null) {
      showToast(context, tr.reviewNothingToSave);
      return;
    }
    Navigator.of(context).pop();
    showToast(context, tr.reviewSaved);
  }

  @override
  Widget build(BuildContext context) {
    final f = c.weekReviewFacts;
    final b = f.breakdown;
    final checks = c.checkInSummary(7);
    final last = daysBefore(b.to, 1);
    final prev = f.previous;
    final prevChange = prev == null ? '' : parseReviewNote(prev.note)[2];
    return UnsavedGuard(
      dirty: () => _decisions.isNotEmpty || _answers.any((a) => a.text.trim().isNotEmpty),
      child: Scaffold(
      appBar: AppBar(title: ScreenTitle(tr.weekReview)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text('${fmtDate(b.from)} — ${fmtDate(last)} · ${tr.todayOngoing}', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 16),
          if (prev != null) ...[
            _Tile(
              title: tr.lastTime(fmtDate(prev.at)),
              children: [
                Text(
                  prevChange.isEmpty ? tr.noChangeDecisions : tr.youDecided(prevChange),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          _Tile(
            title: tr.factsEvents(b.total.events),
            children: [
              if (b.total.events == 0) Text(tr.noEventsThisWeek, style: _sub),
              if (b.total.events > 0) ...[
                for (final line in resourceLines(b.total)) Text(line, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in LifeDimension.all)
                      _Chip(
                        color: dimensionChartColor(d),
                        text: '${LifeDimension.labels[d]} · ${resourceLine(b.byDimension[d]!, money: false)}',
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Text(
                tr.weekBefore(resourceLine(b.previous, money: false)),
                style: _sub,
              ),
            ],
          ),
          if (checks.checked > 0) ...[
            const SizedBox(height: 12),
            _Tile(
              key: const ValueKey('review_checkins'),
              title: tr.checkinsOf(checks.checked, checks.days),
              children: [
                if (checks.rated > 0) Text(tr.ratingsLine(ratingDistribution(checks.ratings)), style: const TextStyle(fontSize: 13)),
                if (checks.tags.isNotEmpty)
                  Text(tr.tagsLine([for (final t in checks.tags.take(6)) '${t.$1} (${t.$2})'].join(', ')), style: const TextStyle(fontSize: 13)),
              ],
            ),
          ],
          if (f.processes.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Tile(
              title: tr.processes,
              children: [
                for (final line in f.processes) ...[
                  const SizedBox(height: 6),
                  Text(line.process.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  Text(
                    '${ProcessStatus.labels[line.process.status]}'
                    '${line.process.rhythm == null ? '' : ' · ${rhythmNowLabel(line.process.rhythm!, c.rhythmOf(line.process.id, count: 1).first)}'}'
                    ' · ${line.week.events == 0 ? tr.noEventsWeek : resourceLine(line.week, money: false)}',
                    style: _sub,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final opt in _options(line.process))
                        ChoiceChip(
                          key: ValueKey('decide_${line.process.id}_${opt.status ?? 'keep'}'),
                          label: Text(opt.label, semanticsLabel: named(opt.label, line.process.title)),
                          selected: _decisions[line.process.id] == opt.status,
                          onSelected: (_) => setState(() {
                            if (opt.status == null) {
                              _decisions.remove(line.process.id);
                            } else {
                              _decisions[line.process.id] = opt.status!;
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ],
          const SizedBox(height: 20),
          for (var i = 0; i < reviewQuestions.length; i++) ...[
            Heading(reviewQuestions[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextField(
              enableIMEPersonalizedLearning: false,
              key: ValueKey('review_q$i'),
              controller: _answers[i],
              minLines: 2,
              maxLines: 6,
              maxLength: 1200,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: tr.inYourWords),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          ElevatedButton(
            key: const ValueKey('review_save'),
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: _save,
            child: Text(tr.saveReview, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
      ),
    );
  }

  /// Варианты решения: «оставить» (без записи) и смены статуса, уместные для текущего.
  static List<({String label, String? status})> _options(LifeProcess p) => [
        (label: tr.keep, status: null),
        if (p.status == ProcessStatus.paused) (label: tr.resume, status: ProcessStatus.active),
        if (p.status == ProcessStatus.active) (label: tr.pause, status: ProcessStatus.paused),
        (label: tr.complete, status: ProcessStatus.completed),
        (label: tr.stop, status: ProcessStatus.stopped),
      ];
}

const _sub = TextStyle(color: AppColors.muted, fontSize: 13);

class _Tile extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Tile({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) => HeadedBlock(
    child: Container(
          padding: const EdgeInsets.all(18),
          decoration: tileDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
  );
}

class _Chip extends StatelessWidget {
  final Color color;
  final String text;
  const _Chip({required this.color, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: tileDecoration(radius: AppRadii.card, color: AppColors.field),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Flexible(child: Text(text, style: const TextStyle(color: Color(0xFFC8C8CC), fontSize: 13))),
          ],
        ),
      );
}
