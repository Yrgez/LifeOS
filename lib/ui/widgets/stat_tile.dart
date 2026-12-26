import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Плитка показателя: «ЗАГОЛОВОК», число, подпись. Итоги месяца в деньгах, сводка журнала тренировок.
class StatTile extends StatelessWidget {
  final String title;
  final String value;
  final String sub;
  final Color valueColor;
  final Color subColor;

  const StatTile(this.title, this.value, {super.key, this.sub = '', this.valueColor = AppColors.text, this.subColor = AppColors.muted});

  @override
  Widget build(BuildContext context) => MergeSemantics( // плитка читается целиком: иначе в ряду сначала все названия, потом все числа
        child: Container(
        padding: const EdgeInsets.all(12),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // заголовок в одну строку: иначе числа соседних плиток встают на разной высоте
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(title, maxLines: 1, style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.bold))),
            const SizedBox(height: 4),
            FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor))),
            // высоту плиток в ряду выравнивает AdaptivePair (IntrinsicHeight + stretch) — заглушка для пустой подписи не нужна
            if (sub.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(sub, style: TextStyle(color: subColor, fontSize: 11)),
            ],
          ],
        ),
        ),
      );
}
