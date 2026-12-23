import 'package:flutter/services.dart';

/// Одно напоминание: когда и что показать. Время — местное: после смены часового пояса останется тем же на часах.
class ScheduledReminder {
  final int id;
  final DateTime at;
  final String title;
  final String body;
  const ScheduledReminder({required this.id, required this.at, required this.title, required this.body});

  Map<String, Object> toMap() => {'id': id, 'at': at.millisecondsSinceEpoch, 'title': title, 'body': body};
}

/// Локальные напоминания на Android: будильники и уведомления без сети.
class LocalReminders {
  static const _ch = MethodChannel('catenna/local_reminders');

  /// Уведомления разрешены (Android 13+ — разрешение, раньше — системный переключатель приложения).
  static Future<bool> permitted() async => await _ch.invokeMethod<bool>('permitted') ?? false;

  /// Запрос разрешения на уведомления (Android 13+); true — разрешено. [openSettings] — если система спросить не может
  /// (Android 12 и раньше, отказ «навсегда»), открыть настройки уведомлений приложения.
  static Future<bool> requestPermission({bool openSettings = false}) async =>
      await _ch.invokeMethod<bool>('requestPermission', {'openSettings': openSettings}) ?? false;

  /// Заменяет всё расписание: прежние напоминания отменяются, новые ставятся.
  static Future<void> replaceAll(List<ScheduledReminder> reminders) =>
      _ch.invokeMethod<void>('replaceAll', {'items': [for (final r in reminders) r.toMap()]});
}
