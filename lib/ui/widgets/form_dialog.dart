import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../../l10n/l10n.dart';

class FieldSpec {
  final String key;
  final String label;
  final String initial;
  final bool numeric;
  final int lines;
  final bool obscure; // скрывать ввод (пароли)
  final Map<String, String>? options; // если задано — выпадающий список (value -> подпись)
  final String? help; // пояснение под полем: переносится по строкам, а не обрезает подпись многоточием
  const FieldSpec(this.key, this.label, {this.initial = '', this.numeric = false, this.lines = 1, this.obscure = false, this.options, this.help});
}

Future<Map<String, String>?> showFormDialog(
  BuildContext context, {
  required String title,
  required List<FieldSpec> fields,
  required String actionLabel,
  Color accent = AppColors.accent,
  Color actionTextColor = Colors.black,
  bool Function(Map<String, String>)? validate,
  String? invalidHint, // что показать, если [validate] не принял ввод; по умолчанию — «проверьте поля»
  String? footer,
}) {
  return showDialog<Map<String, String>>(
    context: context,
    builder: (_) => _FormDialog(
      title: title,
      footer: footer,
      fields: fields,
      actionLabel: actionLabel,
      accent: accent,
      actionTextColor: actionTextColor,
      validate: validate,
      invalidHint: invalidHint,
    ),
  );
}

class _FormDialog extends StatefulWidget {
  final String title;
  final List<FieldSpec> fields;
  final String actionLabel;
  final Color accent;
  final Color actionTextColor;
  final bool Function(Map<String, String>)? validate;
  final String? invalidHint;
  final String? footer; // пояснение под полями (например, журнал правок записи)

  const _FormDialog({
    required this.title,
    this.footer,
    required this.fields,
    required this.actionLabel,
    required this.accent,
    required this.actionTextColor,
    this.validate,
    this.invalidHint,
  });

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final Map<String, TextEditingController> _ctrls = {};
  final Map<String, String> _choices = {};
  bool _invalid = false; // последнее нажатие «Сохранить» не принято

  @override
  void initState() {
    super.initState();
    for (final f in widget.fields) {
      if (f.options != null) {
        _choices[f.key] = f.options!.containsKey(f.initial) ? f.initial : f.options!.keys.first;
      } else {
        _ctrls[f.key] = TextEditingController(text: f.initial);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> _collect() => {
        for (final e in _ctrls.entries) e.key: e.value.text.trim(),
        ..._choices,
      };

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(widget.title, style: const TextStyle(fontSize: 16)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final f in widget.fields)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: f.options != null
                    ? LabeledDropdown(
                        label: f.label,
                        help: f.help,
                        value: _choices[f.key]!,
                        items: f.options!,
                        onChanged: (v) => setState(() => _choices[f.key] = v),
                      )
                    : TextField(
                        enableIMEPersonalizedLearning: false,
                        controller: _ctrls[f.key],
                        keyboardType: f.numeric
                            ? const TextInputType.numberWithOptions(decimal: true)
                            : (f.lines > 1 ? TextInputType.multiline : TextInputType.text),
                        obscureText: f.obscure,
                        autocorrect: !f.obscure, // пароль не должен попасть в подсказки и словарь клавиатуры
                        enableSuggestions: !f.obscure,
                        minLines: f.obscure ? 1 : f.lines,
                        maxLines: f.obscure ? 1 : f.lines,
                        decoration: InputDecoration(labelText: f.label, helperText: f.help, helperMaxLines: 3),
                      ),
              ),
            if (_invalid)
              Semantics(
                liveRegion: true, // программа чтения экрана называет причину сразу
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(widget.invalidHint ?? tr.notSavedCheckFields, key: const ValueKey('form_invalid'), style: const TextStyle(color: AppColors.text, fontSize: 13)),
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
          style: ElevatedButton.styleFrom(backgroundColor: widget.accent),
          onPressed: () {
            final v = _collect();
            if (widget.validate?.call(v) ?? true) {
              Navigator.pop(context, v);
            } else {
              setState(() => _invalid = true);
            }
          },
          child: Text(widget.actionLabel, style: TextStyle(color: widget.actionTextColor, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

/// Выпадающий список без устаревшего DropdownButtonFormField.value.
class LabeledDropdown extends StatelessWidget {
  final String label;
  final String? help; // пояснение под списком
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
  });

  @override
  Widget build(BuildContext context) {
    // подпись поля читается вместе с выбранным значением: «Метрика A, Шаги»
    return Semantics(
      label: label,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          helperText: help,
          helperMaxLines: 3,
          labelStyle: labelColor == null ? null : TextStyle(color: labelColor, fontSize: 11),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: items.containsKey(value) ? value : null,
            isExpanded: true,
            dropdownColor: AppColors.field,
            items: [
              for (final e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ),
    );
  }
}
