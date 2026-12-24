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

  LogResult? res;
  await showFormDialog(
    context,
    title: muscleId == null ? tr.logSet : tr.setFor(c.muscles[muscleId]?.name ?? ''),
    actionLabel: tr.save,
    fields: [
      if (muscleId == null) FieldSpec('m', tr.muscleGroup, initial: muscleOptions.keys.first, options: muscleOptions),
      FieldSpec('w', tr.weightKg, numeric: true, initial: last == null ? '' : fmtDec(last.weight), check: checkDecimal(0.1, WorkoutSet.maxWeight)),
      FieldSpec('r', tr.reps, numeric: true, initial: last == null ? '' : '${last.reps}', check: checkInt(1, WorkoutSet.maxReps)),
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
    onSubmit: (v) {
      final done = res = c.logWorkout(muscleId ?? v['m']!, parseNum(v['w']!)!, parseInt(v['r']!)!, daysAgo: parseInt(v['d']!) ?? 0);
      return done.ok ? null : (c.setsFull ? tr.setsFull : tr.notSavedCheckFields);
    },
  );
  final set = res;
  if (set == null || !set.ok || !context.mounted) return;
  showToast(context, set.isRecord ? tr.newRecord(fmtOneRm(set.oneRm)) : tr.setLogged(fmtOneRm(set.oneRm)));
}
