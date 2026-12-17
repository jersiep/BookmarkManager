import 'bookmark_section.dart';

enum GraphViewMode { graph2d, graph3d }

enum GraphSectionFilter { all, youtube, chrome }

enum GraphNodeKind { root, section, collection, item }

enum GraphEdgeKind { hierarchy, sharedChannelOrDomain, sharedTag, duplicateUrl }

class GraphNode {
  const GraphNode({
    required this.id,
    required this.label,
    this.subtitle = '',
    required this.kind,
    this.section,
    this.collectionId,
    this.itemId,
    this.parentId,
    this.url,
    required this.depth,
    this.weight = 1,
    this.addedAt,
  });

  final String id;
  final String label;
  final String subtitle;
  final GraphNodeKind kind;
  final BookmarkSection? section;
  final String? collectionId;
  final String? itemId;
  final String? parentId;
  final String? url;
  final int depth;
  final int weight;
  final DateTime? addedAt;

  GraphNode copyWith({int? weight}) {
    return GraphNode(
      id: id,
      label: label,
      subtitle: subtitle,
      kind: kind,
      section: section,
      collectionId: collectionId,
      itemId: itemId,
      parentId: parentId,
      url: url,
      depth: depth,
      weight: weight ?? this.weight,
      addedAt: addedAt,
    );
  }
}

class GraphEdge {
  const GraphEdge({
    required this.sourceId,
    required this.targetId,
    required this.kind,
    this.label,
  });

  final String sourceId;
  final String targetId;
  final GraphEdgeKind kind;
  final String? label;

  bool get isHierarchy => kind == GraphEdgeKind.hierarchy;
}

class WorkspaceGraph {
  const WorkspaceGraph({
    required this.nodes,
    required this.edges,
    required this.nodeById,
    required this.neighborsById,
    required this.totalAvailableNodes,
    required this.isTruncated,
    required this.hierarchyEdgeCount,
    required this.relationEdgeCount,
  });

  static const WorkspaceGraph empty = WorkspaceGraph(
    nodes: <GraphNode>[],
    edges: <GraphEdge>[],
    nodeById: <String, GraphNode>{},
    neighborsById: <String, Set<String>>{},
    totalAvailableNodes: 0,
    isTruncated: false,
    hierarchyEdgeCount: 0,
    relationEdgeCount: 0,
  );

  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final Map<String, GraphNode> nodeById;
  final Map<String, Set<String>> neighborsById;
  final int totalAvailableNodes;
  final bool isTruncated;
  final int hierarchyEdgeCount;
  final int relationEdgeCount;
}

class GraphFilterOptions {
  const GraphFilterOptions({
    this.sectionFilter = GraphSectionFilter.all,
    this.showItems = true,
    this.showRelations = true,
    this.showLabels = true,
    this.maxNodes = 350,
  });

  final GraphSectionFilter sectionFilter;
  final bool showItems;
  final bool showRelations;
  final bool showLabels;
  final int maxNodes;

  GraphFilterOptions copyWith({
    GraphSectionFilter? sectionFilter,
    bool? showItems,
    bool? showRelations,
    bool? showLabels,
    int? maxNodes,
  }) {
    return GraphFilterOptions(
      sectionFilter: sectionFilter ?? this.sectionFilter,
      showItems: showItems ?? this.showItems,
      showRelations: showRelations ?? this.showRelations,
      showLabels: showLabels ?? this.showLabels,
      maxNodes: maxNodes ?? this.maxNodes,
    );
  }
}
