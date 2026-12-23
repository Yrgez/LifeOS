import '../core/reminders.dart';

/// Показ напоминаний устройством. Плагин — только в реализации (`local_reminder_scheduler.dart`).
abstract class ReminderScheduler {
  bool get supported;

  /// Уведомления разрешены системой.
  Future<bool> permitted();

  /// Запрос разрешения (Android 13+); true — разрешено. [openSettings] — если система спросить не может
  /// (Android 12 и раньше, отказ «навсегда»), открыть её настройки уведомлений.
  Future<bool> requestPermission({bool openSettings = false});

  /// Заменяет всё расписание.
  Future<void> replaceAll(List<ReminderPlan> plans);
}

/// Платформа без напоминаний (тесты интерфейса, компьютер).
class UnsupportedReminderScheduler implements ReminderScheduler {
  const UnsupportedReminderScheduler();
  @override
  bool get supported => false;
  @override
  Future<bool> permitted() async => false;
  @override
  Future<bool> requestPermission({bool openSettings = false}) async => false;
  @override
  Future<void> replaceAll(List<ReminderPlan> plans) async {}
}

/// Для тестов: запоминает последнее расписание.
class MemoryReminderScheduler implements ReminderScheduler {
  bool allowed;
  bool grantOnRequest;
  List<ReminderPlan> scheduled = const [];
  int replaceCalls = 0;
  int settingsOpened = 0;
  MemoryReminderScheduler({this.allowed = false, this.grantOnRequest = true});

  @override
  bool get supported => true;
  @override
  Future<bool> permitted() async => allowed;
  @override
  Future<bool> requestPermission({bool openSettings = false}) async {
    allowed = allowed || grantOnRequest;
    if (!allowed && openSettings) settingsOpened++;
    return allowed;
  }

  @override
  Future<void> replaceAll(List<ReminderPlan> plans) async {
    replaceCalls++;
    scheduled = List.of(plans);
  }
}
