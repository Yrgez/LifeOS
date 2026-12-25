import 'package:material_ui/material_ui.dart';

import '../../core/life_events.dart';
import '../../core/currency.dart';
import '../../core/rhythm.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/life_event.dart';
import '../../models/life_process.dart';
import '../../state/app_controller.dart';
import 'adaptive_pair.dart';
import 'confirm_dialog.dart';
import 'event_dialog.dart';
import 'form_dialog.dart';
import 'input_sheet.dart';
import '../../l10n/l10n.dart';
import 'section_header.dart';

// ---------------- общий текст ресурсов ----------------

/// Сумма известного и честный счёт неуказанного: «1 ч 30 мин», «1 ч 30 мин (указано в 2 из 5)»; null — не указано нигде.
String? knownSum(ResourceSummary s, int known, String value) => known == 0 ? null : known == s.events ? value : tr.specifiedInParen(value, known, s.events);

/// Сводка одной строкой: «событий 5 · 1 ч 30 мин (указано в 2 из 5) · 700 ₽ (указано в 1 из 5)».
String resourceLine(ResourceSummary s, {bool money = true}) => [
      tr.eventsCount(s.events),
      knownSum(s, s.minutesKnown, fmtMinutes(s.minutes)),
      if (money) knownSum(s, s.moneyKnown, fmtCur(s.money)),
    ].nonNulls.join(' · ');

/// Строки сводки ресурсов: честно показывает, где значения не указаны.
List<String> resourceLines(ResourceSummary s) {
  String part(int known, String value) => knownSum(s, known, value) ?? tr.notSpecified;
  return [
    tr.timeLine(part(s.minutesKnown, fmtMinutes(s.minutes))),
    tr.moneyLine(part(s.moneyKnown, fmtCur(s.money))),
    tr.energyLine(part(s.energyKnown, energyDistribution(s.energy))),
    // внимание показываем, только если его отмечали: пустая строка «не указано» здесь — шум
    if (s.attentionKnown > 0)
      tr.attentionLine(fmtMinutes(s.focusedMinutes), fmtMinutes(s.scatteredMinutes), s.attentionKnown == s.minutesKnown ? '' : tr.attentionMarked(s.attentionKnown, s.minutesKnown)),
  ];
}

/// Статус называет подпись; цветом выделен только идущий процесс.
Color processStatusColor(String s) => s == ProcessStatus.active ? AppColors.accent : AppColors.muted;

// ---------------- диалог процесса ----------------

/// Новый процесс или правка описания ([initial]). Дата начала задаётся только при создании.
Future<void> showProcessSheet(BuildContext context, AppController c, {LifeProcess? initial}) =>
    showInputSheet(context, (_) => _ProcessSheet(controller: c, initial: initial));

class _ProcessSheet extends StatefulWidget {
  final AppController controller;
  final LifeProcess? initial;
  const _ProcessSheet({required this.controller, this.initial});

  @override
  State<_ProcessSheet> createState() => _ProcessSheetState();
}

class _ProcessSheetState extends State<_ProcessSheet> with InputErrors {
  AppController get c => widget.controller;
  late final TextEditingController _title = TextEditingController(text: widget.initial?.title ?? '');
  late final TextEditingController _desc = TextEditingController(text: widget.initial?.description ?? '');
  late final TextEditingController _minutes = TextEditingController(text: widget.initial?.defaultMinutes?.toString() ?? '');
  late final Set<String> _dims = {...?widget.initial?.dimensions};
  late final Set<String> _goals = {...?widget.initial?.goalIds};
  late DateTime _start = widget.initial?.startedAt ?? c.now;
  late int _rhythmTimes = widget.initial?.rhythm?.times ?? 0; // 0 — ритм не задан
  late String _rhythmPeriod = widget.initial?.rhythm?.period ?? RhythmPeriod.week;
  late final Object _opened;

  @override
  void initState() {
    super.initState();
    _opened = _entered;
  }

  /// Введённое целиком — чтобы узнать, есть ли что терять.
  Object get _entered => (_title.text, _desc.text, _minutes.text, (_dims.toList()..sort()).join(','), (_goals.toList()..sort()).join(','), _start, _rhythmTimes, _rhythmPeriod);

  @override
  void dispose() {
    _title.dispose();
    _minutes.dispose();
    _desc.dispose();
    super.dispose();
  }

  bool _save() {
    if (!passes({
      'title': checkFilled(_title.text.trim()),
      'dims': _dims.isEmpty ? tr.chooseDimension : null,
      'minutes': checkInt(1, ResourceCost.maxMinutes, optional: true)(_minutes.text.trim()),
    })) {
      return false;
    }
    final minutes = parseInt(_minutes.text);
    final old = widget.initial;
    final bool ok;
    if (old == null) {
      ok = c.addProcess(
            title: _title.text,
            dimensions: _dims,
            description: _desc.text,
            goalIds: _goals,
            startedAt: _start,
            defaultMinutes: minutes,
            rhythm: _rhythmTimes > 0 ? ProcessRhythm(at: _start, times: _rhythmTimes, period: _rhythmPeriod) : null,
          ) !=
          null;
    } else {
      ok = c.updateProcess(old.id, title: _title.text, dimensions: _dims, description: _desc.text, goalIds: _goals, defaultMinutes: minutes);
      if (ok) c.setProcessRhythm(old.id, _rhythmTimes, period: _rhythmPeriod); // тот же ритм повторно не записывается
    }
    if (!ok) setState(() => errors = {'': tr.processNotSaved});
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final goals = c.goalChoices(widget.initial?.goalIds ?? const []);
    return InputSheet(
      title: editing ? tr.process : tr.processNew,
      dirty: () => _entered != _opened,
      saveKey: const ValueKey('process_save'),
      saveLabel: tr.save,
      onSave: _save,
      refusal: errors[''],
      children: [
        if (!editing)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(tr.processIntro, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ),
        KeyedSubtree(
          key: anchor('title'),
          child: LabeledField(
            tr.name,
            (label) => TextField(
              enableIMEPersonalizedLearning: false,
              key: const ValueKey('process_title'),
              controller: _title,
              autofocus: !editing,
              maxLength: LifeProcess.maxTitle,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: label, errorText: errors['title']),
              onChanged: (_) => fixing('title'),
            ),
          ),
        ),
        fieldLabel(tr.dimensionsCaps),
        DimensionChips(
          key: anchor('dims'),
          keyPrefix: 'pdim',
          selected: _dims,
          onChanged: (d, v) {
            v ? _dims.add(d) : _dims.remove(d);
            fixing('dims');
          },
        ),
        FieldError(errors['dims']),
        if (!editing) ...[
          fieldLabel(tr.startCaps),
          OutlinedButton.icon(
            onPressed: () async {
              final d = await showDatePicker(context: context, initialDate: _start, firstDate: DateTime(1900), lastDate: c.now);
              if (d != null && mounted) setState(() => _start = d);
            },
            icon: const Icon(Icons.event, size: 16),
            label: Text(fmtDate(_start)),
          ),
        ],
        if (goals.isNotEmpty) ...[
          fieldLabel(tr.servesGoalsCaps),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final g in goals)
                TitleChip(
                  g.title,
                                    selected: _goals.contains(g.id),
                  onSelected: (v) => setState(() => v ? _goals.add(g.id) : _goals.remove(g.id)),
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        LabeledField(
          tr.description,
          (label) => TextField(
            enableIMEPersonalizedLearning: false,
            controller: _desc,
            minLines: 1,
            maxLines: 5,
            maxLength: LifeProcess.maxDescription,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: label, helperText: tr.processDescHint),
          ),
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: anchor('minutes'),
          child: LabeledField(
            tr.usualMinutes,
            (label) => TextField(
              enableIMEPersonalizedLearning: false,
              key: const ValueKey('process_minutes'),
              controller: _minutes,
              keyboardType: TextInputType.number,
              // не цель и не план: только подсказка в форме события; время считается по записанным событиям
              decoration: InputDecoration(labelText: label, helperText: tr.usualMinutesHelp, errorText: errors['minutes']),
              onChanged: (_) => fixing('minutes'),
            ),
          ),
        ),
        fieldLabel(tr.rhythmOptionalCaps),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            DropdownButton<int>(
              key: const ValueKey('process_rhythm_times'),
              isExpanded: tightLayout(context), // при крупном шрифте — на всю строку, иначе не помещается
              value: _rhythmTimes.clamp(0, RhythmPeriod.maxTimes[_rhythmPeriod]!),
              items: [
                DropdownMenuItem(value: 0, child: Text(tr.planNotSet)),
                for (var i = 1; i <= RhythmPeriod.maxTimes[_rhythmPeriod]!; i++) DropdownMenuItem(value: i, child: Text(timesLabel(i))),
              ],
              onChanged: (v) => setState(() => _rhythmTimes = v ?? 0),
            ),
            for (final per in RhythmPeriod.all)
              ChoiceChip(
                key: ValueKey('process_rhythm_$per'),
                label: Text(RhythmPeriod.labels[per]!),
                selected: _rhythmPeriod == per,
                onSelected: (_) => setState(() {
                  _rhythmPeriod = per;
                  _rhythmTimes = _rhythmTimes.clamp(0, RhythmPeriod.maxTimes[per]!);
                }),
              ),
          ],
        ),
        Text(tr.rhythmHelp, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      ],
    );
  }
}

// ---------------- карточка в списке ----------------

class ProcessCard extends StatelessWidget {
  final LifeProcess process;
  final ProcessActivity activity;
  final VoidCallback onTap;
  const ProcessCard({super.key, required this.process, required this.activity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = process;
    final a = activity;
    final since = p.isOpen ? tr.sinceDate(fmtDate(p.startedAt)) : '${fmtDate(p.startedAt)} — ${fmtDate(p.endedAt!)}';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (final d in p.dimensions) Container(width: 6, height: 14, margin: const EdgeInsets.only(right: 3), color: dimensionColor(d)),
                const SizedBox(width: 6),
                Expanded(child: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                Text(ProcessStatus.labels[p.status]!, style: TextStyle(color: processStatusColor(p.status), fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              tr.processSinceLine(since, a.resources.events, a.lastAt == null ? '' : tr.lastSuffix(fmtDate(a.lastAt!))),
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
            if (a.resources.events > 0) ...[
              const SizedBox(height: 4),
              for (final line in resourceLines(a.resources).take(2)) Text(line, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------- шапка процесса ----------------

/// Шапка на экране процесса: описание, вложенные ресурсы, журнал статусов и действия.
class ProcessHeader extends StatelessWidget {
  final AppController controller;
  final LifeProcess process;
  const ProcessHeader({super.key, required this.controller, required this.process});

  Future<void> _status(BuildContext context, String status) async {
    await showFormDialog(
      context,
      title: tr.statusLine(ProcessStatus.labels[status]),
      actionLabel: tr.save,
      fields: [FieldSpec('n', tr.why, help: tr.optional, check: checkText(ProcessStatusChange.maxNote, optional: true))],
      onSubmit: (v) => controller.setProcessStatus(process.id, status, note: v['n']!) ? null : tr.notSavedCheckFields,
    );
  }

  Future<void> _remove(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: tr.processDeleteForeverQ,
      message: tr.processDeleteMsg(process.title),
      confirmLabel: tr.delete,
      danger: true,
    );
    if (ok && context.mounted) {
      controller.removeProcess(process.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = process;
    final a = controller.processActivityOf(p.id);
    final goalTitles = {for (final g in controller.goals) g.id: g.title};
    return HeadedBlock(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${ProcessStatus.labels[p.status]} · ${p.dimensions.map((d) => LifeDimension.labels[d]).join(' + ')}',
                    style: TextStyle(color: processStatusColor(p.status), fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
                PopupMenuButton<String>(
                  key: const ValueKey('process_menu'),
                  tooltip: named(tr.actions, p.title),
                  icon: const Icon(Icons.more_vert, color: AppColors.muted, size: 18),
                  onSelected: (v) => switch (v) {
                    'edit' => showProcessSheet(context, controller, initial: process),
                    'remove' => _remove(context),
                    _ => _status(context, v),
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(tr.editDescription)),
                    for (final s in ProcessStatus.all)
                      if (s != p.status) PopupMenuItem(value: s, child: Text(tr.statusLine(ProcessStatus.labels[s]))),
                    PopupMenuItem(value: 'remove', child: Text(tr.deleteForever, style: const TextStyle(color: AppColors.red))),
                  ],
                ),
              ],
            ),
            if (p.description.isNotEmpty) Text(p.description, style: const TextStyle(color: AppColors.text, fontSize: 13)),
            if (p.goalIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('→ ${p.goalIds.map((id) => goalTitles[id] ?? tr.goalDeleted).join(', ')}', style: const TextStyle(color: AppColors.text, fontSize: 11)),
              ),
            if (p.rhythm != null) ...[
              const SizedBox(height: 10),
              RhythmStrip(process: p, spans: controller.rhythmOf(p.id)),
            ],
            const SizedBox(height: 8),
            Text(tr.investedAllTime(a.resources.events),
                style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.bold)),
            if (a.resources.events > 0)
              for (final line in resourceLines(a.resources)) Text(line, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 8),
            Heading(tr.statusLogCaps),
            for (final c in p.statusLog.reversed)
              Text(
                '${fmtDate(c.at)} — ${ProcessStatus.labels[c.status]}${c.note.isEmpty ? '' : ': ${c.note}'}',
                style: const TextStyle(color: AppColors.muted, fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------- ритм ----------------

/// Ритм процесса: заголовок «3 раза в неделю · на этой неделе 2 из 3» и последние периоды —
/// старые слева, текущий справа. Каждый период — сам по себе: без серий и без «сгорания».
class RhythmStrip extends StatelessWidget {
  final LifeProcess process;
  final List<RhythmSpan> spans; // текущий первым
  const RhythmStrip({super.key, required this.process, required this.spans});

  static String _periodLabel(RhythmSpan s, String period) {
    if (s.current) return period == RhythmPeriod.month ? tr.thisMonthShort : tr.thisWeekShort;
    return period == RhythmPeriod.month ? monthShortName(s.from.month) : shortDay(s.from);
  }

  @override
  Widget build(BuildContext context) {
    final r = process.rhythm;
    if (r == null || spans.isEmpty) return const SizedBox.shrink();
    final list = spans.reversed.toList();
    return Column(
      key: const ValueKey('rhythm_strip'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Heading(tr.rhythmCaps(rhythmLabel(r).toUpperCase())),
        const SizedBox(height: 2),
        Text(rhythmNowLabel(r, spans.first), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final s in list)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: MergeSemantics(
                    child: Column(
                      children: [
                        Container(
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: s.reached && s.active ? AppColors.raised : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadii.small),
                            border: Border.all(color: s.current ? AppColors.muted : AppColors.border),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Text(
                                // событие бывает и на паузе — число не прячется
                                !s.active ? (s.done == 0 ? tr.pauseLower : '${s.done} · ${tr.pauseLower}') : (s.target == null ? '${s.done}' : '${s.done}/${s.target}'),
                                style: TextStyle(fontSize: 13, color: s.active ? AppColors.text : AppColors.muted),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(_periodLabel(s, r.period), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
