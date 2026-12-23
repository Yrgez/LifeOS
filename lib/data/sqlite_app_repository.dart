import 'dart:async';
import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

import '../core/app_log.dart';
import '../models/day_snapshot.dart';
import '../models/life_event.dart';
import '../models/models.dart';
import 'app_data.dart';
import 'app_repository.dart';
import 'change_set.dart';

/// Версия SQL-схемы (PRAGMA user_version). Менять при изменении таблиц и добавлять шаг в [onUpgradeSchema].
/// Не путать с [kSchemaVersion] — это версия формата JSON (резервные копии, поля AppData).
/// Базы Catenna создаются с версии 4 (таблицы журналов, снимков и событий; колонка `money_tx.import_id`).
/// 5 — журнал правок операции (`money_tx.hist`).
const int kDbVersion = 6;

/// Хранилище в SQLite.
///
/// * Крупные журналы — отдельные таблицы с индексами: `workout_sets`, `money_tx`, `life_events`, `day_snapshots`.
/// * Небольшие списки (мышцы, цели, узлы графа, процессы…) — таблица `docs` (коллекция, id, позиция, JSON).
/// * Скаляры — таблица `kv`.
///
/// Запись **инкрементальная** на двух уровнях:
/// * журналы пишутся строго по [ChangeSet] от контроллера — без обхода и сериализации всех записей;
/// * небольшие коллекции и скаляры сравниваются с отпечатками последнего записанного состояния —
///   в одной транзакции пишутся только изменившиеся строки.
///
/// Без [ChangeSet] (или с `full`) журналы переписываются целиком — это нужно после импорта, сброса,
/// перехода на новую схему и ошибки записи, когда точный перечень изменений неизвестен.
class SqliteAppRepository implements AppRepository {
  /// [opener] — как открыть базу (в приложении — файл `catenna.db`, в тестах — база в памяти).
  SqliteAppRepository({required this.opener});

  final Future<Database> Function() opener;

  Database? _db;
  Future<void> _tail = Future<void>.value(); // очередь записей: сохранения выполняются строго по одному

  // Отпечатки последнего записанного состояния малых данных. Для журналов отпечатки не нужны.
  Map<String, String> _kvSnap = {};
  Map<String, String> _docSnap = {};

  static const _kvKeys = [
    'netWorth', 'monthlyIncome', 'monthlyExpense', 'dailySteps', 'activeCalories', 'proteinGrams', 'lastDay',
    'healthEnabled', 'lastHealthSyncMs', 'removedHealthWeights',
    'userName', 'stepsGoal', 'proteinGoal', 'onboardingDone', 'currency', 'language', 'heightCm', 'bodyGoal',
    'hiddenSections',
  ];

  static const _listCollections = ['goals', 'salaryHistory', 'graphNodes', 'graphEdges', 'recurring', 'processes', 'weights', 'accounts', 'experiments', 'checkins', 'imports', 'bills', 'categories', 'importRules', 'tasks'];

  // ---------------- открытие и схема ----------------

  /// Открывает (создаёт) базу через фабрику без шифрования. Для SQLCipher см. `data/sqlcipher_opener.dart`:
  /// он использует те же колбэки схемы.
  static Future<Database> openDb(DatabaseFactory factory, String path) {
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: kDbVersion,
        onConfigure: onConfigureDb,
        onCreate: onCreateSchema,
        onUpgrade: onUpgradeSchema,
        onDowngrade: onDowngradeSchema,
      ),
    );
  }

  /// Стёртое человеком стирается и в файле: без этого удалённые строки остаются в нём, пока место не займут другие.
  /// `rawQuery`: команда возвращает строку, а Android не выполняет такое через `execute`.
  static Future<void> onConfigureDb(Database db) => db.rawQuery('PRAGMA secure_delete = ON');

  /// Таблицы схемы. Миграция шифрования копирует именно их: новая таблица обязана попасть сюда.
  static const tables = ['kv', 'docs', 'workout_sets', 'money_tx', 'life_events', 'day_snapshots'];

  /// Коллекции `docs`, упразднённые новыми схемами: читаются один раз — для переноса (см. [AppData.fromJson]),
  /// затем удаляются. Схема 23 — достижения стали событиями-вехами.
  static const _retiredCollections = ['achievements'];

  // база новее приложения: ничего не трогаем, контроллер переходит в режим «только чтение»
  static Future<void> onDowngradeSchema(Database db, int oldVersion, int newVersion) =>
      throw SchemaTooNewException(oldVersion);

  static Future<void> onCreateSchema(Database db, int version) async {
    await db.execute('CREATE TABLE kv (k TEXT PRIMARY KEY, v TEXT NOT NULL)');
    await db.execute('CREATE TABLE docs (coll TEXT NOT NULL, id TEXT NOT NULL, pos INTEGER NOT NULL, body TEXT NOT NULL, PRIMARY KEY (coll, id))');
    await db.execute('''
      CREATE TABLE workout_sets (
        id TEXT PRIMARY KEY,
        muscle_id TEXT NOT NULL,
        ts INTEGER NOT NULL,
        weight REAL NOT NULL,
        reps INTEGER NOT NULL
      )''');
    await db.execute('CREATE INDEX idx_sets_ts ON workout_sets (ts)');
    await db.execute('CREATE INDEX idx_sets_muscle ON workout_sets (muscle_id, ts)');
    await db.execute('''
      CREATE TABLE money_tx (
        id TEXT PRIMARY KEY,
        ts INTEGER NOT NULL,
        is_income INTEGER NOT NULL,
        amount INTEGER NOT NULL,
        category_id TEXT NOT NULL,
        note TEXT NOT NULL,
        affects_net_worth INTEGER NOT NULL,
        recurring_id TEXT,
        import_id TEXT,
        hist TEXT,
        import_key TEXT
      )''');
    await db.execute('CREATE INDEX idx_tx_ts ON money_tx (ts)');
    await db.execute('CREATE INDEX idx_tx_category ON money_tx (category_id, ts)');
    await db.execute('CREATE TABLE day_snapshots (day TEXT PRIMARY KEY, body TEXT NOT NULL)');
    // События: время — отдельной колонкой (индекс для будущих выборок по периоду), остальное — JSON.
    // Формат события богаче и будет расти — JSON избавляет от миграции таблицы на каждое новое поле.
    await db.execute('CREATE TABLE life_events (id TEXT PRIMARY KEY, ts INTEGER NOT NULL, body TEXT NOT NULL)');
    await db.execute('CREATE INDEX idx_events_ts ON life_events (ts)');
  }

  static Future<void> onUpgradeSchema(Database db, int oldVersion, int newVersion) async {
    // Шаги миграции: каждый — для перехода со своей версии; выполняются по порядку.
    if (oldVersion < 4) throw StateError('database version $oldVersion is not a Catenna database'); // такие создавали только сборки LIFE OS
    if (oldVersion < 5) await _addTxColumn(db, 'hist'); // журнал правок операции
    if (oldVersion < 6) await _addTxColumn(db, 'import_key'); // отпечаток строки выписки у исправленной операции
  }

  /// Текстовая колонка журнала операций. Проверяется наличие: шаг безопасен при повторе.
  static Future<void> _addTxColumn(Database db, String name) async {
    final cols = await db.rawQuery('PRAGMA table_info(money_tx)');
    if (cols.any((c) => c['name'] == name)) return;
    await db.execute('ALTER TABLE money_tx ADD COLUMN $name TEXT');
  }

  Future<Database> _open() async => _db ??= await opener();

  Future<void> close() async {
    await _tail;
    await _db?.close();
    _db = null;
  }

  /// Выполняет [action] при закрытой базе и остановленной очереди сохранений (смена шифрования, сброс).
  /// Сохранения, вызванные во время действия, подождут и выполнятся после него; база откроется заново через [opener]
  /// (с актуальным ключом). Отпечатки малых данных остаются верными: содержимое базы не меняется.
  Future<T> exclusive<T>(Future<T> Function() action) {
    final run = _tail.then((_) async {
      await _db?.close();
      _db = null;
      return action();
    });
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  // ---------------- чтение ----------------

  @override
  Future<AppData?> load() async {
    final sw = Stopwatch()..start();
    final db = await _open();
    final init = await db.query('kv', where: 'k = ?', whereArgs: ['initialized']);

    if (init.isEmpty) {
      AppLog.i('storage', 'database is empty: first launch');
      return null;
    }

    final j = await _readAll(db);
    final v = (j['schemaVersion'] as num?)?.toInt() ?? 0;
    if (v > kSchemaVersion) throw SchemaTooNewException(v);
    if (v < kMinSchemaVersion) throw FormatException('SQLite: data schema $v is not supported (minimum $kMinSchemaVersion)');
    final data = AppData.fromJson(j);
    if (v == kSchemaVersion) {
      // запись всегда кладёт все скаляры (и пустые): пропавшая строка — повреждение, а не «ноль»
      final present = {for (final r in await db.query('kv', columns: ['k'])) r['k']};
      data.damaged.addAll([for (final k in _kvKeys) if (!present.contains(k)) '$k (missing)']);
    }
    if (data.damaged.isNotEmpty) AppLog.e('storage', 'damaged data on load — writes will be blocked', null, null, {'damaged': data.damaged.take(20)});
    if (v < kSchemaVersion && data.damaged.isEmpty) {
      // Переход на новую схему: AppData уже перенесла данные — записываем всё целиком, упразднённое удаляем.
      await save(data); // полная запись удаляет и упразднённые коллекции — в той же транзакции
      AppLog.i('storage', 'data migrated to the new schema and rewritten in full', {'from': v, 'to': kSchemaVersion});
    } else {
      _snapshotFrom(data.toJson(includeLogs: false));
    }
    AppLog.i('storage', 'loaded', {
      'schema': v,
      'events': data.events.length,
      'transactions': data.transactions.length,
      'sets': data.workoutSets.length,
      'snapshots': data.snapshots.length,
      'goals': data.goals.length,
      'processes': data.processes.length,
      'ms': sw.elapsedMilliseconds,
    });
    return data;
  }

  Future<Map<String, dynamic>> _readAll(Database db) async {
    final j = <String, dynamic>{};

    dynamic dec(String raw, String what) {
      try {
        return jsonDecode(raw);
      } catch (e, st) {
        AppLog.e('storage', 'corrupt record — load stopped so that nothing is overwritten', e, st, {'record': what});
        // без исходного текста записи: это данные человека
        throw FormatException('SQLite: corrupt record "$what": ${e is FormatException ? e.message : e.runtimeType}');
      }
    }

    for (final r in await db.query('kv')) {
      final k = r['k'] as String;
      final value = dec(r['v'] as String, 'kv:$k');
      if (value != null) j[k] = value;
    }

    // Все коллекции базы — «записаны»: пустая коллекция остаётся пустой (а не заменяется значениями по умолчанию).
    final muscles = <String, dynamic>{};
    final budgets = <String, dynamic>{};
    final lists = {for (final c in _listCollections) c: <dynamic>[]};
    for (final r in _retiredCollections) {
      lists[r] = <dynamic>[];
    }
    for (final r in await db.query('docs', orderBy: 'coll, pos')) {
      final coll = r['coll'] as String;
      final id = r['id'] as String;
      final body = dec(r['body'] as String, '$coll:$id');
      if (body == null) continue;
      if (coll == 'muscles') {
        muscles[id] = body;
      } else if (coll == 'budgets') {
        budgets[id] = (body as Map)['v'];
      } else if (lists.containsKey(coll)) {
        lists[coll]!.add(body);
      }
    }
    j['muscles'] = muscles;
    j['budgets'] = budgets;
    j.addAll(lists);

    j['workoutSets'] = [
      for (final r in await db.query('workout_sets', orderBy: 'ts, id'))
        {'id': r['id'], 'm': r['muscle_id'], 't': r['ts'], 'w': r['weight'], 'r': r['reps']},
    ];
    j['transactions'] = [
      for (final r in await db.query('money_tx', orderBy: 'ts, id'))
        {
          'id': r['id'],
          't': r['ts'],
          'in': r['is_income'] == 1,
          'a': r['amount'],
          'c': r['category_id'],
          'n': r['note'],
          'nw': r['affects_net_worth'] == 1,
          'rid': r['recurring_id'],
          if (r['import_id'] != null) 'imp': r['import_id'],
          if (r['import_key'] != null) 'ik': r['import_key'],
          if (r['hist'] != null) 'hist': dec(r['hist'] as String, 'money_tx:${r['id']}:hist'),
        },
    ];
    j['snapshots'] = [
      for (final r in await db.query('day_snapshots', orderBy: 'day')) dec(r['body'] as String, 'day_snapshots:${r['day']}'),
    ];
    j['events'] = [
      for (final r in await db.query('life_events', orderBy: 'ts, id')) dec(r['body'] as String, 'life_events:${r['id']}'),
    ];
    return j;
  }

  // ---------------- запись ----------------

  @override
  Future<void> save(AppData data, {ChangeSet? changes}) {
    // Сохранения идут по очереди: параллельные вызовы не должны сравнивать состояние с одним и тем же
    // «старым» отпечатком — иначе возможна рассинхронизация таблиц и отпечатков.
    final run = _tail.then((_) => _saveNow(data, changes));
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _saveNow(AppData data, ChangeSet? changes) async {
    final sw = Stopwatch()..start();
    final db = await _open();
    final j = data.toJson(includeLogs: false); // журналы не сериализуем: они пишутся по ChangeSet

    final kv = _kvFrom(j);
    final docs = _docsFrom(j);
    final full = changes == null || changes.full;
    var logOps = 0;

    // полная запись не верит отпечаткам: в базе могли остаться повреждённые строки, которых нет в прочитанном
    final kvSnap = full ? const <String, String>{} : _kvSnap;
    final docSnap = full ? const <String, String>{} : _docSnap;

    await db.transaction((txn) async {
      final b = txn.batch();
      if (full) {
        b.delete('kv');
        b.delete('docs'); // вместе с упразднёнными коллекциями
      }

      kv.forEach((k, v) {
        if (kvSnap[k] != v) b.insert('kv', {'k': k, 'v': v}, conflictAlgorithm: ConflictAlgorithm.replace);
      });
      for (final k in kvSnap.keys) {
        if (!kv.containsKey(k)) b.delete('kv', where: 'k = ?', whereArgs: [k]);
      }

      docs.forEach((key, d) {
        if (docSnap[key] != d.fp) {
          b.insert('docs', {'coll': d.coll, 'id': d.id, 'pos': d.pos, 'body': d.body}, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      });
      for (final key in docSnap.keys) {
        if (!docs.containsKey(key)) {
          final parts = key.split('\u0001');
          b.delete('docs', where: 'coll = ? AND id = ?', whereArgs: [parts[0], parts.sublist(1).join('\u0001')]);
        }
      }

      if (full) {
        // Точный перечень изменений неизвестен — журналы переписываются целиком.
        b.delete('workout_sets');
        b.delete('money_tx');
        b.delete('life_events');
        b.delete('day_snapshots');
        for (final x in data.snapshots.values) {
          b.insert('day_snapshots', _snapRow(x), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        for (final e in data.events) {
          b.insert('life_events', _eventRow(e), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        for (final s in data.workoutSets) {
          b.insert('workout_sets', _setRow(s), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        for (final t in data.transactions) {
          b.insert('money_tx', _txRow(t), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        logOps = data.workoutSets.length + data.transactions.length + data.events.length + data.snapshots.length;
      } else {
        for (final id in changes.setDeletes) {
          b.delete('workout_sets', where: 'id = ?', whereArgs: [id]);
        }
        for (final s in changes.setUpserts.values) {
          b.insert('workout_sets', _setRow(s), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        for (final id in changes.txDeletes) {
          b.delete('money_tx', where: 'id = ?', whereArgs: [id]);
        }
        for (final t in changes.txUpserts.values) {
          b.insert('money_tx', _txRow(t), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        for (final id in changes.eventDeletes) {
          b.delete('life_events', where: 'id = ?', whereArgs: [id]);
        }
        for (final e in changes.eventUpserts.values) {
          b.insert('life_events', _eventRow(e), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        for (final x in changes.snapshotUpserts.values) {
          b.insert('day_snapshots', _snapRow(x), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        logOps = changes.snapshotUpserts.length + changes.eventDeletes.length + changes.eventUpserts.length + changes.setDeletes.length + changes.setUpserts.length + changes.txDeletes.length + changes.txUpserts.length;
      }

      await b.commit(noResult: true);
    });

    // Отпечатки обновляются только после успешной фиксации транзакции: при ошибке следующая запись повторит изменения.
    _kvSnap = kv;
    _docSnap = {for (final e in docs.entries) e.key: e.value.fp};

    if (full) {
      // сброс и импорт копии: прежние данные могли остаться в свободных страницах файла (их освободили до secure_delete)
      try {
        await db.execute('VACUUM');
      } catch (e, st) {
        AppLog.e('storage', 'compacting the database failed — the data is saved', e, st);
      }
    }

    if (full || sw.elapsedMilliseconds >= 50) {
      AppLog.i('storage', full ? 'saved (full rewrite)' : 'saved (slow incremental)', {'logRows': logOps, 'ms': sw.elapsedMilliseconds});
    }
  }

  void _snapshotFrom(Map<String, dynamic> j) {
    _kvSnap = _kvFrom(j);
    _docSnap = {for (final e in _docsFrom(j).entries) e.key: e.value.fp};
  }

  // ---------------- преобразование данных ⇄ строки таблиц ----------------

  static Map<String, Object?> _setRow(WorkoutSet s) => {
        'id': s.id,
        'muscle_id': s.muscleId,
        'ts': s.at.millisecondsSinceEpoch,
        'weight': s.weight,
        'reps': s.reps,
      };

  static Map<String, Object?> _txRow(MoneyTx t) => {
        'id': t.id,
        'ts': t.at.millisecondsSinceEpoch,
        'is_income': t.isIncome ? 1 : 0,
        'amount': t.amount,
        'category_id': t.categoryId,
        'note': t.note,
        'affects_net_worth': t.affectsNetWorth ? 1 : 0,
        'recurring_id': t.recurringId,
        'import_id': t.importId,
        'import_key': t.importKey,
        'hist': t.history.isEmpty ? null : jsonEncode([for (final h in t.history) h.toJson()]),
      };

  static Map<String, Object?> _snapRow(DaySnapshot s) => {'day': s.day, 'body': jsonEncode(s.toJson())};

  static Map<String, Object?> _eventRow(LifeEvent e) => {
        'id': e.id,
        'ts': e.at.millisecondsSinceEpoch,
        'body': jsonEncode(e.toJson()),
      };

  Map<String, String> _kvFrom(Map<String, dynamic> j) => {
        'initialized': '1',
        'schemaVersion': jsonEncode(j['schemaVersion']),
        for (final k in _kvKeys) k: jsonEncode(j[k]),
      };

  Map<String, _Doc> _docsFrom(Map<String, dynamic> j) {
    final out = <String, _Doc>{};
    void add(String coll, String id, int pos, Object? body) {
      out['$coll\u0001$id'] = _Doc(coll, id, pos, jsonEncode(body));
    }

    int pos = 0;
    for (final e in (j['muscles'] as Map<String, dynamic>).entries) {
      add('muscles', e.key, pos++, e.value);
    }
    pos = 0;
    for (final e in (j['budgets'] as Map<String, dynamic>).entries) {
      add('budgets', e.key, pos++, {'v': e.value});
    }

    String idOf(String coll, Map<String, dynamic> m, int i) {
      switch (coll) {
        case 'salaryHistory':
          return '$i'; // у точек зарплаты нет id — ключом служит позиция
        case 'graphEdges':
          return '${m['fromId']}>${m['toId']}';
        default:
          return '${m['id']}';
      }
    }

    for (final coll in _listCollections) {
      final list = j[coll] as List;
      for (int i = 0; i < list.length; i++) {
        final m = list[i] as Map<String, dynamic>;
        add(coll, idOf(coll, m, i), i, m);
      }
    }
    return out;
  }
}

class _Doc {
  final String coll;
  final String id;
  final int pos;
  final String body;
  _Doc(this.coll, this.id, this.pos, this.body);
  String get fp => '$pos|$body';
}
