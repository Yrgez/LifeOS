import 'package:material_ui/material_ui.dart';

import '../../models/life_event.dart';
import '../../l10n/l10n.dart';
import '../theme.dart';
import 'event_dialog.dart' show dimensionColor;

/// Блок с заголовком: у каждого текста — своя остановка программы чтения экрана. Иначе простой текст блока достаётся
/// самому блоку и звучит раньше заголовка: «На сегодня задач нет», потом «СЕГОДНЯ».
class HeadedBlock extends StatelessWidget {
  final Widget child;
  const HeadedBlock({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Semantics(explicitChildNodes: true, child: child);
}

/// Заголовок раздела («РАСХОДЫ ПО КАТЕГОРИЯМ»). По заголовкам программа чтения экрана переходит сразу к нужной части, а не через
/// каждую строку. Android узнаёт заголовок только по `headingLevel`: `header: true` он не замечает.
class Heading extends StatelessWidget {
  final String text;
  final TextStyle style;
  final int level; // 1 — экран, 2 — раздел, 3 — карточка в списке
  final TextAlign? textAlign;
  const Heading(this.text, {super.key, this.style = AppText.caption, this.level = 2, this.textAlign});

  @override
  Widget build(BuildContext context) => Semantics(container: true, headingLevel: level, child: Text(text, style: style, textAlign: textAlign));
}

/// Название экрана в шапке: длинное или крупным шрифтом — в две строки, а не с многоточием.
class ScreenTitle extends StatelessWidget {
  final String text;
  const ScreenTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Semantics(headingLevel: 1, child: Text(text, softWrap: true, maxLines: 2, overflow: TextOverflow.ellipsis));
}

/// Название вкладки. Одно слово во всю ширину: крупным шрифтом уменьшается, а не рвётся.
class TabTitle extends StatelessWidget {
  final String text;
  const TabTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Heading(text, level: 1, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600, letterSpacing: -0.8)),
      );
}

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
            Heading(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
