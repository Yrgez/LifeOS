import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/app_log.dart';
import 'package:catenna/core/statement_import.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/state/app_controller.dart';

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

    test('у FormatException не пишется исходный фрагмент — это данные человека', () {
      const e = FormatException('Unexpected character', '{"note": "Zebulonqx diary"}', 3);
      expect(AppLog.describeError(e), 'FormatException: Unexpected character');
      expect(AppLog.describeError(StateError('x' * 400)).length, lessThanOrEqualTo(301));
    });
  });

  test('в журнале нет личных данных, а отклонения видны с причиной', () async {
    const secret = 'Zebulonqx';
    final c = AppController(MemoryAppRepository(),
        clock: () => DateTime(2026, 11, 20, 12), saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    await c.load();
    c.updateSettings(userName: '$secret Person');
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
    expect(log, contains('W [data] addCategory rejected · check=taken'));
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
