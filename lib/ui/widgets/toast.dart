import 'package:material_ui/material_ui.dart';

/// Короткое сообщение внизу экрана, при желании — с действием («Отменить»). Новое сразу заменяет прежние, а не ждёт в очереди,
/// и исчезает само. С программой чтения экрана сообщение с действием остаётся: до кнопки нужно успеть дойти.
void showToast(BuildContext context, String text, {String? action, VoidCallback? onAction}) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(text),
      duration: Duration(seconds: action == null ? 4 : 8),
      persist: action != null && MediaQuery.accessibleNavigationOf(context),
      action: action == null ? null : SnackBarAction(label: action, onPressed: onAction!),
    ));
}
