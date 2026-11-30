import 'dart:async';
import 'dart:io';

import 'package:sqflite_common/sqlite_api.dart';

import '../core/app_log.dart';
import 'key_store.dart';

/// Открывает базу по пути. [password] == null — без шифрования.
typedef DbOpener = Future<Database> Function(String path, {String? password});

class EncryptionException implements Exception {
  final String message;
  EncryptionException(this.message);
  @override
  String toString() => message;
}

/// Имитация внезапного обрыва миграции (убитый процесс, питание). Бросается только из тестового [DbEncryptionManager.debugHook];
/// менеджер не откатывает изменения при ней — как при настоящем обрыве, — а состояние восстанавливает [DbEncryptionManager.recover].
class MigrationInterrupted extends Error {}

/// Шаги миграции — точки, где в тестах моделируется внезапный сбой (питание, убитый процесс).
enum MigrationStep { afterMarker, afterCopy, afterOldMoved, afterSwapped, afterKeyCommitted }

/// Включение и выключение шифрования базы (SQLCipher) с защитой данных на каждом шаге.
///
/// Исходная база **не изменяется и не удаляется**, пока новая копия не создана, не сверена по числу строк
/// во всех таблицах и не подменила исходную. Путь: копия во временный файл → проверка → исходный файл
/// переименовывается в `.premigrate` → копия становится основной → повторная проверка → фиксация ключа →
/// только после этого старый файл затирается и удаляется. На любом сбое исходная база возвращается на место,
/// а прерванная процессом миграция доводится или откатывается при следующем запуске ([recover]).
///
/// Ключ — случайные 32 байта в безопасном хранилище (Android Keystore / iOS Keychain). Пока ключ
/// есть в хранилище, база считается зашифрованной.
class DbEncryptionManager {
  DbEncryptionManager({
    required this.open,
    required this.keys,
    required this.path,
    required this.tables,
    this.debugHook,
    this.closeDatabase,
  });

  final DbOpener open;
  final KeyStore keys;
  final String path;

  /// Таблицы, которые копируются (см. `SqliteAppRepository.tables`). Неизвестная таблица в базе = отказ
  /// от миграции: данные не должны теряться молча.
  final List<String> tables;

  /// Только для тестов: вызывается после каждого шага; [MigrationInterrupted] имитирует мгновенный сбой.
  final FutureOr<void> Function(MigrationStep step)? debugHook;

  /// Своё закрытие базы (для тестов); сбой закрытия считается провалом проверки.
  final Future<void> Function(Database db)? closeDatabase;

  static const keyName = 'db_key';
  static const pendingKeyName = 'db_key_pending';
  static const markerName = 'db_migration';

  String get _tmp => '$path.migrating';
  String get _old => '$path.premigrate';

  Future<String?> currentKey() => keys.read(keyName);

  Future<void> _closeVerificationDb(Database? db) async {
    if (db == null) return;
    final closer = closeDatabase;
    if (closer == null) {
      await db.close();
    } else {
      await closer(db);
    }
  }
  Future<bool> isEncrypted() async => (await currentKey()) != null;

  // ---------------- восстановление после прерванной миграции ----------------

  /// Вызывать при каждом запуске, до открытия базы.
  Future<void> recover() async {
    final marker = await keys.read(markerName);
    final pending = await keys.read(pendingKeyName);
    if (marker != null && marker != 'to_encrypted' && marker != 'to_plain') {
      throw EncryptionException('unknown database migration marker: $marker');
    }
    _shred(_tmp); // недоделанная копия никому не нужна
    final hasOld = File(_old).existsSync();
    if (marker == null && !hasOld && pending == null) return;

    AppLog.w('crypto', 'recovering after an interrupted encryption migration', {'marker': marker ?? 'none', 'oldFile': hasOld, 'pendingKey': pending != null});
    if (hasOld) {
      final hasMain = File(path).existsSync();
      if (!hasMain) {
        File(_old).renameSync(path); // подмена не завершилась — возвращаем исходную базу
      } else {
        final toEncrypted = marker == 'to_encrypted';
        final current = await keys.read(keyName);
        // пароль, которым должна открываться «новая» база
        final String? expected = marker == null ? current : (toEncrypted ? pending : null);
        final canVerify = marker == null || !toEncrypted || pending != null;
        if (canVerify && await _probe(path, expected)) {
          // новая база на месте и открывается — доводим фиксацию ключа до конца
          if (marker != null) {
            if (toEncrypted) {
              await keys.write(keyName, pending!);
            } else {
              await keys.delete(keyName);
            }
          }
          _shred(_old);
        } else {
          // сначала вернуть ключ к состоянию до миграции, потом файл; если хранилище ключей откажет —
          // .premigrate и метка остаются для повторной попытки
          if (marker == 'to_encrypted') {
            await keys.delete(keyName);
          }
          _shred(path); // новая база не открывается — возвращаем исходную
          File(_old).renameSync(path);
        }
      }
    }
    await _clearMarkers();
  }

  // ---------------- включение / выключение ----------------

  /// Приводит базу к нужному состоянию. Бросает [EncryptionException], если не удалось; при этом база остаётся прежней.
  /// База не должна быть открыта (в приложении — вызывать внутри `SqliteAppRepository.exclusive`).
  Future<void> setEncrypted(bool enable) async {
    await recover();
    final key = await keys.read(keyName);
    if (enable == (key != null)) return;

    if (!File(path).existsSync()) {
      // базы ещё нет: достаточно сменить режим — файл создастся сразу в нужном виде
      if (enable) {
        await keys.write(keyName, generateDbKey());
      } else {
        await keys.delete(keyName);
      }
      return;
    }

    final newKey = enable ? generateDbKey() : null;
    AppLog.i('crypto', enable ? 'encryption migration started' : 'decryption migration started');
    final sw = Stopwatch()..start();
    await keys.write(markerName, enable ? 'to_encrypted' : 'to_plain');
    if (newKey != null) await keys.write(pendingKeyName, newKey);
    await debugHook?.call(MigrationStep.afterMarker);

    var counts = const <String, int>{};
    try {
      _shred(_tmp);
      counts = await _copy(path, key, _tmp, newKey);
      await debugHook?.call(MigrationStep.afterCopy);

      // обе базы закрыты, WAL перенесён в _copy(); служебные файлы убираем до переименований —
      // при сбое исходная база остаётся на месте
      _deleteSidecars(path);
      _deleteSidecars(_tmp);
      File(path).renameSync(_old);
      await debugHook?.call(MigrationStep.afterOldMoved);
      File(_tmp).renameSync(path);
      await debugHook?.call(MigrationStep.afterSwapped);

      if (!await _verify(path, newKey, counts)) throw EncryptionException('verification of the new database failed');

      if (enable) {
        await keys.write(keyName, newKey!);
      } else {
        await keys.delete(keyName);
      }
      await debugHook?.call(MigrationStep.afterKeyCommitted);
    // ignore: avoid_catching_errors — имитация обрыва нарочно Error: обычный код его не ловит, здесь — только пропускает дальше
    } on MigrationInterrupted {
      rethrow; // обрыв: откатывать нечем и некому — разберётся recover() при следующем запуске
    } catch (e, st) {
      AppLog.e('crypto', 'migration failed, rolling back to the original database', e, st, {'enable': enable});
      await _rollback(previousKey: key);
      throw e is EncryptionException ? e : EncryptionException('could not ${enable ? 'enable' : 'disable'} encryption: ${AppLog.describeError(e)}');
    }

    AppLog.i('crypto', enable ? 'database encrypted' : 'encryption removed', {'tables': counts.length, 'rows': counts.values.fold<int>(0, (a, b) => a + b), 'ms': sw.elapsedMilliseconds});
    _shred(_old);
    await _clearMarkers();
  }

  /// Полный сброс: удаляет базу и ключи (когда ключ утерян и базу не открыть). Данные не восстановить.
  Future<void> destroy() async {
    _shred(path);
    _shred(_tmp);
    _shred(_old);
    await keys.delete(keyName);
    await _clearMarkers();
  }

  // ---------------- внутреннее ----------------

  Future<void> _rollback({required String? previousKey}) async {
    try {
      // ключ — раньше файла: если процесс оборвётся между шагами, recover() по метке найдёт верную пару
      if (previousKey == null) {
        await keys.delete(keyName);
      } else {
        await keys.write(keyName, previousKey);
      }
      _shred(_tmp);
      if (File(_old).existsSync()) {
        _shred(path);
        File(_old).renameSync(path);
      }
      // при сбое отката метка и ожидающий ключ остаются: по ним recover() выберет верную пару при запуске
      await _clearMarkers();
    } catch (e, st) {
      AppLog.e('crypto', 'rollback did not finish; recovery markers are kept for the next launch', e, st);
    }
  }

  Future<void> _clearMarkers() async {
    await keys.delete(markerName);
    await keys.delete(pendingKeyName);
  }

  Future<bool> _probe(String file, String? password) async {
    if (!File(file).existsSync()) return false;
    Database? db;
    var valid = false;
    try {
      db = await open(file, password: password);
      await db.rawQuery('SELECT count(*) FROM sqlite_master');
      valid = await _integrityOk(db);
    } catch (_) {
      valid = false;
    }
    try {
      await _closeVerificationDb(db);
    } catch (_) {
      valid = false;
    }
    return valid;
  }

  /// Проверяет внутреннюю согласованность страниц, индексов и таблиц SQLite.
  /// Успешного SELECT из sqlite_master недостаточно: он не проверяет всю структуру файла.
  Future<bool> _integrityOk(Database db) async {
    final rows = await db.rawQuery('PRAGMA integrity_check');
    return rows.length == 1 && rows.first.values.single.toString().toLowerCase() == 'ok';
  }

  Future<int> _count(Database db, String table) async {
    final r = await db.rawQuery('SELECT COUNT(*) AS n FROM $table');
    return (r.first['n'] as num).toInt();
  }

  /// Копирует все таблицы построчно (порциями) и сверяет число строк. Схема приёмника создаётся при открытии.
  Future<Map<String, int>> _copy(String srcPath, String? srcKey, String dstPath, String? dstKey) async {
    final src = await open(srcPath, password: srcKey);
    Database? dst;
    try {
      final rows = await src.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name <> 'android_metadata'");
      final names = rows.map((r) => r['name'] as String).toSet();
      final unknown = names.difference(tables.toSet());
      if (unknown.isNotEmpty) throw EncryptionException('the database has tables unknown to the migration: ${unknown.join(', ')}');

      dst = await open(dstPath, password: dstKey);
      final counts = <String, int>{};
      for (final t in tables) {
        if (!names.contains(t)) continue;
        var last = -1;
        var copied = 0;
        while (true) {
          final chunk = await src.rawQuery('SELECT rowid AS _rid, * FROM $t WHERE rowid > ? ORDER BY rowid LIMIT 1000', [last]);
          if (chunk.isEmpty) break;
          final batch = dst.batch();
          for (final r in chunk) {
            final m = Map<String, Object?>.of(r);
            last = m.remove('_rid') as int;
            batch.insert(t, m);
          }
          await batch.commit(noResult: true);
          copied += chunk.length;
        }
        final srcCount = await _count(src, t);
        final dstCount = await _count(dst, t);
        if (srcCount != copied || dstCount != copied) {
          throw EncryptionException('row count mismatch in table "$t": source $srcCount, copied $dstCount');
        }
        counts[t] = copied;
      }
      // база может быть в режиме WAL: до переименования всё записанное переносится в основной файл
      await _checkpoint(src);
      await _checkpoint(dst);
      return counts;
    } finally {
      // сбой закрытия прерывает миграцию: иначе записанное могло остаться в служебном файле и потеряться
      try {
        await src.close();
      } finally {
        await dst?.close();
      }
    }
  }

  Future<void> _checkpoint(Database db) async {
    final rows = await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
    if (rows.isEmpty) {
      throw EncryptionException('SQLite returned no WAL checkpoint result');
    }
    final result = rows.first;
    final busy = (result['busy'] as num?)?.toInt() ?? 0;
    final log = (result['log'] as num?)?.toInt() ?? -1;
    final checkpointed = (result['checkpointed'] as num?)?.toInt() ?? -1;
    if (busy != 0 || (log >= 0 && checkpointed != log)) {
      throw EncryptionException('could not fully checkpoint the WAL into the main SQLite file');
    }
  }

  Future<bool> _verify(String file, String? password, Map<String, int> expected) async {
    Database? db;
    var valid = false;
    try {
      db = await open(file, password: password);
      valid = await _integrityOk(db);
      if (valid) {
        for (final t in tables) {
          if (await _count(db, t) != (expected[t] ?? 0)) {
            valid = false;
            break;
          }
        }
      }
    } catch (_) {
      valid = false;
    }
    try {
      await _closeVerificationDb(db);
    } catch (_) {
      valid = false;
    }
    return valid;
  }

  void _deleteSidecars(String file) {
    for (final suffix in const ['-wal', '-shm', '-journal']) {
      final sidecar = File('$file$suffix');
      final type = FileSystemEntity.typeSync(sidecar.path, followLinks: false);
      if (type == FileSystemEntityType.notFound) continue;
      if (type != FileSystemEntityType.file) {
        throw EncryptionException(
          'Unexpected SQLite file type ${_fileName(sidecar.path)}: $type',
        );
      }
      try {
        sidecar.deleteSync();
      } catch (e) {
        throw EncryptionException('could not delete SQLite file ${_fileName(sidecar.path)}: $e');
      }
      if (FileSystemEntity.typeSync(sidecar.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        throw EncryptionException('SQLite file ${_fileName(sidecar.path)} still exists after deletion');
      }
    }
  }

  /// Затирает файл нулями и удаляет (вместе с WAL/SHM/journal). Это best-effort: на флеш-памяти с журналируемой
  /// файловой системой гарантии физического стирания нет — поэтому исходная база не должна жить дольше необходимого.
  void _shred(String file) {
    // сначала служебные файлы: если их не удалить, основной файл остаётся — recover() повторит попытку
    final files = ['$file-wal', '$file-shm', '$file-journal', file];
    for (final f in files) {
      final fl = File(f);
      final type = FileSystemEntity.typeSync(f, followLinks: false);
      if (type == FileSystemEntityType.notFound) continue;
      if (type != FileSystemEntityType.file) {
        throw EncryptionException('unexpected database file type ${_fileName(f)}: $type');
      }
      try {
        final len = fl.lengthSync();
        final raf = fl.openSync(mode: FileMode.write);
        try {
          final zeros = List<int>.filled(64 * 1024, 0);
          var left = len;
          while (left > 0) {
            final n = left < zeros.length ? left : zeros.length;
            raf.writeFromSync(zeros, 0, n);
            left -= n;
          }
          raf.flushSync();
        } finally {
          raf.closeSync();
        }
      } catch (e) {
        AppLog.w('crypto', 'could not overwrite a file before deleting it', {'file': _fileName(f), 'error': AppLog.describeError(e)});
      }

      // если затереть не вышло (флеш-память, файловая система) — хотя бы удалить; успех — только когда файла нет
      try {
        fl.deleteSync();
      } catch (e) {
        if (FileSystemEntity.typeSync(f, followLinks: false) != FileSystemEntityType.notFound) {
          throw EncryptionException('could not delete database file ${_fileName(fl.path)}: $e');
        }
      }
      if (FileSystemEntity.typeSync(f, followLinks: false) != FileSystemEntityType.notFound) {
        throw EncryptionException('database file ${_fileName(fl.path)} still exists after deletion');
      }
    }
  }
}

/// Имя файла без пути: путь к каталогу приложения в журнал не пишется.
String _fileName(String path) => path.split(Platform.pathSeparator).last;
