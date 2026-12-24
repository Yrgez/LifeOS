part of '../app_controller.dart';

/// Счета со сроком оплаты. Оплата записывается в историю счёта и по желанию создаёт операцию расхода.
/// Расширение того же library: работает с состоянием контроллера напрямую, мутации — только через `_commit`.
extension BillOps on AppController {
  static const maxBills = 300;

  /// Активные — по ближайшему сроку, затем архив.
  List<Bill> get bills {
    final active = [for (final b in _d.bills) if (b.archivedAt == null) b]
      ..sort((a, b) => (nextDue(a) ?? DateTime(9999)).compareTo(nextDue(b) ?? DateTime(9999)));
    return [...active, for (final b in _d.bills) if (b.archivedAt != null) b];
  }

  Bill? billById(String id) => _d.bills.where((b) => b.id == id).firstOrNull;

  List<(Bill, DateTime)> upcomingBillsWithin(int days) => upcomingBills(_d.bills, _clock(), withinDays: days);

  String? addBill({required String title, int? amount, String categoryId = 'other_exp', required DateTime firstDue, String repeat = BillRepeat.month}) {
    final cat = finCategory(categoryId);
    if (cat == null) return _rejectNull('addBill', 'cat == null');
    if (cat.isIncome) return _rejectNull('addBill', 'cat.isIncome');
    if (cat.isTransfer) return _rejectNull('addBill', 'cat.isTransfer');
    if (_d.bills.length >= maxBills) return _rejectNull('addBill', '_d.bills.length >= maxBills');
    final now = _clock();
    final b = Bill(
      id: _newId('bill_'),
      title: title.trim(),
      amount: amount,
      categoryId: categoryId,
      firstDue: dayKey(firstDue),
      repeat: repeat,
      createdAt: now,
    );
    if (!b.isValid) return _rejectNull('addBill', '!b.isValid');
    _commit(() => _d.bills.add(b));
    return b.id;
  }

  /// Меняет описание счёта. Первый срок и повтор после первой оплаты не меняются — иначе история оплат
  /// перестанет совпадать со сроками (для нового графика заведите новый счёт).
  bool updateBill(String id, {required String title, int? amount, required String categoryId, DateTime? firstDue, String? repeat}) {
    final b = billById(id);
    final cat = finCategory(categoryId);
    if (b == null) return _reject('updateBill', 'b == null');
    if (cat == null) return _reject('updateBill', 'cat == null');
    if (cat.isIncome) return _reject('updateBill', 'cat.isIncome');
    if (cat.isTransfer) return _reject('updateBill', 'cat.isTransfer');
    final schedule = firstDue != null && dayKey(firstDue) != b.firstDue || repeat != null && repeat != b.repeat;
    if (schedule && b.payments.isNotEmpty) return _reject('updateBill', 'schedule && b.payments.isNotEmpty');
    final probe = Bill(
      id: b.id,
      title: title.trim(),
      amount: amount,
      categoryId: categoryId,
      firstDue: firstDue == null ? b.firstDue : dayKey(firstDue),
      repeat: repeat ?? b.repeat,
      createdAt: b.createdAt,
    );
    if (!probe.isValid) return _reject('updateBill', '!probe.isValid');
    _commit(() {
      b
        ..title = probe.title
        ..amount = probe.amount
        ..categoryId = probe.categoryId
        ..firstDue = probe.firstDue
        ..repeat = probe.repeat;
    });
    return true;
  }

  /// Отмечает ближайший срок оплаченным. С [createTransaction] (и известной суммой) добавляется операция
  /// расхода с пометкой счёта. Возвращает оплаченный срок или null. [expected] — срок, который видел человек: если ближайший
  /// уже другой (второе касание), оплата не записывается.
  DateTime? payBill(String id, {bool createTransaction = true, int? amount, DateTime? paidAt, DateTime? expected}) {
    final b = billById(id);
    if (b == null) return _rejectNull('payBill', 'b == null');
    final due = nextDue(b);
    if (due == null) return _rejectNull('payBill', 'due == null');
    if (expected != null && dayKey(expected) != dayKey(due)) return _rejectNull('payBill', 'the expected due date is already paid');
    if (b.payments.length >= Bill.maxPayments) return _rejectNull('payBill', 'b.payments.length >= Bill.maxPayments');
    final now = _clock();
    final when = paidAt ?? now;
    if (when.isAfter(now.add(const Duration(minutes: 5)))) return _rejectNull('payBill', 'when.isAfter(now.add(const Duration(minutes: 5)))');
    final sum = amount ?? b.amount;
    if (sum != null && sum <= 0) return _rejectNull('payBill', 'sum != null && sum <= 0');
    if (sum != null && sum > kMaxAmount) return _rejectNull('payBill', 'sum > kMaxAmount');
    if (createTransaction && sum != null && transactionsFull) return _rejectNull('payBill', 'createTransaction && sum != null && transactionsFull');
    _commit(() {
      String? txId;
      if (createTransaction && sum != null) {
        final tx = MoneyTx(
          id: _newId('tx_'),
          at: when,
          isIncome: false,
          amount: sum,
          categoryId: b.categoryId,
          note: tr.billTxNote(b.title),
          affectsNetWorth: netWorthManual,
        );
        _insertTx(tx, applyNetWorth: true);
        txId = tx.id;
      }
      b.payments.add(BillPayment(due: dayKey(due), paidAt: when, txId: txId));
    });
    return due;
  }

  /// Отменяет последнюю оплату (ошибочное нажатие). Созданная ею операция удаляется, влияние на капитал
  /// откатывается. Явное действие с подтверждением.
  bool undoLastBillPayment(String id) {
    final b = billById(id);
    if (b == null) return _reject('undoLastBillPayment', 'b == null');
    if (b.payments.isEmpty) return _reject('undoLastBillPayment', 'b.payments.isEmpty');
    MoneyTx? removed;
    _commit(() {
      final p = b.payments.removeLast();
      final i = p.txId == null ? -1 : _d.transactions.indexWhere((t) => t.id == p.txId);
      if (i >= 0) {
        final t = _d.transactions.removeAt(i);
        _pending.deleteTx(t.id);
        if (t.affectsNetWorth) _shiftNetWorth(-t.signed);
        removed = t;
      }
    });
    if (removed case final t?) _syncEventsOfTxs({t.id: (t, null)});
    return true;
  }

  /// В архив: счёт больше не платится, история оплат остаётся. [archived] = false — вернуть.
  bool archiveBill(String id, {bool archived = true}) {
    final b = billById(id);
    if (b == null) return _reject('archiveBill', 'b == null');
    _commit(() => b.archivedAt = archived ? _clock() : null);
    return true;
  }

  /// Удаляет счёт с историей оплат (операции в журнале остаются). Явное действие с подтверждением.
  bool removeBill(String id) {
    final i = _d.bills.indexWhere((b) => b.id == id);
    if (i < 0) return _reject('removeBill', 'i < 0');
    AppLog.i('data', 'bill deleted by the user', {'id': id, 'payments': _d.bills[i].payments.length});
    _commit(() => _d.bills.removeAt(i));
    return true;
  }
}
