import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/app_log.dart';
import 'app_lock.dart';
import 'backup_cipher.dart';
import 'biometric_authenticator.dart';
import 'db_encryption.dart';
import 'security_settings.dart';
import '../state/reminders.dart';
import 'auto_backup.dart';
import '../l10n/l10n.dart';

/// Запускает действие при закрытой базе и остановленной очереди сохранений (`SqliteAppRepository.exclusive`).
typedef ExclusiveRunner = Future<T> Function<T>(Future<T> Function() action);

class EncryptionResult {
  final bool ok;
  final String? message;
  const EncryptionResult.success() : ok = true, message = null;
  const EncryptionResult.failure(String this.message) : ok = false;
}

/// Всё, что связано с безопасностью, в одном объекте для интерфейса: блокировка, шифрование базы, шифрование копий.
class SecurityService extends ChangeNotifier {
  SecurityService({
    required this.lock,
    this.encryption,
    this.flushStorage,
    this.exclusive,
    this.onStorageReset,
    this.backupCipher = const BackupCipher(),
    this.backup,
    this.reminders,
  }) {
    lock.addListener(_syncReminders);
  }

  @override
  void dispose() {
    lock.removeListener(_syncReminders);
    super.dispose();
  }

  /// Заглушка для тестов интерфейса и превью: блокировка выключена, шифрование базы недоступно.
  factory SecurityService.disabled() {
    final lock = AppLock(authenticator: FakeAuthenticator(available: false), settings: SecuritySettings())..start();
    return SecurityService(lock: lock, backupCipher: const BackupCipher(iterations: 1000));
  }

  final AppLock lock;

  /// null — шифрование базы не поддерживается (нет SQLCipher/хранилища ключей).
  final DbEncryptionManager? encryption;
  final Future<void> Function()? flushStorage;
  final ExclusiveRunner? exclusive;

  /// Вызывается после сброса хранилища: приложению нужно заново прочитать (создать) данные.
  final Future<void> Function()? onStorageReset;

  final BackupCipher backupCipher;

  /// Автоматическая резервная копия в выбранную папку; null — недоступна (тесты, превью).
  final AutoBackup? backup;

  /// Локальные напоминания; null — недоступны (тесты, превью).
  final Reminders? reminders;

  bool _encrypted = false;
  bool _busy = false;

  bool get encryptionSupported => encryption != null && exclusive != null;
  bool get encrypted => _encrypted;
  bool get busy => _busy;

  Future<void> init() async {
    try {
      _encrypted = await encryption?.isEncrypted() ?? false;
    } catch (e, st) {
      AppLog.e('crypto', 'could not determine the encryption state', e, st);
    }
    reminders?.privateBills = _privateBills; // первое расписание ставит запуск (main), уже с этим признаком
    notifyListeners();
  }

  /// Напоминания о счетах — без названий и сумм, пока включено шифрование базы или блокировка: иначе шторка уведомлений
  /// показывала бы то, что закрыто в приложении. При смене — перепланировать.
  bool get _privateBills => _encrypted || lock.enabled;

  void _syncReminders() {
    final r = reminders;
    if (r == null || r.privateBills == _privateBills) return;
    r.privateBills = _privateBills;
    unawaited(r.resync());
  }

  /// Включает или выключает шифрование базы. Накопленные изменения сначала записываются, затем база закрывается,
  /// копируется в новую форму и открывается заново; сохранения, вызванные за это время, ждут своей очереди.
  Future<EncryptionResult> setEncryption(bool enable) async {
    if (!encryptionSupported) {
      AppLog.w('crypto', 'encryption change refused: not supported on this device');
      return EncryptionResult.failure(tr.encUnavailable);
    }
    if (_busy) {
      AppLog.w('crypto', 'encryption change refused: another operation is in progress');
      return EncryptionResult.failure(tr.operationInProgress);
    }
    if (enable == _encrypted) return const EncryptionResult.success();
    _busy = true;
    notifyListeners();
    try {
      await flushStorage?.call();
      await exclusive!<void>(() => encryption!.setEncrypted(enable));
      _encrypted = enable;
      _syncReminders();
      return const EncryptionResult.success();
    } catch (e, st) {
      // подробности (файлы, WAL, число строк) — в журнал; человеку — что данные не изменены
      AppLog.e('crypto', enable ? 'enabling encryption failed, the original database is kept' : 'disabling encryption failed, the original database is kept', e, st);
      return EncryptionResult.failure(tr.encChangeFailed);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Удаляет базу и ключ (например, если ключ утерян и данные не открыть) и просит приложение начать заново.
  Future<EncryptionResult> resetStorage() async {
    final enc = encryption;
    final run = exclusive;
    if (enc == null || run == null) return EncryptionResult.failure(tr.resetUnavailable);
    if (_busy) {
      AppLog.w('storage', 'storage reset refused: another operation is in progress');
      return EncryptionResult.failure(tr.operationInProgress);
    }
    _busy = true;
    notifyListeners();
    try {
      AppLog.w('storage', 'storage reset requested by the user: deleting the database and the key');
      await run<void>(enc.destroy);
      _encrypted = false;
      _syncReminders();
      await onStorageReset?.call();
      return const EncryptionResult.success();
    } catch (e, st) {
      AppLog.e('storage', 'storage reset failed', e, st);
      return EncryptionResult.failure(tr.resetFailed);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
