part of '../app_controller.dart';

/// Граф связей: узлы и связи, их связь с процессами и целями (`NodeRef`), подтверждение связи журналами.
extension GraphOps on AppController {
  bool addNode(String title, String category) {
    final t = title.trim();
    if (t.isEmpty) return _reject('addNode', 't.isEmpty');
    _commit(() {
      _d.graphNodes.add(GraphNode(
        id: _newId('node_'),
        label: t,
        category: category,
        // небольшой разброс, чтобы новые узлы не слипались в одну точку
        position: Offset(0.5 + (_random.nextDouble() - 0.5) * 0.3, 0.5 + (_random.nextDouble() - 0.5) * 0.3),
      ));
    });
    return true;
  }

  bool addEdge(String a, String b, {String kind = EdgeKind.related, int weight = 1}) {
    if (a == b) return _reject('addEdge', 'a == b');
    if (nodeById(a) == null) return _reject('addEdge', 'nodeById(a) == null');
    if (nodeById(b) == null) return _reject('addEdge', 'nodeById(b) == null');
    if (!EdgeKind.isValid(kind)) return _reject('addEdge', '!EdgeKind.isValid(kind)');
    final exists = _d.graphEdges.any((e) => (e.fromId == a && e.toId == b) || (e.fromId == b && e.toId == a));
    if (exists) return _reject('addEdge', 'exists');
    _commit(() => _d.graphEdges.add(GraphEdge(a, b, kind: kind, weight: clampI(weight, 1, 3))));
    return true;
  }

  /// Меняет тип и/или силу связи. Направление (from→to) не меняется.
  bool updateEdge(String key, {String? kind, int? weight}) {
    final i = _d.graphEdges.indexWhere((e) => e.key == key);
    if (i < 0) return _reject('updateEdge', 'i < 0');
    if (kind != null && !EdgeKind.isValid(kind)) return _reject('updateEdge', 'kind != null && !EdgeKind.isValid(kind)');
    _commit(() => _d.graphEdges[i] = _d.graphEdges[i].copyWith(kind: kind, weight: weight == null ? null : clampI(weight, 1, 3)));
    return true;
  }

  bool removeEdge(String key) {
    if (!_d.graphEdges.any((e) => e.key == key)) return _reject('removeEdge', '!_d.graphEdges.any((e) => e.key == key)');
    _commit(() => _d.graphEdges.removeWhere((e) => e.key == key));
    return true;
  }

  /// Переименовать узел / сменить сферу (цвет следует за сферой). Подпись связанного узла берётся из сущности.
  bool updateNode(String id, {String? label, String? category}) {
    final n = nodeById(id);
    if (n == null) return _reject('updateNode', 'n == null');
    final newLabel = label?.trim();
    if (newLabel != null && newLabel.isEmpty) return _reject('updateNode', 'newLabel != null && newLabel.isEmpty');
    _commit(() {
      // подпись связанного узла берётся из процесса или цели
      if (newLabel != null && !_refExists(n.ref)) n.label = newLabel;
      if (category != null && category != n.category) {
        n.category = category;
        n.argb = nodeArgbFor(category); // цвет следует за сферой
      }
    });
    return true;
  }

  // ---------------- граф: связь с процессами и целями ----------------

  bool _refExists(NodeRef? r) => r != null && refTitle(r) != null;

  /// Название процесса или цели по ссылке; null — сущность удалена (узел хранит последнее название).
  String? refTitle(NodeRef r) => switch (r.type) {
        NodeRef.process => processById(r.id)?.title,
        _ => _goal(r.id)?.title,
      };

  /// Узел, уже связанный с этой сущностью (одна сущность — один узел).
  GraphNode? nodeForRef(NodeRef r) {
    for (final n in _d.graphNodes) {
      if (n.ref == r) return n;
    }
    return null;
  }

  /// Сфера графа по измерению: тело → «gym», материальное → «wealth», разум → «mind».
  String _categoryFor(NodeRef r) {
    final dims = r.type == NodeRef.process ? (processById(r.id)?.dimensions ?? const []) : goalFactOf(r.id).dimensions;
    if (dims.isEmpty) return 'mind';
    return switch (dims.first) { LifeDimension.body => 'gym', LifeDimension.material => 'wealth', _ => 'mind' };
  }

  /// Связывает узел с процессом или целью ([ref] = null снимает связь).
  bool linkNode(String nodeId, NodeRef? ref) {
    final n = nodeById(nodeId);
    if (n == null) return _reject('linkNode', 'n == null');
    if (ref != null) {
      final title = refTitle(ref);
      final taken = nodeForRef(ref);
      if (title == null) return _reject('linkNode', 'title == null');
      if (taken != null && taken.id != nodeId) return _reject('linkNode', 'taken != null && taken.id != nodeId');
    }
    _commit(() => n.ref = ref); // подпись подставит _syncDerived
    return true;
  }

  /// Новый узел для процесса или цели. Возвращает id узла (существующего, если уже есть) или null.
  String? addNodeFor(NodeRef ref) {
    final existing = nodeForRef(ref);
    if (existing != null) return existing.id;
    final title = refTitle(ref);
    if (title == null) return _rejectNull('addNodeFor', 'title == null');
    if (!addNode(title, _categoryFor(ref))) return _rejectNull('addNodeFor', '!addNode(title, _categoryFor(ref))');
    final n = _d.graphNodes.last;
    _commit(() => n.ref = ref);
    return n.id;
  }

  /// Собирает граф из того, что уже есть в жизни: узел на каждый процесс (кроме прекращённых) и цель,
  /// связь «процесс → цель», если процесс указан для цели. Уже нарисованное не трогает, дубликатов не создаёт.
  ({int nodes, int edges}) graphFromEntities() {
    final before = _d.graphNodes.toSet();
    for (final p in _d.processes) {
      if (p.status != ProcessStatus.stopped) addNodeFor(NodeRef(NodeRef.process, p.id));
    }
    for (final g in _d.goals) {
      addNodeFor(NodeRef(NodeRef.goal, g.id));
    }
    var edges = 0;
    for (final p in _d.processes) {
      final from = nodeForRef(NodeRef(NodeRef.process, p.id));
      if (from == null) continue;
      for (final gid in p.goalIds) {
        final to = nodeForRef(NodeRef(NodeRef.goal, gid));
        if (to != null && addEdge(from.id, to.id, kind: EdgeKind.supports)) edges++;
      }
    }
    final added = [for (final n in _d.graphNodes) if (!before.contains(n)) n];
    if (added.isNotEmpty) _commit(() => _layoutInCircle(added)); // новые — сразу по кругу, а не кучей; расставленное человеком не трогаем
    return (nodes: added.length, edges: edges);
  }

  /// Чем подтверждается связь в журналах — для связей между процессами и целями. null — узлы не связаны
  /// с сущностями (связь нарисована человеком, данных о ней нет).
  String? edgeEvidence(GraphEdge e) {
    final a = nodeById(e.fromId)?.ref, b = nodeById(e.toId)?.ref;
    if (a == null || b == null) return null;
    bool touches(LifeEvent ev, NodeRef r) => r.type == NodeRef.process ? ev.processIds.contains(r.id) : ev.goalIds.contains(r.id);
    final both = events.where((ev) => !ev.isSummary && touches(ev, a) && touches(ev, b)).length;
    final parts = <String>[];
    final p = a.type == NodeRef.process ? a : (b.type == NodeRef.process ? b : null);
    final g = a.type == NodeRef.goal ? a : (b.type == NodeRef.goal ? b : null);
    if (p != null && g != null && (processById(p.id)?.goalIds.contains(g.id) ?? false)) parts.add(tr.linkProcessServesGoal);
    parts.add(both == 0 ? tr.linkNoSharedEvents : tr.linkSharedEvents(both));
    return parts.join(' · ');
  }

  void deleteNode(String id) => _commit(() {
        _d.graphNodes.removeWhere((n) => n.id == id);
        _d.graphEdges.removeWhere((e) => e.fromId == id || e.toId == id);
      });

  /// Перетаскивание: без записи на диск на каждый кадр — вызывайте [endMove] по окончании жеста.
  void moveNode(String id, Offset fractionalPos) {
    final n = nodeById(id);
    if (n == null) return _rejectVoid('moveNode', 'n == null');
    n.position = Offset(clampD(fractionalPos.dx, 0.05, 0.95), clampD(fractionalPos.dy, 0.05, 0.95));
    _notify();
  }

  void endMove() => _scheduleSave();

  /// Расставить все узлы по кругу. Возвращает прежние места — для «Отменить» ([restoreLayout]).
  Map<String, Offset> autoLayoutRadial() {
    final before = {for (final n in _d.graphNodes) n.id: n.position};
    if (before.isNotEmpty) _commit(() => _layoutInCircle(_d.graphNodes));
    return before;
  }

  /// Вернуть узлы на места [places]; добавленные позже остаются, где стоят.
  void restoreLayout(Map<String, Offset> places) => _commit(() {
        for (final n in _d.graphNodes) {
          n.position = places[n.id] ?? n.position;
        }
      });

  static void _layoutInCircle(List<GraphNode> nodes) {
    for (final (i, n) in nodes.indexed) {
      final angle = 2 * pi * i / nodes.length - pi / 2;
      n.position = Offset(0.5 + cos(angle) * 0.36, 0.5 + sin(angle) * 0.36);
    }
  }
}
