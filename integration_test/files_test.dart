import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:catenna/data/file_source.dart';
import 'package:catenna/data/folder_backup_storage.dart';
import 'package:catenna/data/system_file_source.dart';

/// Команда сценарию .github/scripts/device_hands.py — он нажимает в системных окнах. Мимо зоны теста: читается журнал Android.
void device(String command) => Zone.root.print('@device $command');

/// Файлы через настоящие системные окна Android. Запуск — bash .github/scripts/device_tests.sh.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const storage = FolderBackupStorage();
  const limit = Timeout(Duration(minutes: 5));

  testWidgets('папка копий: выбор, запись, список, удаление, отказ от доступа', (tester) async {
    final picked = storage.pickFolder();
    device('tap CatennaTest');
    device('tap Use this folder');
    device('tap Allow');
    final folder = (await picked)!;
    expect(await storage.hasAccess(folder), isTrue);
    expect(await storage.folderName(folder), 'CatennaTest');
    await storage.write(folder, 'one.catenna', Uint8List(1000));
    final f = (await storage.list(folder)).single;
    expect((f.name, f.size), ('one.catenna', 1000));
    await storage.delete(folder, f.id);
    expect(await storage.list(folder), isEmpty);
    await storage.release(folder);
    expect(await storage.hasAccess(folder), isFalse);
  }, timeout: limit);

  testWidgets('«Сохранить как» и открытие: замена длинного файла коротким — без хвоста; второе окно не появляется', (tester) async {
    Future<bool> save(String name, Uint8List bytes, List<String> commands) {
      final saved = storage.saveAs(name, bytes, 'application/octet-stream');
      commands.forEach(device);
      return saved;
    }

    Future<Uint8List> open(String name, {int maxBytes = 1 << 20}) async {
      final picked = SystemFileSource(maxBytes: maxBytes).pickFile();
      device('tap $name');
      final f = (await picked)!;
      expect(f.name, name);
      return f.bytes;
    }

    const name = 'saved.catenna';
    final long = Uint8List.fromList(List.generate(200000, (i) => i % 251));
    final short = Uint8List.fromList([1, 2, 3]);
    expect(await save(name, long, ['tap Save']), isTrue);
    expect(await open(name), long);
    // приложение открывают уведомлением поверх окна сохранения: окно остаётся, второго приложения над той же базой нет
    // (Android 12; на Android 14 второй экран не создаёт сама система)
    expect(await save('other.catenna', short, ['relaunch', 'tap $name', 'tap Save', 'tap OK']), isTrue);
    expect(await open(name), short);
    await expectLater(open(name, maxBytes: 2), throwsA(isA<FileTooLargeException>()));
    expect(await save('other.catenna', short, ['cancel']), isFalse);
  }, timeout: limit);
}
