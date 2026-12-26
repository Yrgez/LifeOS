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
import '../widgets/section_header.dart';
import '../widgets/toast.dart';

/// Капитал прошедшего дня: опечатка, которую заметили позже. Предлагается день с наибольшим капиталом — он держит цели.
Future<void> showNetWorthFixDialog(BuildContext context, AppController c) async {
  final days = c.netWorthDays;
  if (days.isEmpty) return;
  final peak = days.reduce((a, b) => b.netWorth! > a.netWorth! ? b : a);
  await showFormDialog(
    context,
    title: tr.netWorthFixTitle,
    actionLabel: tr.save,
    footer: tr.netWorthFixHelp,
    fields: [
      FieldSpec('d', tr.date, initial: fmtDate(dayFromKey(peak.day)), dates: (first: dayFromKey(days.last.day), last: dayFromKey(days.first.day)),
          check: (v) => days.any((x) => x.day == dayKey(parseDate(v)!)) ? null : tr.netWorthNotRecorded),
      FieldSpec('w', tr.netWorthCur(cur), numeric: true, signed: true, initial: '${peak.netWorth}', check: checkAmount(min: -kMaxAmount)),
    ],
    onSubmit: (v) => c.correctNetWorth(parseDate(v['d']!)!, parseAmount(v['w']!)!) ? null : tr.notSavedCheckFields,
  );
}

/// Вкладка «Материальное»: капитал, доход и траты, вход в учёт операций, график зарплаты.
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

  /// Пустое поле — «не указано»: капитал не назван, плана нет.
  Future<void> _editWealthDialog() async {
    String amount(int? v) => v == null || v == 0 ? '' : '$v'; // план 0 — не задан
    await showFormDialog(
      context,
      title: tr.planAndNetWorth,
      actionLabel: tr.save,
      fields: [
        // при счетах капитал считается по остаткам — вручную не задаётся; отрицательным бывает только капитал
        if (!c.netWorthFromAccounts)
          FieldSpec('w', tr.netWorthCur(cur), help: tr.netWorthManualHelp, initial: c.netWorth == null ? '' : '${c.netWorth}', numeric: true, signed: true, check: checkAmount(min: -kMaxAmount, optional: true)),
        FieldSpec('i', tr.incomePerMonthCur(cur), help: tr.planHint, initial: amount(c.monthlyIncome), numeric: true, check: checkAmount(min: 0, optional: true)),
        FieldSpec('e', tr.expensesPerMonthCur(cur), help: tr.planHint, initial: amount(c.monthlyExpense), numeric: true, check: checkAmount(min: 0, optional: true)),
      ],
      onSubmit: (v) => c.updateWealth(netWorth: parseAmount(v['w'] ?? ''), clearNetWorth: v['w'] == '', income: parseAmount(v['i']!) ?? 0, expense: parseAmount(v['e']!) ?? 0) ? null : tr.notSavedCheckFields,
    );
  }

  Future<void> _addAccountDialog() async {
    await showFormDialog(
      context,
      title: tr.accountNew,
      actionLabel: tr.add,
      fields: [
        FieldSpec('n', tr.name, help: tr.accountKindsHint, check: checkText(Account.maxName)),
        FieldSpec('b', tr.balanceNowCur(cur), help: tr.debtMinusHint, numeric: true, signed: true, check: checkAmount(min: -kMaxAmount)),
      ],
      onSubmit: (v) => c.addAccount(v['n']!, parseAmount(v['b']!)!) != null ? null : tr.notSavedCheckFields,
    );
  }

  Future<void> _balanceDialog(Account a) async {
    await showFormDialog(
      context,
      title: a.name,
      actionLabel: tr.save,
      fields: [
        FieldSpec('b', tr.balanceNowCur(cur), help: tr.debtMinusHint, numeric: true, signed: true, initial: '${a.latest.amount}', check: checkAmount(min: -kMaxAmount)),
        FieldSpec('n', tr.name, initial: a.name, check: checkText(Account.maxName)),
      ],
      onSubmit: (v) {
        final b = parseAmount(v['b']!)!;
        // новый снимок, прежние остаются в истории
        final ok = (b == a.latest.amount || c.setAccountBalance(a.id, b)) && (v['n'] == a.name || c.renameAccount(a.id, v['n']!));
        return ok ? null : tr.notSavedCheckFields;
      },
    );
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
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: LeadTrailing(
                        gap: 2,
                        lead: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.name, style: const TextStyle(fontSize: 13)),
                            Text(tr.snapshotOn(fmtDate(a.latest.at)), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                          ],
                        ),
                        trailing: Text(fmtCur(a.latest.amount), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    PopupMenuButton<VoidCallback>(
                      key: ValueKey('account_menu_${a.id}'),
                      tooltip: named(tr.actions, a.name),
                      icon: const Icon(Icons.more_vert, color: AppColors.muted, size: 18),
                      onSelected: (run) => run(),
                      itemBuilder: (_) => [
                        PopupMenuItem(value: () => _balanceDialog(a), child: Text(tr.edit)),
                        PopupMenuItem(value: () => _removeAccount(a), child: Text(tr.delete)),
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
    await showFormDialog(
      context,
      title: old == null ? tr.salaryPointNew : tr.salaryPointEdit,
      actionLabel: old == null ? tr.add : tr.save,
      fields: [
        FieldSpec('y', tr.yearPeriod, initial: old?.year ?? '', check: checkFilled),
        FieldSpec('r', tr.position, help: tr.optional, initial: old?.role ?? ''),
        FieldSpec('s', tr.salaryCur(cur), numeric: true, initial: old == null ? '' : '${old.salary}', check: checkAmount()),
      ],
      onSubmit: (v) {
        final salary = parseAmount(v['s']!)!;
        final ok = old == null ? c.addSalaryStep(v['y']!, v['r']!, salary) : c.updateSalaryStep(index!, v['y']!, v['r']!, salary);
        return ok ? null : tr.notSavedCheckFields;
      },
    );
  }

  Widget _salaryRow(int i) {
    final st = c.salaryHistory[i];
    final name = '${st.year} · ${fmtCur(st.salary)}';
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
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                if (st.role.isNotEmpty) Text(st.role, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.edit, size: 16, color: AppColors.muted), tooltip: named(tr.edit, name), onPressed: () => _addSalaryStepDialog(i)),
          IconButton(
            icon: const Icon(Icons.close, size: 16, color: AppColors.muted),
            tooltip: named(tr.pointDelete, name),
            onPressed: () {
              final removed = c.removeSalaryStep(i);
              if (removed != null) showToast(context, tr.pointDeleted, action: tr.undo, onAction: () => c.insertSalaryStep(i, removed));
            },
          ),
        ],
      ),
    );
  }

  /// Поток месяца: факт по журналу операций; план — подписью ниже. Операций нет — так и сказано.
  /// Плитка читается целиком: иначе в ряду сначала звучали бы оба названия, потом обе суммы.
  Widget _flowTile(String title, int fact, int plan, bool noTx, Color color) => MergeSemantics(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: tileDecoration(radius: AppRadii.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$title · ${isRussian ? monthNames[c.now.month - 1].toLowerCase() : monthShortName(c.now.month)}', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              const SizedBox(height: 6),
              if (noTx)
                Text(tr.noTransactions, style: const TextStyle(fontSize: 13, color: AppColors.muted))
              else
                // большая сумма уменьшается, а не переносится посередине
                FittedBox(fit: BoxFit.scaleDown, child: Text(fmtCur(fact), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color))),
              if (plan > 0) Text(tr.planValue(fmtCur(plan)), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ],
          ),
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
                    TabTitle(tr.dimMaterial),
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
        SectionHeader(tr.secSalary, addKey: const ValueKey('add_salary'), addLabel: tr.salaryPoint, onAdd: _addSalaryStepDialog),
        const SizedBox(height: 12),
        if (steps.isEmpty)
          Text(tr.salaryEmpty, style: const TextStyle(color: AppColors.muted, fontSize: 13))
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: tileDecoration(radius: AppRadii.card),
            child: ChartSemantics(
              label: tr.salaryChart([for (final st in steps) '${st.year} — ${fmtCur(st.salary)}'].join(', ')),
              child: SizedBox(height: 166, width: double.infinity, child: CustomPaint(painter: SalaryLineChartPainter(steps: steps))),
            ),
          ),
        const SizedBox(height: 8),
        for (final i in order) _salaryRow(i),
      ];
  }
}
