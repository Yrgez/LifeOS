import 'package:material_ui/material_ui.dart';

import '../../core/life_events.dart';
import '../../core/currency.dart';
import '../../core/resource_stats.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/life_event.dart';
import '../../state/app_controller.dart';
import '../widgets/event_dialog.dart';
import '../widgets/process_ui.dart';
import 'events_screen.dart';
import '../../l10n/l10n.dart';
import '../widgets/section_header.dart';

/// Ресурсы: куда за период ушли время, деньги и энергия — по измерениям и процессам.
/// Без единого индекса и без «оценок»: только суммы указанного и честный счёт неуказанного.
class ResourcesScreen extends StatefulWidget {
  final AppController controller;
  final int initialDays;
  const ResourcesScreen({super.key, required this.controller, this.initialDays = 7});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  AppController get c => widget.controller;
  late int _days = widget.initialDays;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(tr.resources),
        backgroundColor: AppColors.panel,
        elevation: 0,
      ),
      body: ListenableBuilder(listenable: c, builder: (context, _) => _content()),
    );
  }

  Widget _content() {
    final b = c.resourceBreakdownFor(_days);
    final period = resourcePeriods.firstWhere((p) => p.days == _days);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final p in resourcePeriods)
              ChoiceChip(key: ValueKey('period_${p.days}'), label: Text(p.label), selected: _days == p.days, onSelected: (_) => setState(() => _days = p.days)),
          ],
        ),
        const SizedBox(height: 4),
        Text('${fmtDate(b.from)} — ${fmtDate(daysBefore(b.to, 1))} · ${tr.todayOngoing}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        const SizedBox(height: 12),
        if (b.total.events == 0)
          _Card(
            title: tr.noEventsInPeriodCaps,
            children: [
              Text(
                tr.resourcesEmptyBody,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => EventsScreen(controller: c))),
                  child: Text(tr.goToEvents),
                ),
              ),
            ],
          )
        else ...[
          _totalCard(b, period),
          const SizedBox(height: 12),
          _dimensionCard(b),
          const SizedBox(height: 12),
          _processCard(b),
        ],
        const SizedBox(height: 12),
        _Card(
          title: tr.expensesFromLogCaps,
          children: [
            Text(
              b.financeExpenseCount == 0 ? tr.noExpensesInPeriod : tr.expensesWithCount(fmtCur(b.financeExpense), b.financeExpenseCount),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              tr.separateSource,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  Widget _totalCard(ResourceBreakdown b, ResourcePeriod period) {
    final t = b.total;
    final p = b.previous;
    final hours = b.elapsedMinutes ~/ 60;
    return _Card(
      title: tr.countedEventsCaps(t.events),
      children: [
        for (final line in resourceLines(t)) Text(line, style: const TextStyle(fontSize: 13)),
        if (t.minutesKnown > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              tr.recordedHoursOf(fmtMinutes(t.minutes), hours),
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          tr.previousPeriod(period.label.toLowerCase(), resourceLine(p)),
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
      ],
    );
  }

  Widget _dimensionCard(ResourceBreakdown b) {
    final total = b.total;
    final multi = b.byDimension.values.fold(0, (a, s) => a + s.events) > total.events;
    return _Card(
      title: tr.byDimensionCaps,
      children: [
        if (total.minutes > 0) ...[
          _Sub(tr.time),
          for (final d in LifeDimension.all)
            _Bar(
              label: LifeDimension.labels[d]!,
              value: b.byDimension[d]!.minutes,
              max: total.minutes,
              color: dimensionChartColor(d),
              text: knownSum(b.byDimension[d]!, b.byDimension[d]!.minutesKnown, fmtMinutes(b.byDimension[d]!.minutes)) ?? '—',
            ),
        ],
        if (total.money > 0) ...[
          _Sub(tr.money),
          for (final d in LifeDimension.all)
            _Bar(
              label: LifeDimension.labels[d]!,
              value: b.byDimension[d]!.money,
              max: total.money,
              color: dimensionChartColor(d),
              text: knownSum(b.byDimension[d]!, b.byDimension[d]!.moneyKnown, fmtCur(b.byDimension[d]!.money)) ?? '—',
            ),
        ],
        _Sub(tr.eventsAndEnergy),
        for (final d in LifeDimension.all)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '${LifeDimension.labels[d]}: ${[
                tr.eventsCount(b.byDimension[d]!.events),
                if (knownSum(b.byDimension[d]!, b.byDimension[d]!.energyKnown, energyDistribution(b.byDimension[d]!.energy)) case final v?) tr.energyLower(v),
              ].join(' · ')}',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        if (multi)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              tr.multiDimNote,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ),
      ],
    );
  }

  Widget _processCard(ResourceBreakdown b) {
    final titles = {for (final p in c.processes) p.id: p.title};
    final maxMin = [for (final s in b.byProcess) s.summary.minutes, b.withoutProcess.minutes].fold(0, (a, v) => v > a ? v : a);
    return _Card(
      title: tr.byProcessCaps,
      children: [
        if (b.byProcess.isEmpty)
          Text(tr.noProcessEvents, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        for (final s in b.byProcess)
          MergeSemantics(
            child: InkWell(
              onTap: titles.containsKey(s.processId)
                  ? () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => EventsScreen(controller: c, processId: s.processId)))
                  : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48), // область нажатия
                child: _Bar(
                  label: titles[s.processId] ?? tr.processDeleted,
                  value: s.summary.minutes,
                  max: maxMin,
                  color: AppColors.muted, // одна нейтральная заливка: процесс опознаётся подписью, а не цветом
                  text: resourceLine(s.summary),
                ),
              ),
            ),
          ),
        if (b.withoutProcess.events > 0 && b.byProcess.isNotEmpty)
          _Bar(label: tr.outsideProcesses, value: b.withoutProcess.minutes, max: maxMin, color: const Color(0xFF4C4C52), text: resourceLine(b.withoutProcess)),
        if (b.byProcess.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(tr.barLengthTime, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Card({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => HeadedBlock(
    child: Container(
          padding: const EdgeInsets.all(12),
          decoration: tileDecoration(radius: AppRadii.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading(title),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
  );
}

class _Sub extends StatelessWidget {
  final String text;
  const _Sub(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: Text(text, style: const TextStyle(color: AppColors.text, fontSize: 13, fontWeight: FontWeight.bold)),
      );
}

/// Горизонтальная полоса: подпись слева, значение текстом справа, длина — доля от [max].
class _Bar extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final Color color;
  final String text;
  const _Bar({required this.label, required this.value, required this.max, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    final f = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // не помещается рядом — значение встаёт под подписью: ни имя, ни «указано в 1 из 3» не обрезаются
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(label, style: const TextStyle(fontSize: 13)),
                  Text(text, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 3),
            LayoutBuilder(
              builder: (context, box) => Container(
                height: 8,
                width: box.maxWidth,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(AppRadii.bar)),
                alignment: Alignment.centerLeft,
                child: value <= 0
                    ? null
                    : Container(
                        width: (box.maxWidth * f).clamp(4.0, box.maxWidth),
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadii.bar)),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
