import 'package:material_ui/material_ui.dart';

import '../core/finance_categories.dart';
import 'theme.dart';

/// Значки категорий денег по ключу из данных: встроенные категории и свои (`customCategoryIconKeys`).
const Map<String, IconData> categoryIcons = {
  // встроенные
  'housing': Icons.home,
  'food': Icons.restaurant,
  'transport': Icons.directions_car,
  'health': Icons.favorite,
  'fun': Icons.sports_esports,
  'shopping': Icons.shopping_bag,
  'subs': Icons.autorenew,
  'other': Icons.more_horiz,
  'salary': Icons.work,
  'side': Icons.handyman,
  'invest': Icons.trending_up,
  'transfer': Icons.swap_horiz,
  // свои
  'tag': Icons.sell_outlined,
  'school': Icons.school_outlined,
  'child': Icons.child_care,
  'pets': Icons.pets,
  'gift': Icons.card_giftcard,
  'travel': Icons.flight_takeoff,
  'cafe': Icons.local_cafe_outlined,
  'sport': Icons.fitness_center,
  'book': Icons.menu_book_outlined,
  'phone': Icons.smartphone,
  'beauty': Icons.spa_outlined,
  'work': Icons.work_outline,
};

/// Значок категории; неизвестная (удалённая) — знак вопроса.
IconData categoryIcon(FinCategory? c) => c == null ? Icons.help_outline : categoryIcons[c.iconKey] ?? Icons.sell_outlined;

/// Деньги — измерение «Материальное»: у всех категорий его охра, различаются они значком и названием
/// (двенадцать разных цветов по всему кругу спорили бы с цветами измерений). null — категории нет.
Color? categoryColor(FinCategory? c) => c == null ? null : AppColors.material;
