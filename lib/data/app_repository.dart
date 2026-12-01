import 'app_data.dart';
import 'change_set.dart';

/// Граница между логикой и хранилищем (сейчас — SQLite): контроллер не знает, где лежат данные.
abstract class AppRepository {
  /// null — данных ещё нет (первый запуск). Исключение — хранилище недоступно или данные
  /// от более новой версии приложения; в этом случае контроллер ничего не перезаписывает.
  Future<AppData?> load();
  /// [changes] — что изменилось в журналах с прошлого сохранения. null или `full` — переписать всё.
  /// Реализации, хранящие данные целиком (память), параметр игнорируют.
  Future<void> save(AppData data, {ChangeSet? changes});
}

class SchemaTooNewException implements Exception {
  final int version;
  const SchemaTooNewException(this.version);
  @override
  String toString() => 'Data was written by a newer app version (schema $version, supported up to $kSchemaVersion)';
}

/// Репозиторий в памяти: для тестов и превью.
class MemoryAppRepository implements AppRepository {
  AppData? data;
  Object? loadError;
  int saveCalls = 0;

  /// Сколько следующих сохранений провалить (имитация сбоя записи: нет места, файл занят).
  int failSaves = 0;

  MemoryAppRepository({this.data, this.loadError});

  @override
  Future<AppData?> load() async {
    if (loadError != null) Error.throwWithStackTrace(loadError!, StackTrace.current);
    return data;
  }

  @override
  Future<void> save(AppData d, {ChangeSet? changes}) async {
    saveCalls++;
    if (failSaves > 0) {
      failSaves--;
      throw StateError('simulated write failure');
    }
    data = AppData.fromJson(d.toJson()); // имитируем сериализацию: ловит ошибки toJson/fromJson
  }
}
