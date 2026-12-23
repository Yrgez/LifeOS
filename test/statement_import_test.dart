
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/currency.dart';
import 'package:catenna/core/statement_import.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/data/sqlite_app_repository.dart';
import 'package:catenna/l10n/l10n.dart';
import 'package:catenna/state/app_controller.dart';
import 'package:catenna/ui/screens/statement_import_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Похоже на выгрузку банка: шапка над таблицей, «;», кавычки, копейки через запятую, неразрывные пробелы.
const tinkoffLike = 'Выписка по счёту 40817…\n'
    'Дата операции;Дата платежа;Статус;Сумма операции;Валюта;Категория;Описание\n'
    '17.11.2026 19:40:11;17.11.2026;OK;-450,00;RUB;Рестораны;"Кофейня ""Зерно"""\n'
    '17.11.2026 08:10:00;17.11.2026;OK;-450,00;RUB;Рестораны;"Кофейня ""Зерно"""\n'
    '15.11.2026 10:00:00;15.11.2026;OK;120 000,00;RUB;Зарплата;Аванс\n'
    'вчера;;OK;-100;RUB;;Ошибка даты\n'
    '14.11.2026 12:00:00;14.11.2026;OK;;RUB;;Без суммы\n';

void main() {
  setUpAll(sqfliteFfiInit);
  final now = DateTime(2026, 11, 18, 12);
  AppController make({AppRepository? repo, int maxTx = kMaxTransactions}) => AppController(repo ?? MemoryAppRepository(),
      clock: () => now, saveDelay: const Duration(days: 1), initialData: (n) => AppData.blank(now: n), maxTransactions: maxTx);

  group('разбор', () {
    test('суммы в разных записях', () {
      expect(parseStatementAmount('-1 234,56'), -1235);
      expect(parseStatementAmount('1,234.56'), 1235);
      expect(parseStatementAmount('1.234,40'), 1234);
      expect(parseStatementAmount('−500 ₽'), -500);
      expect(parseStatementAmount('(300.00)'), -300);
      expect(parseStatementAmount('1.234'), 1234); // одна точка и три знака — разряды, как с запятой
      expect(parseStatementAmount('12.5'), 13);
      expect(parseStatementAmount('1,234'), 1234);
      expect(parseStatementAmount('1,5'), 2);
      expect(parseStatementAmount('12,345'), 12345); // запятая — разряды
      expect(parseStatementAmount('1.234.567'), 1234567);
      expect(parseStatementAmount('abc'), isNull);
      // валюта словом с точкой — не дробная часть; минус бывает и в конце
      expect(parseStatementAmount('1 234,56 руб.'), 1235);
      expect(parseStatementAmount('500.00 RUB.'), 500);
      expect(parseStatementAmount('руб.500'), 500);
      expect(parseStatementAmount('Rs.50.00'), 50);
      expect(parseStatementAmount('-.60'), -1);
      expect(parseStatementAmount('500.00-'), -500);
      expect(parseStatementAmount("CHF 1'234.50"), 1235);
      expect(parseStatementAmount('10 USD (950 RUB)'), isNull); // какое из двух — не угадываем
    });

    test('даты: без времени — полдень; неверный календарь отвергается', () {
      expect(parseStatementDate('17.11.2026'), DateTime(2026, 11, 17, 12));
      expect(parseStatementDate('17.11.2026 19:40:11'), DateTime(2026, 11, 17, 19, 40, 11));
      expect(parseStatementDate('2026-11-17T08:05'), DateTime(2026, 11, 17, 8, 5));
      expect(parseStatementDate('17/11/26'), DateTime(2026, 11, 17, 12));
      expect(parseStatementDate('31.02.2026'), isNull);
      expect(parseStatementDate('вчера'), isNull);
      expect(parseStatementDate('2026-05-041'), isNull); // не 4 мая
      expect(parseStatementDate('2026/05/04'), DateTime(2026, 5, 4, 12));
      for (final s in ['4 мая 2026', '04-May-2026', 'May 4, 2026', '4 мая 2026 г.', '4 May 2026']) {
        expect(parseStatementDate(s), DateTime(2026, 5, 4, 12), reason: s);
      }
      expect(parseStatementDate('4 мяу 2026'), isNull);
      for (final s in ['05/04/2026 3:15 PM', '2026-05-04T15:15:00.000Z', '2026-05-04 15:15:00 +0300', '2026-05-04 15:15:00 UTC']) {
        expect(parseStatementDate(s, monthFirst: true), DateTime(2026, 5, 4, 15, 15), reason: s); // время — как в выписке
      }
      expect(parseStatementDate('04.05.2026 12:05 AM'), DateTime(2026, 5, 4, 0, 5));
      expect(parseStatementDate('04.05.2026 15:05 PM'), isNull);
      expect(parseStatementDate('11/05/2026', monthFirst: true), DateTime(2026, 11, 5, 12));
      expect(parseStatementDate('11.05.2026', monthFirst: true), DateTime(2026, 5, 11, 12)); // с точками первым всегда день
    });

    test('порядок «месяц/день»: по числам больше 12, иначе — по языку', () {
      expect(detectMonthFirst(['11/05/2026', '11/18/2026']), isTrue);
      expect(detectMonthFirst(['11/05/2026', '18/11/2026']), isFalse);
      expect(detectMonthFirst(['11/05/2026']), isFalse); // по-русски
      expect(detectMonthFirst(['11.05.2026', '2026-11-05']), isFalse);
      expect((hasOrderedDates(['11/05/2026']), hasOrderedDates(['11.05.2026', '2026-11-05'])), (true, false));
      setLanguage('en');
      addTearDown(() => setLanguage(null));
      expect(detectMonthFirst(['11/05/2026']), isTrue);
      expect(detectMonthFirst(['11.05.2026', '2026-11-05']), isFalse);
      const us = 'Date,Description,Amount\n11/05/2026,Coffee,-4.50\n11/18/2026,Rent,-900\n';
      final t = parseCsvTable(us);
      final p = parseStatement(us, detectMapping(t.header, t.rows), now: now);
      expect([for (final r in p.rows) (r.at.month, r.at.day)], [(11, 5), (11, 18)]);
    });

    test('CSV: разделитель, кавычки, перенос внутри кавычек', () {
      expect(detectDelimiter('a,b,c\n1,2,3'), ',');
      expect(detectDelimiter('a;b;c\n"1,5";2;3'), ';');
      final r = parseCsvRecords('a;b\n"много\nстрок";"он сказал ""да"""\nx;y', ';');
      expect(r.length, 3);
      expect(r[1].$2, ['много\nстрок', 'он сказал "да"']);
      expect(r[2].$1, 4); // номер строки файла учитывает перенос внутри кавычек
    });

    test('разделитель: запятые в описаниях и копейках не перевешивают настоящий', () {
      final csv = 'Дата;Сумма;Описание\n${[for (var d = 10; d < 16; d++) '$d.11.2026;-1234,56;Пятёрочка, Москва, ул. Ленина'].join('\n')}\n';
      expect(detectDelimiter(csv), ';');
      final p = parseStatement(csv, detectMapping(parseCsvTable(csv).header), now: now);
      expect((p.rows.length, p.rejected.length, p.rows.first.note), (6, 0, 'Пятёрочка, Москва, ул. Ленина'));
      expect(detectDelimiter('Date\tAmount\tDetails\n2026-11-10\t-5\tCafe, bar; pub'), '\t');
    });

    test('лишняя кавычка не проглатывает остаток файла', () {
      for (final bad in ['Труба 5" дюймов', '"Кафе без пары', '"Труба 5" дюймов"']) {
        final csv = 'Дата;Описание;Сумма\n10.11.2026;$bad;-100\n11.11.2026;Хлеб;-50\n12.11.2026;"Кофейня ""Зерно""";-70\n13.11.2026;"Чай; сахар";-80\n';
        final p = parseStatement(csv, detectMapping(parseCsvTable(csv).header), now: now);
        expect([for (final r in p.rows) (r.line, r.signed)], [(2, -100), (3, -50), (4, -70), (5, -80)], reason: bad);
        expect(p.rows[2].note, 'Кофейня "Зерно"');
        expect(p.rejected, isEmpty);
      }
      // последняя строка файла: пары нет до самого конца
      final last = parseCsvRecords('a;b\n1;"x', ';');
      expect(last.last.$2, ['1', '"x']);
    });

    test('однострочный чужой файл разбирается сразу, а не секунды', () {
      final json = '[${List.filled(12000, '{"id":"abc","title":"def, ghi","n": 1}').join(',')}]'; // ~470 КБ
      final sw = Stopwatch()..start();
      parseCsvTable(json);
      expect(sw.elapsed, lessThan(const Duration(seconds: 5))); // было больше двадцати секунд
    });

    test('сумма без знака и колонка «приход или расход»', () {
      ParsedStatement parse(String csv) {
        final t = parseCsvTable(csv);
        return parseStatement(csv, detectMapping(t.header, t.rows), now: now);
      }

      final p = parse('Дата;Сумма;Тип операции;Описание\n10.11.2026;500;Списание;Кафе\n11.11.2026;9000;Зачисление;Аванс\n12.11.2026;300;Возврат покупки;Обувь\n13.11.2026;7;Прочее;?\n');
      expect([for (final r in p.rows) r.signed], [-500, 9000, 300]);
      expect([for (final r in p.rejected) (r.line, r.code)], [(5, 'direction')]); // угадывать не нам
      final en = parse('Date,Amount,Type,Description\n2026-11-10,12.40,DEBIT,Coffee\n2026-11-11,900,CREDIT,Pay\n');
      expect([for (final r in en.rows) r.signed], [-12, 900]);
      // суммы уже со знаком: «Тип» — просто сведения
      final signed = parse('Дата;Сумма;Тип;Описание\n10.11.2026;-500;Покупка;Кафе\n11.11.2026;9000;Перевод;Аванс\n');
      expect([for (final r in signed.rows) r.signed], [-500, 9000]);
      // «Тип» без направления не мешает
      expect(parse('Дата;Сумма;Тип;Описание\n10.11.2026;500;Карта;Кафе\n').rows.single.signed, 500);
    });

    test('номер счёта вместо суммы — отказ, а не девять квинтиллионов', () {
      final p = parseStatement('Дата;Сумма\n10.11.2026;40817810099910004312\n', const ColumnMapping(date: 0, amount: 1), now: now);
      expect([for (final r in p.rejected) r.code], ['amount']);
    });

    test('статус и валюта: отклонённое — не трата, сумма — в валюте счёта, чужая валюта — не рубли', () {
      const csv = '"Дата операции";"Дата платежа";"Статус";"Сумма операции";"Валюта операции";"Сумма платежа";"Валюта платежа";"Описание"\n'
          '"10.11.2026 10:00:00";"10.11.2026";"OK";"-10,00";"USD";"-950,00";"RUB";"Apple"\n'
          '"11.11.2026 10:00:00";"";"FAILED";"-500,00";"RUB";"-500,00";"RUB";"Магазин"\n'
          '"12.11.2026 10:00:00";"12.11.2026";"OK";"-20,00";"USD";"-20,00";"USD";"Долларовый счёт"\n';
      final p = parseStatement(csv, detectMapping(parseCsvTable(csv).header), now: now);
      expect([for (final r in p.rows) r.signed], [-950]);
      expect([for (final r in p.rejected) (r.line, r.code)], [(3, 'declined'), (4, 'currency')]);

      // валюта рядом с суммой в той же ячейке; «Валюта операции» относится к другой сумме
      expect(parseStatement('Date,Amount\n2026-11-10,10.00 USD\n2026-11-11,10 RUR', const ColumnMapping(date: 0, amount: 1), now: now).rejected.single.code, 'currency');
      const other = 'Дата;Сумма в валюте счёта;Валюта операции;Описание\n10.11.2026;-950;USD;Apple\n';
      expect(parseStatement(other, detectMapping(parseCsvTable(other).header), now: now).rows.single.signed, -950);
    });

    test('выписка: шапка над таблицей, колонки по названиям, причины отказа с номерами строк', () {
      final t = parseCsvTable(tinkoffLike);
      expect(t.header.first, 'Дата операции');
      final m = detectMapping(t.header);
      expect((m.date, m.amount, m.note), (0, 3, 6)); // «Описание», а не «Категория»
      final p = parseStatement(tinkoffLike, m, now: now);
      expect(p.rows.length, 3);
      expect(p.rows.first.note, 'Кофейня "Зерно"');
      expect(p.rows[2].signed, 120000);
      expect([for (final r in p.rejected) r.line], [6, 7]);
      expect(p.rejected.first.reason, contains('дата'));
      expect(p.rejected.last.reason, contains('сумма'));
    });

    test('строка с датой из будущего отвергается с причиной; завтрашняя — нет: пояс банка бывает впереди', () {
      String row(int shift) => dayKey(DateTime(now.year, now.month, now.day + shift));
      final p = parseStatement('Дата,Описание,Сумма\n${row(0)},Кофе,-100\n${row(1)},Ночной поезд,-200\n${row(3)},Опечатка в годе,-300', const ColumnMapping(date: 0, amount: 2, note: 1), now: now);
      expect([for (final r in p.rows) r.note], ['Кофе', 'Ночной поезд']);
      expect([for (final r in p.rejected) (r.line, r.code)], [(4, 'future')]);
    });

    test('отдельные колонки «приход» и «расход»', () {
      const csv = 'Дата,Описание,Приход,Расход\n2026-11-10,Перевод,"5,000.00",\n2026-11-11,Такси,,350';
      final m = detectMapping(parseCsvTable(csv).header);
      expect((m.amount, m.income, m.expense), (null, 2, 3));
      final p = parseStatement(csv, m, now: now);
      expect([for (final r in p.rows) r.signed], [5000, -350]);
    });

    test('повторы считаются по количеству', () {
      final a = StatementRow(1, DateTime(2026, 11, 17, 8), -450, 'Кофе');
      final b = StatementRow(2, DateTime(2026, 11, 17, 19), -450, 'Кофе');
      final s = splitDuplicates([a, b], [a.fingerprint]);
      expect((s.fresh.length, s.duplicates.length), (1, 1));
    });
  });

  group('контроллер', () {
    test('импорт, повторный импорт без повторов, капитал, отмена', () {
      final c = make();
      final m = detectMapping(parseCsvTable(tinkoffLike).header);
      c.updateWealth(netWorth: 100000);
      final before = c.netWorth;
      final id = c.importStatement(tinkoffLike, m, name: 'Банк, ноябрь')!;
      expect(c.transactions.length, 3);
      expect(c.transactions.every((t) => t.importId == id), isTrue);
      // строки выписки идут не по порядку, а журнал сортируется один раз в конце импорта
      for (var i = 1; i < c.transactions.length; i++) {
        expect(c.transactions[i - 1].at.isAfter(c.transactions[i].at), isFalse);
      }
      expect(c.transactions.where((t) => !t.isIncome).every((t) => t.categoryId == 'other_exp'), isTrue);
      expect(c.netWorth, before); // по умолчанию капитал не меняется

      // день строки запомнен, а не читается из времени операции: другой часовой пояс его не сдвинет
      expect(c.transactions.first.importKey, '2026-11-15|120000|аванс');
      final again = c.previewStatement(tinkoffLike, m);
      expect((again.fresh.length, again.duplicates.length), (0, 3));
      expect(c.importStatement(tinkoffLike, m, name: 'ещё раз'), isNull); // нечего добавить

      final withNw = c.importStatement('Дата;Сумма;Описание\n16.11.2026;-1000;Ужин', const ColumnMapping(date: 0, amount: 1, note: 2),
          name: 'Ужин', affectsNetWorth: true)!;
      expect(c.netWorth, before! - 1000);
      expect(c.undoImport(withNw), 1);
      expect(c.netWorth, before);
      expect(c.undoImport(withNw), isNull);
      expect(c.statementImports.length, 2); // запись импорта остаётся
      expect(c.statementImports.last.undoneAt, isNotNull);
      expect(c.exportCsv('transactions')!.split('\n').first, endsWith('импорт'));
    });

    test('правка и удаление операции не возвращают её строку при повторной загрузке', () async {
      final db = await SqliteAppRepository.openDb(databaseFactoryFfi, inMemoryDatabasePath);
      addTearDown(db.close);
      final repo = SqliteAppRepository(opener: () async => db);
      final c = make(repo: repo);
      await c.load();
      final m = detectMapping(parseCsvTable(tinkoffLike).header);
      final id = c.importStatement(tinkoffLike, m, name: 'Банк')!;
      final edited = c.transactions.firstWhere((t) => t.isIncome);
      for (final note in ['Зарплата за октябрь', 'Зарплата']) {
        c.updateTransaction(edited.id, categoryId: 'salary', amount: 119000, at: DateTime(2026, 11, 14), note: note, affectsNetWorth: false);
      }
      final gone = c.deleteTransaction(c.transactions.firstWhere((t) => !t.isIncome).id)!;
      await c.flush();

      final c2 = make(repo: SqliteAppRepository(opener: () async => db)); // отпечатки переживают перезапуск
      await c2.load();
      expect(c2.previewStatement(tinkoffLike, m).fresh, isEmpty);
      expect(c2.importBackup(c.exportBackup()), isTrue);
      expect(c2.previewStatement(tinkoffLike, m).fresh, isEmpty);

      c2.restoreTransaction(gone); // удаление отменено — строка снова узнаётся по самой операции
      expect(c2.previewStatement(tinkoffLike, m).fresh, isEmpty);
      c2.undoImport(id); // отменён весь импорт — можно загрузить заново
      expect(c2.previewStatement(tinkoffLike, m).fresh.length, 3);
    });

    test('неверные категории и переполнение журнала отвергаются', () {
      final c = make(maxTx: 2);
      final m = detectMapping(parseCsvTable(tinkoffLike).header);
      expect(c.importStatement(tinkoffLike, m, name: 'x', expenseCategory: 'salary'), isNull);
      expect(c.importStatement(tinkoffLike, m, name: ' '), isNull);
      expect(c.importStatement(tinkoffLike, m, name: 'x'), isNull); // 3 операции в журнал на 2
      expect(c.transactions, isEmpty);
    });

    test('SQLite: источник операции хранится и переживает перезапуск', () async {
      final db = await SqliteAppRepository.openDb(databaseFactoryFfi, inMemoryDatabasePath);
      addTearDown(db.close);
      final c = make(repo: SqliteAppRepository(opener: () async => db));
      await c.load();
      final id = c.importStatement(tinkoffLike, detectMapping(parseCsvTable(tinkoffLike).header), name: 'Банк')!;
      await c.flush();
      final c2 = make(repo: SqliteAppRepository(opener: () async => db));
      await c2.load();
      expect(c2.transactions.where((t) => t.importId == id).length, 3);
      expect(c2.statementImports.single.name, 'Банк');
    });
  });

  testWidgets('экран: вставка, предпросмотр, импорт, отмена (360 px)', (tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = AppController(MemoryAppRepository(), clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    await c.load();
    await tester.pumpWidget(MaterialApp(home: StatementImportScreen(controller: c)));
    await tester.enterText(find.byKey(const ValueKey('import_text')), tinkoffLike);
    await tester.pumpAndSettle();
    expect(find.text('Новых операций: 3'), findsOneWidget);
    expect(find.text('Пропущено строк: 2'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('import_name')), 'Банк, ноябрь');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('import_run')));
    await tester.tap(find.byKey(const ValueKey('import_run')));
    await tester.pumpAndSettle();
    expect(c.transactions.length, 3);
    final imp = c.statementImports.single;
    await tester.ensureVisible(find.byKey(ValueKey('import_undo_${imp.id}')));
    await tester.tap(find.byKey(ValueKey('import_undo_${imp.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отменить импорт').last);
    await tester.pumpAndSettle();
    expect(c.transactions, isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5)); // всплывающие подсказки
    c.dispose();
  });

  testWidgets('экран: порядок дня и месяца виден и меняется', (tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = AppController(MemoryAppRepository(), clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.blank(now: n));
    await c.load();
    await tester.pumpWidget(MaterialApp(home: StatementImportScreen(controller: c)));
    await tester.enterText(find.byKey(const ValueKey('import_text')), 'Date,Amount,Description\n11/05/2026,-5,Cafe');
    await tester.pumpAndSettle();
    expect(find.textContaining('11.05.2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('map_date_order')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('месяц, день (12/31)').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('05.11.2026'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('import_text')), 'Дата;Сумма\n11.05.2026;-5');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map_date_order')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
