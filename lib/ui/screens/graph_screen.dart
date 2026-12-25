import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/graph_stats.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../models/models.dart';
import '../../state/app_controller.dart';
import '../painters/graph_painter.dart';
import '../widgets/graph_panels.dart';
import '../widgets/section_header.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';

/// Фильтр по измерению → какие сферы узлов он показывает.
Map<String, String> get _filters => {'all': tr.all, 'body': tr.dimBody, 'mind': tr.dimMind, 'material': tr.dimMaterial};
const _filterCategories = {
  'body': {'gym', 'health'},
  'mind': {'mind'},
  'material': {'wealth'},
};

/// Граф связей: зум и панорама (щипок / перетаскивание пустого места), перетаскивание узлов,
/// правка узлов и связей, типы и сила связей, анализ влияния.
class GraphScreen extends StatefulWidget {
  final AppController controller;
  const GraphScreen({super.key, required this.controller});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  AppController get c => widget.controller;

  final TransformationController _tc = TransformationController();
  String? _selectedNodeId;
  String? _selectedEdgeKey;
  String _filter = 'all';

  // Перетаскивание узла идёт через сырые события указателя (Listener), а не через pan-жест:
  // иначе жест «съедал» бы перетаскивание пустого места, которым InteractiveViewer двигает холст.
  String? _dragNodeId;
  bool _nodeTouched = false; // пока палец на узле, панорама/зум холста отключены
  int _pointers = 0;

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  double get _zoom => _tc.value.getMaxScaleOnAxis();

  Offset _posOf(GraphNode n, Size size) => Offset(n.position.dx * size.width, n.position.dy * size.height);

  GraphNode? _hitNode(Offset pos, Size size) {
    GraphNode? best;
    double bestDist = clampD(32 / _zoom, 18, 44);
    for (final n in c.graphNodes) {
      final d = (_posOf(n, size) - pos).distance;
      if (d < bestDist) {
        bestDist = d;
        best = n;
      }
    }
    return best;
  }

  GraphEdge? _hitEdge(Offset pos, Size size) {
    final nodes = {for (final n in c.graphNodes) n.id: n};
    GraphEdge? best;
    double bestDist = clampD(20 / _zoom, 12, 28);
    for (final e in c.graphEdges) {
      final a = nodes[e.fromId], b = nodes[e.toId];
      if (a == null || b == null) continue;
      final d = (((_posOf(a, size) + _posOf(b, size)) / 2) - pos).distance;
      if (d < bestDist) {
        bestDist = d;
        best = e;
      }
    }
    return best;
  }

  void _clearSelection() => setState(() {
        _selectedNodeId = null;
        _selectedEdgeKey = null;
      });

  void _onTap(Offset pos, Size size) {
    final n = _hitNode(pos, size);
    if (n != null) {
      setState(() {
        _selectedNodeId = n.id;
        _selectedEdgeKey = null;
      });
      return;
    }
    final e = _hitEdge(pos, size);
    if (e != null) {
      setState(() {
        _selectedEdgeKey = e.key;
        _selectedNodeId = null;
      });
      return;
    }
    _clearSelection();
  }

  void _onPointerDown(PointerDownEvent e, Size size) {
    _pointers++;
    if (_pointers > 1) {
      // второй палец — это зум; перетаскивание узла отменяем
      _dragNodeId = null;
      if (_nodeTouched) setState(() => _nodeTouched = false);
      return;
    }
    final n = _hitNode(e.localPosition, size);
    if (n != null) {
      setState(() {
        _dragNodeId = n.id;
        _nodeTouched = true;
        _selectedNodeId = n.id;
        _selectedEdgeKey = null;
      });
    }
  }

  void _onPointerMove(PointerMoveEvent e, Size size) {
    final id = _dragNodeId;
    if (id == null || _pointers != 1) return;
    final n = c.nodeById(id);
    if (n == null) return;
    // e.delta уже в координатах холста (с учётом зума), поэтому делим только на размер
    c.moveNode(id, Offset(n.position.dx + e.delta.dx / size.width, n.position.dy + e.delta.dy / size.height));
  }

  void _onPointerEnd() {
    _pointers = max(0, _pointers - 1);
    if (_pointers == 0) {
      if (_dragNodeId != null) c.endMove();
      _dragNodeId = null;
      if (_nodeTouched) setState(() => _nodeTouched = false);
    }
  }

  // ---------------- диалоги ----------------

  void _fromEntities() {
    if (c.processes.isEmpty && c.goals.isEmpty) return showToast(context, tr.graphNothingToBuild);
    final r = c.graphFromEntities();
    showToast(context, r.nodes == 0 && r.edges == 0 ? tr.allOnGraph : tr.nodesAdded(r.nodes, r.edges));
  }

  // ---------------- построение ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(tr.secGraph),
        backgroundColor: AppColors.panel,
        elevation: 0,
        actions: [
          // словами: по значкам «собрать» и «связать» не угадать
          PopupMenuButton<VoidCallback>(
            key: const ValueKey('graph_menu'),
            icon: const Icon(Icons.more_vert),
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              PopupMenuItem(key: const ValueKey('graph_from_entities'), value: _fromEntities, child: Text(tr.buildFromProcesses)),
              PopupMenuItem(key: const ValueKey('graph_add_node'), value: () => showAddNodeDialog(context, c), child: Text(tr.nodeAdd)),
              PopupMenuItem(key: const ValueKey('graph_add_edge'), value: () => showAddEdgeDialog(context, c, _selectedNodeId), child: Text(tr.linkNodesShort)),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(listenable: c, builder: (context, _) => _content()),
    );
  }

  Widget _content() {
    // выбранный объект мог быть удалён
    final node = c.nodeById(_selectedNodeId);
    final edge = c.graphEdges.where((e) => e.key == _selectedEdgeKey).firstOrNull;
    final isolated = isolatedNodeIds(c.graphNodes, c.graphEdges);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c.graphNodes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              [
                tr.nodesCount(c.graphNodes.length),
                tr.linksCount(c.graphEdges.length),
                if (isolated.isNotEmpty) tr.withoutLinks(isolated.length),
              ].join(' · '),
              key: const ValueKey('graph_counts'),
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
        if (c.graphNodes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: FilterRow<String>(options: _filters, value: _filter, keyPrefix: 'graph_filter', onChanged: (v) => setState(() => _filter = v)),
          ),
        Expanded(child: _canvas(isolated)),
        if (c.graphNodes.isNotEmpty && node == null && edge == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              tr.graphLegend,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ),
        if (node != null)
          GraphNodePanel(
            controller: c,
            node: node,
            onClose: _clearSelection,
            onSelectEdge: (key) => setState(() {
              _selectedEdgeKey = key;
              _selectedNodeId = null;
            }),
          ),
        if (edge != null) GraphEdgePanel(controller: c, edge: edge, onClose: _clearSelection),
      ],
    );
  }

  Widget _canvas(Set<String> isolated) {
    if (c.graphNodes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr.graphEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.black),
                onPressed: _fromEntities,
                child: Text(tr.buildFromProcesses),
              ),
              TextButton(onPressed: () => showAddNodeDialog(context, c), child: Text(tr.nodeAddManually)),
            ],
          ),
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: tileDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.tile),
        child: LayoutBuilder(
          builder: (ctx, box) {
            final size = Size(box.maxWidth, box.maxHeight);
            final degree = weightedDegree(c.graphNodes, c.graphEdges);
            return Stack(
              children: [
                InteractiveViewer(
                  transformationController: _tc,
                  minScale: 0.6,
                  maxScale: 4,
                  boundaryMargin: const EdgeInsets.all(160),
                  panEnabled: !_nodeTouched,
                  scaleEnabled: !_nodeTouched,
                  child: SizedBox(
                    width: size.width,
                    height: size.height,
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (e) => _onPointerDown(e, size),
                      onPointerMove: (e) => _onPointerMove(e, size),
                      onPointerUp: (_) => _onPointerEnd(),
                      onPointerCancel: (_) => _onPointerEnd(),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        // для программы чтения экрана нажатие — по узлам из semanticsBuilder, а не по холсту целиком
                        excludeFromSemantics: true,
                        onTapUp: (d) => _onTap(d.localPosition, size),
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: size,
                            painter: LifeGraphPainter(
                              nodes: c.graphNodes,
                              edges: c.graphEdges,
                              degree: degree,
                              isolated: isolated,
                              selectedNodeId: _selectedNodeId,
                              selectedEdgeKey: _selectedEdgeKey,
                              visibleCategories: _filterCategories[_filter],
                              semanticLabels: {
                                for (final n in c.graphNodes)
                                  n.id: '${n.label}. ${isolated.contains(n.id) ? tr.noLinksCap : tr.linksCount(c.graphEdges.where((e) => e.fromId == n.id || e.toId == n.id).length)}',
                              },
                              onSelect: (id) => setState(() {
                                _selectedNodeId = id;
                                _selectedEdgeKey = null;
                              }),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Column(
                    children: [
                      _canvasButton(Icons.donut_large_outlined, tr.arrangeInCircle, () {
                        final before = c.autoLayoutRadial();
                        _tc.value = Matrix4.identity();
                        if (before.isNotEmpty) showToast(context, tr.arrangedInCircle, action: tr.undo, onAction: () => c.restoreLayout(before));
                      }),
                      const SizedBox(height: 8),
                      _canvasButton(Icons.center_focus_strong_outlined, tr.resetZoom, () => _tc.value = Matrix4.identity()),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _canvasButton(IconData icon, String tooltip, VoidCallback onTap) => Material(
        color: AppColors.raised,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          icon: Icon(icon, size: 18, color: AppColors.text),
          tooltip: tooltip,
          onPressed: onTap,
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          padding: EdgeInsets.zero,
        ),
      );

}
