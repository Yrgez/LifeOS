import 'package:material_ui/material_ui.dart';

import '../../core/finance_categories.dart';
import '../category_style.dart';
import '../theme.dart';
import '../../models/finance_rules.dart';
import '../../state/app_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_dialog.dart';
import '../widgets/section_header.dart';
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

/// Правило разбора выписки: описание содержит [pattern] → категория. true — записано.
Future<bool> showImportRuleDialog(BuildContext context, AppController c, {String? pattern}) async =>
    await showFormDialog(
      context,
      title: pattern == null ? tr.ruleTitle : tr.ruleFor(pattern),
      actionLabel: pattern == null ? tr.save : tr.remember,
      fields: [
        FieldSpec('p', tr.ruleText, help: tr.ruleTextHelp, initial: pattern ?? '', check: checkText(ImportRule.maxPattern, min: 2)),
        FieldSpec('c', tr.category, initial: 'food', options: {for (final x in pickableFinCategories()) x.id: finCategoryLabel(x)}),
      ],
      onSubmit: (v) => c.addImportRule(v['p']!, v['c']!) == null ? tr.ruleNotSaved : null,
    ) !=
    null;

/// Свои категории операций и правила разбора выписки.
class CategoriesScreen extends StatelessWidget {
  final AppController controller;
  const CategoriesScreen({super.key, required this.controller});

  AppController get c => controller;

  Future<void> _editCategory(BuildContext context, [CustomCategory? cat]) async {
    await showFormDialog(
      context,
      title: cat == null ? tr.categoryNew : tr.category,
      actionLabel: tr.save,
      fields: [
        FieldSpec('n', tr.name, initial: cat?.name ?? '', check: checkText(CustomCategory.maxName)),
        if (cat == null) FieldSpec('t', tr.type, initial: 'exp', options: {'exp': tr.expense, 'inc': tr.income}),
        FieldSpec('i', tr.icon, initial: cat?.icon ?? 'tag', options: _iconNames),
      ],
      onSubmit: (v) {
        final isIncome = cat?.isIncome ?? v['t'] == 'inc';
        if (c.isCategoryNameTaken(v['n']!, isIncome: isIncome, except: cat?.id)) return tr.categoryExists;
        final ok = cat == null ? c.addCategory(v['n']!, isIncome: isIncome, icon: v['i']!) != null : c.updateCategory(cat.id, name: v['n']!, icon: v['i']);
        return ok ? null : tr.notSavedCheckFields;
      },
    );
  }

  void _removeRule(BuildContext context, int index, ImportRule r) {
    final removed = c.removeImportRule(r.id);
    if (removed != null) showToast(context, tr.ruleDeleted, action: tr.undo, onAction: () => c.restoreImportRule(index, removed));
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
      appBar: AppBar(title: ScreenTitle(tr.categoriesAndRules), backgroundColor: AppColors.panel, elevation: 0),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final cats = c.customCategories;
          final rules = c.importRules;
          final pending = c.rulesWouldRecategorize().length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SectionHeader(tr.ownCategoriesTitle, addKey: const ValueKey('add_category'), addLabel: tr.category, onAdd: () => _editCategory(context)),
              if (cats.isEmpty)
                Text(tr.ownCategoriesEmpty,
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              for (final x in cats) _categoryTile(context, x),
              const SizedBox(height: 20),
              SectionHeader(tr.rulesTitle, addKey: const ValueKey('add_rule'), addLabel: tr.rule, onAdd: () => showImportRuleDialog(context, c)),
              Text(
                tr.rulesHelp,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 8),
              for (final (i, r) in rules.indexed)
                Container(
                  key: ValueKey('rule_${r.id}'),
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
                  decoration: tileDecoration(radius: AppRadii.card),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('${quoted(r.pattern)} → ${finCategory(r.categoryId)?.name ?? tr.categoryDeleted}',
                            maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                      ),
                      IconButton(
                        tooltip: named(tr.ruleDelete, quoted(r.pattern)),
                        icon: const Icon(Icons.close, size: 18, color: AppColors.muted),
                        onPressed: () => _removeRule(context, i, r),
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
            child: Text(archived ? tr.restore : tr.archive, semanticsLabel: named(archived ? tr.restore : tr.archive, x.name)),
          ),
        ),
      ),
    );
  }
}

