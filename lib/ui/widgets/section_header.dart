import 'package:material_ui/material_ui.dart';

import '../../models/life_event.dart';
import '../../l10n/l10n.dart';
import 'event_dialog.dart' show dimensionColor;

/// Заголовок списка на вкладке: название и, если список пополняют, кнопка «+» со словом.
class SectionHeader extends StatelessWidget {
  final String title;
  final Key? addKey;
  final String? addLabel;
  final VoidCallback? onAdd;
  const SectionHeader(this.title, {super.key, this.addKey, this.addLabel, this.onAdd});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity, // кнопка — у правого края и в колонке, прижатой влево
        child: Wrap(
          alignment: WrapAlignment.spaceBetween, // при крупном шрифте кнопка уходит под заголовок
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            if (onAdd != null) TextButton.icon(key: addKey, onPressed: onAdd, icon: const Icon(Icons.add, size: 18), label: Text(addLabel ?? tr.add)),
          ],
        ),
      );
}

/// Фильтр списка одной строкой чипов; не поместилось (много вариантов, крупный шрифт) — прокручивается вбок.
class FilterRow<T> extends StatelessWidget {
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  final Color? Function(T)? colorOf; // заливка выбранного; null — нейтральная
  final String? keyPrefix;
  const FilterRow({super.key, required this.options, required this.value, required this.onChanged, this.colorOf, this.keyPrefix});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 6,
          children: [
            for (final e in options.entries)
              ChoiceChip(
                key: keyPrefix == null ? null : ValueKey('${keyPrefix}_${e.key}'),
                showCheckmark: false, // выбранное видно по заливке; галочка раздвигала бы строку
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                label: Text(e.value),
                selected: value == e.key,
                selectedColor: colorOf?.call(e.key),
                onSelected: (_) => onChanged(e.key),
              ),
          ],
        ),
      );
}

/// Фильтр по измерению; null — все.
class DimensionFilter extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  const DimensionFilter({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => FilterRow<String?>(
        options: {null: tr.all, ...LifeDimension.labels},
        value: value,
        onChanged: onChanged,
        colorOf: (d) => d == null ? null : dimensionColor(d).withValues(alpha: 0.3),
      );
}
