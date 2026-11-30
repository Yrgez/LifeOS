import 'package:material_ui/material_ui.dart';

import '../../core/graph_stats.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../state/app_controller.dart';
import '../screens/events_screen.dart';
import 'confirm_dialog.dart';
import 'form_dialog.dart';
import 'toast.dart';

/// Сферы узлов (хранятся как есть) — показываются через измерения жизни.
Map<String, String> get graphSphereNames => {
      'mind': tr.sphereMind,
      'wealth': tr.sphereWealth,
      'gym': tr.sphereGym,
      'health': tr.sphereHealth,
    };

Map<String, String> get _weightNames => {'1': tr.strengthWeak, '2': tr.strengthMedium, '3': tr.strengthStrong};

// ---------------- диалоги узлов и связей ----------------

/// Варианты связи узла: процессы и цели (уже связанные с другим узлом не предлагаются).
Map<String, String> _refOptions(AppController c, {GraphNode? node}) {
  bool free(NodeRef r) => c.nodeForRef(r) == null || c.nodeForRef(r)!.id == node?.id;
  return {
    '': tr.notLinked,
    for (final p in c.processes)
      if (free(NodeRef(NodeRef.process, p.id))) 'process:${p.id}': tr.processTitle(p.title),
    for (final g in c.goalChoices([node?.ref?.id]))
      if (free(NodeRef(NodeRef.goal, g.id))) 'goal:${g.id}': tr.goalTitle(g.title),
    // связь с удалённой сущностью остаётся выбранной, пока её не сменят явно
    if (node?.ref != null && c.refTitle(node!.ref!) == null) _refKey(node.ref): tr.labelDeleted(node.label),
  };
}

NodeRef? _parseRef(String v) {
  final i = v.indexOf(':');
  return i < 0 ? null : NodeRef(v.substring(0, i), v.substring(i + 1));
}

String _refKey(NodeRef? r) => r == null ? '' : '${r.type}:${r.id}';

/// Новый узел: свободный (название и сфера) или связанный с процессом / целью (подпись — из данных).
Future<void> showAddNodeDialog(BuildContext context, AppController c) async {
  final refs = _refOptions(c);
  final r = await showFormDialog(
    context,
    title: tr.nodeCreate,
    actionLabel: tr.create,
    accent: AppColors.accent,
    actionTextColor: Colors.black,
    fields: [
      if (refs.length > 1) FieldSpec('ref', tr.linkToProcessOrGoal, initial: '', options: refs),
      FieldSpec('title', tr.nodeName, help: tr.nodeNameFromLink),
      FieldSpec('cat', tr.lifeSphere, initial: 'mind', options: graphSphereNames),
    ],
    validate: (v) => v['title']!.isNotEmpty || (v['ref'] ?? '').isNotEmpty,
  );
  if (r == null) return;
  final ref = _parseRef(r['ref'] ?? '');
  if (ref != null) {
    c.addNodeFor(ref);
  } else {
    c.addNode(r['title']!, r['cat']!);
  }
}

Future<void> showEditNodeDialog(BuildContext context, AppController c, GraphNode n) async {
  final r = await showFormDialog(
    context,
    title: tr.nodeEdit,
    actionLabel: tr.save,
    accent: AppColors.accent,
    actionTextColor: Colors.black,
    fields: [
      // подписи «живых» и связанных узлов подставляются из данных — переименовать их нельзя
      if (n.ref == null) FieldSpec('title', tr.nodeName, initial: n.label),
      FieldSpec('ref', tr.linkToProcessOrGoalShort, initial: _refKey(n.ref), options: _refOptions(c, node: n)),
      FieldSpec('cat', tr.lifeSphere, initial: n.category, options: graphSphereNames),
    ],
    validate: (v) => n.ref != null || v['title']!.isNotEmpty,
  );
  if (r == null) return;
  c.updateNode(n.id, label: n.ref != null ? null : r['title'], category: r['cat']);
  if (r['ref'] != _refKey(n.ref)) c.linkNode(n.id, _parseRef(r['ref'] ?? ''));
}

/// Новая связь; [fromId] — выбранный узел (начало связи).
Future<void> showAddEdgeDialog(BuildContext context, AppController c, [String? fromId]) async {
  if (c.graphNodes.length < 2) return;
  final from = c.nodeById(fromId)?.id ?? c.graphNodes.first.id;
  final to = c.graphNodes.firstWhere((n) => n.id != from).id;
  final options = {for (final n in c.graphNodes) n.id: n.label};

  final r = await showFormDialog(
    context,
    title: tr.linkNodes,
    actionLabel: tr.connect,
    accent: AppColors.accent,
    actionTextColor: Colors.black,
    fields: [
      FieldSpec('from', tr.from, initial: from, options: options),
      FieldSpec('to', tr.to, initial: to, options: options),
      FieldSpec('kind', tr.linkType, initial: EdgeKind.related, options: {
        EdgeKind.related: tr.linkRelatedOpt,
        EdgeKind.supports: tr.linkSupportsOpt,
        EdgeKind.conflicts: tr.linkConflictsOpt,
      }),
      FieldSpec('w', tr.linkStrength, initial: '1', options: _weightNames),
    ],
    validate: (v) => v['from'] != v['to'],
  );
  if (r == null || !context.mounted) return;
  final ok = c.addEdge(r['from']!, r['to']!, kind: r['kind']!, weight: int.parse(r['w']!));
  if (!ok) showToast(context, tr.nodesAlreadyLinked);
}

// ---------------- панели выбранного узла и связи ----------------

class _Panel extends StatelessWidget {
  final String title;
  final Color? dot;
  final VoidCallback onClose;
  final List<Widget> children;
  const _Panel({required this.title, this.dot, required this.onClose, required this.children});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
        decoration: tileDecoration(),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (dot != null) ...[
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: Text(title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                  IconButton(tooltip: tr.close, icon: const Icon(Icons.close, color: AppColors.muted, size: 20), onPressed: onClose),
                ],
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Выбранный узел: сфера, связь с процессом / целью, связи (нажатие выбирает связь), куда ведёт цепочка, действия.
class GraphNodePanel extends StatelessWidget {
  final AppController controller;
  final GraphNode node;
  final VoidCallback onClose;
  final ValueChanged<String> onSelectEdge;
  const GraphNodePanel({super.key, required this.controller, required this.node, required this.onClose, required this.onSelectEdge});

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmDialog(context, title: tr.nodeDeleteQ, message: tr.nodeDeleteMsg(node.label), confirmLabel: tr.delete, danger: true);
    if (!ok || !context.mounted) return;
    controller.deleteNode(node.id);
    onClose();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final links = linksOf(node.id, c.graphNodes, c.graphEdges);
    final reach = downstream(node.id, c.graphEdges);
    final reachNames = [for (final id in reach) if (c.nodeById(id) != null) c.nodeById(id)!.label];
    return _Panel(
      title: node.label,
      dot: node.color,
      onClose: onClose,
      children: [
        Text(graphSphereNames[node.category] ?? node.category, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        if (node.ref != null) _RefLine(controller: c, ref: node.ref!),
        const SizedBox(height: 10),
        if (links.isEmpty)
          Text(tr.noLinks, style: const TextStyle(color: AppColors.muted, fontSize: 13))
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final l in links)
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    '${EdgeKind.isDirected(l.edge.kind) ? (l.outgoing ? '→ ' : '← ') : '— '}'
                    '${l.edge.kind == EdgeKind.conflicts ? tr.hindersPrefix : ''}${l.other.label}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  onPressed: () => onSelectEdge(l.edge.key),
                ),
            ],
          ),
        if (reachNames.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            tr.chainLeadsTo(reachNames.length, reachNames.take(4).join(', '), reachNames.length > 4 ? '…' : ''),
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            // на узком экране или с крупным шрифтом кнопки переносятся, а не вылезают за край
            Expanded(
              child: Wrap(
                children: [
                  TextButton.icon(onPressed: () => showAddEdgeDialog(context, c, node.id), icon: const Icon(Icons.link, size: 18), label: Text(tr.link)),
                  TextButton.icon(onPressed: () => showEditNodeDialog(context, c, node), icon: const Icon(Icons.edit_outlined, size: 18), label: Text(tr.edit)),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('graph_delete_node'),
              tooltip: tr.nodeDelete,
              onPressed: () => _delete(context),
              icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.muted),
            ),
          ],
        ),
      ],
    );
  }
}

/// Строка связи узла: что это за сущность, переход к ней, или пометка, что она удалена.
class _RefLine extends StatelessWidget {
  final AppController controller;
  final NodeRef ref;
  const _RefLine({required this.controller, required this.ref});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final title = c.refTitle(ref);
    final kind = ref.type == NodeRef.process ? tr.process : tr.goal;
    if (title == null) {
      return Text(tr.entityDeleted(kind), style: const TextStyle(color: AppColors.muted, fontSize: 13));
    }
    final open = ref.type == NodeRef.process ? EventsScreen(controller: c, processId: ref.id) : EventsScreen(controller: c, goalId: ref.id);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const ValueKey('node_ref_open'),
        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => open)),
        icon: Icon(ref.type == NodeRef.process ? Icons.autorenew : Icons.flag_outlined, size: 16),
        label: Text(tr.entityEventsResources(kind), style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}

/// Выбранная связь: подтверждение журналами, тип, сила, удаление.
class GraphEdgePanel extends StatelessWidget {
  final AppController controller;
  final GraphEdge edge;
  final VoidCallback onClose;
  const GraphEdgePanel({super.key, required this.controller, required this.edge, required this.onClose});

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmDialog(context, title: tr.linkDeleteQ, message: tr.nodesStay, confirmLabel: tr.delete, danger: true);
    if (!ok || !context.mounted) return;
    controller.removeEdge(edge.key);
    onClose();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final from = c.nodeById(edge.fromId)?.label ?? '?';
    final to = c.nodeById(edge.toId)?.label ?? '?';
    final arrow = EdgeKind.isDirected(edge.kind) ? '→' : '—';
    return _Panel(
      title: '$from $arrow $to',
      onClose: onClose,
      children: [
        if (c.edgeEvidence(edge) case final ev?)
          Text(tr.fromLog(ev), key: const ValueKey('edge_evidence'), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 12),
        Text(tr.linkTypeCaps, style: AppText.caption),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final k in EdgeKind.labels.entries)
              ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Text(k.value),
                selected: edge.kind == k.key,
                onSelected: (_) => c.updateEdge(edge.key, kind: k.key),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(tr.linkStrengthCaps, style: AppText.caption),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final w in _weightNames.entries)
              ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Text(w.value),
                selected: edge.weight == int.parse(w.key),
                onSelected: (_) => c.updateEdge(edge.key, weight: int.parse(w.key)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          onPressed: () => _delete(context),
          icon: const Icon(Icons.link_off, size: 18, color: AppColors.muted),
          label: Text(tr.linkDelete, style: const TextStyle(color: AppColors.muted)),
        ),
      ],
    );
  }
}
