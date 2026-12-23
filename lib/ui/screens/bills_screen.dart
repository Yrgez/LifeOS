import 'package:material_ui/material_ui.dart';

import '../../core/bills.dart';
import '../../core/currency.dart';
import '../../core/finance_categories.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/bill.dart';
import '../../state/app_controller.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_dialog.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';

/// Строка срока: «Интернет · 650 ₽ · завтра». Просрочка — словами и белым текстом вместо серого.
Widget billDueLine(Bill b, DateTime due, DateTime now, {TextStyle? style}) {
  final overdue = daysUntil(due, now) < 0;
  return Text(
    [if (b.amount != null) fmtCur(b.amount!), '${fmtDate(due)} · ${dueLabel(due, now)}'].join(' · '),
    style: (style ?? const TextStyle(fontSize: 13)).copyWith(color: overdue ? AppColors.text : AppColors.muted),
  );
}

/// Счета к оплате: ближайшие сроки, оплата в одно нажатие, история оплат, архив.
class BillsScreen extends StatelessWidget {
  final AppController controller;
  const BillsScreen({super.key, required this.controller});

  AppController get c => controller;

  static Map<String, String> _expenseCats({String? keep}) => {for (final x in pickableFinCategories(income: false, keep: keep)) x.id: x.name};

  Future<void> _edit(BuildContext context, [Bill? b]) async {
    final paid = b != null && b.payments.isNotEmpty;
    final r = await showFormDialog(
      context,
      title: b == null ? tr.billNew : tr.bill,
      actionLabel: tr.save,
      accent: AppColors.accent,
      fields: [
        FieldSpec('t', tr.billTitleHelp, initial: b?.title ?? ''),
        FieldSpec('a', tr.amountCur(cur), help: tr.billAmountHelp, numeric: true, initial: b?.amount?.toString() ?? ''),
        FieldSpec('c', tr.expenseCategory, initial: b?.categoryId ?? 'other_exp', options: _expenseCats(keep: b?.categoryId)),
        if (!paid) ...[
          FieldSpec('d', tr.billNextDue, initial: fmtDate(b == null ? c.now : DateTime.parse(b.firstDue))),
          FieldSpec('r', tr.repeat, initial: b?.repeat ?? BillRepeat.month, options: BillRepeat.labels),
        ],
      ],
      validate: (v) {
        final amountOk = v['a']!.trim().isEmpty || ((parseAmount(v['a']!) ?? 0) > 0);
        return v['t']!.trim().isNotEmpty && amountOk && (paid || parseDate(v['d']!) != null);
      },
      invalidHint: tr.notSavedCheckAmount(fmtCur(1), fmtCur(kMaxAmount)),
    );
    if (r == null || !context.mounted) return;
    final amount = r['a']!.trim().isEmpty ? null : parseAmount(r['a']!);
    final ok = b == null
        ? c.addBill(title: r['t']!, amount: amount, categoryId: r['c']!, firstDue: parseDate(r['d']!)!, repeat: r['r']!) != null
        : c.updateBill(b.id, title: r['t']!, amount: amount, categoryId: r['c']!, firstDue: paid ? null : parseDate(r['d']!), repeat: paid ? null : r['r']);
    if (!ok) showToast(context, tr.billNotSaved);
  }

  Future<void> _pay(BuildContext context, Bill b) async {
    var amount = b.amount;
    if (amount == null) {
      final r = await showFormDialog(
        context,
        title: tr.billPayment(b.title),
        actionLabel: tr.paid,
        accent: AppColors.accent,
        fields: [FieldSpec('a', tr.amountCur(cur), help: tr.billPayAmountHelp, numeric: true)],
        validate: (v) => v['a']!.trim().isEmpty || (parseAmount(v['a']!) ?? 0) > 0,
        invalidHint: tr.notSavedCheckAmount(fmtCur(1), fmtCur(kMaxAmount)),
      );
      if (r == null || !context.mounted) return;
      amount = r['a']!.trim().isEmpty ? null : parseAmount(r['a']!);
    }
    final due = c.payBill(b.id, amount: amount, createTransaction: amount != null);
    if (!context.mounted) return;
    if (due == null) {
      if (amount != null && c.transactionsFull) showToast(context, tr.txJournalFull);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(tr.billPaidLine(b.title, fmtDate(due), amount != null ? tr.billPaidTxSuffix(fmtCur(amount)) : '')),
        action: SnackBarAction(label: tr.undo, onPressed: () => c.undoLastBillPayment(b.id)),
      ));
  }

  Future<void> _menu(BuildContext context, Bill b, String action) async {
    switch (action) {
      case 'edit':
        await _edit(context, b);
      case 'undo':
        final ok = await confirmDialog(context,
            title: tr.billUndoPaymentQ, message: tr.billUndoPaymentMsg, confirmLabel: tr.billUndoPayment, danger: true);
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
      appBar: AppBar(title: Text(tr.secBills), backgroundColor: AppColors.panel, elevation: 0),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('add_bill'),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.black,
        tooltip: tr.billNew,
        onPressed: () => _edit(context),
        child: const Icon(Icons.add),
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
        TextButton(key: ValueKey('pay_${b.id}'), onPressed: () => _pay(context, b), child: Text(tr.paid)),
      PopupMenuButton<String>(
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
      child: largeText(context)
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [info, Row(mainAxisAlignment: MainAxisAlignment.end, children: actions)])
          : Row(children: [Expanded(child: info), ...actions]),
    );
  }
}
