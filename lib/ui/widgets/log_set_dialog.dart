import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../models/models.dart' show WorkoutSet;
import '../../state/app_controller.dart';
import 'form_dialog.dart';
import 'toast.dart';
import '../../l10n/l10n.dart';

/// Диалог записи подхода. Если [muscleId] задан — мышца фиксирована, а вес и повторы
/// подставляются из последнего подхода (быстро записать «ещё один такой же»).
Future<void> showLogSetDialog(BuildContext context, AppController c, {String? muscleId}) async {
  final muscleOptions = {for (final e in c.muscles.entries) e.key: e.value.name};
  final last = muscleId == null ? null : c.lastSetFor(muscleId);

  final r = await showFormDialog(
    context,
    title: muscleId == null ? tr.logSet : tr.setFor(c.muscles[muscleId]?.name ?? ''),
    actionLabel: tr.save,
    fields: [
      if (muscleId == null) FieldSpec('m', tr.muscleGroup, initial: muscleOptions.keys.first, options: muscleOptions),
      FieldSpec('w', tr.weightKgParen, numeric: true, initial: last == null ? '' : fmtDec(last.weight)),
      FieldSpec('r', tr.reps, numeric: true, initial: last == null ? '' : '${last.reps}'),
      FieldSpec('d', tr.when, initial: '0', options: {
        '0': tr.tabToday,
        '1': tr.yesterday,
        '2': tr.days2Ago,
        '3': tr.days3Ago,
        '4': tr.days4Ago,
        '5': tr.days5Ago,
        '6': tr.days6Ago,
      }),
    ],
    validate: (v) {
      final w = parseNum(v['w']!) ?? 0, r = parseInt(v['r']!) ?? 0;
      return w > 0 && w <= WorkoutSet.maxWeight && r > 0 && r <= WorkoutSet.maxReps;
    },
    invalidHint: tr.notSavedCheckSet(fmtKg(WorkoutSet.maxWeight), WorkoutSet.maxReps),
  );
  if (r == null || !context.mounted) return;

  final res = c.logWorkout(
    muscleId ?? r['m']!,
    parseNum(r['w']!)!,
    parseInt(r['r']!)!,
    daysAgo: parseInt(r['d']!) ?? 0,
  );
  if (!res.ok) {
    if (c.setsFull) showToast(context, tr.setsFull);
    return;
  }

  final text = res.isRecord ? tr.newRecord(fmtOneRm(res.oneRm)) : tr.setLogged(fmtOneRm(res.oneRm));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
    ));
}
