part of '../app_controller.dart';

/// Деньги: счета, операции, бюджеты, повторяющиеся операции.
/// Расширение того же library: работает с состоянием контроллера напрямую, мутации — только через `_commit`.
extension FinanceOps on AppController {
  // ---------------- счета ----------------

  List<Account> get accounts => List.unmodifiable(_d.accounts);

  /// Новый счёт с начальным остатком на дату [at] (по умолчанию — сейчас). Возвращает id или null.
  String? addAccount(String name, int balance, {DateTime? at}) {
    final n = name.trim();
    final now = _clock();
    final when = at ?? now;
    if (n.isEmpty) return _rejectNull('addAccount', 'n.isEmpty');
    if (n.length > Account.maxName) return _rejectNull('addAccount', 'n.length > Account.maxName');
    if (when.isAfter(now.add(const Duration(minutes: 5)))) return _rejectNull('addAccount', 'when.isAfter(now.add(const Duration(minutes: 5)))');
    if (balance.abs() > kMaxAmount) return _rejectNull('addAccount', 'balance.abs() > kMaxAmount');
    if (_d.accounts.length >= 200) return _rejectNull('addAccount', '_d.accounts.length >= 200');
    final a = Account(id: _newId('acc_'), name: n, history: [BalanceSnapshot(when, balance)]);
    _commit(() => _d.accounts.add(a));
    return a.id;
  }

  /// Новый снимок остатка (прежние сохраняются). Дата — не раньше последнего снимка и не в будущем.
  bool setAccountBalance(String id, int balance, {DateTime? at}) {
    final i = _d.accounts.indexWhere((a) => a.id == id);
    final now = _clock();
    final when = at ?? now;
    if (i < 0) return _reject('setAccountBalance', 'i < 0');
    if (when.isAfter(now.add(const Duration(minutes: 5)))) return _reject('setAccountBalance', 'when.isAfter(now.add(const Duration(minutes: 5)))');
    final a = _d.accounts[i];
    if (balance.abs() > kMaxAmount) return _reject('setAccountBalance', 'balance.abs() > kMaxAmount');
    if (when.isBefore(a.latest.at)) return _reject('setAccountBalance', 'when.isBefore(a.latest.at)');
    if (a.history.length >= Account.maxHistory) return _reject('setAccountBalance', 'a.history.length >= Account.maxHistory');
    _commit(() => a.history.add(BalanceSnapshot(when, balance)));
    return true;
  }

  bool renameAccount(String id, String name) {
    final n = name.trim();
    final i = _d.accounts.indexWhere((a) => a.id == id);
    if (i < 0) return _reject('renameAccount', 'i < 0');
    if (n.isEmpty) return _reject('renameAccount', 'n.isEmpty');
    if (n.length > Account.maxName) return _reject('renameAccount', 'n.length > Account.maxName');
    _commit(() => _d.accounts[i].name = n);
    return true;
  }

  /// Удаляет счёт вместе с историей (явное действие с подтверждением в интерфейсе).
  bool removeAccount(String id) {
    final i = _d.accounts.indexWhere((a) => a.id == id);
    if (i < 0) return _reject('removeAccount', 'i < 0');
    AppLog.i('data', 'account deleted by the user', {'id': id, 'balances': _d.accounts[i].history.length, 'lastAccount': _d.accounts.length == 1});
    _commit(() => _d.accounts.removeAt(i));
    return true;
  }

  // ---------------- финансы ----------------

  /// Капитал правится вручную, только пока счетов нет; доход и расходы здесь — плановые, 0 — план не задан.
  /// null — не менять; [clearNetWorth] — капитал снова не назван.
  bool updateWealth({int? netWorth, bool clearNetWorth = false, int? income, int? expense}) {
    if ([netWorth, income, expense].any((v) => v != null && v.abs() > kMaxAmount)) return _reject('updateWealth', 'an amount exceeds kMaxAmount');
    _commit(() {
      if ((netWorth != null || clearNetWorth) && _d.accounts.isEmpty) _d.netWorth = netWorth;
      if (income != null) _d.monthlyIncome = max(0, income);
      if (expense != null) _d.monthlyExpense = max(0, expense);
    });
    return true;
  }

  /// Прошедшие дни, за которые записан капитал, — их можно исправить ([correctNetWorth]); новые сверху.
  List<DaySnapshot> get netWorthDays => _memo('netWorthDays', () => List<DaySnapshot>.unmodifiable([
        for (final x in _d.snapshots.values.toList().reversed)
          if (x.netWorth != null && x.day.compareTo(_d.lastDay) < 0) x,
      ]));

  /// Исправляет капитал прошедшего дня: опечатка, замеченная позже, иначе навсегда осталась бы «лучшим значением» и держала
  /// цель достигнутой. Прежнее значение не стирается — остаётся в снимке с датой исправления. Сегодняшний капитал правится
  /// как обычно ([updateWealth], остатки счетов).
  bool correctNetWorth(DateTime day, int value) {
    final x = _d.snapshots[dayKey(day)];
    if (x == null) return _reject('correctNetWorth', 'no snapshot for the day');
    if (x.day.compareTo(_d.lastDay) >= 0) return _reject('correctNetWorth', 'the day is not over');
    if (value.abs() > kMaxAmount) return _reject('correctNetWorth', 'value.abs() > kMaxAmount');
    final was = x.netWorth;
    if (was == null) return _reject('correctNetWorth', 'net worth is not recorded for the day');
    if (was == value) return true;
    final before = x.signature;
    _commit(() {
      x.netWorthFixes.add((at: _clock(), was: was));
      x.netWorth = value;
      _putSnapshot(x, before);
    });
    return true;
  }

  bool addSalaryStep(String year, String role, int salary) {
    if (year.trim().isEmpty) return _reject('addSalaryStep', 'year.trim().isEmpty');
    if (salary <= 0) return _reject('addSalaryStep', 'salary <= 0');
    if (salary > kMaxAmount) return _reject('addSalaryStep', 'salary > kMaxAmount');
    _commit(() => _d.salaryHistory.add(SalaryStep(year: year.trim(), role: role.trim(), salary: salary)));
    return true;
  }

  bool updateSalaryStep(int index, String year, String role, int salary) {
    if (index < 0) return _reject('updateSalaryStep', 'index < 0');
    if (index >= _d.salaryHistory.length) return _reject('updateSalaryStep', 'index >= _d.salaryHistory.length');
    if (year.trim().isEmpty) return _reject('updateSalaryStep', 'year.trim().isEmpty');
    if (salary <= 0) return _reject('updateSalaryStep', 'salary <= 0');
    if (salary > kMaxAmount) return _reject('updateSalaryStep', 'salary > kMaxAmount');
    _commit(() => _d.salaryHistory[index] = SalaryStep(year: year.trim(), role: role.trim(), salary: salary));
    return true;
  }

  /// Удаляет точку и возвращает её (для «Отменить»).
  SalaryStep? removeSalaryStep(int index) {
    if (index < 0) return _rejectNull('removeSalaryStep', 'index < 0');
    if (index >= _d.salaryHistory.length) return _rejectNull('removeSalaryStep', 'index >= _d.salaryHistory.length');
    late SalaryStep removed;
    _commit(() => removed = _d.salaryHistory.removeAt(index));
    AppLog.i('data', 'salary point deleted (undo offered)', {'index': index});
    return removed;
  }

  /// Возвращает точку на прежнее место.
  void insertSalaryStep(int index, SalaryStep step) {
    _commit(() => _d.salaryHistory.insert(clampI(index, 0, _d.salaryHistory.length), step));
  }

  // ---------------- финансы: операции ----------------

  /// Сдвигает названный капитал на [by]; неназванный остаётся неназванным.
  void _shiftNetWorth(int by) {
    if (_d.netWorth case final was?) _d.netWorth = was + by;
  }

  /// Операция — факт: дата позже сегодняшней — опечатка (будущие платежи — счета и повторяющиеся операции).
  bool _isFutureDay(DateTime at) => dateOnly(at).isAfter(dateOnly(_clock()));

  /// Добавляет операцию. Тип (доход, расход, перевод) определяет категория. При [affectsNetWorth] названный капитал
  /// меняется на сумму операции (см. [netWorthManual]); удаление операции откатит ровно это изменение.
  bool addTransaction({
    required String categoryId,
    required int amount,
    DateTime? at,
    String note = '',
    bool affectsNetWorth = true,
  }) {
    final cat = finCategory(categoryId);
    if (cat == null) return _reject('addTransaction', 'cat == null');
    if (amount <= 0) return _reject('addTransaction', 'amount <= 0');
    if (amount > kMaxAmount) return _reject('addTransaction', 'amount > kMaxAmount');
    if (at != null && _isFutureDay(at)) return _reject('addTransaction', 'at is in the future');
    if (transactionsFull) return _reject('addTransaction', 'transactionsFull');
    final tx = MoneyTx(
      id: _newId('tx_'),
      at: at ?? _clock(),
      isIncome: cat.isIncome,
      amount: amount,
      categoryId: categoryId,
      note: note.trim(),
      affectsNetWorth: affectsNetWorth && netWorthManual && !cat.isTransfer,
    );
    _commit(() => _insertTx(tx, applyNetWorth: true));
    return true;
  }

  /// Удаляет операцию и откатывает её влияние на капитал. Возвращает удалённую запись (для «Отменить»).
  MoneyTx? deleteTransaction(String id) {
    final i = _d.transactions.indexWhere((t) => t.id == id);
    if (i < 0) return _rejectNull('deleteTransaction', 'i < 0');
    late MoneyTx removed;
    _commit(() {
      removed = _d.transactions.removeAt(i);
      _pending.deleteTx(removed.id);
      if (removed.affectsNetWorth) _shiftNetWorth(-removed.signed);
      _importOf(removed)?.removedRows.add(_importKeyOf(removed));
    });
    _syncEventsOfTxs({id: (removed, null)});
    AppLog.i('data', 'transaction deleted (undo offered)', {'id': id, 'fromImport': removed.importId != null, 'recurring': removed.recurringId != null});
    return removed;
  }

  void restoreTransaction(MoneyTx tx) {
    if (transactionsFull) return _rejectVoid('restoreTransaction', 'transactionsFull');
    if (_d.transactions.any((t) => t.id == tx.id)) return _rejectVoid('restoreTransaction', '_d.transactions.any((t) => t.id == tx.id)');
    _commit(() {
      _insertTx(tx, applyNetWorth: true);
      _importOf(tx)?.removedRows.remove(_importKeyOf(tx));
    });
    _syncEventsOfTxs({tx.id: (null, tx)});
  }

  StatementImport? _importOf(MoneyTx t) => t.importId == null ? null : _d.imports.where((x) => x.id == t.importId).firstOrNull;

  /// Отпечаток строки выписки, из которой пришла операция, — запомненный при импорте.
  static String _importKeyOf(MoneyTx t) => t.importKey ?? statementFingerprint(t.at, t.signed, t.note);

  /// Изменяет операцию. Влияние на капитал пересчитывается: старое откатывается, новое применяется.
  /// Прежние значения дописываются в журнал правок операции; событие, записанное из этой операции, получает
  /// новую версию с её суммой и датой — у трат одна правда (журнал операций), а не две расходящиеся копии.
  bool updateTransaction(
    String id, {
    required String categoryId,
    required int amount,
    required DateTime at,
    String note = '',
    required bool affectsNetWorth,
  }) {
    final i = _d.transactions.indexWhere((t) => t.id == id);
    final cat = finCategory(categoryId);
    if (i < 0) return _reject('updateTransaction', 'i < 0');
    if (cat == null) return _reject('updateTransaction', 'cat == null');
    if (amount <= 0) return _reject('updateTransaction', 'amount <= 0');
    if (amount > kMaxAmount) return _reject('updateTransaction', 'amount > kMaxAmount');
    final old = _d.transactions[i];
    if (at != old.at && _isFutureDay(at)) return _reject('updateTransaction', 'at is in the future');
    // капитал по счетам или не назван: отметка «учитывать в капитале» у операции не меняется
    final updated = _editedTx(old, cat, amount: amount, at: at, note: note.trim(), affectsNetWorth: netWorthManual ? affectsNetWorth : old.affectsNetWorth);
    if (updated == null) return true;
    _commit(() {
      _moveNetWorth(old, updated);
      _d.transactions.removeAt(i);
      insertSorted(_d.transactions, updated, compareTxs); // дата могла измениться
      _pending.upsertTx(updated);
    });
    _syncEventsOfTxs({id: (old, updated)});
    return true;
  }

  /// Влияние правки операции на названный капитал: прежнее откатывается, новое применяется.
  void _moveNetWorth(MoneyTx old, MoneyTx updated) =>
      _shiftNetWorth((updated.affectsNetWorth ? updated.signed : 0) - (old.affectsNetWorth ? old.signed : 0));

  /// Новая редакция операции: прежние значения дописаны в её журнал правок. null — ничего не изменилось.
  /// Перевод между своими счетами капитал не меняет, что бы ни было отмечено.
  MoneyTx? _editedTx(MoneyTx old, FinCategory cat, {required int amount, required DateTime at, required String note, required bool affectsNetWorth}) {
    if (cat.isTransfer) affectsNetWorth = false;
    final was = [
      if (old.amount != amount || old.isIncome != cat.isIncome) tr.wasAmount(old.isIncome ? '+' : '−', fmtCur(old.amount)),
      if (old.at != at) tr.wasDate(fmtDate(old.at)),
      if (old.categoryId != cat.id) tr.wasCategory(finCategory(old.categoryId)?.name ?? old.categoryId),
      if (old.note != note) old.note.isEmpty ? tr.wasNoNote : tr.wasNote(old.note),
      if (old.affectsNetWorth != affectsNetWorth) old.affectsNetWorth ? tr.wasInNetWorth : tr.wasOutOfNetWorth,
    ];
    if (was.isEmpty) return null;
    final history = [...old.history];
    ChangeNote.append(history, _clock(), tr.wasPrefix(was.join(', ')));
    return MoneyTx(
      id: old.id,
      at: at,
      isIncome: cat.isIncome,
      amount: amount,
      categoryId: cat.id,
      note: note,
      affectsNetWorth: affectsNetWorth,
      recurringId: old.recurringId,
      importId: old.importId,
      importKey: old.importId == null ? null : _importKeyOf(old),
      history: List.unmodifiable(history),
    );
  }

  /// Событие, записанное из операции, следует за ней — у трат одна правда (журнал операций). [edits] — операция до и после
  /// по её id: «после» нет — удалена (сумма из события уходит, само событие остаётся), «до» нет — удаление отменено.
  /// Сумму и дату, поправленные в событии вручную, не трогаем.
  void _syncEventsOfTxs(Map<String, (MoneyTx?, MoneyTx?)> edits) {
    int? money(MoneyTx? t) => t == null || !t.isExpense ? null : t.amount;
    for (final e in events.where((e) => e.source == EventSource.auto && e.refs.any((r) => r.type == EventRef.transaction && edits.containsKey(r.id))).toList()) {
      final (old, now) = edits[e.refs.firstWhere((r) => r.type == EventRef.transaction && edits.containsKey(r.id)).id]!;
      final c = e.cost;
      var next = c.money == money(old) ? money(now) : c.money;
      // отмена удаления возвращает сумму, только если её убрало удаление, а не человек
      if (old == null && (e.supersedesId == null || eventById(e.supersedesId!)?.cost.money != next)) next = c.money;
      // событие не бывает в будущем: операция записана полуднем, а сейчас может быть утро
      final when = old != null && now != null && e.at == old.at ? (now.at.isAfter(_clock()) ? _clock() : now.at) : e.at;
      if (next == c.money && when == e.at) continue;
      reviseEvent(e.id,
          title: e.title,
          dimensions: e.dimensions,
          kind: e.kind,
          at: when,
          note: e.note,
          cost: ResourceCost(minutes: c.minutes, money: next, energy: c.energy, attention: c.attention),
          goalIds: e.goalIds,
          processIds: e.processIds);
    }
  }

  // ---------------- импорт выписки ----------------

  List<StatementImport> get statementImports => List.unmodifiable(_d.imports);

  /// Сколько операций ещё помещается в журнал. Импорт сверх предела не выполняется: вытеснять старые
  /// операции ради новых нельзя.
  int get transactionCapacityLeft => _maxTx - _d.transactions.length;

  /// Журнал операций заполнен: новые не принимаются, старые не вытесняются (история не стирается сама).
  bool get transactionsFull => transactionCapacityLeft <= 0;

  /// Сколько строк предпросмотра разберут правила.
  int statementRuleHits(List<StatementRow> rows) => rows.where((r) => categoryByRules(r.note, r.signed > 0, _d.importRules) != null).length;

  /// Частые описания списаний без правила — чтобы назначить категорию сразу из предпросмотра.
  List<(String, int)> statementUnmatched(List<StatementRow> rows) =>
      unmatchedPatterns([for (final r in rows) if (r.signed < 0) (r.note, false)], _d.importRules);

  /// Предпросмотр: что будет добавлено, что уже загружалось раньше, какие строки не распознаны.
  ({ParsedStatement parsed, List<StatementRow> fresh, List<StatementRow> duplicates}) previewStatement(String text, ColumnMapping mapping) {
    // экран предпросмотра перерисовывается часто — разбор и сверка с журналом только при новом тексте или колонках
    return _memo(('statementPreview', text, mapping.key), () {
      final parsed = parseStatement(text, mapping, now: _clock());
      final existing = [
        for (final t in _d.transactions) if (t.importId != null) _importKeyOf(t),
        for (final x in _d.imports) if (x.undoneAt == null) ...x.removedRows,
      ];
      final split = splitDuplicates(parsed.rows, existing);
      return (parsed: parsed, fresh: split.fresh, duplicates: split.duplicates);
    });
  }

  /// Импортирует новые строки выписки как операции со ссылкой на импорт. Категории — общие для всех
  /// поступлений и списаний (поправить можно у каждой операции). [affectsNetWorth] по умолчанию выключен:
  /// капитал обычно уже учитывает прошлые траты. Возвращает id импорта или null (нечего добавить, не помещается,
  /// неверные категории или название).
  String? importStatement(
    String text,
    ColumnMapping mapping, {
    required String name,
    String expenseCategory = 'other_exp',
    String incomeCategory = 'other_inc',
    bool affectsNetWorth = false,
  }) {
    final exp = finCategory(expenseCategory), inc = finCategory(incomeCategory);
    final n = name.trim();
    if (exp == null) return _rejectNull('importStatement', 'exp == null');
    if (exp.isIncome) return _rejectNull('importStatement', 'exp.isIncome');
    if (inc == null) return _rejectNull('importStatement', 'inc == null');
    if (!inc.isIncome) return _rejectNull('importStatement', '!inc.isIncome');
    if (n.isEmpty) return _rejectNull('importStatement', 'n.isEmpty');
    if (n.length > StatementImport.maxName) return _rejectNull('importStatement', 'n.length > StatementImport.maxName');
    final p = previewStatement(text, mapping);
    if (p.fresh.isEmpty) return _rejectNull('importStatement', 'p.fresh.isEmpty');
    if (p.fresh.length > transactionCapacityLeft) return _rejectNull('importStatement', 'p.fresh.length > transactionCapacityLeft');
    if (_d.imports.length >= 5000) return _rejectNull('importStatement', '_d.imports.length >= 5000');
    final now = _clock();
    final id = _newId('imp_');
    _commit(() {
      for (var k = 0; k < p.fresh.length; k++) {
        final r = p.fresh[k];
        // правила человека — первыми; не подошло ни одно — категория по умолчанию
        final cat = finCategory(categoryByRules(r.note, r.signed > 0, _d.importRules) ?? '') ?? (r.signed > 0 ? inc : exp);
        _insertTx(
          MoneyTx(
            id: _newId('tx_'),
            at: r.at,
            isIncome: r.signed > 0,
            amount: r.signed.abs(),
            categoryId: cat.id,
            note: r.note,
            affectsNetWorth: affectsNetWorth && netWorthManual && !cat.isTransfer,
            importId: id,
            importKey: r.fingerprint, // день — как в выписке: после смены пояса он читался бы из операции другим
          ),
          applyNetWorth: true,
          sort: false,
        );
      }
      _sortTransactions(); // один раз на весь импорт, а не на каждую строку
      _d.imports.add(StatementImport(id: id, at: now, name: n, added: p.fresh.length, duplicates: p.duplicates.length, rejected: p.parsed.rejected.length));
    });
    // отброшенные строки — отклонение: импорт прошёл, но не весь файл
    (p.parsed.rejected.isEmpty ? AppLog.i : AppLog.w)('import', 'statement imported', {
      'id': id,
      'added': p.fresh.length,
      'duplicates': p.duplicates.length,
      'rejectedRows': p.parsed.rejected.length,
      for (final code in {for (final r in p.parsed.rejected) r.code}) 'rejected.$code': p.parsed.rejected.where((r) => r.code == code).length,
    });
    return id;
  }

  /// Отмена импорта: его операции удаляются (влияние на капитал откатывается), запись импорта остаётся
  /// с пометкой времени отмены. Явное действие с подтверждением в интерфейсе.
  int? undoImport(String importId) {
    final imp = _d.imports.where((x) => x.id == importId).firstOrNull;
    if (imp == null) return _rejectNull('undoImport', 'imp == null');
    if (imp.undoneAt != null) return _rejectNull('undoImport', 'imp.undoneAt != null');
    final removed = <String, (MoneyTx?, MoneyTx?)>{};
    _commit(() {
      _d.transactions.removeWhere((t) {
        if (t.importId != importId) return false;
        _pending.deleteTx(t.id);
        if (t.affectsNetWorth) _shiftNetWorth(-t.signed);
        removed[t.id] = (t, null);
        return true;
      });
      imp.undoneAt = _clock();
    });
    _syncEventsOfTxs(removed);
    AppLog.i('import', 'statement import undone', {'id': importId, 'removed': removed.length});
    return removed.length;
  }

  // ---------------- бюджеты ----------------

  Map<String, int> get budgets => Map.unmodifiable(_d.budgets);

  /// Итоги шести месяцев по [month] включительно: проход по всему журналу — в кэше, а не при каждой перерисовке.
  List<MonthTotals> monthsTrend(DateTime month) => _memo(('monthsTrend', ymKey(month)), () => lastMonthsTotals(_d.transactions, month, 6));

  /// Лимит расходов на месяц по категории; [limit] ≤ 0 снимает лимит. Только для категорий расходов (перевод — не расход).
  bool setBudget(String categoryId, int limit) {
    final cat = finCategory(categoryId);
    if (cat == null) return _reject('setBudget', 'cat == null');
    if (cat.isIncome) return _reject('setBudget', 'cat.isIncome');
    if (cat.isTransfer) return _reject('setBudget', 'cat.isTransfer');
    if (limit > kMaxAmount) return _reject('setBudget', 'limit > kMaxAmount');
    _commit(() {
      if (limit > 0) {
        _d.budgets[categoryId] = limit;
      } else {
        _d.budgets.remove(categoryId);
      }
    });
    return true;
  }

  // ---------------- повторяющиеся операции ----------------

  List<RecurringTx> get recurring => List.unmodifiable(_d.recurring);

  /// Создаёт правило. Операции создаются автоматически, начиная с ближайшей даты не раньше сегодняшнего дня.
  bool addRecurring({
    required String categoryId,
    required int amount,
    required int dayOfMonth,
    String note = '',
    bool affectsNetWorth = true,
  }) {
    if (finCategory(categoryId) == null) return _reject('addRecurring', 'finCategory(categoryId) == null');
    if (amount <= 0) return _reject('addRecurring', 'amount <= 0');
    if (amount > kMaxAmount) return _reject('addRecurring', 'amount > kMaxAmount');
    if (dayOfMonth < 1) return _reject('addRecurring', 'dayOfMonth < 1');
    if (dayOfMonth > 31) return _reject('addRecurring', 'dayOfMonth > 31');
    _commit(() {
      _d.recurring.add(RecurringTx(
        id: _newId('rec_'),
        categoryId: categoryId,
        amount: amount,
        dayOfMonth: dayOfMonth,
        note: note.trim(),
        affectsNetWorth: affectsNetWorth,
        start: dateOnly(_clock()),
      ));
      _generateRecurring();
    });
    return true;
  }

  /// Изменяет правило. Новые значения действуют на ещё не созданные операции; уже созданные не меняются,
  /// обработанные месяцы повторно не создаются. Дата начала правила сохраняется.
  bool updateRecurring(
    String id, {
    required String categoryId,
    required int amount,
    required int dayOfMonth,
    String note = '',
    required bool affectsNetWorth,
  }) {
    final i = _d.recurring.indexWhere((r) => r.id == id);
    if (i < 0) return _reject('updateRecurring', 'i < 0');
    if (finCategory(categoryId) == null) return _reject('updateRecurring', 'finCategory(categoryId) == null');
    if (amount <= 0) return _reject('updateRecurring', 'amount <= 0');
    if (amount > kMaxAmount) return _reject('updateRecurring', 'amount > kMaxAmount');
    if (dayOfMonth < 1) return _reject('updateRecurring', 'dayOfMonth < 1');
    if (dayOfMonth > 31) return _reject('updateRecurring', 'dayOfMonth > 31');
    final old = _d.recurring[i];
    _commit(() {
      _d.recurring[i] = RecurringTx(
        id: old.id,
        categoryId: categoryId,
        amount: amount,
        dayOfMonth: dayOfMonth,
        note: note.trim(),
        affectsNetWorth: affectsNetWorth,
        start: old.start,
        lastMonth: old.lastMonth,
        monthBefore: old.monthBefore,
        lastRun: old.lastRun,
      );
      _generateRecurring(); // новое число могло «наступить» уже сегодня
    });
    return true;
  }

  /// Удаляет правило; уже созданные им операции остаются. Возвращает удалённое (для «Отменить»).
  RecurringTx? removeRecurring(String id) {
    final i = _d.recurring.indexWhere((r) => r.id == id);
    if (i < 0) return _rejectNull('removeRecurring', 'i < 0');
    late RecurringTx removed;
    _commit(() => removed = _d.recurring.removeAt(i));
    AppLog.i('data', 'recurring rule deleted (undo offered)', {'id': id});
    return removed;
  }

  /// Возвращает удалённое правило на прежнее место.
  void restoreRecurring(int index, RecurringTx r) {
    if (_d.recurring.any((x) => x.id == r.id)) return _rejectVoid('restoreRecurring', 'the rule is already in the list');
    _commit(() {
      _d.recurring.insert(clampI(index, 0, _d.recurring.length), r);
      _generateRecurring();
    });
  }

  /// Создаёт наступившие операции по правилам. Идемпотентно: месяц, уже обработанный правилом
  /// (`lastMonth`), повторно не создаётся — даже если операцию потом удалили вручную.
  void _generateRecurring() {
    final today = dateOnly(_clock());
    final thisMonth = DateTime(today.year, today.month, 1);
    _undoFutureRuns(today);
    var created = 0;
    for (final r in _d.recurring) {
      final cat = finCategory(r.categoryId);
      if (cat == null) {
        AppLog.w('data', 'recurring rule skipped: its category no longer exists', {'rule': r.id, 'category': r.categoryId});
        continue;
      }
      var month = parseYm(r.lastMonth) == null ? DateTime(r.start.year, r.start.month, 1) : addMonths(parseYm(r.lastMonth)!, 1);
      int guard = 0;
      while (!month.isAfter(thisMonth) && guard++ < 60) {
        final due = DateTime(month.year, month.month, min(r.dayOfMonth, daysInMonth(month)));
        if (due.isAfter(today)) break; // срок ещё не наступил — вернёмся позже
        if (due.isBefore(r.start)) {
          // срок этого месяца прошёл до создания правила: операции нет, и месяц не обработан — число ещё могут исправить
          month = addMonths(month, 1);
          continue;
        }
        final id = 'rec_${r.id}_${ymKey(month)}';
        if (!_d.transactions.any((t) => t.id == id)) {
          if (transactionsFull) {
            AppLog.w('data', 'transaction log is full — recurring transaction not created', {'rule': r.id, 'month': ymKey(month), 'createdBefore': created});
            return; // месяц не отмечен обработанным: операция появится, когда в журнале освободится место
          }
          _insertTx(
            MoneyTx(
              id: id,
              at: DateTime(due.year, due.month, due.day, 9),
              isIncome: cat.isIncome,
              amount: r.amount,
              categoryId: r.categoryId,
              note: r.note,
              affectsNetWorth: r.affectsNetWorth && netWorthManual && !cat.isTransfer,
              recurringId: r.id,
            ),
            applyNetWorth: true,
          );
          created++;
        }
        if (r.lastRun != dayKey(today)) {
          r
            ..monthBefore = r.lastMonth
            ..lastRun = dayKey(today);
        }
        r.lastMonth = ymKey(month);
        month = addMonths(month, 1);
      }
      if (guard > 60) AppLog.w('data', 'recurring rule: more than 60 months due at once — the rest is postponed', {'rule': r.id});
    }
    if (created > 0) AppLog.i('data', 'recurring transactions created', {'count': created});
  }

  /// Часы ушли вперёд и вернулись: операции, созданные правилами за дни, которые не наступили, — не факты. Убираются
  /// (с влиянием на капитал) и появятся в свой срок; остаются те, что человек правил или записал событием. Завтрашний
  /// день — не «будущее»: столько даёт перелёт на запад. Если же и до того прогона часы показывали позже, чем сейчас,
  /// неверны нынешние (сброс после разрядки батареи) — ничего не трогаем.
  void _undoFutureRuns(DateTime today) {
    final tomorrow = dayKey(DateTime(today.year, today.month, today.day + 1));
    final limit = DateTime(today.year, today.month, today.day + 2);
    final removed = <MoneyTx>[];
    String? firstRun; // с какого дня эти операции были в капитале
    for (final r in _d.recurring) {
      if (r.lastRun.compareTo(tomorrow) <= 0) continue;
      final before = parseYm(r.monthBefore) ?? r.start;
      if (ymKey(before).compareTo(ymKey(today)) > 0) continue;
      final recorded = {for (final e in events) for (final x in e.refs) if (x.type == EventRef.transaction) x.id};
      final own = _d.transactions.where((t) => t.recurringId == r.id && !t.at.isBefore(limit) && t.history.isEmpty && !recorded.contains(t.id)).toList();
      removed.addAll(own);
      if (own.any((t) => t.affectsNetWorth) && (firstRun == null || r.lastRun.compareTo(firstRun) < 0)) firstRun = r.lastRun;
      r
        ..lastMonth = r.monthBefore
        ..lastRun = '';
    }
    if (removed.isEmpty) return;
    final ids = {for (final t in removed) t.id};
    _d.transactions.removeWhere((t) => ids.contains(t.id));
    for (final t in removed) {
      _pending.deleteTx(t.id);
      if (t.affectsNetWorth) _shiftNetWorth(-t.signed);
    }
    // капитал «дней» с того прогона посчитан с этими операциями: он не был лучшим значением — «нет данных»
    if (firstRun != null) {
      for (final x in [for (final x in _d.snapshots.values) if (x.day.compareTo(firstRun) >= 0 && x.netWorth != null) x]) {
        final before = x.signature;
        x.netWorth = null;
        _putSnapshot(x, before);
      }
    }
    AppLog.w('data', 'recurring transactions dated in the future removed: the clock was ahead', {'count': ids.length});
  }

  /// Вызывающий заранее проверяет [transactionsFull]: сверх предела запись не делается.
  void _insertTx(MoneyTx tx, {required bool applyNetWorth, bool sort = true}) {
    assert(!transactionsFull, 'transaction log is full');
    if (sort) {
      insertSorted(_d.transactions, tx, compareTxs);
    } else {
      _d.transactions.add(tx); // пакет (импорт выписки): сортировка один раз в конце
    }
    _pending.upsertTx(tx);
    if (applyNetWorth && tx.affectsNetWorth) _shiftNetWorth(tx.signed);
  }

  void _sortTransactions() => _d.transactions.sort(compareTxs);
}
