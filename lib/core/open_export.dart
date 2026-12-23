import 'dart:convert';
import 'dart:typed_data';

import '../models/body.dart';
import '../models/day_checkin.dart';
import '../models/day_snapshot.dart';
import '../models/life_event.dart';
import '../models/life_process.dart';
import '../models/models.dart';
import 'chronicle.dart';
import 'finance_categories.dart';
import 'utils.dart';
import '../l10n/l10n.dart';

/// Открытый экспорт: данные в форматах, которые читаются без Catenna — таблицы CSV (Excel, LibreOffice, Python)
/// и хроника в Markdown (обычный текст). Это не резервная копия: восстановить из него приложение нельзя,
/// зато через 20 лет его можно прочитать чем угодно. Принцип владения данными.

/// Поле CSV: кавычки, если в значении есть разделитель, кавычка или перенос строки. Текст, который таблица приняла бы
/// за формулу (`=`, `+`, `-`, `@` в начале — например, описание операции из выписки), получает апостроф: иначе
/// Excel или Google Таблицы выполнили бы его при открытии.
String csvField(Object? v) {
  var s = v == null ? '' : '$v';
  if (v is String && s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(RegExp(r'[",\n\r;]'))) return '"${s.replaceAll('"', '""')}"';
  return s;
}

/// Байты файла открытого экспорта. CSV — с меткой UTF-8 в начале: иначе Excel показывает кириллицу нечитаемо.
Uint8List exportFileBytes(String name, String text) => Uint8List.fromList(utf8.encode(name.endsWith('.csv') ? '\uFEFF$text' : text));

/// Тип файла для системного диалога сохранения.
String exportMime(String name) => name.endsWith('.csv') ? 'text/csv' : (name.endsWith('.md') ? 'text/markdown' : 'text/plain');

String _csv(List<String> header, Iterable<List<Object?>> rows) {
  final b = StringBuffer()..writeln(header.map(csvField).join(','));
  for (final r in rows) {
    b.writeln(r.map(csvField).join(','));
  }
  return b.toString();
}

String _dt(DateTime d) => '${dayKey(d)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Все события, включая версии и отменённые, — с колонками, по которым это видно.
String eventsCsv(List<LifeEvent> all, {Map<String, String> goalTitles = const {}, Map<String, String> processTitles = const {}}) => _csv(
      ['id', tr.csvWhen, tr.csvRecorded, tr.csvKind, tr.csvDimensions, tr.csvTitle, tr.csvMinutes, tr.csvAttention, tr.csvMoney, tr.csvEnergy, tr.csvGoals, tr.csvProcesses, tr.csvSource, tr.csvSupersedes, tr.csvVoided, tr.csvNote],
      [
        for (final e in all)
          [
            e.id,
            _dt(e.at),
            _dt(e.recordedAt),
            LifeEventKind.labels[e.kind],
            e.dimensions.map((d) => LifeDimension.labels[d]).join(' + '),
            e.title,
            e.cost.minutes,
            Attention.labels[e.cost.attention],
            e.cost.money,
            e.cost.energy,
            e.goalIds.map((g) => goalTitles[g] ?? g).join('; '),
            e.processIds.map((p) => processTitles[p] ?? p).join('; '),
            e.source,
            e.supersedesId,
            e.voidedAt == null ? null : _dt(e.voidedAt!),
            e.note,
          ],
      ],
    );

String transactionsCsv(List<MoneyTx> txs) => _csv(
      ['id', tr.csvWhen, tr.csvType, tr.csvCategory, tr.csvAmount, tr.csvInNetWorth, tr.csvNote, tr.csvRecurring, tr.csvImport],
      [
        for (final t in txs)
          [t.id, _dt(t.at), t.isTransfer ? tr.csvTransfer : (t.isIncome ? tr.csvIncome : tr.csvExpense), finCategory(t.categoryId)?.name ?? t.categoryId, t.amount, t.affectsNetWorth ? tr.csvYes : tr.csvNo, t.note, t.recurringId == null ? '' : tr.csvYes, t.importId],
      ],
    );

String snapshotsCsv(Iterable<DaySnapshot> snaps) => _csv(
      [tr.csvDay, tr.csvSteps, tr.csvActiveKcal, tr.csvProteinG, tr.csvSleepMin, tr.csvNetWorth, tr.csvGraphNodes, tr.csvActivitySource],
      [for (final s in snaps) [s.day, s.steps, s.activeCalories, s.protein, s.sleepMinutes, s.netWorth, s.graphNodes, s.activitySource]],
    );

String weightsCsv(List<WeightEntry> ws) => _csv(
      [tr.csvWhen, tr.csvWeightKg, tr.csvSource],
      [for (final w in ws) [_dt(w.at), w.kg, w.source == 'health' ? 'Health Connect' : tr.csvManual]],
    );

String setsCsv(List<WorkoutSet> sets, Map<String, MuscleGroup> muscles) => _csv(
      [tr.csvWhen, tr.csvMuscleGroup, tr.csvWeightKg, tr.csvReps, tr.csvEst1rm],
      [for (final s in sets) [_dt(s.at), muscles[s.muscleId]?.name ?? s.muscleId, s.weight, s.reps, round1(oneRM(s.weight, s.reps))]],
    );

/// Отметки дня — все версии: правка видна как новая строка, заменяющая прежнюю.
String checkInsCsv(List<DayCheckIn> all) => _csv(
      ['id', tr.csvDay, tr.csvRating, tr.csvTags, tr.csvNote, tr.csvRecorded, tr.csvSupersedes],
      [for (final c in all) [c.id, c.day, c.rating, c.tags.join('; '), c.note, _dt(c.recordedAt), c.supersedesId]],
    );

/// Одна строка Markdown: перенос в названии (бывает в описаниях из выписки) разорвал бы список или заголовок.
String _line(String s) => s.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ');

/// Хроника в Markdown: месяцы → дни → записи; заметки событий — цитатой. Новые сверху, как в приложении.
String chronicleMarkdown({
  required String userName,
  required DateTime now,
  required List<ChronicleEntry> entries,
  required Map<String, DaySnapshot> snapshots,
  required List<LifeEvent> currentEvents,
  required List<LifeProcess> processes,
  Map<String, DayCheckIn> checkIns = const {},
}) {
  final notes = {for (final e in currentEvents) e.id: e.note};
  final b = StringBuffer()
    ..writeln(tr.mdChronicleTitle(userName.isEmpty ? '' : ' — ${_line(userName)}'))
    ..writeln()
    ..writeln(tr.mdExported(fmtDate(now)))
    ..writeln();
  for (final m in groupChronicle(entries, snapshots: snapshots, checkIns: checkIns)) {
    b.writeln('## ${monthYear(m.month)}');
    b.writeln();
    for (final d in m.days) {
      final day = dayFromKey(d.day);
      b.writeln('### ${fmtDate(day)}, ${dayNames[day.weekday - 1]}');
      final s = d.snapshot;
      if (s != null) {
        final parts = [
          if (s.steps != null) tr.mdSteps(s.steps!),
          if (s.sleepMinutes != null) tr.mdSleep(s.sleepMinutes!),
          if (s.netWorth != null) '${tr.mdNetWorth(s.netWorth!)}${s.netWorthFixes.isEmpty ? '' : tr.netWorthFixed(s.netWorthFixes.map((f) => f.was).join(' → '))}',
        ];
        if (parts.isNotEmpty) b.writeln('_${parts.join(' · ')}_');
      }
      final ch = d.checkIn;
      if (ch != null) {
        final head = [if (ch.rating != null) tr.dayRatingOf(ch.rating!, DayCheckIn.maxRating), ...ch.tags];
        if (head.isNotEmpty) b.writeln('**${_line(head.join(' · '))}**');
        if (ch.note.isNotEmpty) b.writeln('> ${ch.note.replaceAll('\n', '\n> ')}');
      }
      b.writeln();
      for (final e in d.entries) {
        final time = '${e.at.hour.toString().padLeft(2, '0')}:${e.at.minute.toString().padLeft(2, '0')}';
        b.writeln('- $time — ${_line(e.title)}${e.detail.isEmpty ? '' : ' _(${_line(e.detail)})_'}');
        final note = e.kind == ChronicleKind.event ? notes[e.refId] ?? '' : '';
        if (note.isNotEmpty) {
          for (final line in note.split('\n')) {
            b.writeln('  > $line');
          }
        }
      }
      b.writeln();
    }
  }
  final open = [for (final p in processes) if (p.isOpen) _line(p.title)];
  if (open.isNotEmpty) b.writeln(tr.mdOpenProcesses(open.join(', ')));
  return b.toString();
}
