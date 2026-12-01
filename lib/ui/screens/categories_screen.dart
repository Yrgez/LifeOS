import 'package:material_ui/material_ui.dart';

import '../../core/finance_categories.dart';
import '../category_style.dart';
import '../theme.dart';
import '../../models/finance_rules.dart';
import '../../state/app_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_dialog.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';

Map<String, String> get _iconNames => {
  'tag': tr.iconTag,
  'school': tr.iconStudy,
  'child': tr.iconKids,
  'pets': tr.iconPets,
  'gift': tr.iconGifts,
  'travel': tr.iconTravel,
  'cafe': tr.iconCafe,
  'sport': tr.iconSport,
  'book': tr.iconBooks,
  'phone': tr.iconPhone,
  'beauty': tr.iconBeauty,
  'work': tr.iconWork,
};

/// Свои категории операций и правила разбора выписки.
class CategoriesScreen extends StatelessWidget {
  final AppController controller;
  const CategoriesScreen({super.key, required this.controller});

  AppController get c => controller;

  static Map<String, String> _categoryOptions() => {for (final x in pickableFinCategories()) x.id: '${x.isIncome ? tr.income : tr.expense} • ${x.name}'};

  Future<void> _editCategory(BuildContext context, [CustomCategory? cat]) async {
    final r = await showFormDialog(
      context,
      title: cat == null ? tr.categoryNew : tr.category,
      actionLabel: tr.save,
      accent: AppColors.accent,
      fields: [
        FieldSpec('n', tr.name, initial: cat?.name ?? ''),
        if (cat == null) FieldSpec('t', tr.type, initial: 'exp', options: {'exp': tr.expense, 'inc': tr.income}),
        FieldSpec('i', tr.icon, initial: cat?.icon ?? 'tag', options: _iconNames),
      ],
      validate: (v) => v['n']!.trim().isNotEmpty && v['n']!.trim().length <= CustomCategory.maxName,
    );
    if (r == null || !context.mounted) return;
    final ok = cat == null ? c.addCategory(r['n']!, isIncome: r['t'] == 'inc', icon: r['i']!) != null : c.updateCategory(cat.id, name: r['n']!, icon: r['i']);
    if (!ok) showToast(context, tr.categoryExists);
  }

  Future<void> _addRule(BuildContext context) async {
    final r = await showFormDialog(
      context,
      title: tr.ruleTitle,
      actionLabel: tr.save,
      accent: AppColors.accent,
      fields: [
        FieldSpec('p', tr.ruleIfContains, help: tr.ruleExample),
        FieldSpec('c', tr.category, initial: 'food', options: _categoryOptions()),
      ],
      validate: (v) => v['p']!.trim().length >= 2,
    );
    if (r == null || !context.mounted) return;
    if (c.addImportRule(r['p']!, r['c']!) == null) showToast(context, tr.ruleNotSaved);
  }

  Future<void> _apply(BuildContext context, int n) async {
    final ok = await confirmDialog(context,
        title: tr.rulesApplyQ,
        message: tr.rulesApplyMsg(n),
        confirmLabel: tr.apply);
    if (!ok || !context.mounted) return;
    showToast(context, tr.rulesApplied(c.applyRulesToImported()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr.categoriesAndRules), backgroundColor: AppColors.panel, elevation: 0),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final cats = c.customCategories;
          final rules = c.importRules;
          final pending = c.rulesWouldRecategorize().length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Row(
                children: [
                  Expanded(child: Text(tr.ownCategoriesCaption, style: AppText.caption)),
                  TextButton.icon(
                      key: const ValueKey('add_category'),
                      onPressed: () => _editCategory(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(tr.add)),
                ],
              ),
              if (cats.isEmpty)
                Text(tr.ownCategoriesEmpty,
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              for (final x in cats) _categoryTile(context, x),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: Text(tr.rulesCaption, style: AppText.caption)),
                  TextButton.icon(
                      key: const ValueKey('add_rule'),
                      onPressed: () => _addRule(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(tr.add)),
                ],
              ),
              Text(
                tr.rulesHelp,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 8),
              for (final r in rules)
                Container(
                  key: ValueKey('rule_${r.id}'),
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
                  decoration: tileDecoration(radius: AppRadii.card),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('${quoted(r.pattern)} → ${finCategory(r.categoryId)?.name ?? tr.categoryDeleted}',
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                      ),
                      IconButton(
                        tooltip: tr.ruleDelete,
                        icon: const Icon(Icons.close, size: 18, color: AppColors.muted),
                        onPressed: () => c.removeImportRule(r.id),
                      ),
                    ],
                  ),
                ),
              if (pending > 0) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const ValueKey('apply_rules'),
                  onPressed: () => _apply(context, pending),
                  child: Text(tr.rulesApplyToLoaded(pending)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _categoryTile(BuildContext context, CustomCategory x) {
    final n = c.transactionsInCategory(x.id);
    final archived = x.archivedAt != null;
    return Padding(
      key: ValueKey('category_${x.id}'),
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.field), side: const BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(categoryIcons[x.icon] ?? Icons.sell_outlined, color: archived ? AppColors.muted : AppColors.text),
          title: Text(x.name, style: TextStyle(color: archived ? AppColors.muted : AppColors.text)),
          subtitle: Text(tr.categoryLine(x.isIncome ? tr.incomeShort : tr.expenseShort, n, archived ? tr.archivedSuffix : ''),
              style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          onTap: () => _editCategory(context, x),
          trailing: TextButton(
            onPressed: () => c.archiveCategory(x.id, archived: !archived),
            child: Text(archived ? tr.restore : tr.archive),
          ),
        ),
      ),
    );
  }
}

