import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_log.dart';
import '../core/backup_schedule.dart';
import '../data/backup_storage.dart';
import '../state/app_controller.dart';
import 'backup_cipher.dart';
import 'key_store.dart';
import '../l10n/l10n.dart';

/// Итог попытки сделать копию.
enum BackupOutcome { done, notConfigured, noAccess, failed }

/// Автоматическая резервная копия: зашифрованная паролем копия всех данных — в папку, которую человек выбрал
/// (на телефоне или в облаке через системный проводник). Делается при запуске и возвращении в приложение,
/// если пора; хранятся последние [backupKeepCount] копий.
///
/// Настройки — устройства, а не данных (SharedPreferences): адрес папки на другом телефоне ничего не значит.
/// Пароль копий — в защищённом хранилище (Android Keystore); восстановить копию без него нельзя.
/// Ничего не отправляется туда, куда человек сам не указал.
class AutoBackup extends ChangeNotifier {
  static const passKey = 'backup_passphrase';
  static const _kFolder = 'bk_folder';
  static const _kFolderName = 'bk_folder_name';
  static const _kInterval = 'bk_interval_days';
  static const _kLast = 'bk_last_ms';
  static const _kLastFile = 'bk_last_file';
  static const _kError = 'bk_error';

  AutoBackup({
    required this.controller,
    required this.storage,
    required this.keys,
    this.cipher = const BackupCipher(useIsolate: true),
    SharedPreferences? prefs,
    DateTime Function()? clock,
  })  : _prefs = prefs,
        _clock = clock ?? DateTime.now;

  /// Заглушка: автокопия недоступна (тесты интерфейса, платформы без хранилища).
  factory AutoBackup.disabled(AppController controller) =>
      AutoBackup(controller: controller, storage: const UnsupportedBackupStorage(), keys: MemoryKeyStore());

  final AppController controller;
  final BackupStorage storage;
  final KeyStore keys;
  final BackupCipher cipher;
  final DateTime Function() _clock;
  SharedPreferences? _prefs;

  String? _folder;
  String? _folderName;
  int _intervalDays = 7;
  DateTime? _lastAt;
  String? _lastFile;
  String? _error;
  bool _hasPassword = false;
  bool _running = false;

  bool get supported => storage is! UnsupportedBackupStorage;
  String? get folder => _folder;
  String? get folderName => _folderName;
  int get intervalDays => _intervalDays;
  DateTime? get lastAt => _lastAt;
  String? get lastFile => _lastFile;

  /// Последняя ошибка автокопии (сбрасывается удачной копией); null — ошибок нет.
  String? get error => _error;
  bool get hasPassword => _hasPassword;
  bool get configured => _folder != null && _hasPassword;
  bool get running => _running;

  /// Напоминание на «Сегодня»: копий нет давно (или вовсе), либо автокопия перестала получаться.
  bool needsAttention(DateTime now) {
    if (!supported) return false;
    if (_error != null) return true;
    final d = daysSinceBackup(_lastAt, now);
    return d == null || d >= backupReminderDays;
  }

  Future<SharedPreferences> get _p async => _prefs ??= await SharedPreferences.getInstance();

  Future<void> init() async {
    try {
      final p = await _p;
      _folder = p.getString(_kFolder);
      _folderName = p.getString(_kFolderName);
      final i = p.getInt(_kInterval) ?? 7;
      _intervalDays = backupIntervalOptions.contains(i) ? i : 7;
      final last = p.getInt(_kLast);
      _lastAt = last == null ? null : DateTime.fromMillisecondsSinceEpoch(last);
      _lastFile = p.getString(_kLastFile);
      _error = p.getString(_kError);
      _hasPassword = (await keys.read(passKey))?.isNotEmpty ?? false;
      AppLog.i('backup', 'auto backup state', {
        'supported': supported,
        'folder': _folder != null,
        'password': _hasPassword,
        'intervalDays': _intervalDays,
        'lastAt': _lastAt,
        'lastError': _error != null,
      });
    } catch (e, st) {
      AppLog.e('backup', 'reading auto backup settings failed', e, st);
    }
    notifyListeners();
  }

  /// Выбор папки: true — выбрана, false — человек передумал, null — не получилось (причина — в журнале).
  /// Доступ к прежней папке возвращается системе.
  Future<bool?> chooseFolder() async {
    try {
      final f = await storage.pickFolder();
      if (f == null) {
        AppLog.i('backup', 'folder choice cancelled');
        return false;
      }
      final previous = _folder;
      _folder = f;
      _folderName = await storage.folderName(f);
      _error = null;
      final p = await _p;
      await p.setString(_kFolder, f);
      if (_folderName != null) await p.setString(_kFolderName, _folderName!);
      await p.remove(_kError);
      if (previous != null && previous != f) await _release(previous);
      AppLog.i('backup', 'backup folder chosen');
      notifyListeners();
      return true;
    } catch (e, st) {
      AppLog.e('backup', 'choosing the backup folder failed', e, st);
      return null;
    }
  }

  Future<void> _release(String folder) async {
    try {
      await storage.release(folder);
      AppLog.i('backup', 'access to the previous backup folder released');
    } catch (e, st) {
      AppLog.e('backup', 'releasing access to the backup folder failed', e, st);
    }
  }

  /// Пароль копий. Хранится в защищённом хранилище устройства; нужен, чтобы восстановить копию на другом телефоне.
  Future<bool> setPassword(String passphrase) async {
    if (passphrase.length < BackupCipher.minPassphraseLength) {
      AppLog.w('backup', 'backup password rejected: too short', {'min': BackupCipher.minPassphraseLength});
      return false;
    }
    await keys.write(passKey, passphrase);
    _hasPassword = true;
    AppLog.i('backup', 'backup password set');
    notifyListeners();
    return true;
  }

  Future<void> setInterval(int days) async {
    if (!backupIntervalOptions.contains(days)) return;
    _intervalDays = days;
    await (await _p).setInt(_kInterval, days);
    notifyListeners();
  }

  /// Отключить автокопию: забыть папку (и вернуть доступ к ней) и пароль. Уже сделанные копии остаются в папке.
  Future<void> disable() async {
    final p = await _p;
    final previous = _folder;
    for (final k in [_kFolder, _kFolderName, _kError]) {
      await p.remove(k);
    }
    await keys.delete(passKey);
    _folder = _folderName = _error = null;
    _hasPassword = false;
    AppLog.i('backup', 'auto backup turned off by the user');
    if (previous != null) await _release(previous);
    notifyListeners();
  }

  /// Копия, если пора (вызывается при запуске и возвращении в приложение). Ошибки не всплывают — запоминаются.
  Future<BackupOutcome?> maybeRun() async {
    if (!supported || !configured || _running || !controller.loaded) {
      if (supported && !configured) AppLog.i('backup', 'auto backup skipped: not configured', {'folder': _folder != null, 'password': _hasPassword});
      if (supported && !controller.loaded) AppLog.w('backup', 'auto backup skipped: data not loaded');
      return null;
    }
    if (!backupDue(_lastAt, _clock(), _intervalDays)) return null;
    return runNow();
  }

  /// Сделать копию сейчас. Старые копии удаляются только после того, как новая записана.
  Future<BackupOutcome> runNow() async {
    if (!configured) {
      AppLog.w('backup', 'backup refused: folder or password missing', {'folder': _folder != null, 'password': _hasPassword});
      return BackupOutcome.notConfigured;
    }
    if (_running) {
      AppLog.w('backup', 'backup refused: another backup is running');
      return BackupOutcome.failed;
    }
    if (controller.loadFailed) {
      // данные прочитаны не полностью: такая копия вытеснила бы из папки прежние, целые
      AppLog.w('backup', 'backup refused: data was not read completely, earlier backups are kept');
      await _fail(await _p, tr.backupPartialData);
      notifyListeners();
      return BackupOutcome.failed;
    }
    _running = true;
    notifyListeners();
    final p = await _p;
    try {
      final folder = _folder!;
      final sw = Stopwatch()..start();
      if (!await storage.hasAccess(folder)) {
        AppLog.w('backup', 'backup failed: no access to the folder (permission revoked or folder deleted)');
        await _fail(p, tr.backupNoFolderAccess(_folderName ?? tr.backupsFolderDefault));
        return BackupOutcome.noAccess;
      }
      final pass = await keys.read(passKey);
      if (pass == null || pass.isEmpty) {
        AppLog.w('backup', 'backup failed: the password is missing from secure storage');
        _hasPassword = false;
        await _fail(p, tr.backupNoPassword);
        return BackupOutcome.notConfigured;
      }
      final now = _clock();
      final encrypted = await cipher.encrypt(controller.exportBackup(), pass);
      final taken = {for (final f in await storage.list(folder)) f.name};
      var name = backupFileName(now);
      // имя занято — система дала бы файлу своё («… (1)»), и копия не нашлась бы при проверке
      for (var n = 2; taken.contains(name); n++) {
        name = backupFileName(now).replaceFirst(backupFileExtension, '-$n$backupFileExtension');
      }
      final bytes = Uint8List.fromList(utf8.encode(encrypted));
      await storage.write(folder, name, bytes);
      // проверка до очистки: файл появился в папке и (если папка сообщает размер) записан целиком;
      // иначе копия не считается сделанной, и прежние копии не удаляются
      final all = await storage.list(folder);
      final written = all.where((f) => f.name == name).firstOrNull;
      if (written == null || (written.size > 0 && written.size != bytes.length)) {
        AppLog.e('backup', 'backup written but not confirmed by the folder — old backups kept', null, null,
            {'file': name, 'found': written != null, 'size': written?.size, 'expected': bytes.length});
        // обрезанный файл восстановить нельзя, а среди восьми хранимых он вытеснил бы хорошую копию
        if (written != null) {
          try {
            await storage.delete(folder, written.id);
          } catch (e, st) {
            AppLog.e('backup', 'could not remove the incomplete backup file', e, st, {'file': name});
          }
        }
        await _fail(p, tr.backupNotConfirmed);
        return BackupOutcome.failed;
      }
      _lastAt = now;
      _lastFile = name;
      _error = null;
      await p.setInt(_kLast, now.millisecondsSinceEpoch);
      await p.setString(_kLastFile, name);
      await p.remove(_kError);
      // очистка — после проверенной записи и по возможности: её сбой копию не отменяет
      try {
        final drop = backupsToDelete(all.map((f) => f.name));
        for (final f in all) {
          if (drop.contains(f.name)) await storage.delete(folder, f.id);
        }
        AppLog.i('backup', 'backup written', {'file': name, 'bytes': bytes.length, 'ms': sw.elapsedMilliseconds, 'kept': all.length - drop.length, 'deleted': drop.length});
      } catch (e, st) {
        AppLog.e('backup', 'backup written, but old backups were not removed', e, st, {'file': name});
      }
      return BackupOutcome.done;
    } catch (e, st) {
      AppLog.e('backup', 'backup failed', e, st);
      await _fail(p, tr.backupWriteFailed(e is PlatformException ? e.message ?? e.code : AppLog.describeError(e)));
      return BackupOutcome.failed;
    } finally {
      _running = false;
      notifyListeners();
    }
  }

  Future<void> _fail(SharedPreferences p, String message) async {
    _error = message;
    await p.setString(_kError, message);
  }
}
