import 'package:material_ui/material_ui.dart';

import '../../core/bills.dart';
import '../../core/currency.dart';
import '../../core/finance_categories.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../core/workout_stats.dart' show dateOnly;
import '../../models/bill.dart';
import '../../models/day_snapshot.dart' show dayFromKey;
import '../../state/app_controller.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_dialog.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';
import '../widgets/section_header.dart';

/// Строка срока: «Интернет · 650 ₽ · завтра». Просрочка — словами и белым текстом вместо серого.
Widget billDueLine(Bill b, DateTime due, DateTime now, {TextStyle? style}) {
  final overdue = daysUntil(due, now) < 0;
  return Text(
    [if (b.amount != null) fmtCur(b.amount!), '${fmtDate(due)} · ${dueLabel(due, now)}'].join(' · '),
    style: (style ?? const TextStyle(fontSize: 13)).copyWith(color: overdue ? AppColors.text : AppColors.muted),
  );
}

/// Счета к оплате: ближайшие сроки, оплата в одно нажатие, история оплат, архив.
class BillsScreen extends StatefulWidget {
  final AppController controller;
  const BillsScreen({super.key, required this.controller});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  AppController get c => widget.controller;

  // последняя оплата: второе касание попадает уже на кнопку следующего срока
  String? _paidId;
  final _sincePaid = Stopwatch();

  static Map<String, String> _expenseCats({String? keep}) => {for (final x in pickableFinCategories(income: false, keep: keep)) x.id: x.name};

  Future<void> _edit(BuildContext context, [Bill? b]) async {
    final paid = b != null && b.payments.isNotEmpty;
    final due = b == null ? dateOnly(c.now) : dayFromKey(b.firstDue);
    await showFormDialog(
      context,
      title: b == null ? tr.billNew : tr.bill,
      actionLabel: tr.save,
      fields: [
        FieldSpec('t', tr.name, help: tr.billTitleHelp, initial: b?.title ?? '', check: checkText(Bill.maxTitle)),
        FieldSpec('a', tr.amountCur(cur), help: tr.billAmountHelp, numeric: true, initial: b?.amount?.toString() ?? '', check: checkAmount(optional: true)),
        FieldSpec('c', tr.expenseCategory, initial: b?.categoryId ?? 'other_exp', options: _expenseCats(keep: b?.categoryId)),
        if (!paid) ...[
          // просроченный счёт тоже можно записать: первый срок бывает в прошлом
          FieldSpec('d', tr.billNextDue, initial: fmtDate(due), dates: (first: DateTime(due.year - 5), last: DateTime(due.year + 10, 12, 31))),
          FieldSpec('r', tr.repeat, initial: b?.repeat ?? BillRepeat.month, options: BillRepeat.labels),
        ],
      ],
      onSubmit: (v) {
        final amount = parseAmount(v['a']!), day = paid ? null : parseDate(v['d']!);
        final ok = b == null
            ? c.addBill(title: v['t']!, amount: amount, categoryId: v['c']!, firstDue: day!, repeat: v['r']!) != null
            : c.updateBill(b.id, title: v['t']!, amount: amount, categoryId: v['c']!, firstDue: day, repeat: v['r']);
        return ok ? null : tr.billNotSaved;
      },
    );
  }

  /// Оплата срока [due], который человек видел: второе касание («Оплачено» дважды) следующий срок не оплачивает.
  Future<void> _pay(BuildContext context, Bill b, DateTime due) async {
    if (_paidId == b.id && _sincePaid.elapsed < const Duration(seconds: 2)) return;
    DateTime? paid;
    String? pay(int? amount) {
      paid = c.payBill(b.id, amount: amount, createTransaction: amount != null, expected: due);
      return paid != null ? null : (amount != null && c.transactionsFull ? tr.txJournalFull : tr.billNotPaid);
    }

    var amount = b.amount;
    if (amount == null) {
      await showFormDialog(
        context,
        title: tr.billPayment(b.title),
        actionLabel: tr.paid,
        fields: [FieldSpec('a', tr.amountCur(cur), help: tr.billPayAmountHelp, numeric: true, check: checkAmount(optional: true))],
        onSubmit: (v) => pay(amount = parseAmount(v['a']!)),
      );
    } else if (pay(amount) case final refusal?) {
      return showToast(context, refusal);
    }
    if (paid == null || !context.mounted) return;
    _paidId = b.id;
    _sincePaid
      ..reset()
      ..start();
    showToast(context, tr.billPaidLine(b.title, fmtDate(paid!), amount != null ? tr.billPaidTxSuffix(fmtCur(amount!)) : ''),
        action: tr.undo, onAction: () {
          _paidId = null; // отменил и платит снова — это уже не второе касание
          c.undoLastBillPayment(b.id);
        });
  }

  Future<void> _menu(BuildContext context, Bill b, String action) async {
    switch (action) {
      case 'edit':
        await _edit(context, b);
      case 'undo':
        final ok = await confirmDialog(context,
            title: tr.billUndoPaymentQ, message: tr.billUndoPaymentMsg, confirmLabel: tr.billUndoPayment, cancelLabel: tr.no, danger: true);
        if (ok) c.undoLastBillPayment(b.id);
      case 'archive':
        c.archiveBill(b.id, archived: b.archivedAt == null);
      case 'remove':
        final ok = await confirmDialog(context,
            title: tr.billDeleteQ,
            message: tr.billDeleteMsg(b.title),
            confirmLabel: tr.delete,
            danger: true);
        if (ok) c.removeBill(b.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(tr.secBills), backgroundColor: AppColors.panel, elevation: 0),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add_bill'),
        tooltip: tr.billNew,
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: Text(tr.bill, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final list = c.bills;
          final now = c.now;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(tr.billsEmpty,
                      textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                ),
              for (final b in list) _tile(context, b, now),
            ],
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, Bill b, DateTime now) {
    final due = nextDue(b);
    final last = b.payments.isEmpty ? null : b.payments.last;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(b.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: b.archivedAt == null ? AppColors.text : AppColors.muted)),
        if (due != null) billDueLine(b, due, now) else Text(b.archivedAt != null ? tr.archivedShort : tr.paidShort, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        Text(
          [BillRepeat.labels[b.repeat]!, if (last != null) tr.lastPaid(fmtDate(last.paidAt))].join(' · '),
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
      ],
    );
    final actions = <Widget>[
      if (due != null)
        TextButton(key: ValueKey('pay_${b.id}'), onPressed: () => _pay(context, b, due), child: Text(tr.paid, semanticsLabel: named(tr.paid, b.title))),
      PopupMenuButton<String>(
        tooltip: named(tr.actions, b.title),
        icon: const Icon(Icons.more_vert, color: AppColors.muted, size: 20),
        onSelected: (v) => _menu(context, b, v),
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(tr.edit)),
          if (b.payments.isNotEmpty) PopupMenuItem(value: 'undo', child: Text(tr.billUndoLastPayment)),
          PopupMenuItem(value: 'archive', child: Text(b.archivedAt == null ? tr.archive : tr.unarchive)),
          PopupMenuItem(value: 'remove', child: Text(tr.delete)),
        ],
      ),
    ];
    return Container(
      key: ValueKey('bill_${b.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      decoration: tileDecoration(radius: AppRadii.card),
      // при крупном шрифте кнопки — под описанием: иначе название и срок рвутся посередине слова
      child: tightLayout(context)
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [info, Row(mainAxisAlignment: MainAxisAlignment.end, children: actions)])
          : Row(children: [Expanded(child: info), ...actions]),
    );
  }
}
