import '../l10n/l10n.dart';

/// Категория операции. Набор фиксированный: тип операции (доход/расход) определяется категорией.
class FinCategory {
  final String id;
  final String name;
  final bool isIncome;

  /// Ключ значка; сам значок и цвет — в интерфейсе (`lib/ui/category_style.dart`).
  final String iconKey;
  const FinCategory(this.id, this.name, this.isIncome, this.iconKey);
}

/// Встроенные категории на текущем языке (список строится один раз на язык: finCategory зовут на каждой строке операции).
List<FinCategory> get kFinCategories => _builtin[currentLanguage] ??= _buildBuiltin();
final _builtin = <String, List<FinCategory>>{};

List<FinCategory> _buildBuiltin() => List.unmodifiable(<FinCategory>[
  // расходы
  FinCategory('housing', tr.catHousing, false, 'housing'),
  FinCategory('food', tr.catFood, false, 'food'),
  FinCategory('transport', tr.catTransport, false, 'transport'),
  FinCategory('health', tr.catHealth, false, 'health'),
  FinCategory('fun', tr.catFun, false, 'fun'),
  FinCategory('shopping', tr.catShopping, false, 'shopping'),
  FinCategory('subs', tr.catSubscriptions, false, 'subs'),
  FinCategory('other_exp', tr.catOther, false, 'other'),
  // доходы
  FinCategory('salary', tr.catSalary, true, 'salary'),
  FinCategory('side', tr.catSideIncome, true, 'side'),
  FinCategory('invest', tr.catInvest, true, 'invest'),
  FinCategory('other_inc', tr.catOther, true, 'other'),
]);

/// Значки, доступные своим категориям: ключ хранится в данных, сам значок — в интерфейсе (`category_style.dart`).
const customCategoryIconKeys = ['tag', 'school', 'child', 'pets', 'gift', 'travel', 'cafe', 'sport', 'book', 'phone', 'beauty', 'work'];

/// Свои категории человека — регистрируются контроллером после загрузки и изменений (как текущая валюта).
List<FinCategory> _custom = const [];
Set<String> _archived = const {};

void setCustomFinCategories(List<FinCategory> categories, {Set<String> archived = const {}}) {
  _custom = List.unmodifiable(categories);
  _archived = Set.unmodifiable(archived);
}

FinCategory customFinCategory(String id, String name, bool isIncome, String icon) =>
    FinCategory(id, name, isIncome, customCategoryIconKeys.contains(icon) ? icon : 'tag');

/// Все категории: встроенные и свои (включая архивные — по ним ищутся старые операции).
List<FinCategory> get allFinCategories => [...kFinCategories, ..._custom];

/// Категории для выбора: встроенные и свои без архивных. [keep] — оставить архивную, если её выбрала уже существующая запись.
List<FinCategory> pickableFinCategories({bool? income, String? keep}) => [
      for (final c in allFinCategories)
        if ((income == null || c.isIncome == income) && (!_archived.contains(c.id) || c.id == keep)) c,
    ];

FinCategory? finCategory(String id) {
  for (final c in kFinCategories) {
    if (c.id == id) return c;
  }
  for (final c in _custom) {
    if (c.id == id) return c;
  }
  return null;
}
