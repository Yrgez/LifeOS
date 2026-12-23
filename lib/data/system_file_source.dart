import 'package:backup_folder/backup_folder.dart';
import 'package:flutter/services.dart' show PlatformException;

import 'file_source.dart';

/// Системный выбор файла (Android — Storage Access Framework, свой плагин `packages/backup_folder`).
/// Файл читается в память прямо из источника: копия на диске не создаётся и никуда не отправляется. Тип не ограничивается:
/// на части телефонов фильтр по типу прячет нужные CSV — содержимое проверяется уже после выбора.
class SystemFileSource implements FileSource {
  /// Больше не читаем вовсе: это не выписка, а держать такое в памяти незачем.
  final int maxBytes;
  const SystemFileSource({required this.maxBytes});

  @override
  Future<PickedFile?> pickFile() async {
    try {
      final f = await BackupFolder.openFile(maxBytes);
      return f == null ? null : PickedFile(f.$1, f.$2);
    } on PlatformException catch (e) {
      if (e.code == 'too_large') throw const FileTooLargeException();
      rethrow;
    }
  }
}
