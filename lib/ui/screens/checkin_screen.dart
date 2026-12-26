import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../../core/utils.dart';
import '../../models/day_checkin.dart';
import '../../state/app_controller.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';
import '../widgets/section_header.dart';

/// «Сегодня», «Вчера» или дата — о каком дне отметка.
String checkInDayLabel(DateTime day, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(day.year, day.month, day.day);
  if (d == today) return tr.tabToday;
  if (d == DateTime(today.year, today.month, today.day - 1)) return tr.yesterday;
  return shortDate(d);
}

/// Переключатель оценки 1–5: круглые кнопки, выбранная — белая.
class RatingPicker extends StatelessWidget {
  final int? value;
  final ValueChanged<int> onSelected;
  final String keyPrefix;
  const RatingPicker({super.key, required this.value, required this.onSelected, this.keyPrefix = 'rating'});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (var r = DayCheckIn.minRating; r <= DayCheckIn.maxRating; r++) ...[
            if (r > DayCheckIn.minRating) const SizedBox(width: 8),
            Expanded(
              // программа чтения экрана слышит «Оценка 3 из 5», а не просто «3»; высота 48 — область нажатия Android
              child: Semantics(
                button: true,
                selected: value == r,
                inMutuallyExclusiveGroup: true,
                label: tr.ratingOf(r, DayCheckIn.maxRating),
                onTap: () => onSelected(r),
                excludeSemantics: true,
                child: Material(
                  key: ValueKey('${keyPrefix}_$r'),
                  color: value == r ? AppColors.accent : AppColors.field,
                  shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelected(r),
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: Text('$r', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: value == r ? Colors.black : AppColors.text)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
}

/// Отметка дня: оценка, метки, строка дневника. Правка сохраняется новой версией.
class CheckInScreen extends StatefulWidget {
  final AppController controller;
  final DateTime day;
  final int? initialRating; // оценка, выбранная на плитке «Сегодня»
  const CheckInScreen({super.key, required this.controller, required this.day, this.initialRating});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  AppController get c => widget.controller;
  int? _rating;
  late List<String> _tags;
  late final TextEditingController _note;
  final _newTag = TextEditingController();
  late final Object _opened;

  @override
  void initState() {
    super.initState();
    final cur = c.checkInFor(widget.day);
    _rating = widget.initialRating ?? cur?.rating;
    _tags = [...?cur?.tags];
    _note = TextEditingController(text: cur?.note ?? '');
    _opened = (cur?.rating, _tags.join(','), _note.text, '');
  }

  bool get _dirty => (_rating, _tags.join(','), _note.text, _newTag.text) != _opened;

  @override
  void dispose() {
    _note.dispose();
    _newTag.dispose();
    super.dispose();
  }

  void _addTag(String raw) {
    final t = DayCheckIn.normalizeTag(raw);
    if (t.isEmpty || t.length > DayCheckIn.maxTagLength || _tags.contains(t)) return;
    if (_tags.length >= DayCheckIn.maxTags) return showToast(context, tr.tagsLimit(DayCheckIn.maxTags));
    setState(() => _tags.add(t));
    _newTag.clear();
  }

  void _save() {
    if (_newTag.text.trim().isNotEmpty) _addTag(_newTag.text);
    if (_rating == null && _tags.isEmpty && _note.text.trim().isEmpty) return showToast(context, tr.checkinNothing);
    final id = c.setCheckIn(widget.day, rating: _rating, tags: _tags, note: _note.text);
    if (id == null) {
      showToast(context, tr.checkinNotSaved);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final versions = c.checkInVersions(widget.day);
    final suggestions = [for (final t in c.checkInTagSuggestions) if (!_tags.contains(t)) t].take(12).toList();
    return UnsavedGuard(
      dirty: () => _dirty,
      child: Scaffold(
      appBar: AppBar(title: ScreenTitle('${checkInDayLabel(widget.day, c.now)} · ${fmtDate(widget.day)}'), backgroundColor: AppColors.panel, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Heading(tr.remCheckinTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          RatingPicker(value: _rating, onSelected: (r) => setState(() => _rating = _rating == r ? null : r)),
          const SizedBox(height: 6),
          Text(DayCheckIn.ratingHint, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 24),
          Heading(tr.tagsCaption),
          const SizedBox(height: 4),
          Text(tr.tagsHelp, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in _tags)
                InputChip(
                  key: ValueKey('tag_on_$t'),
                  label: chipTitle(context, t, reserve: 24),
                  selected: true,
                  showCheckmark: false,
                  // крестик не растёт с высотой метки, но остаётся нажимаемым
                  deleteIcon: const Icon(Icons.close, size: 16),
                  deleteIconBoxConstraints: tightLayout(context) ? const BoxConstraints(minWidth: 48, maxWidth: 48, maxHeight: 16) : null,
                  deleteButtonTooltipMessage: named(tr.delete, t),
                  onDeleted: () => setState(() => _tags.remove(t)),
                ),
              for (final t in suggestions) ActionChip(key: ValueKey('tag_add_$t'), label: chipTitle(context, t), onPressed: () => _addTag(t)),
            ],
          ),
          TextField(
            enableIMEPersonalizedLearning: false,
            key: const ValueKey('checkin_new_tag'),
            controller: _newTag,
            maxLength: DayCheckIn.maxTagLength,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: tr.tagNew,
              counterText: '',
              suffixIcon: IconButton(icon: const Icon(Icons.add), tooltip: tr.tagAdd, onPressed: () => _addTag(_newTag.text)),
            ),
            onSubmitted: _addTag,
          ),
          const SizedBox(height: 12),
          Heading(tr.noteCaption),
          TextField(
            enableIMEPersonalizedLearning: false,
            key: const ValueKey('checkin_note'),
            controller: _note,
            maxLines: 3,
            minLines: 1,
            maxLength: DayCheckIn.maxNote,
            decoration: InputDecoration(hintText: tr.checkinNoteHint, counterText: ''),
            textCapitalization: TextCapitalization.sentences,
          ),
          if (versions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                tr.checkinRecorded(fmtDate(versions.first.recordedAt), fmtTime(versions.first.recordedAt), versions.length > 1 ? tr.checkinEditsSuffix(versions.length - 1, fmtTime(versions.last.recordedAt)) : ''),
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('checkin_save'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(48)),
            onPressed: _save,
            child: Text(tr.save),
          ),
        ],
      ),
      ),
    );
  }
}

