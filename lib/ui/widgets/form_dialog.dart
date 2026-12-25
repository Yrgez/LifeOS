import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/currency.dart';
import '../../core/utils.dart';
import '../../core/workout_stats.dart' show dateOnly;
import '../theme.dart';
import '../../l10n/l10n.dart';
import 'adaptive_pair.dart';
import 'confirm_dialog.dart';
import 'input_sheet.dart' show revealField;

/// Поле окна ввода: текст, число, список ([options]) или день ([dates]).
class FieldSpec {
  final String key;
  final String label; // короткая: в поле она — одна строка; пояснение — в [help]
  final String initial;
  final bool numeric;
  final bool signed; // число бывает отрицательным (долг) — на клавиатуре нужен минус
  final int lines;
  final bool obscure; // скрывать ввод (пароли)
  final Map<String, String>? options; // если задано — выпадающий список (value -> подпись)
  final ({DateTime first, DateTime last})? dates; // день выбирают в календаре; значение — как у [fmtDate]
  final bool clearable; // день можно убрать
  final String? help; // пояснение под полем: переносится по строкам, а не обрезает подпись многоточием
  final bool Function(Map<String, String> v)? visibleIf; // поле нужно не при всяком выборе выше
  final String? Function(String value)? check; // причина, почему значение не подходит; null — подходит
  const FieldSpec(this.key, this.label,
      {this.initial = '', this.numeric = false, this.signed = false, this.lines = 1, this.obscure = false, this.options, this.dates, this.clearable = false, this.help, this.visibleIf, this.check});

  bool get _typed => options == null && dates == null;
}

/// Проверки для [FieldSpec.check]: null — принято, иначе причина словами. [optional] — поле можно оставить пустым.
String? checkFilled(String v) => v.isEmpty ? tr.fillIn : null;

/// Текст от [min] до [max] знаков: длиннее хранить нельзя, а обрезать молча — терять написанное.
String? Function(String) checkText(int max, {int min = 1, bool optional = false}) => (v) {
      if (v.isEmpty) return optional ? null : tr.fillIn;
      return v.length < min ? tr.textTooShort(min) : (v.length > max ? tr.textTooLong(max, v.length) : null);
    };

/// Сумма: разбор [parseAmount] — один на все поля с деньгами.
String? Function(String) checkAmount({int min = 1, int max = kMaxAmount, bool optional = false}) => (v) {
      if (v.isEmpty) return optional ? null : tr.fillIn;
      final n = parseAmount(v);
      if (n == null && parseNum(v) == null) return tr.numberNeeded(fmtMoney(1500));
      return n == null || n < min || n > max ? tr.rangeAllowed(fmtCur(min), fmtCur(max)) : null; // null — число, но больше предела
    };

/// Целое число от [min] до [max].
String? Function(String) checkInt(int min, int max, {bool optional = false}) => (v) {
      if (v.isEmpty) return optional ? null : tr.fillIn;
      final n = parseInt(v);
      if (n == null) return tr.numberNeeded('${clampI(10, min, max)}');
      return n < min || n > max ? tr.rangeAllowed(fmtMoney(min), fmtMoney(max)) : null;
    };

/// Дробное число от [min] до [max], например вес.
String? Function(String) checkDecimal(double min, double max, {bool optional = false}) => (v) {
      if (v.isEmpty) return optional ? null : tr.fillIn;
      final n = parseNum(v);
      if (n == null || !n.isFinite) return tr.numberNeeded(fmtDec(clampD(72.5, min, max)));
      return n < min || n > max ? tr.rangeAllowed(fmtDec(min), fmtDec(max)) : null;
    };

/// Выбор времени — в 24-часовом виде, как время и показывается: «14:00», а не «2:00 PM».
Future<TimeOfDay?> pickTime(BuildContext context, TimeOfDay initial) => showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );

/// Прошедшие дни и сегодня: дата факта (операции, замера) не бывает в будущем. [keep] — уже записанный день позже.
({DateTime first, DateTime last}) pastDays(DateTime now, {DateTime? keep}) {
  final today = dateOnly(now);
  return (first: DateTime(1900), last: keep != null && keep.isAfter(today) ? dateOnly(keep) : today);
}

/// Окно ввода. Закрывается, только если [onSubmit] записал введённое (вернул null); отказ — причина словами, и окно с введённым
/// остаётся. Ошибка поля — под самим полем. Закрыть с введённым («Назад», касание мимо) — после вопроса.
Future<Map<String, String>?> showFormDialog(
  BuildContext context, {
  required String title,
  required List<FieldSpec> fields,
  required String actionLabel,
  FutureOr<String?> Function(Map<String, String> v)? onSubmit,
  String? footer,
  bool danger = false, // стирает или заменяет данные — кнопка красная, как в [confirmDialog]
}) {
  return showDialog<Map<String, String>>(
    context: context,
    builder: (_) => _FormDialog(title: title, footer: footer, fields: fields, actionLabel: actionLabel, danger: danger, onSubmit: onSubmit),
  );
}

class _FormDialog extends StatefulWidget {
  final String title;
  final List<FieldSpec> fields;
  final String actionLabel;
  final FutureOr<String?> Function(Map<String, String>)? onSubmit;
  final bool danger;
  final String? footer; // пояснение под полями (например, журнал правок записи)

  const _FormDialog({required this.title, this.footer, required this.fields, required this.actionLabel, required this.danger, this.onSubmit});

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final Map<String, TextEditingController> _ctrls = {};
  final Map<String, FocusNode> _focus = {};
  final Map<String, GlobalKey> _rows = {};
  final Map<String, String> _choices = {};
  final _refusalKey = GlobalKey();
  late final Map<String, String> _initial;
  Map<String, String> _errors = const {}; // поле → причина
  String? _refusal; // почему не записано всё вместе
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final f in widget.fields) {
      _rows[f.key] = GlobalKey();
      if (f.options != null) {
        _choices[f.key] = f.options!.containsKey(f.initial) ? f.initial : f.options!.keys.first;
      } else {
        _ctrls[f.key] = TextEditingController(text: f.initial);
        if (f._typed) _focus[f.key] = FocusNode();
      }
    }
    _initial = _collect();
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    for (final n in _focus.values) {
      n.dispose();
    }
    super.dispose();
  }

  Map<String, String> _collect() => {
        for (final e in _ctrls.entries) e.key: e.value.text.trim(),
        ..._choices,
      };

  bool get _dirty => _collect().entries.any((e) => e.value != _initial[e.key]);

  List<FieldSpec> _shown() {
    final v = _collect();
    return [for (final f in widget.fields) if (f.visibleIf?.call(v) ?? true) f];
  }

  Future<void> _submit() async {
    if (_busy) return;
    final v = _collect();
    final errors = <String, String>{};
    for (final f in _shown()) {
      final e = f.check?.call(v[f.key]!);
      if (e != null) errors[f.key] = e;
    }
    setState(() {
      _errors = errors;
      _refusal = null;
    });
    if (errors.isNotEmpty) {
      _focus[errors.keys.first]?.requestFocus();
      return revealField(_rows[errors.keys.first]!);
    }
    _busy = true;
    try {
      final refusal = await widget.onSubmit?.call(v);
      if (!mounted) return;
      if (refusal == null) return Navigator.pop(context, v);
      setState(() => _refusal = refusal);
      revealField(_refusalKey);
    } finally {
      _busy = false;
    }
  }

  void _changed(FieldSpec f) {
    if (_errors.containsKey(f.key) || _refusal != null) {
      setState(() {
        _errors = {..._errors}..remove(f.key);
        _refusal = null;
      });
    }
  }

  Future<void> _pickDay(FieldSpec f) async {
    FocusManager.instance.primaryFocus?.unfocus(); // после календаря клавиатура прежнего поля не возвращается
    final (:first, :last) = f.dates!;
    final ctrl = _ctrls[f.key]!;
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: parseDate(ctrl.text) ?? (now.isBefore(first) ? first : (now.isAfter(last) ? last : now)),
      firstDate: first,
      lastDate: last,
    );
    if (day == null || !mounted) return;
    setState(() => ctrl.text = fmtDate(day));
    _changed(f);
  }

  Widget _field(FieldSpec f, List<FieldSpec> shown) {
    if (f.options != null) {
      return LabeledDropdown(
        label: f.label,
        help: f.help,
        error: _errors[f.key],
        value: _choices[f.key]!,
        items: f.options!,
        onChanged: (v) {
          setState(() => _choices[f.key] = v);
          _changed(f);
        },
      );
    }
    return LabeledField(f.label, (label) => _input(f, shown, InputDecoration(labelText: label, helperText: f.help, errorText: _errors[f.key])));
  }

  Widget _input(FieldSpec f, List<FieldSpec> shown, InputDecoration decoration) {
    final ctrl = _ctrls[f.key]!;
    if (f.dates != null) {
      // кнопка с видом поля: поле ввода «только для чтения» программа чтения экрана и переключатели нажать не могут
      return Semantics(
        button: true,
        child: InkWell(
          key: ValueKey('date_${f.key}'),
          onTap: () => _pickDay(f),
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: InputDecorator(
            isEmpty: ctrl.text.isEmpty,
            decoration: decoration.copyWith(
              suffixIcon: f.clearable && ctrl.text.isNotEmpty
                  ? IconButton(
                      tooltip: named(tr.clear, f.label),
                      icon: const Icon(Icons.close, size: 18, color: AppColors.muted),
                      onPressed: () => setState(ctrl.clear),
                    )
                  : const ExcludeSemantics(child: Icon(Icons.event, size: 18, color: AppColors.muted)),
            ),
            child: Text(ctrl.text, style: const TextStyle(fontSize: 16)),
          ),
        ),
      );
    }
    final typed = [for (final x in shown) if (x._typed) x];
    final next = typed.skipWhile((x) => x != f).skip(1).firstOrNull;
    return TextField(
      enableIMEPersonalizedLearning: false,
      controller: ctrl,
      focusNode: _focus[f.key],
      autofocus: f == typed.first,
      keyboardType: f.numeric ? TextInputType.numberWithOptions(decimal: true, signed: f.signed) : (f.lines > 1 ? TextInputType.multiline : TextInputType.text),
      textCapitalization: f.numeric || f.obscure ? TextCapitalization.none : TextCapitalization.sentences,
      textInputAction: f.lines > 1 ? TextInputAction.newline : (next == null ? TextInputAction.done : TextInputAction.next),
      onEditingComplete: f.lines > 1 ? null : () => next == null ? _submit() : _focus[next.key]!.requestFocus(),
      onChanged: (_) => _changed(f),
      obscureText: f.obscure,
      autocorrect: !f.obscure, // пароль не должен попасть в подсказки и словарь клавиатуры
      enableSuggestions: !f.obscure,
      minLines: f.obscure ? 1 : f.lines,
      maxLines: f.obscure ? 1 : f.lines,
      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 60), // вместе с полем видна и причина под ним
      decoration: decoration,
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown();
    return UnsavedGuard(
      dirty: () => _dirty,
      child: AlertDialog(
        backgroundColor: AppColors.card,
        insetPadding: const EdgeInsets.all(16),
        scrollable: true, // заголовок прокручивается вместе с полями: набок и с клавиатурой места едва хватает на одно поле
        title: Text(widget.title, style: const TextStyle(fontSize: 16)),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final f in shown) Padding(key: _rows[f.key], padding: const EdgeInsets.only(top: 6, bottom: 8), child: _field(f, shown)),
              if (_refusal != null)
                Semantics(
                  key: _refusalKey,
                  liveRegion: true, // программа чтения экрана называет причину сразу
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_refusal!, key: const ValueKey('form_refusal'), style: const TextStyle(color: AppColors.text, fontSize: 13)),
                  ),
                ),
              if (widget.footer != null)
                Align(alignment: Alignment.centerLeft, child: Text(widget.footer!, style: const TextStyle(color: AppColors.muted, fontSize: 11))),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr.cancel, style: const TextStyle(color: AppColors.muted)),
          ),
          ElevatedButton(
            style: widget.danger ? ElevatedButton.styleFrom(backgroundColor: AppColors.red) : null,
            onPressed: _submit,
            child: Text(widget.actionLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

/// Выпадающий список без устаревшего DropdownButtonFormField.value.
class LabeledDropdown extends StatelessWidget {
  final String label;
  final String? help; // пояснение под списком
  final String? error; // почему выбор не подходит
  final Color? labelColor;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String> onChanged;

  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.labelColor,
    this.help,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final large = tightLayout(context);
    final field = InputDecorator(
        decoration: InputDecoration(
          labelText: large ? null : label, // крупным шрифтом — над полем, как у [LabeledField]
          helperText: help,
          errorText: error,
          labelStyle: labelColor == null ? null : TextStyle(color: labelColor, fontSize: 11),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: items.containsKey(value) ? value : null,
            isExpanded: true,
            itemHeight: null, // длинный вариант переносится на вторую строку, а не обрезается
            dropdownColor: AppColors.field,
            items: [
              for (final e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            // высота поля — по выбранному: по умолчанию её задаёт самый длинный вариант, и крупным шрифтом поле занимает треть экрана
            selectedItemBuilder: (_) => [for (final _ in items.entries) Align(alignment: Alignment.centerLeft, child: Text(items[value] ?? ''))],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
    );
    // подпись поля читается вместе с выбранным значением: «Метрика A, Шаги»
    return MergeSemantics(
      child: large ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [fieldCaption(label), field]) : field,
    );
  }
}
