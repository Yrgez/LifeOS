import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart' show getDatabasesPath, openDatabase;

import 'package:catenna/core/app_log.dart';
import 'package:catenna/core/reminders.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/folder_backup_storage.dart';
import 'package:catenna/data/local_reminder_scheduler.dart';
import 'package:catenna/data/sqlcipher_opener.dart';
import 'package:catenna/data/sqlite_app_repository.dart';
import 'package:catenna/main.dart' as app;
import 'package:catenna/models/life_event.dart';
import 'package:catenna/security/db_encryption.dart';
import 'package:catenna/security/device_uptime.dart';
import 'package:catenna/security/local_auth_authenticator.dart';
import 'package:catenna/security/secure_key_store.dart';
import 'package:catenna/state/app_controller.dart';

import 'sqlcipher_4_10_db.dart';

/// На настоящем Android (эмулятор в CI): то, что юнит-тесты подменяют, — SQLCipher, Keystore
/// (flutter_secure_storage), нативные каналы своих плагинов и запуск приложения целиком.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SQLCipher и Keystore: запись, шифрование, перезапуск, расшифровка', (tester) async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'device-test.db');
    final keys = SecureKeyStore();
    for (final f in [path, '$path-journal', '$path-wal']) {
      if (File(f).existsSync()) File(f).deleteSync();
    }
    await keys.delete(DbEncryptionManager.keyName);
    final enc = DbEncryptionManager(open: openSqlCipher, keys: keys, path: path, tables: SqliteAppRepository.tables);
    SqliteAppRepository repo() => SqliteAppRepository(opener: () async => openSqlCipher(path, password: await keys.read(DbEncryptionManager.keyName)));

    final now = DateTime.now();
    var c = AppController(repo(), saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    await c.load();
    expect(c.addEvent(title: 'On device', dimensions: [LifeDimension.mind], at: now), isNotNull);
    c.addTransaction(categoryId: 'food', amount: 12);
    await c.flush();
    // удалённое стирается и в самом файле (SQLCipher собран без SECURE_DELETE — включает приложение)
    c.addTransaction(categoryId: 'food', amount: 13, note: 'ERASEDNOTE');
    await c.flush();
    bool onDisk() => latin1.decode(File(path).readAsBytesSync()).contains('ERASEDNOTE');
    expect(onDisk(), isTrue);
    c.deleteTransaction(c.transactions.firstWhere((t) => t.note == 'ERASEDNOTE').id);
    await c.flush();
    expect(onDisk(), isFalse);
    final before = c.exportBackup();
    c.dispose();

    await enc.setEncrypted(true);
    expect(await enc.isEncrypted(), isTrue);
    expect(await keys.read(DbEncryptionManager.keyName), isNotNull); // ключ — в Keystore
    // без ключа зашифрованная база не открывается
    await expectLater(SqliteAppRepository(opener: () => openSqlCipher(path)).load(), throwsA(anything));

    c = AppController(repo(), saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    await c.load();
    expect(c.loadFailed, isFalse);
    expect(c.exportBackup(), before); // после шифрования данные те же
    c.dispose();

    await enc.setEncrypted(false);
    expect(await enc.isEncrypted(), isFalse);
    c = AppController(SqliteAppRepository(opener: () => openSqlCipher(path)), saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    await c.load();
    expect(c.exportBackup(), before);
    c.dispose();
  });

  testWidgets('база, зашифрованная прежней SQLCipher 4.10, открывается, дополняется и открывается снова', (tester) async {
    final path = p.join(await getDatabasesPath(), 'sqlcipher-4-10.db');
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(base64.decode(sqlcipher410Db));
    var db = await openDatabase(path, password: 'catenna-test-key');
    // в сборке — версия из build.gradle.kts, а не та, что закрепил плагин
    final version = '${(await db.rawQuery('PRAGMA cipher_version')).single.values.single}';
    expect(int.parse(version.split('.')[1]), greaterThanOrEqualTo(22), reason: version);
    expect(await db.query('notes'), [
      {'body': 'Записано SQLCipher 4.10'},
    ]);
    await db.insert('notes', {'body': 'и дополнено'});
    await db.execute('VACUUM');
    await db.close();
    db = await openDatabase(path, password: 'catenna-test-key');
    expect((await db.query('notes')).map((r) => r['body']), ['Записано SQLCipher 4.10', 'и дополнено']);
    expect(await db.rawQuery('PRAGMA cipher_integrity_check'), isEmpty);
    await db.close();
  });

  testWidgets('нативные каналы своих плагинов и биометрии отвечают', (tester) async {
    const reminders = LocalReminderScheduler();
    expect(await reminders.permitted(), isA<bool>());
    await reminders.replaceAll([ReminderPlan(DateTime.now().add(const Duration(days: 2)), 'Catenna', 'device test', 'checkin')]);
    await reminders.replaceAll(const []);

    const folder = FolderBackupStorage();
    const nowhere = 'content://com.android.externalstorage.documents/tree/primary%3Anothing';
    expect(await folder.hasAccess(nowhere), isFalse);
    await folder.release(nowhere); // доступа и не было — не ошибка
    // причина отказа видна, а адреса папки в ней нет: текст уходит в журнал и на экран
    await expectLater(folder.write(nowhere, 'x.catenna', Uint8List(1)),
        throwsA(isA<PlatformException>().having((e) => '$e', 'text', allOf(contains('SecurityException'), isNot(contains('content:'))))));

    expect(await LocalAuthAuthenticator().isAvailable(), isA<bool>());
    // время работы устройства отвечает система: запасной секундомер в первом вызове показал бы почти ноль
    expect(deviceUptime(), greaterThan(const Duration(seconds: 20)));
  });

  testWidgets('приложение запускается настоящим main(): база, ключи, плагины — без сбоев в журнале', (tester) async {
    final onError = FlutterError.onError;
    AppLog.reset();
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));
    FlutterError.onError = onError; // main() ставит свой перехват — вернуть тестовый

    final log = AppLog.export();
    expect(log, contains('[app] ready'), reason: log);
    expect(AppLog.errors, 0, reason: log);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
