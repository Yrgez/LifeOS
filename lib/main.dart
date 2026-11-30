import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui';

import 'package:flutter/foundation.dart' show kProfileMode, kReleaseMode;

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart' show getDatabasesPath;

import 'app.dart';
import 'core/app_log.dart';
import 'core/app_version.dart';
import 'data/app_data.dart';
import 'data/folder_backup_storage.dart';
import 'data/local_reminder_scheduler.dart';
import 'data/health_connect_source.dart';
import 'data/sqlcipher_opener.dart';
import 'data/sqlite_app_repository.dart';
import 'security/app_lock.dart';
import 'security/auto_backup.dart';
import 'security/backup_cipher.dart';
import 'security/db_encryption.dart';
import 'security/local_auth_authenticator.dart';
import 'security/screen_security.dart';
import 'security/secure_key_store.dart';
import 'security/security_service.dart';
import 'security/security_settings.dart';
import 'state/app_controller.dart';
import 'state/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final startup = Stopwatch()..start();

  // Глобальный перехват ошибок: больше никаких тихих падений — каждое попадает в журнал со стеком.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLog.e('app', 'Flutter framework error', details.exception, details.stack, {
      if (details.library != null) 'library': details.library,
      if (details.context != null) 'context': details.context!.toDescription(),
    });
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLog.e('app', 'uncaught error', error, stack);
    return true;
  };

  // Журнал диагностики — файлом рядом с базой: переживает перезапуск и падение, наружу не уходит.
  final dbDir = await getDatabasesPath();
  AppLog.attachFile(p.join(dbDir, 'catenna-diagnostics.log'));
  AppLog.i('app', 'session start', {
    'version': kAppVersion.isEmpty ? 'dev' : kAppVersion,
    'build': kAppBuild.isEmpty ? '-' : kAppBuild,
    'commit': kAppCommit.isEmpty ? '-' : kAppCommit,
    'mode': kReleaseMode ? 'release' : (kProfileMode ? 'profile' : 'debug'),
    'os': '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    'dart': Platform.version.split(' ').first,
    'deviceLocale': Platform.localeName,
    'schema': kSchemaVersion,
    'db': kDbVersion,
  });

  // ---- хранилище: SQLite (при включённом шифровании — SQLCipher с ключом из Keystore) ----
  final dbPath = p.join(dbDir, 'catenna.db');
  final keys = SecureKeyStore();
  final encryption = DbEncryptionManager(open: openSqlCipher, keys: keys, path: dbPath, tables: SqliteAppRepository.tables);
  Object? recoveryError;
  try {
    await encryption.recover(); // доводит или откатывает прерванную смену шифрования — до открытия базы
  } catch (e, st) {
    recoveryError = e;
    AppLog.e('crypto', 'encryption state recovery failed — writes will be blocked', e, st);
  }

  final repository = SqliteAppRepository(
    // ключ читается при каждом открытии: после смены шифрования база откроется уже с актуальным ключом
    opener: () async => openSqlCipher(dbPath, password: await keys.read(DbEncryptionManager.keyName)),
  );

  final controller = AppController(
    repository,
    health: HealthConnectSource(),
    // новая установка начинается с чистого листа; примеры данных — по выбору на экране знакомства
    initialData: (now) => AppData.blank(now: now),
  );
  if (recoveryError != null) {
    controller.blockWrites('encryption state recovery failed: ${AppLog.describeError(recoveryError)}');
  }
  await controller.load(); // при сбое загрузки или восстановления запись остаётся отключённой

  // ---- безопасность: блокировка, шифрование базы и копий ----
  final lock = AppLock(
    authenticator: LocalAuthAuthenticator(),
    settings: await SecuritySettings.load(),
    screen: MethodChannelScreenSecurity(),
  )
    ..start() // холодный старт: если блокировка включена — приложение сразу заблокировано
    ..attach();

  // автокопия в папку, выбранную человеком (Android); настройки и пароль — на устройстве
  final backup = AutoBackup(controller: controller, storage: FolderBackupStorage.forPlatform(), keys: keys);
  await backup.init();
  // локальные напоминания (отметка дня, сроки счетов, обзор) — выключены, пока человек не включит
  final reminders = Reminders(controller: controller, scheduler: LocalReminderScheduler.forPlatform());
  await reminders.init();

  final security = SecurityService(
    lock: lock,
    encryption: encryption,
    flushStorage: controller.flush,
    exclusive: repository.exclusive,
    onStorageReset: controller.onStorageReset, // явный сброс снимает блокировку и создаёт новое хранилище
    backupCipher: const BackupCipher(useIsolate: true),
    backup: backup,
    reminders: reminders,
  );
  await security.init();

  AppLog.i('app', 'ready', {
    'startupMs': startup.elapsedMilliseconds,
    'loaded': controller.loaded,
    'readOnly': controller.loadFailed,
    'language': controller.language,
    'encrypted': security.encrypted,
    'lock': lock.enabled,
    'health': controller.healthEnabled,
    'onboarded': controller.onboardingDone,
  });
  runApp(CatennaApp(controller: controller, security: security));
  unawaited(backup.maybeRun());
  unawaited(reminders.resync()); // не ждём: копия пишется в фоне, ошибка запоминается и видна на «Сегодня»
}
