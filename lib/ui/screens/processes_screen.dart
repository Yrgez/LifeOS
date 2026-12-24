import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../../models/life_process.dart';
import '../../state/app_controller.dart';
import '../widgets/process_ui.dart';
import '../widgets/section_header.dart';
import 'events_screen.dart';
import '../../l10n/l10n.dart';

/// Процессы жизни: идущие и на паузе сверху, завершённые и прекращённые — ниже (история не прячется).
class ProcessesScreen extends StatefulWidget {
  final AppController controller;
  const ProcessesScreen({super.key, required this.controller});

  @override
  State<ProcessesScreen> createState() => _ProcessesScreenState();
}

class _ProcessesScreenState extends State<ProcessesScreen> {
  AppController get c => widget.controller;
  String? _dimension;

  void _open(LifeProcess p) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => EventsScreen(controller: c, processId: p.id)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr.processes),
        backgroundColor: AppColors.panel,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add_process'),
        icon: const Icon(Icons.add),
        label: Text(tr.process, style: const TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => showProcessSheet(context, c),
      ),
      body: ListenableBuilder(listenable: c, builder: (context, _) => _content()),
    );
  }

  Widget _content() {
    final list = [for (final p in c.processes) if (_dimension == null || p.touches(_dimension!)) p];
    final open = [for (final p in list) if (p.isOpen) p];
    final closed = [for (final p in list) if (!p.isOpen) p]..sort((a, b) => b.endedAt!.compareTo(a.endedAt!));
    Widget card(LifeProcess p) => ProcessCard(key: ValueKey(p.id), process: p, activity: c.processActivityOf(p.id), onTap: () => _open(p));
    Widget section(String t) => Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 8),
          child: Text(t, style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        DimensionFilter(value: _dimension, onChanged: (d) => setState(() => _dimension = d)),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              tr.processesEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
        if (open.isNotEmpty) ...[section(tr.activeAndPausedCaps), for (final p in open) card(p)],
        if (closed.isNotEmpty) ...[section(tr.finishedCaps), for (final p in closed) card(p)],
      ],
    );
  }
}
