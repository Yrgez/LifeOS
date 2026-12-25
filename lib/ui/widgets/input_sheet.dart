import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'confirm_dialog.dart';
import 'section_header.dart';
import '../../l10n/l10n.dart';

/// Лист ввода во всю высоту содержимого, клавиатура его поднимает. true — записано.
Future<bool> showInputSheet(BuildContext context, WidgetBuilder builder) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false, // потянутый вниз лист закрылся бы в обход вопроса о введённом
      showDragHandle: false,
      barrierLabel: tr.close, // иначе фон под листом программа чтения экрана зовёт «Маска»
      builder: builder,
    ) ??
    false;

/// Рамка листа ввода (событие, задача, процесс): заголовок прокручивается вместе с полями, кнопка сохранения закреплена внизу.
/// Закрывается, когда [onSave] записал введённое (вернул true); с несохранённым вводом — после вопроса.
class InputSheet extends StatefulWidget {
  final String title;
  final bool Function() dirty;
  final List<Widget> children;
  final Key? saveKey;
  final String saveLabel;
  final bool Function() onSave;
  final String? refusal; // почему не записано всё вместе; причина у поля — под полем
  const InputSheet({super.key, required this.title, required this.dirty, required this.children, this.saveKey, required this.saveLabel, required this.onSave, this.refusal});

  @override
  State<InputSheet> createState() => _InputSheetState();
}

class _InputSheetState extends State<InputSheet> {
  bool _saved = false; // второе касание, пока лист закрывается, не запишет то же ещё раз

  void _save() {
    if (_saved || !widget.onSave()) return;
    _saved = true;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final footer = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldError(widget.refusal, key: const ValueKey('sheet_refusal')),
        ElevatedButton(
          key: widget.saveKey,
          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56), padding: const EdgeInsets.fromLTRB(24, 0, 8, 0)),
          onPressed: _save,
          child: Row(
            children: [
              Expanded(child: Text(widget.saveLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward, size: 18, color: AppColors.text),
              ),
            ],
          ),
        ),
      ],
    );
    return UnsavedGuard(
      dirty: widget.dirty,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: LayoutBuilder(
          builder: (context, box) {
            // телефон набок с открытой клавиатурой: закреплённая кнопка заняла бы половину места — там она в конце полей
            final pinned = box.maxHeight >= 360;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Heading(widget.title, level: 1, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.4))),
                            IconButton(
                              tooltip: tr.close,
                              onPressed: () => Navigator.maybePop(context),
                              style: IconButton.styleFrom(backgroundColor: AppColors.raised, side: const BorderSide(color: AppColors.border)),
                              icon: const Icon(Icons.close, size: 18, color: AppColors.text),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...widget.children,
                        if (!pinned) Padding(padding: const EdgeInsets.only(top: 12), child: footer),
                      ],
                    ),
                  ),
                ),
                if (pinned) Padding(padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.paddingOf(context).bottom), child: footer),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Причина под тем, что текстовым полем не является (выбор измерений). null — ничего.
class FieldError extends StatelessWidget {
  final String? text;
  const FieldError(this.text, {super.key});

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Semantics(
          liveRegion: true, // программа чтения экрана называет причину сразу
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(text!, style: const TextStyle(color: AppColors.text, fontSize: 13))),
        );
}

/// Ошибки полей: поле → причина. Кнопка сохранения не гаснет молча, а называет, чего не хватает, и прокручивает к первому.
mixin InputErrors<T extends StatefulWidget> on State<T> {
  Map<String, String> errors = const {};
  final _anchors = <String, GlobalKey>{};

  /// Метка поля [id] для прокрутки к нему.
  GlobalKey anchor(String id) => _anchors[id] ??= GlobalKey();

  /// [found] — причины по полям в порядке сверху вниз (null — подходит). true — ошибок нет.
  bool passes(Map<String, String?> found) {
    setState(() => errors = {for (final e in found.entries) if (e.value != null) e.key: e.value!});
    if (errors.isEmpty) return true;
    revealField(anchor(errors.keys.first));
    return false;
  }

  /// Поле исправляют — причина больше не нужна.
  void fixing(String id) => setState(() => errors = {...errors}..remove(id));
}

/// Прокрутить к полю: причина за краем окна или под клавиатурой не видна.
void revealField(GlobalKey key) => WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = key.currentContext;
      if (ctx != null) unawaited(Scrollable.ensureVisible(ctx, alignment: 0.5, duration: const Duration(milliseconds: 150)));
    });
