import 'dart:typed_data';

/// Место для резервных копий вне базы приложения: папка, выбранная человеком (на Android — через системный
/// проводник, в том числе облачная). Плагин — только в реализации (`folder_backup_storage.dart`).

class StoredBackup {
  final String id;
  final String name;

  /// Размер в байтах; 0 — папка его не сообщила (так бывает у облачных папок).
  final int size;
  const StoredBackup(this.id, this.name, [this.size = 0]);
}

abstract class BackupStorage {
  /// Выбор папки; адрес папки или null, если выбор отменён. Бросает, если выбор невозможен.
  Future<String?> pickFolder();

  /// Доступ к папке ещё есть (его можно отозвать или удалить папку).
  Future<bool> hasAccess(String folder);

  /// Вернуть системе постоянный доступ к папке: приложению он больше не нужен.
  Future<void> release(String folder);

  /// Отображаемое имя папки.
  Future<String?> folderName(String folder);

  Future<void> write(String folder, String name, Uint8List bytes);
  Future<List<StoredBackup>> list(String folder);
  Future<void> delete(String folder, String id);

  /// «Сохранить как» в месте, которое человек выберет сам (открытый экспорт). false — отменено.
  Future<bool> saveAs(String name, Uint8List bytes, String mime);
}

/// Хранилище недоступно на этой платформе (тесты, компьютер): автокопия просто не предлагается.
class UnsupportedBackupStorage implements BackupStorage {
  const UnsupportedBackupStorage();
  @override
  Future<String?> pickFolder() => throw UnsupportedError('backup folder is not available on this platform');
  @override
  Future<bool> hasAccess(String folder) async => false;
  @override
  Future<void> release(String folder) async {}
  @override
  Future<String?> folderName(String folder) async => null;
  @override
  Future<void> write(String folder, String name, Uint8List bytes) => throw UnsupportedError('no backup storage on this platform');
  @override
  Future<bool> saveAs(String name, Uint8List bytes, String mime) => throw UnsupportedError('no backup storage on this platform');
  @override
  Future<List<StoredBackup>> list(String folder) async => const [];
  @override
  Future<void> delete(String folder, String id) async {}
}

/// Для тестов: папки и файлы в памяти.
class MemoryBackupStorage implements BackupStorage {
  final Map<String, Map<String, Uint8List>> folders = {};
  String? nextPick = 'content://папка/копии';
  bool access = true;
  Object? writeError;
  Object? pickError;

  /// Папки, доступ к которым возвращён.
  final released = <String>[];

  /// Имитация папки, которая сообщила об успехе, но записала не всё ([truncateTo] байт) или не записала вовсе.
  int? truncateTo;
  bool dropWrites = false;

  /// Файлы, сохранённые через «Сохранить как»; [saveAsCancelled] — человек закрыл диалог.
  final Map<String, Uint8List> savedAs = {};
  bool saveAsCancelled = false;

  @override
  Future<bool> saveAs(String name, Uint8List bytes, String mime) async {
    if (saveAsCancelled) return false;
    savedAs[name] = bytes;
    return true;
  }

  @override
  Future<String?> pickFolder() async {
    if (pickError != null) Error.throwWithStackTrace(pickError!, StackTrace.current);
    final f = nextPick;
    if (f != null) folders.putIfAbsent(f, () => {});
    return f;
  }

  @override
  Future<bool> hasAccess(String folder) async => access && folders.containsKey(folder);

  @override
  Future<void> release(String folder) async => released.add(folder);

  @override
  Future<String?> folderName(String folder) async => folder.split('/').last;

  @override
  Future<void> write(String folder, String name, Uint8List bytes) async {
    if (writeError != null) Error.throwWithStackTrace(writeError!, StackTrace.current);
    if (dropWrites) return;
    (folders[folder] ??= {})[name] = truncateTo == null ? bytes : Uint8List.sublistView(bytes, 0, truncateTo);
  }

  @override
  Future<List<StoredBackup>> list(String folder) async => [for (final e in (folders[folder] ?? const <String, Uint8List>{}).entries) StoredBackup(e.key, e.key, e.value.length)];

  @override
  Future<void> delete(String folder, String id) async => folders[folder]?.remove(id);
}
