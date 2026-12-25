import 'package:material_ui/material_ui.dart';

import '../../core/chronicle.dart';
import '../../core/currency.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/day_checkin.dart';
import '../../models/day_snapshot.dart';
import '../../models/life_event.dart';
import '../../state/app_controller.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/event_dialog.dart';
import '../widgets/section_header.dart';
import 'events_screen.dart';
import 'search_screen.dart';
import '../../l10n/l10n.dart';

/// Хроника (PAST): лента жизни по месяцам и дням — события, процессы, достижения и состояние дня.
class ChronicleScreen extends StatefulWidget {
  final AppController controller;
  final bool embedded; // вкладка оболочки: без собственной шапки
  const ChronicleScreen({super.key, required this.controller, this.embedded = false});

  @override
  State<ChronicleScreen> createState() => _ChronicleScreenState();
}

class _ChronicleScreenState extends State<ChronicleScreen> {
  AppController get c => widget.controller;
  String? _dimension;
  bool _quietDays = false;
  int _months = 3;

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) return ListenableBuilder(listenable: c, builder: (context, _) => _content());
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(tr.chronicle),
        backgroundColor: AppColors.panel,
        elevation: 0,
      ),
      body: ListenableBuilder(listenable: c, builder: (context, _) => _content()),
    );
  }

  Widget _content() {
    final months = c.chronicleMonths(dimension: _dimension, quietDays: _quietDays);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (widget.embedded)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: Row(
              children: [
                Expanded(child: TabTitle(tr.chronicle)),
                IconButton(
                  key: const ValueKey('chronicle_search'),
                  tooltip: tr.search,
                  icon: const Icon(Icons.search),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SearchScreen(controller: c))),
                ),
              ],
            ),
          ),
        DimensionFilter(value: _dimension, onChanged: (d) => setState(() => _dimension = d)),
        if (_dimension == null)
          Align(
            alignment: Alignment.centerLeft,
            child: TitleChip(
              tr.quietDays,
              key: const ValueKey('quiet_days'),
              selected: _quietDays,
              onSelected: (v) => setState(() => _quietDays = v),
            ),
          ),
        const SizedBox(height: 8),
        if (months.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              tr.chronicleEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
        // каждый день — отдельный элемент списка: строятся только видимые, а не все дни показанных месяцев
        for (final m in months.take(_months)) ..._MonthSection.children(m, c),
        if (months.length > _months)
          TextButton(onPressed: () => setState(() => _months += 6), child: Text(tr.earlierMonths(months.length - _months))),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Heading(text),
      );
}

/// Месяц хроники — заголовок и дни отдельными элементами списка.
class _MonthSection {
  static List<Widget> children(ChronicleMonth month, AppController controller) => [
        _Header(monthYear(month.month).toUpperCase()),
        for (final d in month.days) _DayTile(day: d, controller: controller),
      ];

  static Widget _entry(BuildContext context, AppController controller, ChronicleEntry e) {
    final (icon, color) = switch (e.kind) {
      ChronicleKind.event => (Icons.circle, e.dimensions.isEmpty ? AppColors.muted : dimensionColor(e.dimensions.first)),
      ChronicleKind.process => (Icons.autorenew, AppColors.text),
      _ => (Icons.flag_outlined, AppColors.text), // цель
    };
    final id = e.refId ?? '';
    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));
    // нажатие открывает саму запись; удалённую открывать нечего
    final event = e.kind == ChronicleKind.event ? controller.eventById(id) : null;
    return MergeSemantics(
      child: InkWell(
        key: event == null ? null : ValueKey('chronicle_$id'), // у цели записей бывает несколько
        onTap: switch (e.kind) {
          ChronicleKind.event when event != null => () => showEventSheet(context, controller, initial: event),
          ChronicleKind.process when controller.processById(id) != null => () => push(EventsScreen(controller: controller, processId: id)),
          ChronicleKind.goal when controller.goals.any((g) => g.id == id) => () => push(EventsScreen(controller: controller, goalId: id)),
          _ => null,
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48), // область нажатия
          child: _Line(
            icon: icon,
            color: color,
            title: e.title,
            detail: [
              if (e.detail.isNotEmpty) e.detail,
              if (e.dimensions.isNotEmpty) e.dimensions.map((d) => LifeDimension.labels[d]).join(' + '),
            ].join(' · '),
          ),
        ),
      ),
    );
  }

}

class _DayTile extends StatelessWidget {
  final ChronicleDay day;
  final AppController controller;
  const _DayTile({required this.day, required this.controller});

  @override
  Widget build(BuildContext context) {
    final d = day;
    final snapshot = d.snapshot == null ? '' : _snapshotLine(d.snapshot!, netWorth: d.netWorthChanged);
    return HeadedBlock(
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Heading(_dayTitle(d.day), level: 3, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            if (snapshot.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 2), child: Text(snapshot, style: const TextStyle(color: AppColors.muted, fontSize: 11))),
            if (d.checkIn != null) _checkInLines(d.checkIn!),
            for (final e in d.entries) _MonthSection._entry(context, controller, e),
          ],
        ),
      ),
    );
  }

  /// Отметка дня: оценка и метки одной строкой, заметка — отдельной.
  static Widget _checkInLines(DayCheckIn ch) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ch.rating != null || ch.tags.isNotEmpty)
              Text(
                [if (ch.rating != null) tr.dayRatingOf(ch.rating, DayCheckIn.maxRating), ...ch.tags].join(' · '),
                style: const TextStyle(fontSize: 13),
              ),
            if (ch.note.isNotEmpty) Text(quoted(ch.note), style: const TextStyle(color: AppColors.muted, fontSize: 13, fontStyle: FontStyle.italic)),
          ],
        ),
      );

  static String _dayTitle(String key) {
    final d = dayFromKey(key);
    final weekday = dayNames[d.weekday - 1];
    return isRussian ? '${dayMonth(d)}, $weekday' : '$weekday, ${dayMonth(d)}';
  }

  /// Состояние дня: только известные значения; у шагов и калорий — откуда они.
  static String _snapshotLine(DaySnapshot s, {required bool netWorth}) => [
        if (s.steps != null) tr.mdSteps(fmtMoney(s.steps!)),
        if (s.activeCalories != null) tr.kcalValue(s.activeCalories),
        if (EventSource.labels[s.activitySource] case final src? when s.steps != null || s.activeCalories != null) src,
        if (s.protein != null) tr.proteinGrams(s.protein),
        if (s.sleepMinutes != null) tr.sleepValue(fmtMinutes(s.sleepMinutes!)),
        if (netWorth && s.netWorth != null) '${tr.mdNetWorth(fmtCur(s.netWorth!))}${s.netWorthFixes.isEmpty ? '' : tr.netWorthFixed(s.netWorthFixes.map((f) => fmtCur(f.was)).join(' → '))}',
      ].join(' · ');
}

class _Line extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String detail;
  const _Line({required this.icon, required this.color, required this.title, required this.detail});

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: icon == Icons.circle ? 8 : 14, color: color)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 13)),
                    if (detail.isNotEmpty) Text(detail, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
