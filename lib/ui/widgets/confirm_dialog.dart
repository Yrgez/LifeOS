import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../../l10n/l10n.dart';

/// Диалог подтверждения. true — пользователь подтвердил.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel, // null — «Подтвердить»
  String? cancelLabel, // null — «Отмена»; для «Отменить …?» — «Нет»: «Отмена» и «Отменить» рядом не различить
  bool danger = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.card,
      insetPadding: const EdgeInsets.all(16),
      scrollable: true,
      title: Text(title, style: const TextStyle(fontSize: 16)),
      content: Text(message, style: const TextStyle(color: AppColors.text, fontSize: 13)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(cancelLabel ?? tr.cancel, style: const TextStyle(color: AppColors.muted))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: danger ? AppColors.red : AppColors.accent),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel ?? tr.confirm, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Закрытие с несохранённым вводом («Назад», касание мимо окна) — только после вопроса. Ничего не введено — закрывается сразу.
class UnsavedGuard extends StatelessWidget {
  final bool Function() dirty;
  final Widget child;
  const UnsavedGuard({super.key, required this.dirty, required this.child});

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (dirty() && !await confirmDialog(context, title: tr.discardQ, message: tr.discardMsg, confirmLabel: tr.close)) return;
          if (context.mounted) Navigator.pop(context);
        },
        child: child,
      );
}
