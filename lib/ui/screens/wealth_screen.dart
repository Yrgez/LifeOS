import 'package:material_ui/material_ui.dart';

import '../../core/currency.dart';
import '../../core/finance_stats.dart';
import '../../core/sections.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/day_snapshot.dart' show dayFromKey;
import '../../models/models.dart';
import '../../state/app_controller.dart';
import '../painters/chart_painters.dart';
import '../widgets/chart_semantics.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_dialog.dart';
import 'bills_screen.dart';
import 'finance_screen.dart';
import '../../l10n/l10n.dart';
import '../widgets/adaptive_pair.dart';

/// Капитал прошедшего дня: опечатка, которую заметили позже. Предлагается день с наибольшим капиталом — он держит цели.
Future<void> showNetWorthFixDialog(BuildContext context, AppController c) async {
  final days = c.netWorthDays;
  if (days.isEmpty) return;
  final peak = days.reduce((a, b) => b.netWorth! > a.netWorth! ? b : a);
  final r = await showFormDialog(
    context,
    title: tr.netWorthFixTitle,
    actionLabel: tr.save,
    accent: AppColors.accent,
    footer: tr.netWorthFixHelp,
    fields: [
      FieldSpec('d', tr.dateField, initial: fmtDate(dayFromKey(peak.day))),
      FieldSpec('w', tr.netWorthCur(cur), numeric: true, initial: '${peak.netWorth}'),
    ],
    validate: (v) {
      final d = parseDate(v['d']!);
      return parseAmount(v['w']!) != null && d != null && days.any((x) => x.day == dayKey(d));
    },
    invalidHint: tr.notSavedCheckDay,
  );
  if (r == null) return;
  c.correctNetWorth(parseDate(r['d']!)!, parseAmount(r['w']!)!);
}

/// Вкладка «Капитал»: капитал, доход и траты, вход в учёт операций, график зарплаты.
class WealthScreen extends StatefulWidget {
  final AppController controller;
  const WealthScreen({super.key, required this.controller});

  @override
  State<WealthScreen> createState() => _WealthScreenState();
}

class _WealthScreenState extends State<WealthScreen> {
  AppController get c => widget.controller;

  void _openFinance() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FinanceScreen(controller: c)));
  }

  /// Карточка-вход в учёт финансов. Итоги месяца — в плитках выше, второй раз не повторяются.
  Widget _financeEntryCard() {
    return Material(
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.tile), side: const BorderSide(color: AppColors.border)),
      child: InkWell(
        key: const ValueKey('open_finance'),
        onTap: _openFinance,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.receipt_long_outlined, color: AppColors.text),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr.txAccounting, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(tr.txAccountingHint, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editWealthDialog() async {
    String amount(int? v) => v == null || v == 0 ? '' : '$v'; // план 0 — не задан
    final r = await showFormDialog(
      context,
      title: tr.planAndNetWorth,
      actionLabel: tr.save,
      accent: AppColors.accent,
      fields: [
        // при счетах капитал считается по остаткам — вручную не задаётся
        if (!c.netWorthFromAccounts) FieldSpec('w', tr.netWorthCur(cur), help: tr.netWorthManualHelp, initial: c.netWorth == null ? '' : '${c.netWorth}', numeric: true),
        FieldSpec('i', tr.incomePerMonthCur(cur), help: tr.planHint, initial: amount(c.monthlyIncome), numeric: true),
        FieldSpec('e', tr.expensesPerMonthCur(cur), help: tr.planHint, initial: amount(c.monthlyExpense), numeric: true),
      ],
      // пустое поле — без изменений; отрицательным бывает только капитал
      validate: (v) => v.entries.every((e) {
        final amount = parseAmount(e.value);
        return e.value.isEmpty || (amount != null && (amount >= 0 || e.key == 'w'));
      }),
    );
    if (r == null || !mounted) return;
    c.updateWealth(netWorth: r['w'] == null ? null : parseAmount(r['w']!), income: parseAmount(r['i']!), expense: parseAmount(r['e']!));
  }

  Future<void> _addAccountDialog() async {
    final r = await showFormDialog(
      context,
      title: tr.accountNew,
      actionLabel: tr.add,
      accent: AppColors.accent,
      fields: [
        FieldSpec('n', tr.name, help: tr.accountKindsHint),
        FieldSpec('b', tr.balanceNowCur(cur), help: tr.debtMinusHint, numeric: true),
      ],
      validate: (v) => v['n']!.trim().isNotEmpty && parseAmount(v['b']!) != null,
    );
    if (r == null || !mounted) return;
    c.addAccount(r['n']!, parseAmount(r['b']!)!);
  }

  Future<void> _balanceDialog(Account a) async {
    final r = await showFormDialog(
      context,
      title: a.name,
      actionLabel: tr.recordBalance,
      accent: AppColors.accent,
      fields: [
        FieldSpec('b', tr.balanceNowParen(cur), numeric: true, initial: '${a.latest.amount}'),
        FieldSpec('n', tr.name, initial: a.name),
      ],
      validate: (v) => v['n']!.trim().isNotEmpty && parseAmount(v['b']!) != null,
    );
    if (r == null || !mounted) return;
    final b = parseAmount(r['b']!)!;
    if (b != a.latest.amount) c.setAccountBalance(a.id, b); // новый снимок, прежние остаются в истории
    if (r['n']!.trim() != a.name) c.renameAccount(a.id, r['n']!);
  }

  Future<void> _removeAccount(Account a) async {
    final manual = c.manualNetWorth;
    final after = c.accounts.length > 1 ? '' : (manual == null ? tr.lastAccountUnknown : tr.lastAccountNote(fmtCur(manual)));
    final ok = await confirmDialog(
      context,
      title: tr.accountDeleteQ,
      message: tr.accountDeleteMsg(a.name, a.history.length, after),
      confirmLabel: tr.delete,
      danger: true,
    );
    if (ok && mounted) c.removeAccount(a.id);
  }

  /// Норма сбережений и за что она: последний полный месяц — текущий ещё идёт, и зарплата первого числа дала бы «99 %».
  /// Дохода в нём не было — по плану, если заданы и доход, и расходы. null — считать не из чего.
  ({String of, int rate})? _savings() {
    final month = addMonths(c.now, -1);
    final fact = monthTotals(c.transactions, month.year, month.month).savingsRate;
    if (fact != null) return (of: tr.forMonth(isRussian ? monthNames[month.month - 1].toLowerCase() : monthNames[month.month - 1]), rate: fact.round());
    if (c.monthlyIncome <= 0 || c.monthlyExpense <= 0) return null;
    return (of: tr.byPlan, rate: MonthTotals(c.monthlyIncome, c.monthlyExpense).savingsRate!.round());
  }

  /// Капитал: по счетам (у каждой цифры — дата снимка) или указанный вручную.
  Widget _capitalTile() {
    final accounts = c.accounts;
    final worth = c.netWorth;
    final title = worth == null
        ? tr.netWorthUnknown
        : accounts.isNotEmpty
            ? tr.netWorthByAccounts
            : c.netWorthMovedByTransactions
                ? tr.netWorthManualMoved
                : tr.netWorthManual;
    final savings = _savings();
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: tileDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 6),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(worth == null ? '—' : fmtCur(worth), key: const ValueKey('net_worth'), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600, letterSpacing: -0.8))),
          if (savings != null) ...[
            const SizedBox(height: 4),
            Text(
              tr.savingsRateLine(savings.of, savings.rate),
              key: const ValueKey('savings_rate'),
              style: TextStyle(color: savings.rate == 0 ? AppColors.text : (savings.rate > 0 ? AppColors.green : AppColors.red), fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
          const SizedBox(height: 10),
          for (final a in accounts)
            InkWell(
              onTap: () => _balanceDialog(a),
              onLongPress: () => _removeAccount(a),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(a.name, style: const TextStyle(fontSize: 13))),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(fmtCur(a.latest.amount), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        Text(tr.snapshotOn(fmtDate(a.latest.at)), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (accounts.isEmpty)
            Text(tr.accountsEmpty, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          Wrap(
            children: [
              TextButton.icon(
                key: const ValueKey('add_account'),
                onPressed: _addAccountDialog,
                icon: const Icon(Icons.add, size: 18),
                label: Text(tr.account),
              ),
              if (c.netWorthDays.isNotEmpty)
                TextButton(key: const ValueKey('fix_net_worth'), onPressed: () => showNetWorthFixDialog(context, c), child: Text(tr.netWorthFixAction)),
            ],
          ),
        ],
      ),
    );
  }

  /// Добавить точку графика зарплаты или изменить существующую ([index]).
  Future<void> _addSalaryStepDialog([int? index]) async {
    final old = (index != null && index >= 0 && index < c.salaryHistory.length) ? c.salaryHistory[index] : null;
    final r = await showFormDialog(
      context,
      title: old == null ? tr.salaryPointNew : tr.salaryPointEdit,
      actionLabel: old == null ? tr.add : tr.save,
      fields: [
        FieldSpec('y', tr.yearPeriod, initial: old?.year ?? ''),
        FieldSpec('r', tr.position, initial: old?.role ?? ''),
        FieldSpec('s', tr.salaryParen(cur), numeric: true, initial: old == null ? '' : '${old.salary}'),
      ],
      validate: (v) => v['y']!.isNotEmpty && (parseAmount(v['s']!) ?? 0) > 0,
      invalidHint: tr.notSavedCheckAmount(fmtCur(1), fmtCur(kMaxAmount)),
    );
    if (r == null || !mounted) return;
    if (old == null) {
      c.addSalaryStep(r['y']!, r['r']!, parseAmount(r['s']!)!);
    } else {
      c.updateSalaryStep(index!, r['y']!, r['r']!, parseAmount(r['s']!)!);
    }
  }

  Widget _salaryRow(int i) {
    final st = c.salaryHistory[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(12, 2, 0, 2),
      decoration: tileDecoration(radius: AppRadii.card),
      child: Row(
        children: [
          // год и сумма — строкой, должность — под ними: при крупном шрифте строка переносится, а не вылезает за край
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${st.year} · ${fmtCur(st.salary)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                if (st.role.isNotEmpty) Text(st.role, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.edit, size: 16, color: AppColors.muted), tooltip: tr.edit, onPressed: () => _addSalaryStepDialog(i)),
          IconButton(
            icon: const Icon(Icons.close, size: 16, color: AppColors.muted),
            tooltip: tr.pointDelete,
            onPressed: () {
              final removed = c.removeSalaryStep(i);
              if (removed == null) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(tr.pointDeleted),
                  action: SnackBarAction(label: tr.undo, onPressed: () => c.insertSalaryStep(i, removed)),
                ));
            },
          ),
        ],
      ),
    );
  }

  /// Поток месяца: факт по журналу операций; план — подписью ниже. Операций нет — так и сказано.
  Widget _flowTile(String title, int fact, int plan, bool noTx, Color color) => Container(
        padding: const EdgeInsets.all(16),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$title · ${isRussian ? monthNames[c.now.month - 1].toLowerCase() : monthShortName(c.now.month)}', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 6),
            Text(noTx ? tr.noTransactions : fmtCur(fact), style: TextStyle(fontSize: noTx ? 15 : 18, fontWeight: FontWeight.w600, color: noTx ? AppColors.muted : color)),
            if (plan > 0) Text(tr.planValue(fmtCur(plan)), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final fact = monthTotals(c.transactions, c.now.year, c.now.month);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(tr.dimMaterial, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600, letterSpacing: -0.8))),
                    const SizedBox(height: 2),
                    Text(tr.materialSubtitle, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                  ],
                ),
              ),
              IconButton(tooltip: tr.editNetWorthIncome, onPressed: _editWealthDialog, icon: const Icon(Icons.edit_outlined, color: AppColors.text, size: 22)),
            ],
          ),
          const SizedBox(height: 12),
          _capitalTile(),
          const SizedBox(height: 16),
          // факт — из журнала операций; ручные цифры — план и подписаны так
          AdaptivePair(
            children: [
              _flowTile(tr.income, fact.income, c.monthlyIncome, fact.isEmpty, AppColors.text),
              _flowTile(tr.spending, fact.expense, c.monthlyExpense, fact.isEmpty, AppColors.red),
            ],
          ),
          const SizedBox(height: 12),
          _financeEntryCard(),
          if (c.isShown(Sections.bills)) ...[const SizedBox(height: 12), _billsTile()],
          if (c.isShown(Sections.salary)) ..._salarySection(),
        ],
      ),
    );
  }

  /// Ближайшие платежи на 14 дней и просроченные; пусто — приглашение добавить.
  Widget _billsTile() {
    final up = c.upcomingBillsWithin(14);
    final total = c.bills.where((b) => b.archivedAt == null).length;
    return Material(
      key: const ValueKey('bills_tile'),
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.tile), side: const BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BillsScreen(controller: c))),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(tr.secBills, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
                  Text(total == 0 ? tr.addLower : tr.totalValue(total), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
              if (total == 0)
                Text(tr.billsHint, style: const TextStyle(color: AppColors.muted, fontSize: 13))
              else if (up.isEmpty)
                Text(tr.noPayments14, style: const TextStyle(color: AppColors.muted, fontSize: 13))
              else
                for (final (b, due) in up.take(3))
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(b.title, style: const TextStyle(fontSize: 13)), billDueLine(b, due, c.now)],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _salarySection() {
    // по годам, а не в порядке ввода: точка за 2023-й, добавленная последней, встаёт перед 2025-м
    final order = salaryOrder(c.salaryHistory);
    final steps = [for (final i in order) c.salaryHistory[i]];
    return [
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(tr.secSalary, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
            IconButton(
                tooltip: tr.salaryPointAdd,
                onPressed: _addSalaryStepDialog,
                icon: const Icon(Icons.add_circle_outline, color: AppColors.text, size: 24)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          height: 200,
          decoration: tileDecoration(radius: AppRadii.card),
          child: ChartSemantics(
            label: tr.salaryChart(steps.isEmpty ? tr.noData : [for (final st in steps) '${st.year} — ${fmtCur(st.salary)}'].join(', ')),
            child: CustomPaint(size: Size.infinite, painter: SalaryLineChartPainter(steps: steps)),
          ),
        ),
        const SizedBox(height: 8),
        for (final i in order) _salaryRow(i),
      ];
  }
}
