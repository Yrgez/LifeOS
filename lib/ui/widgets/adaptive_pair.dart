import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// С какого системного масштаба шрифта плитки и кнопки «в ряд» встают друг под другом.
const double kStackTextScale = 1.3;

/// Уже этого экрана (Android: крупный «Размер экрана») тесно и при обычном шрифте.
const double kNarrowWidth = 340;

/// Тесно ли тексту: крупный системный шрифт или узкий экран — в узкой колонке слова рвались бы посередине («Груд-ные мыш-цы»).
bool tightLayout(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) / 10 >= kStackTextScale || MediaQuery.sizeOf(context).width < kNarrowWidth;

/// Плитки или кнопки в ряд равной высоты; когда тесно ([tightLayout]) — друг под другом
/// на всю ширину, чтобы текст не дробился в узкой колонке.
class AdaptivePair extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  const AdaptivePair({super.key, required this.children, this.spacing = 12});

  @override
  Widget build(BuildContext context) {
    if (tightLayout(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, w) in children.indexed) ...[
            if (i > 0) SizedBox(height: spacing),
            // IntrinsicHeight — для плиток со Spacer внутри: без него в столбце высота не ограничена
            IntrinsicHeight(child: w),
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, w) in children.indexed) ...[
            if (i > 0) SizedBox(width: spacing),
            Expanded(child: w),
          ],
        ],
      ),
    );
  }
}

/// Строка «описание слева — значение справа» (как плитка ресурсов). При крупном шрифте значение уходит под описание:
/// иначе крупные цифры выдавливают текст за край.
class LeadTrailing extends StatelessWidget {
  final Widget lead;
  final Widget trailing;
  final double gap;
  const LeadTrailing({super.key, required this.lead, required this.trailing, this.gap = 8});

  @override
  Widget build(BuildContext context) {
    if (tightLayout(context)) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [lead, SizedBox(height: gap), trailing]);
    }
    return Row(children: [Expanded(child: lead), SizedBox(width: gap), trailing]);
  }
}

/// Подпись чипа, которая бывает длинной (название от человека, показатель крупным шрифтом): переносится. Без предела ширины
/// чип считает высоту по одной строке и обрезает остальное молча: «доход 500 000 ₽ /». [reserve] — место под значок справа.
Widget chipTitle(BuildContext context, String title, {double reserve = 0}) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: min(MediaQuery.sizeOf(context).width, 600) - 112 - reserve), // поля листа, отступы чипа, галочка
      child: Text(title, softWrap: true, maxLines: 6, overflow: TextOverflow.ellipsis),
    );

/// Чип выбора с длинной подписью. Галочка — своим значком: штатная растёт с высотой чипа и отнимала бы ширину у текста.
class TitleChip extends StatelessWidget {
  final String title;
  final bool selected;
  final ValueChanged<bool> onSelected;
  const TitleChip(this.title, {super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) => FilterChip(
        label: chipTitle(context, title),
        selected: selected,
        onSelected: onSelected,
        showCheckmark: false,
        avatar: selected ? const Icon(Icons.check, size: 16, color: AppColors.text) : null,
        avatarBoxConstraints: const BoxConstraints.tightFor(width: 24, height: 16),
      );
}

/// Поле с подписью. Внутри поля подпись — одна строка, и крупным шрифтом обрезалась бы многоточием: тогда она стоит над полем и переносится.
/// [field] получает подпись для `labelText`; null — она уже сверху.
class LabeledField extends StatelessWidget {
  final String label;
  final Widget Function(String? labelText) field;
  const LabeledField(this.label, this.field, {super.key});

  @override
  Widget build(BuildContext context) => !tightLayout(context)
      ? field(label)
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: fieldCaption(label)),
            Semantics(label: label, child: field(null)),
          ],
        );
}

/// Подпись над полем — см. [LabeledField].
Widget fieldCaption(String label) =>
    Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13)));

/// Строка с переключателем. При крупном шрифте переключатель — под текстом, а не справа:
/// иначе длинные слова названия («Эксперименты») рвутся посередине. Для программы чтения экрана — одна строка.
Widget adaptiveSwitchTile(
  BuildContext context, {
  Key? key,
  required Widget title,
  Widget? subtitle,
  Widget? secondary,
  required bool value,
  required ValueChanged<bool>? onChanged,
  Color? activeThumbColor,
}) {
  if (!tightLayout(context)) {
    return SwitchListTile(key: key, secondary: secondary, title: title, subtitle: subtitle, value: value, activeThumbColor: activeThumbColor, onChanged: onChanged);
  }
  return MergeSemantics(
    child: ListTile(
      key: key,
      title: title,
      onTap: onChanged == null ? null : () => onChanged(!value),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subtitle != null) subtitle,
          Switch(value: value, activeThumbColor: activeThumbColor, onChanged: onChanged),
        ],
      ),
    ),
  );
}
