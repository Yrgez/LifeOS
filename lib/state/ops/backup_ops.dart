part of '../app_controller.dart';

/// Резервная копия и открытый экспорт: копия целиком, CSV и Markdown, восстановление из копии.
extension BackupOps on AppController {
  /// Открытый экспорт: CSV-таблица по [kind] (events, transactions, days, weights, sets) или null — нет такого набора.
  String? exportCsv(String kind) => switch (kind) {
        'events' => eventsCsv(_d.events,
            goalTitles: {for (final g in _d.goals) g.id: g.title}, processTitles: {for (final p in _d.processes) p.id: p.title}),
        'transactions' => transactionsCsv(_d.transactions),
        'days' => snapshotsCsv(_d.snapshots.values),
        'weights' => weightsCsv(_d.weights),
        'sets' => setsCsv(_d.workoutSets, _d.muscles),
        'checkins' => checkInsCsv(_d.checkIns),
        _ => null,
      };

  /// Хроника в Markdown — читается без приложения.
  String exportChronicleMarkdown() => chronicleMarkdown(
        userName: _d.userName,
        now: _clock(),
        entries: chronicle,
        snapshots: _d.snapshots,
        currentEvents: events,
        processes: _d.processes,
        checkIns: checkInsByDay,
      );

  String exportBackup() => const JsonEncoder.withIndent('  ').convert(_d.toJson());

  /// Заменяет ВСЕ данные. false — текст не является корректной копией или восстанавливать сейчас нельзя ([restoreBlocked]);
  /// данные не тронуты. Повреждённые данные копия заменяет целиком, поэтому запрет записи с них снимается.
  bool importBackup(String raw) {
    if (_restoreBlocked) return _reject('importBackup', '_restoreBlocked (storage state unknown or a newer schema)');
    try {
      final j = jsonDecode(raw);
      if (j is! Map<String, dynamic>) {
        AppLog.w('import', 'backup rejected: not a JSON object', {'chars': raw.length});
        return false;
      }
      final v = j['schemaVersion'];
      if (v is! int || v < kMinSchemaVersion || v > kSchemaVersion) {
        // старее — копии тестовых сборок LIFE OS
        AppLog.w('import', 'backup rejected: unsupported schema', {'schema': v, 'supported': '$kMinSchemaVersion..$kSchemaVersion'});
        return false;
      }
      _d = AppData.fromJson(j, now: _clock(), strict: true);
      _syncRegistries();
      _pending.markFull();
      _loaded = true; // пользователь явно задал данные — можно писать
      _writesBlocked = false;
      _reportedUnsaved = false;
      AppLog.i('import', 'backup restored: all data replaced', {
        'schema': v,
        'events': _d.events.length,
        'transactions': _d.transactions.length,
        'sets': _d.workoutSets.length,
        'goals': _d.goals.length,
      });
    } catch (e, st) {
      AppLog.e('import', 'backup rejected: invalid data (nothing changed)', e, st);
      return false;
    }
    _rollOverDays();
    _generateRecurring();
    _commit(() {});
    return true;
  }
}
