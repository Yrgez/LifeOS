import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../../core/currency.dart';
import '../../core/utils.dart';
import '../../models/life_event.dart';
import '../../models/life_process.dart';
import '../../state/app_controller.dart';
import '../../l10n/l10n.dart';
import 'adaptive_pair.dart';
import 'form_dialog.dart';
import 'input_sheet.dart';
import 'toast.dart';
import 'section_header.dart';

Color dimensionColor(String d) => switch (d) {
      LifeDimension.body => AppColors.body,
      LifeDimension.mind => AppColors.mind,
      _ => AppColors.material,
    };

/// Заливка столбиков графиков по измерению: приглушённые шаги тех же оттенков одной светлоты.
Color dimensionChartColor(String d) => switch (d) {
      LifeDimension.body => AppColors.bodyChart,
      LifeDimension.mind => AppColors.mindChart,
      _ => AppColors.materialChart,
    };

/// Подпись группы полей в диалогах события и процесса («ИЗМЕРЕНИЯ», «РЕСУРСЫ»).
Widget fieldLabel(String t) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Heading(t),
    );

/// Чипы измерений: общий вид для события, задачи и процесса. [keyPrefix] — ключи для тестов.
class DimensionChips extends StatelessWidget {
  final Set<String> selected;
  final String keyPrefix;
  final void Function(String dimension, bool on) onChanged;
  const DimensionChips({super.key, required this.selected, required this.keyPrefix, required this.onChanged});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        children: [
          for (final d in LifeDimension.all)
            FilterChip(
              key: ValueKey('${keyPrefix}_$d'),
              label: Text(LifeDimension.labels[d]!),
              selected: selected.contains(d),
              selectedColor: dimensionColor(d).withValues(alpha: 0.3),
              onSelected: (v) => onChanged(d, v),
            ),
        ],
      );
}

/// Новое событие или новая версия ([initial]): лист ввода закрывается, когда запись попала в журнал.
Future<void> showEventSheet(
  BuildContext context,
  AppController c, {
  LifeEvent? initial,
  String? presetDimension,
  String? presetProcessId,
  String? presetGoalId,
  String? presetKind,
}) async {
  if (initial == null && c.eventsFull) return showToast(context, tr.eventsFull);
  final saved = await showInputSheet(
    context,
    (_) => _EventSheet(
      controller: c,
      initial: initial,
      presetDimension: presetDimension,
      presetProcessId: presetProcessId,
      presetGoalId: presetGoalId,
      presetKind: presetKind,
    ),
  );
  if (!saved || !context.mounted) return;
  showToast(context, initial != null ? tr.versionSaved : (presetKind == LifeEventKind.milestone ? tr.milestoneSaved : tr.eventSaved));
}

class _EventSheet extends StatefulWidget {
  final AppController controller;
  final LifeEvent? initial;
  final String? presetDimension;
  final String? presetProcessId;
  final String? presetGoalId;
  final String? presetKind;
  const _EventSheet({required this.controller, this.initial, this.presetDimension, this.presetProcessId, this.presetGoalId, this.presetKind});

  @override
  State<_EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends State<_EventSheet> with InputErrors {
  AppController get c => widget.controller;
  late final TextEditingController _title;
  late final TextEditingController _note;
  late final TextEditingController _minutes;
  late final TextEditingController _money;
  late Set<String> _dims;
  late String _kind;
  late DateTime _at;
  int? _energy;
  String? _attention;
  late Set<String> _goals;
  late Set<String> _procs;
  late final Object _opened;

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    final preset = e == null && widget.presetProcessId != null ? c.processById(widget.presetProcessId!) : null;
    _title = TextEditingController(text: e?.title ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _minutes = TextEditingController(text: (e?.cost.minutes ?? preset?.defaultMinutes)?.toString() ?? '');
    _money = TextEditingController(text: e?.cost.money?.toString() ?? '');
    // событие в процессе по умолчанию относится к его измерениям
    _dims = e?.dimensions.toSet() ?? {if (widget.presetDimension != null) widget.presetDimension!, ...?preset?.dimensions};
    _kind = e?.kind ?? widget.presetKind ?? LifeEventKind.action;
    _at = e?.at ?? c.now;
    _energy = e?.cost.energy;
    _attention = e?.cost.attention;
    _goals = e?.goalIds.toSet() ?? {if (widget.presetGoalId != null) widget.presetGoalId!};
    _procs = e?.processIds.toSet() ?? {if (widget.presetProcessId != null) widget.presetProcessId!};
    _opened = _entered;
  }

  /// Введённое целиком — чтобы узнать, есть ли что терять.
  Object get _entered => (_title.text, _note.text, _minutes.text, _money.text, _kind, _at, _energy, _attention, (_dims.toList()..sort()).join(','), (_goals.toList()..sort()).join(','), (_procs.toList()..sort()).join(','));

  // выбирать можно открытые процессы; уже связанные закрытые остаются видны, чтобы связь можно было снять
  List<LifeProcess> get _processOptions => [
        for (final p in c.processes)
          if (p.isOpen || _procs.contains(p.id)) p
      ];

  @override
  void dispose() {
    for (final c in [_title, _note, _minutes, _money]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _save() {
    final title = _title.text.trim(), minutes = _minutes.text.trim(), money = _money.text.trim();
    if (!passes({
      'title': checkFilled(title),
      'dims': _dims.isEmpty ? tr.chooseDimension : null,
      'minutes': checkInt(0, ResourceCost.maxMinutes, optional: true)(minutes),
      'money': checkAmount(min: 0, optional: true)(money), // пусто — «не указано»
    })) {
      return false;
    }
    final m = parseInt(minutes);
    final cost = ResourceCost(minutes: m, money: parseAmount(money), energy: _energy, attention: m == null ? null : _attention);
    // цели, удалённые после записи события, сохраняются в его истории
    final id = widget.initial == null
        ? c.addEvent(title: title, dimensions: _dims, kind: _kind, at: _at, note: _note.text.trim(), cost: cost, goalIds: _goals, processIds: _procs)
        : c.reviseEvent(widget.initial!.id, title: title, dimensions: _dims, kind: _kind, at: _at, note: _note.text.trim(), cost: cost, goalIds: _goals, processIds: _procs);
    if (id == null) setState(() => errors = {'': widget.initial == null ? tr.eventNotSaved : tr.versionNotSaved});
    return id != null;
  }

  Future<void> _pickDate() async {
    final now = c.now;
    final d = await showDatePicker(
      context: context,
      initialDate: _at,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (d == null || !mounted) return;
    final t = await pickTime(context, TimeOfDay.fromDateTime(_at));
    if (!mounted) return;
    var at = DateTime(d.year, d.month, d.day, t?.hour ?? _at.hour, t?.minute ?? _at.minute);
    if (at.isAfter(now)) at = now;
    setState(() => _at = at);
  }

  InputDecoration _dec(String? label, [String? error]) => InputDecoration(labelText: label, errorText: error, isDense: true);

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final goals = c.goalChoices(widget.initial?.goalIds ?? const []);
    final minutes = LabeledField(
      tr.timeMin,
      (label) => TextField(
        enableIMEPersonalizedLearning: false,
        key: anchor('minutes'),
        controller: _minutes,
        keyboardType: TextInputType.number,
        decoration: _dec(label, errors['minutes']),
        onChanged: (_) => fixing('minutes'),
      ),
    );
    final money = LabeledField(
      tr.moneyCur(cur),
      (label) => TextField(
        enableIMEPersonalizedLearning: false,
        key: anchor('money'),
        controller: _money,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: _dec(label, errors['money']),
        onChanged: (_) => fixing('money'),
      ),
    );
    return InputSheet(
      title: editing ? tr.eventNewVersion : (widget.presetKind == LifeEventKind.milestone ? tr.milestoneNew : tr.eventNew),
      dirty: () => _entered != _opened,
      saveKey: const ValueKey('event_save'),
      saveLabel: editing ? tr.saveVersion : tr.recordAction,
      onSave: _save,
      refusal: errors[''],
      children: [
        if (editing)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(tr.previousVersionStays, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ),
        KeyedSubtree(
          key: anchor('title'),
          child: LabeledField(
            tr.whatHappened,
            (label) => TextField(
              enableIMEPersonalizedLearning: false,
              key: const ValueKey('event_title'),
              controller: _title,
              autofocus: !editing,
              maxLength: LifeEvent.maxTitle,
              textCapitalization: TextCapitalization.sentences,
              decoration: _dec(label, errors['title']),
              onChanged: (_) => fixing('title'),
            ),
          ),
        ),
        fieldLabel(tr.dimensionsCaps),
        DimensionChips(
          key: anchor('dims'),
          keyPrefix: 'dim',
          selected: _dims,
          onChanged: (d, v) {
            v ? _dims.add(d) : _dims.remove(d);
            fixing('dims');
          },
        ),
        FieldError(errors['dims']),
        const SizedBox(height: 14),
        LabeledDropdown(
          label: tr.eventKind,
          value: _kind,
          // «обзор» создаётся только экраном обзора недели
          items: {for (final e in LifeEventKind.labels.entries) if (e.key != LifeEventKind.review || _kind == LifeEventKind.review) e.key: e.value},
          onChanged: (v) => setState(() => _kind = v),
        ),
        fieldLabel(tr.whenCaps),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.event, size: 16),
          label: Text('${fmtDate(_at)} ${fmtTime(_at)}'),
        ),
        fieldLabel(tr.resourcesOptionalCaps),
        if (tightLayout(context)) ...[minutes, const SizedBox(height: 12), money] else Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Expanded(child: minutes), const SizedBox(width: 8), Expanded(child: money)],
        ),
        if (_minutes.text.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final a in Attention.all)
                ChoiceChip(
                  key: ValueKey('attention_$a'),
                  label: Text(Attention.labels[a]!),
                  selected: _attention == a,
                  onSelected: (v) => setState(() => _attention = v ? a : null),
                ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Text(tr.energyHelp, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          children: [
            for (var i = ResourceCost.minEnergy; i <= ResourceCost.maxEnergy; i++)
              ChoiceChip(
                key: ValueKey('energy_$i'),
                label: Text('$i', semanticsLabel: tr.energyOf(i, ResourceCost.maxEnergy)),
                selected: _energy == i,
                onSelected: (v) => setState(() => _energy = v ? i : null),
              ),
          ],
        ),
        if (goals.isNotEmpty) ...[
          fieldLabel(tr.leadsToGoalsCaps),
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
        if (_processOptions.isNotEmpty) ...[
          fieldLabel(tr.inProcessCaps),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final p in _processOptions)
                TitleChip(
                  p.title,
                  key: ValueKey('proc_${p.id}'),
                                    selected: _procs.contains(p.id),
                  onSelected: (v) => setState(() => v ? _procs.add(p.id) : _procs.remove(p.id)),
                ),
            ],
          ),
        ],
        fieldLabel(tr.noteCaption),
        LabeledField(
          tr.detailsContext,
          (label) => TextField(
            enableIMEPersonalizedLearning: false,
            controller: _note,
            minLines: 3,
            maxLines: 8,
            maxLength: LifeEvent.maxNote,
            textCapitalization: TextCapitalization.sentences,
            decoration: _dec(label),
          ),
        ),
      ],
    );
  }
}
