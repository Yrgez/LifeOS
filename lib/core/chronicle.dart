import '../models/day_checkin.dart';
import '../models/day_snapshot.dart';
import '../models/life_event.dart';
import '../models/life_process.dart';
import '../models/models.dart';
import 'utils.dart';
import '../l10n/l10n.dart';

/// Хроника (PAST): единая лента того, что было, собранная из журналов. Ничего не хранит сама —
/// только читает события (вехи — тоже события), журналы статусов процессов и целей, дневные снимки. Чистая логика без Flutter.

class ChronicleKind {
  static const event = 'event';
  static const process = 'process'; // смена статуса процесса (включая начало)
  static const goal = 'goal'; // постановка цели и её изменения
}

class ChronicleEntry {
  final String kind;
  final DateTime at;
  final String title;
  final String detail;
  final List<String> dimensions; // пусто — измерение неизвестно
  final String? refId; // id события или процесса — для перехода

  const ChronicleEntry({
    required this.kind,
    required this.at,
    required this.title,
    this.detail = '',
    this.dimensions = const [],
    this.refId,
  });
}

/// Месяц хроники: записи сгруппированы по дням (новые сверху).
class ChronicleMonth {
  final DateTime month; // первое число
  final List<ChronicleDay> days;
  const ChronicleMonth(this.month, this.days);
}

class ChronicleDay {
  final String day; // yyyy-MM-dd
  final List<ChronicleEntry> entries; // по убыванию времени
  final DaySnapshot? snapshot;
  final DayCheckIn? checkIn; // вечерняя отметка дня
  final bool netWorthChanged; // капитал стал другим или исправлен: иначе одно и то же число стояло бы в каждом дне
  const ChronicleDay(this.day, this.entries, this.snapshot, {this.checkIn, this.netWorthChanged = false});
}

/// Все записи хроники.
List<ChronicleEntry> chronicleEntries({
  required List<LifeEvent> currentEvents,
  required List<LifeProcess> processes,
  List<GlobalGoal> goals = const [],
}) {
  final out = <ChronicleEntry>[
    for (final e in currentEvents)
      ChronicleEntry(
        kind: ChronicleKind.event,
        at: e.at,
        title: e.title,
        detail: LifeEventKind.labels[e.kind] ?? '',
        dimensions: e.dimensions,
        refId: e.id,
      ),
  ];
  for (final p in processes) {
    for (var i = 0; i < p.statusLog.length; i++) {
      final c = p.statusLog[i];
      final what = i == 0 ? tr.chronProcessStarted : tr.chronProcessStatus(_statusPhrase(c.status));
      out.add(ChronicleEntry(
        kind: ChronicleKind.process,
        at: c.at,
        title: '$what ${quoted(p.title)}',
        detail: c.note,
        dimensions: p.dimensions,
        refId: p.id,
      ));
    }
  }
  for (final g in goals) {
    for (final h in g.history) {
      out.add(ChronicleEntry(kind: ChronicleKind.goal, at: h.at, title: tr.chronGoal(g.title), detail: h.text, refId: g.id));
    }
  }
  out.sort((a, b) => b.at.compareTo(a.at));
  return out;
}

String _statusPhrase(String s) => switch (s) {
      ProcessStatus.active => tr.phraseResumed,
      ProcessStatus.paused => tr.phrasePaused,
      ProcessStatus.completed => tr.phraseCompleted,
      _ => tr.phraseStopped,
    };

/// Группировка по месяцам (новые сверху). [snapshots] — по ключу дня, по возрастанию; день без записей
/// попадает в ленту, только если [includeQuietDays] и о нём есть что показать. День с отметкой ([checkIns])
/// и день с исправленным капиталом попадают всегда: это записи человека о дне.
List<ChronicleMonth> groupChronicle(
  List<ChronicleEntry> entries, {
  required Map<String, DaySnapshot> snapshots,
  bool includeQuietDays = false,
  Map<String, DayCheckIn> checkIns = const {},
}) {
  final byMonth = <DateTime, Map<String, List<ChronicleEntry>>>{};
  Map<String, List<ChronicleEntry>> bucket(DateTime t) => byMonth.putIfAbsent(DateTime(t.year, t.month), () => {});

  for (final e in entries) {
    (bucket(e.at)[dayKey(e.at)] ??= []).add(e);
  }
  for (final key in checkIns.keys) {
    bucket(dayFromKey(key)).putIfAbsent(key, () => []);
  }
  final changed = <String>{};
  int? worth;
  for (final x in snapshots.values) {
    if (x.netWorthFixes.isNotEmpty || (x.netWorth != null && x.netWorth != worth)) changed.add(x.day);
    worth = x.netWorth ?? worth;
    final quiet = changed.contains(x.day) || x.steps != null || x.activeCalories != null || x.protein != null || x.sleepMinutes != null;
    if (x.netWorthFixes.isNotEmpty || (includeQuietDays && quiet)) bucket(dayFromKey(x.day)).putIfAbsent(x.day, () => []);
  }
  final months = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final m in months)
      ChronicleMonth(m, [
        for (final key in (byMonth[m]!.keys.toList()..sort((a, b) => b.compareTo(a))))
          ChronicleDay(key, byMonth[m]![key]!..sort((a, b) => b.at.compareTo(a.at)), snapshots[key], checkIn: checkIns[key], netWorthChanged: changed.contains(key)),
      ]),
  ];
}
