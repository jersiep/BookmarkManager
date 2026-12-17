import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/graph_models.dart';
import '../utils/url_utils.dart';
import 'workspace_cleanup_service.dart';

class WorkspaceGraphService {
  const WorkspaceGraphService();

  static String collectionNodeId(String collectionId) => 'col:$collectionId';
  static String itemNodeId(String itemId) => 'item:$itemId';
  static String sectionNodeId(BookmarkSection section) => 'sec_${section.name}';

  WorkspaceGraph buildGraph({
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
    required bool youtubeEnabled,
    required bool chromeEnabled,
    GraphFilterOptions options = const GraphFilterOptions(),
    String? expandedCollectionId,
    int maxExpandedItems = 60,
    String rootLabel = 'Bookmarks',
    String searchQuery = '',
  }) {
    final activeSections = <BookmarkSection>[
      if (youtubeEnabled &&
          (options.sectionFilter == GraphSectionFilter.all ||
              options.sectionFilter == GraphSectionFilter.youtube))
        BookmarkSection.youtube,
      if (chromeEnabled &&
          (options.sectionFilter == GraphSectionFilter.all ||
              options.sectionFilter == GraphSectionFilter.chrome))
        BookmarkSection.chrome,
    ];

    if (activeSections.isEmpty) {
      return WorkspaceGraph.empty;
    }

    final activeSet = activeSections.toSet();
    final filteredCollections =
        collections.where((c) => activeSet.contains(c.section)).toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final query = searchQuery.trim().toLowerCase();
    final filteredItems = items
        .where((i) => activeSet.contains(i.section))
        .toList();
    final itemCountByCollection = <String, int>{};
    for (final item in filteredItems) {
      itemCountByCollection[item.collectionId] =
          (itemCountByCollection[item.collectionId] ?? 0) + 1;
    }
    if (query.isNotEmpty) {
      final byId = {for (final c in filteredCollections) c.id: c};
      final keep = <String>{};
      void keepPath(String? id) {
        while (id != null && keep.add(id)) {
          id = byId[id]?.parentId;
        }
      }

      for (final c in filteredCollections) {
        if (c.title.toLowerCase().contains(query)) keepPath(c.id);
      }
      filteredItems.retainWhere((i) {
        final match =
            i.title.toLowerCase().contains(query) ||
            i.subtitle.toLowerCase().contains(query) ||
            i.url.toLowerCase().contains(query);
        if (match) keepPath(i.collectionId);
        return match || i.collectionId == expandedCollectionId;
      });
      filteredCollections.retainWhere((c) => keep.contains(c.id));
      activeSections.retainWhere(
        (s) => filteredCollections.any((c) => c.section == s),
      );
    }
    final showItems = options.showItems || query.isNotEmpty;
    final visibleItems = showItems
        ? filteredItems
        : filteredItems
              .where((i) => i.collectionId == expandedCollectionId)
              .toList();
    visibleItems.sort((a, b) => a.order.compareTo(b.order));

    if (filteredCollections.isEmpty && filteredItems.isEmpty) {
      return WorkspaceGraph.empty;
    }

    final hasCombinedRoot = activeSections.length > 1;
    final budget = math.max(1, options.maxNodes);

    final rawNodes = <GraphNode>[];
    final edges = <GraphEdge>[];
    final includedCollectionIds = <String>{};

    if (hasCombinedRoot && rawNodes.length < budget) {
      rawNodes.add(
        GraphNode(
          id: 'root',
          label: rootLabel,
          subtitle: '${filteredCollections.length} / ${filteredItems.length}',
          kind: GraphNodeKind.root,
          depth: 0,
        ),
      );
    }

    final sectionDepth = hasCombinedRoot ? 1 : 0;
    for (final sec in activeSections) {
      if (rawNodes.length >= budget) break;
      final secId = sectionNodeId(sec);
      final secCols = filteredCollections.where((c) => c.section == sec).length;
      final secItems = filteredItems.where((i) => i.section == sec).length;
      rawNodes.add(
        GraphNode(
          id: secId,
          label: sec == BookmarkSection.youtube ? 'YouTube' : 'Chrome',
          subtitle: '$secCols • $secItems',
          kind: GraphNodeKind.section,
          section: sec,
          parentId: hasCombinedRoot ? 'root' : null,
          depth: sectionDepth,
        ),
      );
      if (hasCombinedRoot) {
        edges.add(
          GraphEdge(
            sourceId: 'root',
            targetId: secId,
            kind: GraphEdgeKind.hierarchy,
          ),
        );
      }
    }

    final colById = <String, BookmarkCollection>{
      for (final c in filteredCollections) c.id: c,
    };
    final depthCache = <String, int>{};

    int collectionDepth(String id) {
      final cached = depthCache[id];
      if (cached != null) return cached;
      var depth = sectionDepth + 1;
      var currentParent = colById[id]?.parentId;
      final seen = <String>{id};
      while (currentParent != null &&
          colById.containsKey(currentParent) &&
          seen.add(currentParent)) {
        depth++;
        currentParent = colById[currentParent]?.parentId;
      }
      depthCache[id] = depth;
      return depth;
    }

    // Add collections breadth-first by depth so parent folders are always added before children.
    final sortedCollections = List<BookmarkCollection>.from(filteredCollections)
      ..sort((a, b) {
        final dCmp = collectionDepth(a.id).compareTo(collectionDepth(b.id));
        return dCmp != 0 ? dCmp : a.order.compareTo(b.order);
      });

    for (final col in sortedCollections) {
      if (rawNodes.length >= budget) break;
      final nodeId = collectionNodeId(col.id);
      final hasParentNode =
          col.parentId != null && includedCollectionIds.contains(col.parentId);
      final parentNodeId = hasParentNode
          ? collectionNodeId(col.parentId!)
          : sectionNodeId(col.section);
      final itemCount = itemCountByCollection[col.id] ?? 0;

      rawNodes.add(
        GraphNode(
          id: nodeId,
          label: col.title,
          subtitle: '$itemCount',
          kind: GraphNodeKind.collection,
          section: col.section,
          collectionId: col.id,
          parentId: parentNodeId,
          depth: collectionDepth(col.id),
          addedAt: col.createdAt,
        ),
      );
      includedCollectionIds.add(col.id);
      edges.add(
        GraphEdge(
          sourceId: parentNodeId,
          targetId: nodeId,
          kind: GraphEdgeKind.hierarchy,
        ),
      );
    }

    final includedItems = <BookmarkItem>[];
    final includedItemIds = <String>{};
    var addedExpandedCount = 0;

    void addItemNode(BookmarkItem item) {
      if (!includedItemIds.add(item.id)) return;
      final parentId = collectionNodeId(item.collectionId);
      final nodeId = itemNodeId(item.id);
      rawNodes.add(
        GraphNode(
          id: nodeId,
          label: item.title,
          subtitle: item.subtitle,
          kind: GraphNodeKind.item,
          section: item.section,
          collectionId: item.collectionId,
          itemId: item.id,
          parentId: parentId,
          url: item.url,
          depth: collectionDepth(item.collectionId) + 1,
          addedAt: item.addedAt,
        ),
      );
      includedItems.add(item);
      edges.add(
        GraphEdge(
          sourceId: parentId,
          targetId: nodeId,
          kind: GraphEdgeKind.hierarchy,
        ),
      );
    }

    if (expandedCollectionId != null &&
        includedCollectionIds.contains(expandedCollectionId)) {
      for (final item in visibleItems) {
        if (item.collectionId != expandedCollectionId) continue;
        if (addedExpandedCount >= maxExpandedItems) break;
        addItemNode(item);
        addedExpandedCount++;
      }
    }

    if (showItems && rawNodes.length < budget) {
      final byCollection = <String, List<BookmarkItem>>{};
      for (final item in filteredItems) {
        if (!includedCollectionIds.contains(item.collectionId)) continue;
        if (includedItemIds.contains(item.id)) continue;
        byCollection
            .putIfAbsent(item.collectionId, () => <BookmarkItem>[])
            .add(item);
      }

      // Distribute remaining budget round-robin across collections so all folders show leaves.
      final collectionOrder = sortedCollections
          .where((c) => byCollection.containsKey(c.id))
          .map((c) => c.id)
          .toList();
      final offsets = <String, int>{for (final id in collectionOrder) id: 0};

      var progress = true;
      while (rawNodes.length < budget && progress) {
        progress = false;
        for (final colId in collectionOrder) {
          if (rawNodes.length >= budget) break;
          final list = byCollection[colId]!;
          final idx = offsets[colId]!;
          if (idx >= list.length) continue;
          final item = list[idx];
          offsets[colId] = idx + 1;
          progress = true;
          addItemNode(item);
        }
      }
    }

    final totalAvailableNodes =
        (hasCombinedRoot ? 1 : 0) +
        activeSections.length +
        filteredCollections.length +
        visibleItems.length;

    final hierarchyEdgeCount = edges.length;

    if (options.showRelations && includedItems.length >= 2) {
      _appendSemanticEdges(
        includedItems: includedItems,
        edges: edges,
        maxTotalRelationEdges: rawNodes.length * 2,
      );
    }

    final neighborsById = <String, Set<String>>{
      for (final node in rawNodes) node.id: <String>{},
    };
    for (final edge in edges) {
      neighborsById[edge.sourceId]?.add(edge.targetId);
      neighborsById[edge.targetId]?.add(edge.sourceId);
    }

    final weightedNodes = rawNodes
        .map(
          (n) =>
              n.copyWith(weight: math.max(1, neighborsById[n.id]?.length ?? 1)),
        )
        .toList();
    final nodeById = <String, GraphNode>{
      for (final n in weightedNodes) n.id: n,
    };

    return WorkspaceGraph(
      nodes: weightedNodes,
      edges: edges,
      nodeById: nodeById,
      neighborsById: neighborsById,
      totalAvailableNodes: totalAvailableNodes,
      isTruncated: weightedNodes.length < totalAvailableNodes,
      hierarchyEdgeCount: hierarchyEdgeCount,
      relationEdgeCount: edges.length - hierarchyEdgeCount,
    );
  }

  void _appendSemanticEdges({
    required List<BookmarkItem> includedItems,
    required List<GraphEdge> edges,
    required int maxTotalRelationEdges,
  }) {
    final existingPairs = <String>{};
    final relationDegree = <String, int>{};
    var addedRelationEdges = 0;

    bool tryAddEdge(
      BookmarkItem a,
      BookmarkItem b,
      GraphEdgeKind kind,
      String? label,
    ) {
      if (addedRelationEdges >= maxTotalRelationEdges) return false;
      if (a.id == b.id) return false;
      final idA = itemNodeId(a.id);
      final idB = itemNodeId(b.id);
      if ((relationDegree[idA] ?? 0) >= 4 || (relationDegree[idB] ?? 0) >= 4) {
        return false;
      }
      final pairKey = idA.compareTo(idB) <= 0 ? '$idA|$idB' : '$idB|$idA';
      if (!existingPairs.add(pairKey)) return false;

      edges.add(
        GraphEdge(sourceId: idA, targetId: idB, kind: kind, label: label),
      );
      relationDegree[idA] = (relationDegree[idA] ?? 0) + 1;
      relationDegree[idB] = (relationDegree[idB] ?? 0) + 1;
      addedRelationEdges++;
      return true;
    }

    // 1. Canonical duplicate / shared URL across collections
    final byCanonicalKey = <String, List<BookmarkItem>>{};
    for (final item in includedItems) {
      final key = WorkspaceCleanupService.canonicalDedupeKey(item);
      if (key.isEmpty) continue;
      byCanonicalKey.putIfAbsent(key, () => <BookmarkItem>[]).add(item);
    }
    for (final group in byCanonicalKey.values) {
      if (group.length < 2) continue;
      for (var i = 1; i < group.length && i <= 6; i++) {
        tryAddEdge(group.first, group[i], GraphEdgeKind.duplicateUrl, 'dup');
      }
    }

    // 2. Shared tags
    final byTag = <String, List<BookmarkItem>>{};
    for (final item in includedItems) {
      for (final tag in item.tags) {
        final norm = tag.trim().toLowerCase();
        if (norm.isEmpty) continue;
        byTag.putIfAbsent(norm, () => <BookmarkItem>[]).add(item);
      }
    }
    for (final entry in byTag.entries) {
      final group = entry.value;
      if (group.length < 2 || group.length > 12) continue;
      var groupEdges = 0;
      for (var i = 0; i < group.length - 1 && groupEdges < 6; i++) {
        if (tryAddEdge(
          group[i],
          group[i + 1],
          GraphEdgeKind.sharedTag,
          '#${entry.key}',
        )) {
          groupEdges++;
        }
      }
    }

    // 3. Shared channel (YouTube) or domain (Chrome) across items
    final bySource = <String, List<BookmarkItem>>{};
    for (final item in includedItems) {
      String sourceKey = '';
      if (item.section == BookmarkSection.youtube) {
        final sub = item.subtitle.trim();
        if (sub.isNotEmpty && sub.toLowerCase() != 'youtube') {
          sourceKey = 'yt:${sub.toLowerCase()}';
        }
      } else {
        final host = UrlUtils.extractHost(item.url).toLowerCase();
        final sub = item.subtitle.trim().toLowerCase();
        final chosen = host.isNotEmpty ? host : sub;
        if (chosen.isNotEmpty) {
          sourceKey = 'chr:$chosen';
        }
      }
      if (sourceKey.isNotEmpty) {
        bySource.putIfAbsent(sourceKey, () => <BookmarkItem>[]).add(item);
      }
    }

    for (final entry in bySource.entries) {
      final group = entry.value;
      if (group.length < 2) continue;
      final label = entry.key.substring(entry.key.indexOf(':') + 1);
      var groupEdges = 0;
      // Prefer cross-collection links first, then chain adjacent items in the same source.
      final crossCol = <BookmarkItem>[];
      final seenCols = <String>{};
      for (final item in group) {
        if (seenCols.add(item.collectionId)) {
          crossCol.add(item);
        }
      }
      if (crossCol.length >= 2) {
        for (var i = 1; i < crossCol.length && groupEdges < 6; i++) {
          if (tryAddEdge(
            crossCol.first,
            crossCol[i],
            GraphEdgeKind.sharedChannelOrDomain,
            label,
          )) {
            groupEdges++;
          }
        }
      } else if (group.length <= 10) {
        for (var i = 0; i < group.length - 1 && groupEdges < 5; i++) {
          if (tryAddEdge(
            group[i],
            group[i + 1],
            GraphEdgeKind.sharedChannelOrDomain,
            label,
          )) {
            groupEdges++;
          }
        }
      }
    }
  }
}

class GraphNodeState {
  GraphNodeState({
    required this.x,
    required this.y,
    required this.z,
    this.vx = 0,
    this.vy = 0,
    this.vz = 0,
    this.pinned = false,
  });

  double x;
  double y;
  double z;
  double vx;
  double vy;
  double vz;
  bool pinned;
}

class ProjectedNode3D {
  const ProjectedNode3D({
    required this.node,
    required this.state,
    required this.screenPos,
    required this.zRotated,
    required this.scale,
    required this.depthFactor,
  });

  final GraphNode node;
  final GraphNodeState state;
  final Offset screenPos;
  final double zRotated;
  final double scale;
  final double depthFactor;
}

class GraphLayoutSimulation {
  GraphLayoutSimulation({
    required this.graph,
    required this.is3D,
    int seed = 42,
    Map<String, GraphNodeState>? previousStates,
  }) : _random = math.Random(seed),
       _previousStates = previousStates {
    _initializePositions();
  }

  final WorkspaceGraph graph;
  final bool is3D;
  final math.Random _random;
  final Map<String, GraphNodeState>? _previousStates;

  final Map<String, GraphNodeState> states = <String, GraphNodeState>{};
  double alpha = 1.0;

  static const double alphaMin = 0.004;
  static const double alphaDecay = 0.022;
  static const double velocityDecay = 0.78;
  static const double _maxDisplacement = 24.0;

  bool get isActive => alpha > alphaMin && graph.nodes.length > 1;

  void reheat([double target = 0.65]) {
    if (alpha < target) {
      alpha = target;
    }
  }

  void _initializePositions() {
    final nodes = graph.nodes;
    if (nodes.isEmpty) return;

    if (!is3D) {
      _init2DRadial(nodes);
    } else {
      _init3DSpherical(nodes);
    }
  }

  void _init2DRadial(List<GraphNode> nodes) {
    final childrenByParent = <String, List<GraphNode>>{};
    final roots = <GraphNode>[];
    for (final node in nodes) {
      if (node.parentId == null || !graph.nodeById.containsKey(node.parentId)) {
        roots.add(node);
      } else {
        childrenByParent
            .putIfAbsent(node.parentId!, () => <GraphNode>[])
            .add(node);
      }
    }

    final subtreeWeights = <String, int>{};
    int weightOf(GraphNode node) {
      final cached = subtreeWeights[node.id];
      if (cached != null) return cached;
      final children = childrenByParent[node.id] ?? const <GraphNode>[];
      var sum = 1;
      for (final c in children) {
        sum += weightOf(c);
      }
      subtreeWeights[node.id] = sum;
      return sum;
    }

    for (final root in roots) {
      weightOf(root);
    }

    void placeSubtree(
      GraphNode node,
      double startAngle,
      double endAngle,
      double radius,
    ) {
      final mid = (startAngle + endAngle) * 0.5;
      final jitter = node.kind == GraphNodeKind.item
          ? (_random.nextDouble() - 0.5) * 28.0
          : 0.0;
      final r = math.max(0.0, radius + jitter);
      states[node.id] = GraphNodeState(
        x: r * math.cos(mid),
        y: r * math.sin(mid),
        z: 0,
      );

      final children = childrenByParent[node.id] ?? const <GraphNode>[];
      if (children.isEmpty) return;
      final totalChildWeight = children.fold<int>(
        0,
        (acc, c) => acc + weightOf(c),
      );
      var cursor = startAngle;
      final span = endAngle - startAngle;
      for (final child in children) {
        final share = span * (weightOf(child) / math.max(1, totalChildWeight));
        final nextRadius =
            radius + (child.kind == GraphNodeKind.item ? 82.0 : 120.0);
        placeSubtree(child, cursor, cursor + share, nextRadius);
        cursor += share;
      }
    }

    if (roots.length == 1) {
      final root = roots.first;
      states[root.id] = GraphNodeState(x: 0, y: 0, z: 0);
      final children = childrenByParent[root.id] ?? const <GraphNode>[];
      final totalChildWeight = children.fold<int>(
        0,
        (acc, c) => acc + weightOf(c),
      );
      var cursor = 0.0;
      for (final child in children) {
        final share =
            math.pi * 2 * (weightOf(child) / math.max(1, totalChildWeight));
        placeSubtree(child, cursor, cursor + share, 125.0);
        cursor += share;
      }
    } else {
      final total = roots.fold<int>(0, (acc, r) => acc + weightOf(r));
      var cursor = 0.0;
      for (final root in roots) {
        final share = math.pi * 2 * (weightOf(root) / math.max(1, total));
        placeSubtree(root, cursor, cursor + share, 110.0);
        cursor += share;
      }
    }

    for (final node in nodes) {
      states.putIfAbsent(
        node.id,
        () => GraphNodeState(
          x: (_random.nextDouble() - 0.5) * 200,
          y: (_random.nextDouble() - 0.5) * 200,
          z: 0,
        ),
      );
    }
  }

  void _init3DSpherical(List<GraphNode> nodes) {
    const goldenAngle = 2.399963229728653;

    // Place root / top hubs first, then distribute children on local spherical shells.
    final ordered = List<GraphNode>.from(nodes)
      ..sort((a, b) => a.depth.compareTo(b.depth));

    final totals = <String?, int>{};
    for (final node in ordered) {
      totals[node.parentId] = (totals[node.parentId] ?? 0) + 1;
    }
    final childrenCounts = <String?, int>{};
    for (final node in ordered) {
      final siblingIndex = childrenCounts[node.parentId] ?? 0;
      childrenCounts[node.parentId] = siblingIndex + 1;
      final prev = _previousStates?[node.id];
      if (prev != null) {
        states[node.id] = GraphNodeState(
          x: prev.x,
          y: prev.y,
          z: prev.z,
          pinned: prev.pinned,
        );
        continue;
      }

      if (node.depth == 0 &&
          ordered.firstWhere((n) => n.depth == 0) == node &&
          nodes.where((n) => n.depth == 0).length == 1) {
        states[node.id] = GraphNodeState(x: 0, y: 0, z: 0);
        continue;
      }

      final parentState = node.parentId != null ? states[node.parentId!] : null;
      final px = parentState?.x ?? 0.0;
      final py = parentState?.y ?? 0.0;
      final pz = parentState?.z ?? 0.0;

      final radius = switch (node.kind) {
        GraphNodeKind.root => 0.0,
        GraphNodeKind.section => 120.0,
        GraphNodeKind.collection => parentState == null ? 150.0 : 105.0,
        GraphNodeKind.item => 64.0 + (_random.nextDouble() * 24.0),
      };

      final t = (siblingIndex + 0.5) / totals[node.parentId]!;
      final yUnit = 1.0 - 2.0 * t;
      final radial = math.sqrt(math.max(0.0, 1.0 - yUnit * yUnit));
      final theta =
          goldenAngle * (siblingIndex + 1) + _random.nextDouble() * 0.25;

      states[node.id] = GraphNodeState(
        x: px + radius * radial * math.cos(theta),
        y: py + radius * yUnit,
        z: pz + radius * radial * math.sin(theta),
      );
    }
  }

  void step() {
    if (!isActive) return;
    final nodes = graph.nodes;
    final n = nodes.length;
    if (n <= 1) {
      alpha = alphaMin;
      return;
    }

    // 1. Repulsion
    final repulsionStrength = is3D ? 1700.0 : 2100.0;
    if (n <= 220) {
      _applyExactRepulsion(nodes, repulsionStrength);
    } else {
      _applySpatialGridRepulsion(nodes, repulsionStrength);
    }

    // 2. Spring attraction along edges
    for (final edge in graph.edges) {
      final sa = states[edge.sourceId];
      final sb = states[edge.targetId];
      if (sa == null || sb == null) continue;

      final targetNode = graph.nodeById[edge.targetId];
      final double idealDist;
      final double stiffness;
      if (edge.isHierarchy) {
        idealDist = targetNode?.kind == GraphNodeKind.item
            ? (is3D ? 62.0 : 68.0)
            : (is3D ? 112.0 : 118.0);
        stiffness = 0.085;
      } else {
        idealDist = is3D ? 155.0 : 165.0;
        stiffness = 0.022;
      }

      var dx = sb.x - sa.x;
      var dy = sb.y - sa.y;
      var dz = is3D ? (sb.z - sa.z) : 0.0;
      var dist = math.sqrt(dx * dx + dy * dy + dz * dz);
      if (dist < 0.001) {
        dx = 0.5;
        dy = 0.5;
        dz = is3D ? 0.5 : 0.0;
        dist = math.sqrt(dx * dx + dy * dy + dz * dz);
      }

      final force = (dist - idealDist) / dist * stiffness * alpha;
      final fx = dx * force;
      final fy = dy * force;
      final fz = dz * force;

      if (!sa.pinned) {
        sa.vx += fx;
        sa.vy += fy;
        if (is3D) sa.vz += fz;
      }
      if (!sb.pinned) {
        sb.vx -= fx;
        sb.vy -= fy;
        if (is3D) sb.vz -= fz;
      }
    }

    // 3. Gentle centering gravity + integration
    const gravity = 0.012;
    for (final node in nodes) {
      final s = states[node.id]!;
      if (s.pinned) {
        s.vx = 0;
        s.vy = 0;
        s.vz = 0;
        continue;
      }

      s.vx -= s.x * gravity * alpha;
      s.vy -= s.y * gravity * alpha;
      if (is3D) {
        s.vz -= s.z * gravity * alpha;
      } else {
        s.z = 0;
        s.vz = 0;
      }

      s.vx *= velocityDecay;
      s.vy *= velocityDecay;
      s.vz *= velocityDecay;

      s.x += s.vx.clamp(-_maxDisplacement, _maxDisplacement);
      s.y += s.vy.clamp(-_maxDisplacement, _maxDisplacement);
      if (is3D) {
        s.z += s.vz.clamp(-_maxDisplacement, _maxDisplacement);
      }
    }

    alpha = math.max(alphaMin, alpha * (1.0 - alphaDecay));
  }

  void _applyExactRepulsion(List<GraphNode> nodes, double strength) {
    final len = nodes.length;
    for (var i = 0; i < len; i++) {
      final sa = states[nodes[i].id]!;
      for (var j = i + 1; j < len; j++) {
        final sb = states[nodes[j].id]!;
        _repelPair(sa, sb, strength);
      }
    }
  }

  void _applySpatialGridRepulsion(List<GraphNode> nodes, double strength) {
    final cellSize = is3D ? 140.0 : 120.0;
    final grid = <(int, int, int), List<GraphNodeState>>{};

    for (final node in nodes) {
      final s = states[node.id]!;
      final gx = (s.x / cellSize).floor();
      final gy = (s.y / cellSize).floor();
      final gz = is3D ? (s.z / cellSize).floor() : 0;
      grid.putIfAbsent((gx, gy, gz), () => <GraphNodeState>[]).add(s);
    }

    final zRange = is3D ? const <int>[-1, 0, 1] : const <int>[0];
    for (final entry in grid.entries) {
      final (gx, gy, gz) = entry.key;
      final bucketA = entry.value;

      for (var dx = -1; dx <= 1; dx++) {
        for (var dy = -1; dy <= 1; dy++) {
          for (final dz in zRange) {
            final keyB = (gx + dx, gy + dy, gz + dz);
            final bucketB = grid[keyB];
            if (bucketB == null) continue;

            if (keyB == entry.key) {
              for (var i = 0; i < bucketA.length; i++) {
                for (var j = i + 1; j < bucketA.length; j++) {
                  _repelPair(bucketA[i], bucketA[j], strength);
                }
              }
            } else if (_isOrderedAfter(keyB, entry.key)) {
              for (final sa in bucketA) {
                for (final sb in bucketB) {
                  _repelPair(sa, sb, strength);
                }
              }
            }
          }
        }
      }
    }
  }

  bool _isOrderedAfter((int, int, int) b, (int, int, int) a) {
    if (b.$1 != a.$1) return b.$1 > a.$1;
    if (b.$2 != a.$2) return b.$2 > a.$2;
    return b.$3 > a.$3;
  }

  void _repelPair(GraphNodeState sa, GraphNodeState sb, double strength) {
    var dx = sb.x - sa.x;
    var dy = sb.y - sa.y;
    var dz = is3D ? (sb.z - sa.z) : 0.0;
    var distSq = dx * dx + dy * dy + dz * dz;
    if (distSq < 0.01) {
      dx = (_random.nextDouble() - 0.5) * 4.0 + 0.5;
      dy = (_random.nextDouble() - 0.5) * 4.0 + 0.5;
      dz = is3D ? (_random.nextDouble() - 0.5) * 4.0 : 0.0;
      distSq = dx * dx + dy * dy + dz * dz;
    }
    const minDistSq = 18.0 * 18.0;
    final clampedDistSq = math.max(minDistSq, distSq);
    if (clampedDistSq > 340.0 * 340.0) return;

    final dist = math.sqrt(clampedDistSq);
    final mag = (strength * alpha) / (clampedDistSq * dist);
    final fx = dx * mag;
    final fy = dy * mag;
    final fz = dz * mag;

    if (!sa.pinned) {
      sa.vx -= fx;
      sa.vy -= fy;
      if (is3D) sa.vz -= fz;
    }
    if (!sb.pinned) {
      sb.vx += fx;
      sb.vy += fy;
      if (is3D) sb.vz += fz;
    }
  }

  List<ProjectedNode3D> project3D({
    required double yaw,
    required double pitch,
    required double distance,
    required Size viewport,
    Offset panOffset = Offset.zero,
  }) {
    final cosY = math.cos(yaw);
    final sinY = math.sin(yaw);
    final cosX = math.cos(pitch);
    final sinX = math.sin(pitch);

    final fov = math.min(viewport.width, viewport.height) * 0.85;
    final cx = viewport.width * 0.5 + panOffset.dx;
    final cy = viewport.height * 0.5 + panOffset.dy;

    final projected = <ProjectedNode3D>[];
    var minZ = double.infinity;
    var maxZ = double.negativeInfinity;

    final rotated = <(GraphNode, GraphNodeState, double, double, double)>[];
    for (final node in graph.nodes) {
      final s = states[node.id];
      if (s == null) continue;

      final x1 = s.x * cosY - s.z * sinY;
      final z1 = s.x * sinY + s.z * cosY;
      final y2 = s.y * cosX - z1 * sinX;
      final z2 = s.y * sinX + z1 * cosX;

      if (z2 < minZ) minZ = z2;
      if (z2 > maxZ) maxZ = z2;
      rotated.add((node, s, x1, y2, z2));
    }

    final zSpan = math.max(1.0, maxZ - minZ);
    for (final entry in rotated) {
      final (node, s, rx, ry, rz) = entry;
      // Camera looks from +Z toward origin; positive rz is closer to camera.
      final cameraDepth = math.max(40.0, distance - rz);
      final scale = (fov / cameraDepth).clamp(0.12, 4.5);
      final screenPos = Offset(cx + rx * scale, cy + ry * scale);
      final depthFactor = ((rz - minZ) / zSpan).clamp(0.0, 1.0);
      projected.add(
        ProjectedNode3D(
          node: node,
          state: s,
          screenPos: screenPos,
          zRotated: rz,
          scale: scale,
          depthFactor: depthFactor,
        ),
      );
    }

    // Back-to-front painter's order (furthest zRotated first).
    projected.sort((a, b) => a.zRotated.compareTo(b.zRotated));
    return projected;
  }
}

class BlockNodeLayout {
  const BlockNodeLayout({required this.node, required this.rect});

  final GraphNode node;
  final Rect rect;
}

class BlockDiagramLayout {
  const BlockDiagramLayout({
    required this.blocks,
    required this.byId,
    required this.bounds,
  });

  static const BlockDiagramLayout empty = BlockDiagramLayout(
    blocks: <BlockNodeLayout>[],
    byId: <String, BlockNodeLayout>{},
    bounds: Rect.zero,
  );

  final List<BlockNodeLayout> blocks;
  final Map<String, BlockNodeLayout> byId;
  final Rect bounds;
}

BlockDiagramLayout computeBlockDiagramLayout(WorkspaceGraph graph) {
  final nodes = graph.nodes;
  if (nodes.isEmpty) return BlockDiagramLayout.empty;

  const horizontalGap = 42.0;
  const verticalGap = 12.0;
  const rootGap = 36.0;

  Size blockSizeFor(GraphNodeKind kind) {
    return switch (kind) {
      GraphNodeKind.root => const Size(132, 44),
      GraphNodeKind.section => const Size(128, 44),
      GraphNodeKind.collection => const Size(268, 40),
      GraphNodeKind.item => const Size(260, 44),
    };
  }

  final childrenByParent = <String, List<GraphNode>>{};
  final roots = <GraphNode>[];
  var maxDepth = 0;

  for (final node in nodes) {
    if (node.depth > maxDepth) maxDepth = node.depth;
    if (node.parentId == null || !graph.nodeById.containsKey(node.parentId)) {
      roots.add(node);
    } else {
      childrenByParent
          .putIfAbsent(node.parentId!, () => <GraphNode>[])
          .add(node);
    }
  }

  final columnMaxWidth = List<double>.filled(maxDepth + 1, 0.0);
  for (final node in nodes) {
    final w = blockSizeFor(node.kind).width;
    if (w > columnMaxWidth[node.depth]) {
      columnMaxWidth[node.depth] = w;
    }
  }

  final columnX = List<double>.filled(maxDepth + 1, 0.0);
  for (var d = 1; d <= maxDepth; d++) {
    columnX[d] = columnX[d - 1] + columnMaxWidth[d - 1] + horizontalGap;
  }

  final subtreeSpan = <String, double>{};
  final visitingSpan = <String>{};
  double measureSpan(GraphNode node) {
    final cached = subtreeSpan[node.id];
    if (cached != null) return cached;
    final ownH = blockSizeFor(node.kind).height;
    if (!visitingSpan.add(node.id)) return ownH;

    final children = childrenByParent[node.id] ?? const <GraphNode>[];
    if (children.isEmpty) {
      subtreeSpan[node.id] = ownH;
      return ownH;
    }

    var childrenTotal = 0.0;
    for (var i = 0; i < children.length; i++) {
      childrenTotal += measureSpan(children[i]);
      if (i > 0) childrenTotal += verticalGap;
    }
    final result = math.max(ownH, childrenTotal);
    subtreeSpan[node.id] = result;
    return result;
  }

  for (final root in roots) {
    measureSpan(root);
  }
  for (final node in nodes) {
    measureSpan(node);
  }

  final blocks = <BlockNodeLayout>[];
  final placedIds = <String>{};

  void placeSubtree(GraphNode node, double bandTop) {
    if (!placedIds.add(node.id)) return;
    final size = blockSizeFor(node.kind);
    final bandHeight = subtreeSpan[node.id] ?? size.height;
    final x = columnX[node.depth];
    final y = bandTop + (bandHeight - size.height) * 0.5;

    blocks.add(
      BlockNodeLayout(
        node: node,
        rect: Rect.fromLTWH(x, y, size.width, size.height),
      ),
    );

    final children = childrenByParent[node.id] ?? const <GraphNode>[];
    if (children.isEmpty) return;

    var childrenTotal = 0.0;
    for (var i = 0; i < children.length; i++) {
      childrenTotal +=
          subtreeSpan[children[i].id] ?? blockSizeFor(children[i].kind).height;
      if (i > 0) childrenTotal += verticalGap;
    }

    var childTop = bandTop + math.max(0.0, (bandHeight - childrenTotal) * 0.5);
    for (final child in children) {
      final childSpan =
          subtreeSpan[child.id] ?? blockSizeFor(child.kind).height;
      placeSubtree(child, childTop);
      childTop += childSpan + verticalGap;
    }
  }

  var cursorY = 0.0;
  for (final root in roots) {
    placeSubtree(root, cursorY);
    cursorY +=
        (subtreeSpan[root.id] ?? blockSizeFor(root.kind).height) + rootGap;
  }
  for (final node in nodes) {
    if (!placedIds.contains(node.id)) {
      placeSubtree(node, cursorY);
      cursorY += blockSizeFor(node.kind).height + verticalGap;
    }
  }

  var minX = double.infinity;
  var minY = double.infinity;
  var maxX = double.negativeInfinity;
  var maxY = double.negativeInfinity;
  for (final b in blocks) {
    if (b.rect.left < minX) minX = b.rect.left;
    if (b.rect.top < minY) minY = b.rect.top;
    if (b.rect.right > maxX) maxX = b.rect.right;
    if (b.rect.bottom > maxY) maxY = b.rect.bottom;
  }

  return BlockDiagramLayout(
    blocks: blocks,
    byId: <String, BlockNodeLayout>{for (final b in blocks) b.node.id: b},
    bounds: blocks.isEmpty ? Rect.zero : Rect.fromLTRB(minX, minY, maxX, maxY),
  );
}
