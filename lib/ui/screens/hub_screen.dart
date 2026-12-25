import 'package:material_ui/material_ui.dart';

import '../../core/backup_schedule.dart';
import '../../core/currency.dart';
import '../../core/life_events.dart';
import '../../core/memories.dart';
import '../../core/rhythm.dart';
import '../../core/sections.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/day_checkin.dart';
import '../../models/experiment.dart';
import '../../models/life_event.dart';
import '../../models/life_process.dart';
import '../../security/auto_backup.dart';
import '../../security/security_service.dart';
import '../../state/app_controller.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/event_dialog.dart';
import '../widgets/health_card.dart';
import '../widgets/log_set_dialog.dart';
import '../widgets/process_ui.dart';
import '../widgets/task_ui.dart';
import '../widgets/toast.dart';
import 'bills_screen.dart';
import 'checkin_screen.dart';
import 'events_screen.dart';
import 'experiments_screen.dart';
import 'finance_screen.dart' show showTransactionDialog;
import 'processes_screen.dart';
import 'resources_screen.dart';
import 'review_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'tasks_screen.dart';
import '../../l10n/l10n.dart';
import '../widgets/section_header.dart';

/// Вкладка «Сегодня» (PRESENT): плитки состояния дня, идущие процессы, ресурсы недели. Отсюда же — запись события.
class HubScreen extends StatelessWidget {
  final AppController controller;
  final SecurityService security;
  const HubScreen({super.key, required this.controller, required this.security});

  AppController get c => controller;

  void _push(BuildContext context, Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final now = c.now;
    final active = [
      for (final p in c.processes)
        if (p.status == ProcessStatus.active) p
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // дата — над заголовком во всю ширину: кнопки справа её не обрезают
          Text(
            '${c.userName.isEmpty ? '' : '${c.userName} · '}${_weekday(now)}, ${dayMonth(now)}',
            key: const ValueKey('today_date'),
            style: const TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: TabTitle(tr.tabToday),
              ),
              const SizedBox(width: 8),
              _RoundButton(
                key: const ValueKey('open_search'),
                icon: Icons.search,
                tooltip: tr.search,
                onTap: () => _push(context, SearchScreen(controller: c)),
              ),
              const SizedBox(width: 10),
              _RoundButton(
                icon: Icons.tune,
                tooltip: tr.settings,
                onTap: () => _push(context, SettingsScreen(controller: c, security: security)),
              ),
              const SizedBox(width: 10),
              // запись любого вида — отсюда: не нужно искать, на какой вкладке живёт расход или подход
              PopupMenuButton<VoidCallback>(
                key: const ValueKey('quick_add'),
                tooltip: tr.recordNew,
                position: PopupMenuPosition.under,
                onSelected: (run) => run(),
                itemBuilder: (_) => [
                  _addItem('event', Icons.timeline, tr.event, () => showEventSheet(context, c)),
                  if (c.isShown(Sections.tasks)) _addItem('task', Icons.check_circle_outline, tr.task, () => showTaskSheet(context, c)),
                  _addItem('tx', Icons.receipt_long_outlined, tr.kindTransactionLabel, () => showTransactionDialog(context, c)),
                  if (c.isShown(Sections.workouts)) _addItem('set', Icons.fitness_center, tr.setWord, () => showLogSetDialog(context, c)),
                ],
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                  child: SizedBox(width: 48, height: 48, child: Icon(Icons.add, size: 21, color: Colors.black)),
                ),
              ),
            ],
          ),
          if (c.weekReviewDue && c.isShown(Sections.review)) ...[
            const SizedBox(height: 16),
            _Tile(
              key: const ValueKey('review_tile'),
              onTap: () => _push(context, ReviewScreen(controller: c)),
              child: Row(
                children: [
                  const Icon(Icons.event_note_outlined, color: AppColors.text),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr.weekReview, style: _label),
                        const SizedBox(height: 2),
                        Text(tr.remReviewBody, style: _sub),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
            ),
          ],
          if (security.backup != null)
            _BackupReminder(backup: security.backup!, controller: c, open: () => _push(context, SettingsScreen(controller: c, security: security))),
          if (c.isShown(Sections.checkIn)) _CheckInTile(controller: c, push: (w) => _push(context, w)),
          // платежи — только просроченные и на сегодня-завтра: остальное ждёт на «Материальном»
          if (c.isShown(Sections.bills))
            for (final (b, due) in c.upcomingBillsWithin(1).take(2))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _Tile(
                  key: ValueKey('hub_bill_${b.id}'),
                  onTap: () => _push(context, BillsScreen(controller: c)),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long_outlined, color: AppColors.text),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [Text(b.title, style: _label), billDueLine(b, due, now)],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 20),
          if (c.isShown(Sections.tasks)) _TasksTile(controller: c, push: (w) => _push(context, w)),
          if (c.isShown(Sections.workouts) || c.isShown(Sections.steps)) ...[
            AdaptivePair(
              children: [
                if (c.isShown(Sections.workouts)) _RecoveryTile(controller: c),
                if (c.isShown(Sections.steps)) _StepsTile(controller: c, onTap: () => _push(context, _HealthScreen(controller: c))),
              ],
            ),
            const SizedBox(height: 12),
          ],
          _ProcessesTile(
              controller: c,
              active: active,
              onOpen: (p) => _push(context, EventsScreen(controller: c, processId: p.id)),
              onAll: () => _push(context, ProcessesScreen(controller: c))),
          const SizedBox(height: 12),
          _ResourcesTile(controller: c, onTap: () => _push(context, ResourcesScreen(controller: c))),
          for (final x in c.isShown(Sections.experiments) ? c.experiments.where((x) => !x.isFinished(now) && !now.isBefore(x.startedAt)).take(2) : const <Experiment>[]) ...[
            const SizedBox(height: 12),
            _Tile(
              key: ValueKey('hub_exp_${x.id}'),
              onTap: () => _push(context, ExperimentScreen(controller: c, id: x.id)),
              child: Row(
                children: [
                  const Icon(Icons.science_outlined, color: AppColors.text),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(x.title, style: _label, maxLines: 4, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(tr.experimentStageLine(experimentStage(x, now)), style: _sub),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
            ),
          ],
          if (c.memory != null && c.isShown(Sections.memory)) ...[
            const SizedBox(height: 12),
            _MemoryTile(memory: c.memory!),
          ],
          const SizedBox(height: 16),
          AdaptivePair(
            spacing: 10,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('open_events'),
                onPressed: () => _push(context, EventsScreen(controller: c)),
                icon: const Icon(Icons.timeline, size: 18),
                label: Text(tr.events),
              ),
              if (active.isNotEmpty) // без идущих процессов туда же ведёт плитка выше
                OutlinedButton.icon(
                  key: const ValueKey('open_processes'),
                  onPressed: () => _push(context, ProcessesScreen(controller: c)),
                  icon: const Icon(Icons.autorenew, size: 18),
                  label: Text(tr.processes),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static PopupMenuItem<VoidCallback> _addItem(String id, IconData icon, String label, VoidCallback run) => PopupMenuItem(
        key: ValueKey('quick_$id'),
        value: run,
        child: Row(children: [Icon(icon, size: 20, color: AppColors.muted), const SizedBox(width: 12), Flexible(child: Text(label))]),
      );

  static String _weekday(DateTime d) => [tr.monday, tr.tuesday, tr.wednesday, tr.thursday, tr.friday, tr.saturday, tr.sunday][d.weekday - 1];
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _RoundButton({super.key, required this.icon, required this.tooltip, required this.onTap});

  @override
  // 48 px — минимальная область нажатия по рекомендации Android; название кнопки читается из подсказки
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: AppColors.raised,
            shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox(width: 48, height: 48, child: Icon(icon, size: 21, color: AppColors.text)),
            ),
          ),
        ),
      );
}

/// Плитка: тёмно-серая, скруглённая, нажимаемая.
class _Tile extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  const _Tile({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.tile), side: const BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

const _sub = TextStyle(color: AppColors.muted, fontSize: 13);
const _label = TextStyle(fontSize: 16, fontWeight: FontWeight.w500);

/// Кольцо — доля восстановленных групп мышц (счёт, а не процент «готовности»).
class _RecoveryTile extends StatelessWidget {
  final AppController controller;
  const _RecoveryTile({required this.controller});

  @override
  Widget build(BuildContext context) {
    final r = controller.recovery;
    return Tooltip(
      message: tr.recoveryTooltip,
      child: _Tile(
        key: const ValueKey('recovery_tile'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // кольцо дублирует подпись ниже — программе чтения экрана достаточно текста
            ExcludeSemantics(
              child: SizedBox(
                width: 52,
                height: 52,
                child: CustomPaint(
                  painter: _RingPainter(!r.hasWorkouts || r.total == 0 ? 0 : r.recovered / r.total),
                  child: Center(child: Text(r.hasWorkouts ? '${r.recovered}' : '—', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                ),
              ),
            ),
            const SizedBox(height: 28),
            // одним словом в строку: на узком экране шрифт чуть уменьшается, а не рвёт слово
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(tr.recovered, style: _label)),
            const SizedBox(height: 2),
            Text(r.hasWorkouts ? tr.recoveredGroups(r.recovered, r.total) : tr.noWorkoutsYetLower, style: _sub),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  const _RingPainter(this.fraction);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(2), 0, 6.2832, false, p..color = AppColors.track);
    if (fraction > 0) canvas.drawArc(rect.deflate(2), -1.5708, 6.2832 * fraction.clamp(0.0, 1.0), false, p..color = AppColors.text);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

class _StepsTile extends StatelessWidget {
  final AppController controller;
  final VoidCallback onTap;
  const _StepsTile({required this.controller, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final steps = c.dailySteps, goal = c.stepsGoal;
    final src = steps == null
        ? tr.noData
        : c.snapshotFor(c.now)?.activitySource == 'health'
            ? 'Health Connect'
            : tr.manualShort;
    return _Tile(
      key: const ValueKey('steps_tile'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // той же высоты, что кольцо соседней плитки: подписи обеих стоят на одной линии
          SizedBox(
            height: 52,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(steps == null ? '—' : fmtMoney(steps), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600, letterSpacing: -1)),
            ),
          ),
          const SizedBox(height: 28),
          Text(tr.steps, style: _label),
          const SizedBox(height: 2),
          Text(goal == null ? src : tr.goalSource(fmtMoney(goal), src), style: _sub),
          // цель не поставлена — и полосы нет: мерить не от чего
          if (goal != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.bar),
              child: ExcludeSemantics(child: LinearProgressIndicator(value: ((steps ?? 0) / goal).clamp(0.0, 1.0), minHeight: 4)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Идущие процессы: точечный календарь трёх месяцев для самого активного (светлая точка — в этот день
/// было событие процесса) и строки процессов. Точки — только факты из журнала событий.
class _ProcessesTile extends StatelessWidget {
  final AppController controller;
  final List<LifeProcess> active;
  final ValueChanged<LifeProcess> onOpen;
  final VoidCallback onAll;
  const _ProcessesTile({required this.controller, required this.active, required this.onOpen, required this.onAll});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (active.isEmpty) {
      return _Tile(
        key: const ValueKey('processes_tile'),
        onTap: onAll,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr.noProcesses, style: _label),
                  const SizedBox(height: 2),
                  Text(tr.startProcessHint, style: _sub),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      );
    }
    // самый активный — с последним событием позже остальных
    final acts = {for (final p in active) p.id: c.processActivityOf(p.id)};
    final sorted = [...active]..sort((a, b) {
        final la = acts[a.id]!.lastAt, lb = acts[b.id]!.lastAt;
        if (la == null) return lb == null ? 0 : 1;
        if (lb == null) return -1;
        return lb.compareTo(la);
      });
    final top = sorted.first;
    final days = {for (final e in c.eventsForProcess(top.id)) if (!e.isSummary) dayKey(e.at)};
    final now = c.now;
    return _Tile(
      key: const ValueKey('processes_tile'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr.processDots(top.title), maxLines: 4, overflow: TextOverflow.ellipsis, style: _sub),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start, // подписи месяцев на одной линии при разном числе рядов точек
            children: [
              for (var m = 2; m >= 0; m--) Expanded(child: _MonthDots(month: DateTime(now.year, now.month - m), today: now, active: days)),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in sorted.take(3))
            InkWell(
              key: ValueKey('today_${p.id}'),
              onTap: () => onOpen(p),
              borderRadius: BorderRadius.circular(AppRadii.small),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration:
                          BoxDecoration(color: p.dimensions.isEmpty ? AppColors.muted : dimensionChartColor(p.dimensions.first), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.title, maxLines: 4, overflow: TextOverflow.ellipsis, style: _label),
                          Text(_processLine(p, acts[p.id]!, c), style: _sub),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
                  ],
                ),
              ),
            ),
          if (active.length > 3) TextButton(onPressed: onAll, child: Text(tr.allProcesses(active.length))),
        ],
      ),
    );
  }

  static String _processLine(LifeProcess p, ProcessActivity a, AppController c) => [
        if (p.rhythm != null) rhythmNowLabel(p.rhythm!, c.rhythmOf(p.id, count: 1).first) else tr.statusActive,
        tr.inTotal(resourceLine(a.resources, money: false)), // рядом с числами недели — за всё время
      ].join(' · ');
}

class _MonthDots extends StatelessWidget {
  final DateTime month;
  final DateTime today;
  final Set<String> active;
  const _MonthDots({required this.month, required this.today, required this.active});

  @override
  Widget build(BuildContext context) {
    final n = DateTime(month.year, month.month + 1, 0).day;
    final isCurrent = month.year == today.year && month.month == today.month;
    final shown = isCurrent ? today.day : n; // будущие дни не рисуются
    final marked = [for (var d = 1; d <= shown; d++) if (active.contains(dayKey(DateTime(month.year, month.month, d)))) d].length;
    // точек программа чтения экрана не видит — называет, сколько дней отмечено
    return Semantics(
      label: named(monthNames[month.month - 1], tr.daysCount(marked)),
      excludeSemantics: true,
      child: Column(
        children: [
          // название месяца — одной строкой: при крупном шрифте чуть сжимается, а не рвётся («Сентяб-рь»)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(monthNames[month.month - 1], maxLines: 1, style: const TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 7 * 6 + 6 * 4, // ровно 7 точек в ряд, как неделя
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var d = 1; d <= shown; d++)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active.contains(dayKey(DateTime(month.year, month.month, d))) ? AppColors.text : const Color(0xFF3A3A3E),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourcesTile extends StatelessWidget {
  final AppController controller;
  final VoidCallback onTap;
  const _ResourcesTile({required this.controller, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = controller.resourceBreakdownFor(7);
    final t = b.total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Tile(
          key: const ValueKey('open_resources'),
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: LeadTrailing(
            lead: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr.resources, style: _label),
                const SizedBox(height: 2),
                Text(
                  t.events == 0 ? tr.resources7None : tr.resources7Time(t.minutesKnown, t.events),
                  style: _sub,
                ),
              ],
            ),
            trailing: Column(
              crossAxisAlignment: tightLayout(context) ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Text(t.minutesKnown > 0 ? fmtMinutes(t.minutes) : '—', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.4)),
                if (t.moneyKnown > 0) Text(fmtCur(t.money), style: _sub),
              ],
            ),
          ),
        ),
        if (t.events > 0) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in LifeDimension.all)
                if (b.byDimension[d]!.events > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: tileDecoration(radius: AppRadii.card),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: dimensionChartColor(d), shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${LifeDimension.labels[d]} · ${resourceLine(b.byDimension[d]!, money: false)}',
                            style: const TextStyle(color: Color(0xFFC8C8CC), fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Здоровье дня: подключение Health Connect, синхронизация, ручной ввод, неделя шагов.
class _HealthScreen extends StatelessWidget {
  final AppController controller;
  const _HealthScreen({required this.controller});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: ScreenTitle(tr.dayHealth)),
        body: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [HealthCard(controller: controller)]),
        ),
      );
}

/// «В этот день»: было → стало, только факты из журналов.
/// Задачи на сегодня (с невыполненными с прошлых дней): «Сделано» в одно нажатие. Пусто — короткая строка.
class _TasksTile extends StatelessWidget {
  final AppController controller;
  final void Function(Widget) push;
  const _TasksTile({required this.controller, required this.push});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final list = c.tasksForToday;
    final someday = c.tasksSomeday.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _Tile(
        key: const ValueKey('tasks_tile'),
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(list.isEmpty ? tr.noTasksToday : tr.tasksToday(list.length), style: _label),
                      if (someday > 0) Text(tr.tasksNoDate(someday), style: _sub),
                    ],
                  ),
                ),
                IconButton(key: const ValueKey('hub_add_task'), tooltip: tr.taskNew, icon: const Icon(Icons.add), onPressed: () => showTaskSheet(context, c)),
                IconButton(
                  key: const ValueKey('open_tasks'),
                  tooltip: tr.allTasks,
                  icon: const Icon(Icons.chevron_right, color: AppColors.muted),
                  onPressed: () => push(TasksScreen(controller: c)),
                ),
              ],
            ),
            for (final t in list.take(5)) TaskRow(controller: c, task: t),
            if (list.length > 5)
              TextButton(onPressed: () => push(TasksScreen(controller: c)), child: Text(tr.moreN(list.length - 5))),
          ],
        ),
      ),
    );
  }
}

/// Напоминание о резервной копии: данные только на телефоне — без копии их можно потерять вместе с ним.
/// Видно, только когда нужно: копий давно не было или автокопия перестала получаться. Новичка не дёргает,
/// пока в приложении меньше недели данных.
class _BackupReminder extends StatelessWidget {
  final AutoBackup backup;
  final AppController controller;
  final VoidCallback open;
  const _BackupReminder({required this.backup, required this.controller, required this.open});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: backup,
        builder: (context, _) {
          final now = controller.now;
          if (!backup.needsAttention(now)) return const SizedBox.shrink();
          final days = daysSinceBackup(backup.lastAt, now);
          if (days == null && backup.error == null && controller.snapshotsByDay.length < 7) return const SizedBox.shrink();
          final (title, sub) = backup.error != null
              ? (tr.backupFailed, backup.error!)
              : days == null
                  ? (tr.noBackupYet, tr.dataOnlyHere)
                  : (tr.noBackupDays(days), tr.lastBackup(fmtDate(backup.lastAt!)));
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _Tile(
              key: const ValueKey('backup_reminder'),
              onTap: open,
              child: Row(
                children: [
                  const Icon(Icons.backup_outlined, color: AppColors.text),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(title, style: _label), Text(sub, style: _sub)], // причина сбоя — целиком
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
            ),
          );
        },
      );
}

/// Вечерняя отметка дня: вопрос с оценкой в одно нажатие, после — короткая строка с итогом.
class _CheckInTile extends StatelessWidget {
  final AppController controller;
  final void Function(Widget) push;
  const _CheckInTile({required this.controller, required this.push});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final now = c.now;
    final ask = c.checkInPromptDay;
    if (ask != null) {
      final today = DateTime(now.year, now.month, now.day) == ask;
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: _Tile(
          key: const ValueKey('checkin_tile'),
          onTap: () => push(CheckInScreen(controller: c, day: ask)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(today ? tr.remCheckinTitle : tr.howWasYesterday, style: _label),
              const SizedBox(height: 2),
              Text(DayCheckIn.ratingHint, style: _sub),
              const SizedBox(height: 12),
              RatingPicker(
                value: null,
                keyPrefix: 'hub_rating',
                onSelected: (r) {
                  c.setCheckIn(ask, rating: r);
                  showToast(context, tr.dayRatingLine(checkInDayLabel(ask, now), r, DayCheckIn.maxRating),
                      action: tr.tagsAndNote, onAction: () => push(CheckInScreen(controller: c, day: ask)));
                },
              ),
            ],
          ),
        ),
      );
    }
    final done = c.checkInFor(now);
    if (done == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: _Tile(
        key: const ValueKey('checkin_done'),
        onTap: () => push(CheckInScreen(controller: c, day: now)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr.dayChecked, style: _sub),
                  const SizedBox(height: 2),
                  Text(
                    [if (done.rating != null) tr.ofCount(done.rating, DayCheckIn.maxRating), ...done.tags].join(' · '),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: _label,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _MemoryTile extends StatelessWidget {
  final Memory memory;
  const _MemoryTile({required this.memory});

  @override
  Widget build(BuildContext context) => _Tile(
        key: const ValueKey('memory_tile'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${memory.daysAgo >= 365 ? tr.yearAgo : tr.monthAgo} · ${dayMonth(memory.day)} ${memory.day.year}',
              style: _label,
            ),
            const SizedBox(height: 6),
            for (final l in memory.lines)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(l.text, style: const TextStyle(fontSize: 13, color: Color(0xFFC8C8CC))),
              ),
          ],
        ),
      );
}
