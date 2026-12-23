import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../../core/currency.dart';
import '../../core/utils.dart';
import '../../models/life_event.dart';
import '../../models/life_process.dart';
import '../../models/models.dart';
import '../../l10n/l10n.dart';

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
      child: Text(t, style: AppText.caption),
    );

/// Что ввёл пользователь в диалоге события.
class EventDraft {
  final String title;
  final Set<String> dimensions;
  final String kind;
  final DateTime at;
  final String note;
  final ResourceCost cost;
  final Set<String> goalIds;
  final Set<String> processIds;
  const EventDraft({
    required this.title,
    required this.dimensions,
    required this.kind,
    required this.at,
    required this.note,
    required this.cost,
    required this.goalIds,
    required this.processIds,
  });
}

/// Диалог «Зафиксировать событие» / «Новая версия». [initial] — правка существующего события.
Future<EventDraft?> showEventDialog(
  BuildContext context, {
  required DateTime now,
  required List<GlobalGoal> goals,
  List<LifeProcess> processes = const [],
  LifeEvent? initial,
  String? presetDimension,
  String? presetProcessId,
  String? presetGoalId,
  String? presetKind,
}) {
  // нижняя панель во всю высоту содержимого (как в макете), клавиатура её поднимает
  return showModalBottomSheet<EventDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _EventDialog(
      now: now,
      goals: goals,
      processes: processes,
      initial: initial,
      presetDimension: presetDimension,
      presetProcessId: presetProcessId,
      presetGoalId: presetGoalId,
      presetKind: presetKind,
    ),
  );
}

class _EventDialog extends StatefulWidget {
  final DateTime now;
  final List<GlobalGoal> goals;
  final List<LifeProcess> processes;
  final LifeEvent? initial;
  final String? presetDimension;
  final String? presetProcessId;
  final String? presetGoalId;
  final String? presetKind;
  const _EventDialog({
    required this.now,
    required this.goals,
    required this.processes,
    this.initial,
    this.presetDimension,
    this.presetProcessId,
    this.presetGoalId,
    this.presetKind,
  });

  @override
  State<_EventDialog> createState() => _EventDialogState();
}

class _EventDialogState extends State<_EventDialog> {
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

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    _title = TextEditingController(text: e?.title ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    int? presetMinutes;
    for (final p in widget.processes) {
      if (p.id == widget.presetProcessId) presetMinutes = p.defaultMinutes;
    }
    _minutes = TextEditingController(text: (e?.cost.minutes ?? (e == null ? presetMinutes : null))?.toString() ?? '');
    _money = TextEditingController(text: e?.cost.money?.toString() ?? '');
    _dims = e != null ? e.dimensions.toSet() : {if (widget.presetDimension != null) widget.presetDimension!};
    _kind = e?.kind ?? widget.presetKind ?? LifeEventKind.action;
    _at = e?.at ?? widget.now;
    _energy = e?.cost.energy;
    _attention = e?.cost.attention;
    _goals = e?.goalIds.toSet() ?? {if (widget.presetGoalId != null) widget.presetGoalId!};
    _procs = e?.processIds.toSet() ?? {if (widget.presetProcessId != null) widget.presetProcessId!};
    // событие в процессе по умолчанию относится к его измерениям
    if (e == null && widget.presetProcessId != null) {
      for (final p in widget.processes) {
        if (p.id == widget.presetProcessId) _dims.addAll(p.dimensions);
      }
    }
  }

  // выбирать можно открытые процессы; уже связанные закрытые остаются видны, чтобы связь можно было снять
  List<LifeProcess> get _processOptions => [
        for (final p in widget.processes)
          if (p.isOpen || _procs.contains(p.id)) p
      ];

  @override
  void dispose() {
    for (final c in [_title, _note, _minutes, _money]) {
      c.dispose();
    }
    super.dispose();
  }

  // пусто — «не указано»; иначе неотрицательное целое
  int? _opt(TextEditingController c) => c.text.trim().isEmpty ? null : parseInt(c.text);
  bool _optOk(TextEditingController c) {
    final v = parseInt(c.text) ?? -1;
    return c.text.trim().isEmpty || (v >= 0 && v <= kMaxAmount);
  }

  bool get _valid =>
      _title.text.trim().isNotEmpty &&
      _dims.isNotEmpty &&
      _optOk(_minutes) &&
      _optOk(_money) &&
      (_opt(_minutes) ?? 0) <= ResourceCost.maxMinutes &&
      !_at.isAfter(widget.now.add(const Duration(minutes: 5)));

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _at,
      firstDate: DateTime(1900),
      lastDate: widget.now,
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_at));
    if (!mounted) return;
    var at = DateTime(d.year, d.month, d.day, t?.hour ?? _at.hour, t?.minute ?? _at.minute);
    if (at.isAfter(widget.now)) at = widget.now;
    setState(() => _at = at);
  }

  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.field,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.small), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    editing ? tr.eventNewVersion : tr.eventNew,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.4),
                  ),
                ),
                IconButton(
                  tooltip: tr.close,
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(backgroundColor: AppColors.raised, side: const BorderSide(color: AppColors.border)),
                  icon: const Icon(Icons.close, size: 18, color: Color(0xFFC8C8CC)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (editing)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(tr.previousVersionStays, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              ),
            TextField(
              enableIMEPersonalizedLearning: false,
              key: const ValueKey('event_title'),
              controller: _title,
              maxLength: LifeEvent.maxTitle,
              decoration: _dec(tr.whatHappened),
              onChanged: (_) => setState(() {}),
            ),
            fieldLabel(tr.dimensionsCaps),
            Wrap(
              spacing: 8,
              children: [
                for (final d in LifeDimension.all)
                  FilterChip(
                    key: ValueKey('dim_$d'),
                    label: Text(LifeDimension.labels[d]!),
                    selected: _dims.contains(d),
                    selectedColor: dimensionColor(d).withValues(alpha: 0.3),
                    onSelected: (v) => setState(() => v ? _dims.add(d) : _dims.remove(d)),
                  ),
              ],
            ),
            fieldLabel(tr.kindCaps),
            DropdownButtonFormField<String>(
              initialValue: _kind,
              isExpanded: true, // длинное название вида при крупном шрифте обрезается, а не вылезает за край
              decoration: _dec(tr.eventKind),
              items: [
                // «обзор» создаётся только экраном обзора недели
                  for (final e in LifeEventKind.labels.entries)
                    if (e.key != LifeEventKind.review || _kind == LifeEventKind.review) DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _kind = v ?? _kind),
            ),
            fieldLabel(tr.whenCaps),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event, size: 16),
              label: Text('${fmtDate(_at)} ${fmtTime(_at)}'),
            ),
            fieldLabel(tr.resourcesOptionalCaps),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    enableIMEPersonalizedLearning: false,
                    controller: _minutes,
                    keyboardType: TextInputType.number,
                    decoration: _dec(tr.timeMin),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    enableIMEPersonalizedLearning: false,
                    controller: _money,
                    keyboardType: TextInputType.number,
                    decoration: _dec(tr.moneyCur(cur)),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            if (_opt(_minutes) != null) ...[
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
                    label: Text('$i'),
                    selected: _energy == i,
                    onSelected: (v) => setState(() => _energy = v ? i : null),
                  ),
              ],
            ),
            if (widget.goals.isNotEmpty) ...[
              fieldLabel(tr.leadsToGoalsCaps),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final g in widget.goals)
                    FilterChip(
                      label: Text(g.title, overflow: TextOverflow.ellipsis),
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
                    FilterChip(
                      key: ValueKey('proc_${p.id}'),
                      label: Text(p.title, overflow: TextOverflow.ellipsis),
                      selected: _procs.contains(p.id),
                      onSelected: (v) => setState(() => v ? _procs.add(p.id) : _procs.remove(p.id)),
                    ),
                ],
              ),
            ],
            fieldLabel(tr.noteCaption),
            TextField(enableIMEPersonalizedLearning: false, controller: _note, maxLines: 3, maxLength: LifeEvent.maxNote, decoration: _dec(tr.detailsContext)),
            const SizedBox(height: 20),
            ElevatedButton(
              key: const ValueKey('event_save'),
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56), padding: const EdgeInsets.fromLTRB(24, 0, 8, 0)),
              onPressed: _valid
                  ? () => Navigator.pop(
                        context,
                        EventDraft(
                          title: _title.text.trim(),
                          dimensions: _dims,
                          kind: _kind,
                          at: _at,
                          note: _note.text.trim(),
                          cost: ResourceCost(
                            minutes: _opt(_minutes),
                            money: _opt(_money),
                            energy: _energy,
                            attention: _opt(_minutes) == null ? null : _attention),
                          // цели, удалённые после записи события, сохраняются в его истории
                          goalIds: _goals,
                          processIds: _procs,
                        ),
                      )
                  : null,
              child: Row(
                children: [
                  Expanded(child: Text(editing ? tr.saveVersion : tr.recordAction, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: _valid ? Colors.black : Colors.black26, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward, size: 18, color: AppColors.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
