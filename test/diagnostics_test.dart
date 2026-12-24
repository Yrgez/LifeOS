import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/app_log.dart';
import 'package:catenna/core/statement_import.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:sqflite_common/src/exception.dart'; // ignore: implementation_imports — вид ошибки, как её собирает плагин
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Журнал диагностики: по-английски, без личных данных, каждое отклонение — с причиной; переживает перезапуск.
void main() {
  setUp(AppLog.reset);

  group('тексты', () {
    final cyrillic = RegExp('[А-Яа-яЁё]');
    // вызовы, чей текст уходит в журнал: записи, отказы операций, исключения, сообщения разбора
    final calls = RegExp(r'AppLog\.[iwe]\(|_reject\w*\(|\b\w*(?:Exception|Error)\(|\blog\(');

    /// Аргументы вызова до парной скобки, без комментариев (строки учитываются).
    String args(String src, int open) {
      final out = StringBuffer();
      var depth = 0;
      String? quote;
      for (var i = open; i < src.length; i++) {
        final ch = src[i];
        if (quote != null) {
          out.write(ch);
          if (ch == r'\' && i + 1 < src.length) {
            out.write(src[++i]);
          } else if (ch == quote) {
            quote = null;
          }
          continue;
        }
        if (src.startsWith('//', i)) {
          final nl = src.indexOf('\n', i);
          if (nl < 0) break;
          i = nl;
          continue;
        }
        if (ch == "'" || ch == '"') quote = ch;
        if (ch == '(') depth++;
        if (ch == ')' && --depth == 0) break;
        out.write(ch);
      }
      return out.toString();
    }

    test('записи журнала и тексты исключений в lib — только по-английски', () {
      final found = <String>[];
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart') || f.path.contains('/l10n/')) continue;
        final src = f.readAsStringSync();
        for (final m in calls.allMatches(src)) {
          final a = args(src, m.end - 1);
          if (cyrillic.hasMatch(a)) found.add('${f.path}:${'\n'.allMatches(src.substring(0, m.start)).length + 1}: ${a.split('\n').first}');
        }
      }
      expect(found, isEmpty);
    });

    test('нативный код не отдаёт текст системной ошибки: в нём бывает путь к папке', () {
      final native = [for (final d in ['packages', 'android/app/src']) ...Directory(d).listSync(recursive: true)]
          .whereType<File>()
          .where((f) => f.path.endsWith('.java') || f.path.endsWith('.kt'));
      expect(native.length, greaterThanOrEqualTo(6));
      for (final f in native) {
        expect(RegExp(r'\.error\([^;]*\be\.(?:toString|getMessage|message|localizedMessage)\b').hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
      }
    });

    test('у FormatException не пишется исходный фрагмент — это данные человека', () {
      const e = FormatException('Unexpected character', '{"note": "Zebulonqx diary"}', 3);
      expect(AppLog.describeError(e), 'FormatException: Unexpected character');
      expect(AppLog.describeError(StateError('x' * 400)).length, lessThanOrEqualTo(301));
    });

    test('ошибка базы: причина и запрос остаются, значения записи — нет', () async {
      // так плагин передаёт ошибку на Android: значения — рядом с запросом
      final android = SqfliteDatabaseException('database or disk is full (code 13)', {
        'sql': 'INSERT OR REPLACE INTO kv (k, v) VALUES (?, ?)',
        'arguments': ['userName', '"Zebulonqx"'],
      });
      expect(AppLog.describeError(android),
          "DatabaseException(database or disk is full (code 13)) sql 'INSERT OR REPLACE INTO kv (k, v) VALUES (?, ?)' <values>");

      // и настоящая ошибка записи: её текст собирает сама библиотека
      sqfliteFfiInit();
      final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      await db.execute('CREATE TABLE t (a TEXT PRIMARY KEY)');
      await db.insert('t', {'a': 'Zebulonqx'});
      final e = await db.insert('t', {'a': 'Zebulonqx'}).then<Object?>((_) => null, onError: (Object e) => e);
      expect('$e', contains('Zebulonqx'));
      expect(AppLog.describeError(e!), allOf(contains('UNIQUE'), contains('<values>'), isNot(contains('Zebulonqx'))));
      await db.close();
    });

    test('пути к файлам человека скрыты, причина ошибки остаётся', () {
      expect(AppLog.describeError(StateError('content://com.android.externalstorage.documents/tree/primary%3AZebulonqx/document/1')), 'Bad state: <path>');
      expect(AppLog.describeError(StateError('/storage/emulated/0/Zebulonqx diary/a.csv: open failed: ENOENT')), 'Bad state: <path>: open failed: ENOENT');
      expect(AppLog.describeError(const PathNotFoundException('/storage/emulated/0/My Zebulonqx/a.csv', OSError('No such file', 2))),
          "PathNotFoundException: OS Error: No such file, errno = 2, path = '<path>'");
      expect(AppLog.describeError(StateError('/data/user/0/io.github.yrgez.catenna/databases/catenna.db locked')), contains('catenna.db')); // своя база — не тайна
    });
  });

  test('в журнале нет личных данных, а отклонения видны с причиной', () async {
    const secret = 'Zebulonqx';
    final c = AppController(MemoryAppRepository(),
        clock: () => DateTime(2026, 11, 20, 12), saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    await c.load();
    c.setUserName('$secret Person');
    final ev = c.addEvent(title: '$secret lesson', dimensions: [LifeDimension.mind], note: '$secret note')!;
    expect(c.addEvent(title: '  ', dimensions: [LifeDimension.mind]), isNull);
    c.addTransaction(categoryId: 'food', amount: 40, note: '$secret groceries');
    c.addAccount('$secret bank', 1000);
    c.addGoal('$secret goal', 'mind', ['$secret step']);
    c.addCategory('$secret cat', isIncome: false);
    expect(c.addCategory('$secret cat', isIncome: false), isNull);
    const csv = 'Date,Amount,Description\n$secret-day,100,x\n01.11.2026,-500,$secret shop\n01.11.2026,0,zero\n';
    expect(c.importStatement(csv, detectMapping(parseCsvTable(csv).header), name: '$secret bank'), isNotNull);
    expect(c.importBackup('{"userName": "$secret", '), isFalse);
    expect(c.importBackup('["$secret"]'), isFalse);
    c.purgeEvent(ev);
    await c.flush();

    final log = AppLog.export();
    expect(log, isNot(contains(secret)));
    expect(log, isNot(matches(RegExp(r'\b(?:title|note|name|amount|balance)='))));
    expect(log, contains('W [data] addEvent rejected · check='));
    expect(log, contains('W [data] addCategory rejected · check="the name is taken"'));
    expect(log, contains('W [import] statement imported')); // строки отброшены — отклонение
    expect(log, allOf(contains('rejected.date=1'), contains('rejected.zero=1')));
    expect(log, contains('E [import] backup rejected: invalid data'));
    expect(log, contains('W [import] backup rejected: not a JSON object'));
    expect(AppLog.warnings, greaterThanOrEqualTo(4));
    expect(AppLog.errors, greaterThanOrEqualTo(1));
    c.dispose();
  });

  test('файл: прошлые записи подтягиваются после перезапуска, большой файл ужимается', () {
    final dir = Directory.systemTemp.createTempSync('catenna_log');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/catenna-diagnostics.log';

    AppLog.i('app', 'before the file');
    AppLog.attachFile(path);
    AppLog.w('data', 'first run');
    expect(File(path).readAsStringSync(), allOf(contains('before the file'), contains('W [data] first run')));

    AppLog.reset(); // «перезапуск»
    AppLog.attachFile(path);
    AppLog.i('app', 'second run');
    expect(AppLog.recent.join('\n'), allOf(contains('first run'), contains('second run')));

    File(path).writeAsStringSync('${List.filled(12000, '2026-01-01T00:00:00.000+00:00 I [app] filler line').join('\n')}\n');
    AppLog.reset();
    AppLog.attachFile(path);
    final size = File(path).lengthSync();
    expect(size, lessThan(512 * 1024));
    expect(File(path).readAsStringSync().split('\n').first, startsWith('2026-01-01T')); // обрезано по границе строки
    expect(AppLog.recent.length, lessThanOrEqualTo(500));

    AppLog.clear();
    expect(File(path).readAsStringSync(), contains('diagnostic log cleared'));
    expect(File(path).readAsStringSync(), isNot(contains('filler')));
  });
}
