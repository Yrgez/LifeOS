import 'package:material_ui/material_ui.dart';

import '../../core/currency.dart';
import '../../core/finance_categories.dart';
import '../../core/finance_stats.dart';
import '../category_style.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../core/workout_stats.dart';
import '../../models/models.dart';
import '../../state/app_controller.dart';
import '../painters/chart_painters.dart';
import '../widgets/chart_semantics.dart';
import '../widgets/form_dialog.dart';
import 'categories_screen.dart';
import 'statement_import_screen.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/stat_tile.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';
import '../widgets/section_header.dart';

/// Категории для выбора: встроенные и свои; архивная остаётся, только если её уже выбрала правимая запись.
Map<String, String> _allCategoryOptions({String? keep}) => {for (final k in pickableFinCategories(keep: keep)) k.id: finCategoryLabel(k)};

/// «+1 000 ₽», «−500 ₽», «0 ₽» — ноль без знака.
String _signed(int v) => '${v > 0 ? '+' : v < 0 ? '−' : ''}${fmtCur(v.abs())}';

Map<String, String> get _capitalOptions => {'1': tr.yes, '0': tr.noJustTracking};

/// Диалог добавления (или правки, если задан [existing]) операции. Тип определяется категорией.
Future<void> showTransactionDialog(BuildContext context, AppController c, {MoneyTx? existing}) async {
  final r = await showFormDialog(
    context,
    title: existing == null ? tr.txNew : tr.txEdit,
    actionLabel: tr.save,
    footer: existing == null || existing.history.isEmpty
        ? null
        : tr.editsList(existing.history.reversed.map((h) => '${fmtDate(h.at)} — ${h.text}').join('\n')),
    fields: [
      FieldSpec('c', tr.category, initial: existing?.categoryId ?? 'food', options: _allCategoryOptions(keep: existing?.categoryId)),
      FieldSpec('a', tr.amountCur(cur), numeric: true, initial: existing == null ? '' : '${existing.amount}', check: checkAmount()),
      FieldSpec('d', tr.date, initial: fmtDate(existing?.at ?? c.now), dates: pastDays(c.now, keep: existing?.at)),
      FieldSpec('n', tr.note, help: tr.optional, initial: existing?.note ?? ''),
      // капитал по счетам или не указан: операции его не меняют, и спрашивать не о чем
      if (c.netWorthManual)
        FieldSpec('w', tr.countInNetWorth, initial: (existing?.affectsNetWorth ?? true) ? '1' : '0', options: _capitalOptions),
    ],
    onSubmit: (v) {
      final date = parseDate(v['d']!)!;
      final now = c.now;
      final DateTime at;
      if (existing != null && date == dateOnly(existing.at)) {
        at = existing.at; // дата не менялась — время суток сохраняем
      } else if (date == dateOnly(now)) {
        at = now;
      } else {
        at = DateTime(date.year, date.month, date.day, 12);
      }
      final amount = parseAmount(v['a']!)!;
      final ok = existing == null
          ? c.addTransaction(categoryId: v['c']!, amount: amount, at: at, note: v['n']!, affectsNetWorth: v['w'] != '0')
          : c.updateTransaction(existing.id, categoryId: v['c']!, amount: amount, at: at, note: v['n']!, affectsNetWorth: v['w'] == null ? existing.affectsNetWorth : v['w'] == '1');
      return ok ? null : (existing == null && c.transactionsFull ? tr.txJournalFull : tr.notSavedCheckFields);
    },
  );
  if (r != null && context.mounted) showToast(context, existing == null ? tr.txAdded : tr.txChanged);
}

/// Лимит расходов на месяц по категории. Пустое значение или 0 снимает лимит.
Future<void> showBudgetDialog(BuildContext context, AppController c, {String? categoryId}) async {
  final expenseOptions = {for (final k in pickableFinCategories(income: false, keep: categoryId)) k.id: k.name};
  final cat = categoryId != null && expenseOptions.containsKey(categoryId) ? categoryId : expenseOptions.keys.first;
  final current = c.budgets[cat];
  await showFormDialog(
    context,
    title: tr.monthlyLimit,
    actionLabel: tr.save,
    fields: [
      FieldSpec('c', tr.expenseCategoryPl, initial: cat, options: expenseOptions),
      // 0 снимает лимит; 0,4 округлилось бы до нуля — это не просьба его снять
      FieldSpec('l', tr.limitPerMonth(cur), help: tr.emptyNoLimit, numeric: true, initial: current == null ? '' : '$current', check: (v) => parseNum(v) == 0 ? null : checkAmount(optional: true)(v)),
    ],
    onSubmit: (v) => c.setBudget(v['c']!, parseAmount(v['l']!) ?? 0) ? null : tr.notSavedCheckFields,
  );
}

/// Диалог правила повторяющейся операции: создание или правка ([existing]).
Future<void> showRecurringDialog(BuildContext context, AppController c, {RecurringTx? existing}) async {
  await showFormDialog(
    context,
    title: existing == null ? tr.recurringTx : tr.ruleEdit,
    actionLabel: existing == null ? tr.create : tr.save,
    fields: [
      FieldSpec('c', tr.category, initial: existing?.categoryId ?? 'housing', options: _allCategoryOptions(keep: existing?.categoryId)),
      FieldSpec('a', tr.amountCur(cur), numeric: true, initial: existing == null ? '' : '${existing.amount}', check: checkAmount()),
      FieldSpec('d', tr.dayOfMonth, numeric: true, initial: '${existing?.dayOfMonth ?? c.now.day}', check: checkInt(1, 31)),
      FieldSpec('n', tr.note, help: tr.optional, initial: existing?.note ?? ''),
      if (c.netWorthManual)
        FieldSpec('w', tr.countInNetWorth, initial: (existing?.affectsNetWorth ?? true) ? '1' : '0', options: _capitalOptions),
    ],
    onSubmit: (v) {
      final amount = parseAmount(v['a']!)!, day = parseInt(v['d']!)!;
      final ok = existing == null
          ? c.addRecurring(categoryId: v['c']!, amount: amount, dayOfMonth: day, note: v['n']!, affectsNetWorth: v['w'] != '0')
          : c.updateRecurring(existing.id, categoryId: v['c']!, amount: amount, dayOfMonth: day, note: v['n']!, affectsNetWorth: v['w'] == null ? existing.affectsNetWorth : v['w'] == '1');
      return ok ? null : tr.notSavedCheckFields;
    },
  );
}

/// Правила повторяющихся операций: добавить, изменить нажатием, удалить с «Отменить».
class RecurringScreen extends StatelessWidget {
  final AppController controller;
  const RecurringScreen({super.key, required this.controller});

  AppController get c => controller;

  void _remove(BuildContext context, int index, RecurringTx r) {
    final removed = c.removeRecurring(r.id);
    if (removed != null) showToast(context, tr.recurringDeleted, action: tr.undo, onAction: () => c.restoreRecurring(index, removed));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(tr.recurringTitle), backgroundColor: AppColors.panel, elevation: 0),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add_recurring'),
        onPressed: () => showRecurringDialog(context, c),
        icon: const Icon(Icons.add),
        label: Text(tr.rule, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final rules = c.recurring;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Text(rules.isEmpty ? tr.recurringEmpty : tr.recurringHelp, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              const SizedBox(height: 8),
              for (final (i, r) in rules.indexed)
                ListTile(
                  key: ValueKey('recurring_${r.id}'),
                  contentPadding: EdgeInsets.zero,
                  onTap: () => showRecurringDialog(context, c, existing: r),
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: (categoryColor(finCategory(r.categoryId)) ?? Colors.white24).withValues(alpha: 0.18),
                    child: Icon(categoryIcon(finCategory(r.categoryId)), size: 16, color: categoryColor(finCategory(r.categoryId)) ?? AppColors.muted),
                  ),
                  title: Text('${finCategory(r.categoryId)?.name ?? r.categoryId}${r.note.isEmpty ? '' : ' • ${r.note}'}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    tr.recurringLine(r.dayOfMonth, finCategory(r.categoryId)?.isIncome == true ? '+' : '−', fmtCur(r.amount), r.affectsNetWorth || !c.netWorthManual || finCategory(r.categoryId)?.isTransfer == true ? '' : tr.outOfNetWorthSuffix),
                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.muted, size: 18),
                    tooltip: named(tr.recurringDelete, finCategory(r.categoryId)?.name ?? r.categoryId),
                    onPressed: () => _remove(context, i, r),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Учёт операций: месяц, итоги, динамика, расходы по категориям, список операций.
class FinanceScreen extends StatefulWidget {
  final AppController controller;
  const FinanceScreen({super.key, required this.controller});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  AppController get c => widget.controller;
  late DateTime _month = addMonths(c.now, 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(tr.txAccounting),
        backgroundColor: AppColors.panel,
        elevation: 0,
        actions: [
          // словами: по одному значку не угадать ни категории, ни импорт
          PopupMenuButton<Widget>(
            key: const ValueKey('finance_menu'),
            icon: const Icon(Icons.more_vert),
            onSelected: (screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
            itemBuilder: (_) => [
              PopupMenuItem(value: RecurringScreen(controller: c), child: Text(tr.recurringTitle)),
              PopupMenuItem(value: CategoriesScreen(controller: c), child: Text(tr.categoriesAndRules)),
              PopupMenuItem(value: StatementImportScreen(controller: c), child: Text(tr.statementImportCsv)),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(tr.kindTransactionLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => showTransactionDialog(context, c),
      ),
      body: ListenableBuilder(listenable: c, builder: (context, _) => _content()),
    );
  }

  bool get _isCurrentMonth => _month.year == c.now.year && _month.month == c.now.month;

  Widget _content() {
    final all = c.transactions;
    final totals = monthTotals(all, _month.year, _month.month);
    final monthTxs = txsOfMonth(all, _month.year, _month.month);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        _monthSelector(),
        const SizedBox(height: 8),
        // два столбца, баланс — строкой ниже: в три узких столбца суммы сжимались каждая по-своему
        if (monthTxs.isEmpty)
          StatTile(tr.balanceCaps, '—', sub: tr.noTransactions) // «+0 ₽» был бы итогом, которого нет
        else ...[
          AdaptivePair(
            spacing: 8,
            children: [
              StatTile(tr.incomeCaps, _signed(totals.income), valueColor: AppColors.green),
              StatTile(tr.expenseCaps, _signed(-totals.expense), valueColor: AppColors.red),
            ],
          ),
          const SizedBox(height: 8),
          StatTile(
            tr.balanceCaps,
            _signed(totals.saldo),
            valueColor: totals.saldo >= 0 ? AppColors.material : AppColors.red,
            // норма сбережений — у законченного месяца: зарплата первого числа и одна покупка дали бы «99 %»
            sub: _isCurrentMonth ? tr.monthOngoing : (totals.savingsRate == null ? tr.noIncome : tr.savingsPercent(totals.savingsRate!.round())),
          ),
        ],
        const SizedBox(height: 12),
        _trendCard(),
        const SizedBox(height: 12),
        _categoriesCard(totals),
        const SizedBox(height: 16),
        Heading(tr.transactionsCaps),
        const SizedBox(height: 8),
        ..._list(monthTxs),
      ],
    );
  }

  Widget _monthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(tooltip: tr.prevMonth, icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _month = addMonths(_month, -1))),
        SizedBox(width: 170, child: Text(monthYear(_month), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
        IconButton(
          tooltip: tr.nextMonth,
          icon: const Icon(Icons.chevron_right),
          onPressed: _isCurrentMonth ? null : () => setState(() => _month = addMonths(_month, 1)),
        ),
      ],
    );
  }

  Widget _trendCard() {
    final months = c.monthsTrend(_month);
    final empty = months.every((m) => m.isEmpty);
    final labels = List.generate(6, (i) => monthShortName(addMonths(_month, i - 5).month));
    return HeadedBlock(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wrap: при крупном шрифте легенда уходит под заголовок
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Heading(tr.sixMonthTrend),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const CircleAvatar(radius: 4, backgroundColor: AppColors.green),
                  const SizedBox(width: 4),
                  Text(tr.incomeShort, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  const SizedBox(width: 8),
                  const CircleAvatar(radius: 4, backgroundColor: AppColors.red),
                  const SizedBox(width: 4),
                  Text(tr.expenseShort, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                ]),
              ],
            ),
            const SizedBox(height: 10),
            if (empty) Text(tr.noTransactions, style: const TextStyle(color: AppColors.muted, fontSize: 13)) else ChartSemantics(
              label: tr.sixMonthChart([for (var i = 0; i < months.length; i++) tr.monthIncomeExpense(labels[i], fmtCur(months[i].income), fmtCur(months[i].expense))].join('; ')),
              child: SizedBox(
                height: 90 + DualBarsPainter.labelsHeight,
                width: double.infinity,
                child: CustomPaint(
                  painter: DualBarsPainter(
                    a: months.map((m) => m.income.toDouble()).toList(),
                    b: months.map((m) => m.expense.toDouble()).toList(),
                    labels: labels,
                    colorA: AppColors.green,
                    colorB: AppColors.red,
                  ),
                ),
              ),
            ),
            if (!empty && _isCurrentMonth) Text(tr.lastMonthOngoing(labels.last), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _categoriesCard(MonthTotals totals) {
    final statuses = budgetStatuses(c.transactions, c.budgets, _month.year, _month.month);
    final exceeded = statuses.where((s) => s.exceeded).length;
    return HeadedBlock(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // на узком экране заголовок переносится, а не выталкивает соседей за край
                Flexible(child: Heading(tr.spendingByCategory)),
                TextButton.icon(
                  onPressed: () => showBudgetDialog(context, c),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 24)),
                  icon: const Icon(Icons.speed, size: 14),
                  label: Text(tr.limits, style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
            if (exceeded > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 4),
                child: Text(tr.limitsExceeded(exceeded), style: const TextStyle(color: AppColors.text, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 8),
            if (statuses.isEmpty)
              Text(tr.noSpendingThisMonth, style: const TextStyle(color: AppColors.muted, fontSize: 13))
            else
              for (final st in statuses) _categoryRow(st, totals.expense),
          ],
        ),
      ),
    );
  }

  /// Полоса — только у категории с лимитом: доля лимита. Без лимита мерить нечем, и рядом стояли бы два разных масштаба.
  Widget _categoryRow(BudgetStatus st, int total) {
    final cat = finCategory(st.categoryId);
    final color = st.exceeded ? AppColors.text : AppColors.materialChart; // превышение — белым и знаком ⚠, не цветом
    final pct = total <= 0 ? 0 : (st.spent / total * 100).round();
    final name = Text(cat?.name ?? st.categoryId, style: const TextStyle(fontSize: 13));
    final label = st.hasLimit
        ? '${fmtMoney(st.spent)} / ${fmtCur(st.limit)}'
        : '${fmtCur(st.spent)} · $pct%';
    final amount = Text(
      st.exceeded ? '$label ⚠' : label,
      textAlign: TextAlign.right,
      style: TextStyle(color: st.exceeded ? AppColors.text : AppColors.muted, fontSize: 11, fontWeight: st.exceeded ? FontWeight.bold : FontWeight.normal),
    );
    // доля видна и из «потрачено / лимит» рядом: программа чтения экрана прочла бы голое число
    final bar = ExcludeSemantics(
      child: LinearProgressIndicator(
        value: st.ratio.clamp(0.0, 1.0),
        minHeight: 6,
        borderRadius: BorderRadius.circular(AppRadii.bar),
        backgroundColor: AppColors.track,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
    return InkWell(
      onTap: () => showBudgetDialog(context, c, categoryId: st.categoryId),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48), // область нажатия
        child: Row(
          children: [
            Icon(categoryIcon(cat), size: 16, color: categoryColor(cat) ?? AppColors.muted),
            const SizedBox(width: 8),
            if (tightLayout(context))
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [name, if (st.hasLimit) Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: bar), amount],
                ),
              )
            else ...[
              if (!st.hasLimit) Expanded(child: name) else ...[SizedBox(width: 92, child: name), Expanded(child: bar)],
              const SizedBox(width: 8),
              SizedBox(width: 104, child: amount),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _list(List<MoneyTx> txs) {
    if (txs.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(child: Text(tr.noTxThisMonth, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
        ),
      ];
    }
    final out = <Widget>[];
    int? currentDay;
    for (final t in txs) {
      final di = dayIndex(t.at);
      if (di != currentDay) {
        currentDay = di;
        final counted = txs.where((x) => dayIndex(x.at) == di && !x.isTransfer);
        final dayTotal = counted.fold(0, (a, x) => a + x.signed);
        out.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(shortDate(t.at), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
              const SizedBox(width: 8),
              if (counted.isNotEmpty) Text(_signed(dayTotal), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            ],
          ),
        ));
      }
      out.add(_txTile(t));
    }
    return out;
  }

  /// Событие жизни со ссылкой на операцию.
  void _markAsEvent(MoneyTx t) => showToast(context, c.eventFromTransaction(t.id) == null ? tr.eventNotRecorded : tr.txMarkedAsEvent);

  void _delete(MoneyTx t) {
    final removed = c.deleteTransaction(t.id);
    if (removed != null) showToast(context, tr.txDeleted, action: tr.undo, onAction: () => c.restoreTransaction(removed));
  }

  Widget _txTile(MoneyTx t) {
    final cat = finCategory(t.categoryId);
    final outOfNetWorth = !t.affectsNetWorth && c.netWorthManual && !t.isTransfer;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.small),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showTransactionDialog(context, c, existing: t),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
        children: [
          CircleAvatar(radius: 15, backgroundColor: (categoryColor(cat) ?? Colors.white24).withValues(alpha: 0.18), child: Icon(categoryIcon(cat), size: 15, color: categoryColor(cat) ?? AppColors.muted)),
          const SizedBox(width: 10),
          Expanded(
            child: LeadTrailing(
              gap: 2,
              lead: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cat?.name ?? t.categoryId, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  if (t.note.isNotEmpty || outOfNetWorth || t.recurringId != null || t.importId != null || t.history.isNotEmpty)
                    Text(
                      [
                        if (t.recurringId != null) tr.recurringMark,
                        if (t.importId != null) tr.fromStatement,
                        if (t.history.isNotEmpty) tr.editedOn(fmtDate(t.history.last.at)),
                        if (t.note.isNotEmpty) t.note,
                        if (outOfNetWorth) tr.outOfNetWorth,
                      ].join(' • '),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                ],
              ),
              trailing: Text(
                '${t.isIncome ? '+' : '−'}${fmtCur(t.amount)}',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: t.isTransfer ? AppColors.muted : (t.isIncome ? AppColors.green : Colors.white)),
              ),
            ),
          ),
          PopupMenuButton<VoidCallback>(
            key: ValueKey('tx_menu_${t.id}'),
            tooltip: named(tr.actions, '${cat?.name ?? t.categoryId}, ${fmtCur(t.amount)}'),
            icon: const Icon(Icons.more_vert, color: AppColors.muted, size: 18),
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              PopupMenuItem(value: () => showTransactionDialog(context, c, existing: t), child: Text(tr.edit)),
              PopupMenuItem(value: () => _markAsEvent(t), child: Text(tr.txToEvent)),
              PopupMenuItem(value: () => _delete(t), child: Text(tr.delete)),
            ],
          ),
        ],
            ),
          ),
        ),
      ),
    );
  }
}
