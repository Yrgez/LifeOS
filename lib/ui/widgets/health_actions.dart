import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../state/app_controller.dart';
import 'toast.dart';
import '../../l10n/l10n.dart';

/// Строка статуса Health Connect (общая для карточки здоровья, настроек и знакомства).
String healthStatusLine(AppController c) {
  if (c.healthMessage != null) return c.healthMessage!;
  if (!c.healthSupported) return tr.manualEntryAndroid;
  if (!c.healthEnabled) return tr.manualEntryConnect;
  final t = c.lastHealthSync;
  if (t == null) return tr.healthWaitingSync;
  return tr.healthSyncedAt(dayKey(t) == dayKey(c.now) ? fmtTime(t) : '${fmtDate(t)} ${fmtTime(t)}');
}

/// Подключает Health Connect (если ещё не подключён) или синхронизирует данные и показывает итог.
Future<void> syncHealthWithToast(BuildContext context, AppController c) async {
  final st = c.healthEnabled ? await c.syncHealth() : await c.connectHealth();
  if (!context.mounted) return;
  showToast(context, switch (st) {
    HealthSyncStatus.ok => tr.healthUpdated,
    HealthSyncStatus.unsupported => tr.healthUnsupported,
    HealthSyncStatus.permissionDenied => c.healthMessage ?? tr.healthDenied,
    HealthSyncStatus.failed => c.healthMessage ?? tr.syncFailed,
    HealthSyncStatus.busy => tr.syncInProgress,
  });
}
