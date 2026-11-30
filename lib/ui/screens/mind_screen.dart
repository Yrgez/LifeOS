import 'package:material_ui/material_ui.dart';

import '../../core/sections.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/life_event.dart';
import '../../state/app_controller.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/event_dialog.dart';
import '../widgets/goals_ui.dart';
import '../widgets/toast.dart';
import 'events_screen.dart';
import 'experiments_screen.dart';
import 'graph_screen.dart';
import 'processes_screen.dart';

/// Вкладка «Разум» (MIND): цели, вехи, вход в граф связей и процессы.
class MindScreen extends StatefulWidget {
  final AppController controller;
  const MindScreen({super.key, required this.controller});

  @override
  State<MindScreen> createState() => _MindScreenState();
}

class _MindScreenState extends State<MindScreen> {
  AppController get c => widget.controller;

  /// Веха — событие вида «веха»: тот же журнал, версии и отмена, что у любого события.
  Future<void> _addMilestone() async {
    if (c.eventsFull) {
      showToast(context, 'Журнал событий заполнен — новые события не принимаются');
      return;
    }
    final d = await showEventDialog(context, now: c.now, goals: c.goalChoices(), processes: c.processes, presetKind: LifeEventKind.milestone);
    if (d == null || !mounted) return;
    final id = c.addEvent(
      title: d.title,
      dimensions: d.dimensions,
      kind: d.kind,
      at: d.at,
      note: d.note,
      cost: d.cost,
      goalIds: d.goalIds,
      processIds: d.processIds,
    );
    showToast(context, id == null ? 'Веха не сохранена: проверьте данные' : 'Веха зафиксирована');
  }

  void _openMilestones() =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventsScreen(controller: c, kind: LifeEventKind.milestone)));

  Future<void> _addNewGoalDialog() => showNewGoalDialog(context, c);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Разум', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w600, letterSpacing: -0.8))),
          const SizedBox(height: 2),
          const Text('Цели, вехи, связи', style: TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 20),
          AdaptivePair(
            spacing: 8,
            children: [
              if (c.isShown(Sections.graph))
                OutlinedButton.icon(
                  key: const ValueKey('open_graph'),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => GraphScreen(controller: c))),
                  icon: const Icon(Icons.hub_outlined, size: 18),
                  label: const Text('Граф связей'),
                ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProcessesScreen(controller: c))),
                icon: const Icon(Icons.autorenew, size: 18),
                label: const Text('Процессы'),
              ),
            ],
          ),
          if (c.isShown(Sections.experiments)) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('open_experiments'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExperimentsScreen(controller: c))),
                icon: const Icon(Icons.science_outlined, size: 18),
                label: const Text('Эксперименты'),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: Text('Цели', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              IconButton(tooltip: 'Новая цель', onPressed: _addNewGoalDialog, icon: const Icon(Icons.add_circle_outline, color: AppColors.text, size: 26)),
            ],
          ),
          const SizedBox(height: 12),
          for (final goal in c.goals)
            if (!goal.isClosed) GoalCard(key: ValueKey(goal.id), controller: c, goal: goal),
          if (c.goals.any((g) => g.isClosed)) ClosedGoals(controller: c),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: Text('Вехи', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
              IconButton(tooltip: 'Новая веха', onPressed: _addMilestone, icon: const Icon(Icons.add_circle_outline, color: AppColors.text, size: 26)),
            ],
          ),
          const SizedBox(height: 10),
          if (c.milestones.isEmpty)
            const Text('Вех пока нет. Веха — событие-результат: «пробежал 10 км», «закрыл кредит». Достигнутые цели записываются сами.',
                style: TextStyle(color: AppColors.muted, fontSize: 13)),
          for (final e in c.milestones.take(5))
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: tileDecoration(radius: AppRadii.card),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.raised, borderRadius: BorderRadius.circular(AppRadii.small)),
                    child: Icon(e.goalIds.isEmpty ? Icons.stars : Icons.verified, color: dimensionColor(e.dimensions.first), size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('${e.dimensions.map((d) => LifeDimension.labels[d]).join(' + ')} • ${fmtDate(e.at)}',
                            style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (c.milestones.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const ValueKey('all_milestones'),
                onPressed: _openMilestones,
                child: Text(c.milestones.length > 5 ? 'Все вехи (${c.milestones.length})' : 'Править и отменять — в журнале вех'),
              ),
            ),
        ],
      ),
    );
  }
}
