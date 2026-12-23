import 'package:material_ui/material_ui.dart';

import '../../core/life_events.dart';
import '../../core/resource_stats.dart' show periodBounds;
import '../../core/currency.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/life_event.dart';
import '../../state/app_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/event_dialog.dart';
import '../widgets/process_ui.dart';
import '../widgets/toast.dart';
import '../widgets/task_ui.dart';
import '../../l10n/l10n.dart';

/// Журнал событий жизни: факты по измерениям BODY / MIND / MATERIAL, их ресурсы и версии.
/// С [processId] — экран процесса: шапка процесса и только его события.
/// С [goalId] — события цели (напрямую и через её процессы). С [kind] — только события этого вида (вехи).
class EventsScreen extends StatefulWidget {
  final AppController controller;
  final String? processId;
  final String? goalId;
  final String? kind;
  const EventsScreen({super.key, required this.controller, this.processId, this.goalId, this.kind});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  AppController get c => widget.controller;

  String? _dimension; // null — все измерения
  int _shown = 50;

  Future<void> _add() async {
    if (c.eventsFull) {
      showToast(context, tr.eventsFull);
      return;
    }
    final d = await showEventDialog(
      context,
      now: c.now,
      goals: c.goalChoices(),
      processes: c.processes,
      presetDimension: _dimension,
      presetProcessId: widget.processId,
      presetGoalId: widget.goalId,
      presetKind: widget.kind,
    );
    if (d == null || !mounted) return;
    final id = c.addEvent(
      title: d.title,
      dimensions: d.dimensions,
      kind: d.kind,
      at: d.at,
      note: d.note,
      cost: d.cost,
      goalIds: d.goalIds,
      processIds: d.processIds,
    );
    showToast(context, id == null ? tr.eventNotSaved : tr.eventSaved);
  }

  Future<void> _revise(LifeEvent e) async {
    final d = await showEventDialog(context, now: c.now, goals: c.goalChoices(e.goalIds), processes: c.processes, initial: e);
    if (d == null || !mounted) return;
    final id = c.reviseEvent(
      e.id,
      title: d.title,
      dimensions: d.dimensions,
      kind: d.kind,
      at: d.at,
      note: d.note,
      cost: d.cost,
      goalIds: d.goalIds,
      processIds: d.processIds,
    );
    showToast(context, id == null ? tr.versionNotSaved : tr.versionSaved);
  }

  void _repeat(LifeEvent e) {
    final id = c.repeatEvent(e.id);
    showToast(context, id == null ? tr.repeatFailed : tr.repeatDone);
  }

  void _void(LifeEvent e) {
    if (!c.voidEvent(e.id)) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr.eventVoided),
      action: SnackBarAction(label: tr.restore, onPressed: () => c.unvoidEvent(e.id)),
    ));
  }

  Future<void> _purge(LifeEvent e) async {
    final versions = c.eventRevisions(e.id).length;
    final ok = await confirmDialog(
      context,
      title: tr.deleteForeverQ,
      message: tr.eventDeleteMsg(e.title, versions > 1 ? tr.andAllVersions(versions) : ''),
      confirmLabel: tr.delete,
      danger: true,
    );
    if (ok && mounted) c.purgeEvent(e.id);
  }

  void _showHistory(LifeEvent e) {
    final chain = c.eventRevisions(e.id);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(tr.aboutRecord, style: const TextStyle(fontSize: 16)),
        content: SizedBox(
          width: 420,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (var i = 0; i < chain.length; i++)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${i + 1}. ${chain[i].title}', style: const TextStyle(fontSize: 13)),
                  subtitle: Text(
                    '${tr.versionLine(_fmt(chain[i].at), _fmt(chain[i].recordedAt), chain[i].isVoided ? tr.voidedSuffix(_fmt(chain[i].voidedAt!)) : '')}\n'
                    '${tr.sourceLine(EventSource.labels[chain[i].source])}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr.close))],
      ),
    );
  }

  static String _fmt(DateTime d) => '${fmtDate(d)} ${fmtTime(d)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ListenableBuilder(
          listenable: c,
          builder: (context, _) => Text(
            widget.processId != null
                ? (c.processById(widget.processId!)?.title ?? tr.process)
                : widget.goalId != null
                    ? (c.goals.where((g) => g.id == widget.goalId).firstOrNull?.title ?? tr.goal)
                    : widget.kind != null
                        ? (LifeEventKind.labels[widget.kind] == null ? tr.events : tr.kindTitle(LifeEventKind.labels[widget.kind]))
                        : tr.events,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
        ),
        backgroundColor: AppColors.panel,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add_event'),
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text(tr.event, style: const TextStyle(fontWeight: FontWeight.bold)),
        onPressed: _add,
      ),
      body: ListenableBuilder(listenable: c, builder: (context, _) => _content()),
    );
  }

  Widget _content() {
    final pid = widget.processId;
    final process = pid == null ? null : c.processById(pid);
    final gid = widget.goalId;
    final source = gid == null ? c.events : c.eventsForGoal(gid);
    final all = source.reversed
        .where((e) => (_dimension == null || e.touches(_dimension!)) && (pid == null || e.processIds.contains(pid)) && (widget.kind == null || e.kind == widget.kind))
        .toList();
    // те же границы, что в «Ресурсах»: сегодня и шесть дней до него
    final week = periodBounds(c.now, 7);
    final inWeek = all.where((e) => !e.at.isBefore(week.from) && e.at.isBefore(week.to)).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        if (process != null) ...[ProcessHeader(controller: c, process: process), const SizedBox(height: 12)],
        if (pid != null || gid != null) ...[_TasksBlock(controller: c, processId: pid, goalId: gid), const SizedBox(height: 12)],
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(label: Text(tr.all), selected: _dimension == null, onSelected: (_) => setState(() => _dimension = null)),
            for (final d in LifeDimension.all)
              ChoiceChip(
                label: Text(LifeDimension.labels[d]!),
                selected: _dimension == d,
                selectedColor: dimensionColor(d).withValues(alpha: 0.3),
                onSelected: (_) => setState(() => _dimension = d),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.kind == null) ...[_WeekCard(inWeek), const SizedBox(height: 12)],
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              tr.eventsEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
        for (final e in all.take(_shown)) _EventTile(event: e, controller: c, onRevise: _revise, onVoid: _void, onPurge: _purge, onHistory: _showHistory, onRepeat: _repeat),
        if (all.length > _shown)
          TextButton(onPressed: () => setState(() => _shown += 50), child: Text(tr.showMore(all.length - _shown))),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  final List<LifeEvent> events;
  const _WeekCard(this.events);

  @override
  Widget build(BuildContext context) {
    final summary = summarizeEvents(events);
    final skipped = events.length - summary.events;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: tileDecoration(radius: AppRadii.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr.last7DaysEvents(summary.events), style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.bold)),
          if (summary.events > 0) ...[
            const SizedBox(height: 6),
            for (final line in resourceLines(summary)) Text(line, style: const TextStyle(fontSize: 13)),
          ],
          // в списке ниже они есть, а в числе — нет
          if (skipped > 0) Text(tr.summariesNotCounted(skipped), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final LifeEvent event;
  final AppController controller;
  final void Function(LifeEvent) onRevise;
  final void Function(LifeEvent) onVoid;
  final void Function(LifeEvent) onPurge;
  final void Function(LifeEvent) onHistory;
  final void Function(LifeEvent) onRepeat;
  const _EventTile({
    required this.event,
    required this.controller,
    required this.onRevise,
    required this.onVoid,
    required this.onPurge,
    required this.onHistory,
    required this.onRepeat,
  });

  @override
  Widget build(BuildContext context) {
    final e = event;
    final goalTitles = {for (final g in controller.goals) g.id: g.title};
    final processTitles = {for (final p in controller.processes) p.id: p.title};
    final versions = e.supersedesId == null ? 1 : controller.eventRevisions(e.id).length;
    // происхождение — когда оно не очевидно: записано не в тот же день или не человеком; остальное — в «О записи»
    final origin = [
      if (dayKey(e.recordedAt) != dayKey(e.at)) tr.recordedOn(fmtDate(e.recordedAt)),
      if (e.source != EventSource.manual) tr.sourceLine(EventSource.labels[e.source]),
    ];
    final cost = [
      if (e.cost.minutes != null) tr.minutesValue(e.cost.minutes),
      if (e.cost.money != null) fmtCur(e.cost.money!),
      if (e.cost.energy != null) tr.energyValue(e.cost.energy),
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: tileDecoration(radius: AppRadii.card),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [for (final d in e.dimensions) Container(width: 6, height: 14, margin: const EdgeInsets.only(bottom: 2), color: dimensionColor(d))],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 2),
                Text(
                  '${LifeEventKind.labels[e.kind]} · ${e.dimensions.map((d) => LifeDimension.labels[d]).join(' + ')} · ${fmtDate(e.at)}'
                  '${versions > 1 ? tr.versionsSuffix(versions) : ''}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
                if (origin.isNotEmpty) Text(origin.join(' · '), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                if (cost.isNotEmpty) Text(cost.join(' · '), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                if (e.goalIds.isNotEmpty)
                  Text(
                    '→ ${e.goalIds.map((id) => goalTitles[id] ?? tr.goalDeleted).join(', ')}',
                    style: const TextStyle(color: AppColors.text, fontSize: 11),
                  ),
                if (e.processIds.isNotEmpty)
                  Text(
                    '⟳ ${e.processIds.map((id) => processTitles[id] ?? tr.processDeleted).join(', ')}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                if (e.note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(e.note, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.muted, size: 18),
            onSelected: (v) => switch (v) {
              'edit' => onRevise(e),
              'history' => onHistory(e),
              'repeat' => onRepeat(e),
              'void' => onVoid(e),
              _ => onPurge(e),
            },
            itemBuilder: (_) => [
              if (e.kind != LifeEventKind.review) PopupMenuItem(value: 'repeat', child: Text(tr.repeatToday)),
              PopupMenuItem(value: 'edit', child: Text(tr.correctNewVersion)),
              PopupMenuItem(value: 'history', child: Text(tr.aboutRecord)),
              PopupMenuItem(value: 'void', child: Text(tr.voidAction)),
              PopupMenuItem(value: 'purge', child: Text(tr.deleteForever, style: const TextStyle(color: AppColors.red))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Задачи процесса или цели: шаги, которые ещё впереди. «Сделано» записывает событие сюда же.
class _TasksBlock extends StatelessWidget {
  final AppController controller;
  final String? processId;
  final String? goalId;
  const _TasksBlock({required this.controller, this.processId, this.goalId});

  @override
  Widget build(BuildContext context) {
    final list = controller.openTasksFor(processId: processId, goalId: goalId);
    return Container(
      key: const ValueKey('tasks_block'),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: tileDecoration(radius: AppRadii.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(list.isEmpty ? tr.noTasks : tr.tasksCount(list.length), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
              TextButton.icon(
                key: const ValueKey('block_add_task'),
                onPressed: () => showTaskSheet(context, controller, presetProcessId: processId, presetGoalId: goalId),
                icon: const Icon(Icons.add, size: 18),
                label: Text(tr.task),
              ),
            ],
          ),
          for (final t in list) TaskRow(controller: controller, task: t),
        ],
      ),
    );
  }
}

