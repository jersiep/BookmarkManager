import 'dart:ui' show Size;

import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/models/graph_models.dart';
import 'package:bookmark_manager/services/workspace_graph_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = WorkspaceGraphService();
  final now = DateTime.utc(2026, 6, 1);

  final collections = <BookmarkCollection>[
    BookmarkCollection(
      id: 'yt_1',
      section: BookmarkSection.youtube,
      title: 'Science',
      order: 0,
      createdAt: now,
      updatedAt: now,
    ),
    BookmarkCollection(
      id: 'yt_2',
      section: BookmarkSection.youtube,
      title: 'Engineering',
      order: 1,
      createdAt: now,
      updatedAt: now,
    ),
    BookmarkCollection(
      id: 'chr_root',
      section: BookmarkSection.chrome,
      title: 'Bookmarks Bar',
      order: 0,
      createdAt: now,
      updatedAt: now,
    ),
    BookmarkCollection(
      id: 'chr_sub',
      section: BookmarkSection.chrome,
      parentId: 'chr_root',
      title: 'Docs',
      order: 1,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  final items = <BookmarkItem>[
    BookmarkItem(
      id: 'i_yt_1',
      section: BookmarkSection.youtube,
      collectionId: 'yt_1',
      title: 'Rocket Launch',
      url: 'https://www.youtube.com/watch?v=abc12345678',
      subtitle: 'Veritasium',
      tags: const <String>['physics', 'space'],
      order: 0,
      addedAt: now,
      updatedAt: now,
    ),
    BookmarkItem(
      id: 'i_yt_2',
      section: BookmarkSection.youtube,
      collectionId: 'yt_2',
      title: 'Orbital Mechanics',
      url: 'https://youtu.be/abc12345678',
      subtitle: 'Veritasium',
      tags: const <String>['space'],
      order: 0,
      addedAt: now,
      updatedAt: now,
    ),
    BookmarkItem(
      id: 'i_yt_3',
      section: BookmarkSection.youtube,
      collectionId: 'yt_2',
      title: 'Bridge Physics',
      url: 'https://www.youtube.com/watch?v=xyz98765432',
      subtitle: 'Veritasium',
      tags: const <String>['physics'],
      order: 1,
      addedAt: now,
      updatedAt: now,
    ),
    BookmarkItem(
      id: 'i_chr_1',
      section: BookmarkSection.chrome,
      collectionId: 'chr_root',
      title: 'Flutter Docs',
      url: 'https://docs.flutter.dev/ui',
      subtitle: 'docs.flutter.dev',
      order: 0,
      addedAt: now,
      updatedAt: now,
    ),
    BookmarkItem(
      id: 'i_chr_2',
      section: BookmarkSection.chrome,
      collectionId: 'chr_sub',
      title: 'Dart Packages',
      url: 'https://docs.flutter.dev/packages',
      subtitle: 'docs.flutter.dev',
      order: 0,
      addedAt: now,
      updatedAt: now,
    ),
  ];

  test('search reveals hidden matches and their ancestors only', () {
    final graph = service.buildGraph(
      collections: collections,
      items: items,
      youtubeEnabled: true,
      chromeEnabled: true,
      options: const GraphFilterOptions(showItems: false),
      searchQuery: ' DART ',
    );
    expect(
      graph.nodeById.keys,
      unorderedEquals([
        'sec_chrome',
        'col:chr_root',
        'col:chr_sub',
        'item:i_chr_2',
      ]),
    );
  });

  test('builds combined YouTube + Chrome tree with semantic cross-links', () {
    final graph = service.buildGraph(
      collections: collections,
      items: items,
      youtubeEnabled: true,
      chromeEnabled: true,
    );

    expect(graph.nodeById.containsKey('root'), isTrue);
    expect(graph.nodeById.containsKey('sec_youtube'), isTrue);
    expect(graph.nodeById.containsKey('sec_chrome'), isTrue);
    expect(
      graph
          .nodeById[WorkspaceGraphService.collectionNodeId('chr_sub')]
          ?.parentId,
      WorkspaceGraphService.collectionNodeId('chr_root'),
    );
    expect(graph.isTruncated, isFalse);
    expect(graph.hierarchyEdgeCount, 11);
    expect(graph.relationEdgeCount, greaterThan(0));
    expect(
      graph.edges.any((e) => e.kind == GraphEdgeKind.duplicateUrl),
      isTrue,
    );
    expect(
      graph.edges.any((e) => e.kind == GraphEdgeKind.sharedChannelOrDomain),
      isTrue,
    );
  });

  test('respects showRelations, showItems, and sectionFilter', () {
    final foldersOnly = service.buildGraph(
      collections: collections,
      items: items,
      youtubeEnabled: true,
      chromeEnabled: true,
      options: const GraphFilterOptions(
        sectionFilter: GraphSectionFilter.chrome,
        showItems: false,
        showRelations: false,
      ),
    );

    expect(foldersOnly.nodeById.containsKey('root'), isFalse);
    expect(foldersOnly.nodeById.containsKey('sec_youtube'), isFalse);
    expect(foldersOnly.nodeById.containsKey('sec_chrome'), isTrue);
    expect(foldersOnly.nodes.any((n) => n.kind == GraphNodeKind.item), isFalse);
    expect(foldersOnly.relationEdgeCount, 0);
  });

  test('caps huge workspaces cleanly and marks isTruncated', () {
    final hugeItems = List<BookmarkItem>.generate(
      1200,
      (i) => BookmarkItem(
        id: 'bulk_$i',
        section: BookmarkSection.chrome,
        collectionId: i.isEven ? 'chr_root' : 'chr_sub',
        title: 'Bookmark $i',
        url: 'https://example.com/$i',
        subtitle: 'example.com',
        order: i,
        addedAt: now,
        updatedAt: now,
      ),
    );

    final graph = service.buildGraph(
      collections: collections,
      items: hugeItems,
      youtubeEnabled: false,
      chromeEnabled: true,
      options: const GraphFilterOptions(maxNodes: 150),
    );

    expect(graph.nodes.length, 150);
    expect(graph.isTruncated, isTrue);
    expect(graph.totalAvailableNodes, 1203);
  });

  test(
    '2D and 3D GraphLayoutSimulation settles cleanly with finite coords',
    () {
      final graph = service.buildGraph(
        collections: collections,
        items: items,
        youtubeEnabled: true,
        chromeEnabled: true,
      );

      final sim2d = GraphLayoutSimulation(graph: graph, is3D: false);
      var steps2d = 0;
      while (sim2d.isActive && steps2d < 400) {
        sim2d.step();
        steps2d++;
      }
      expect(sim2d.isActive, isFalse);
      for (final state in sim2d.states.values) {
        expect(state.x.isFinite, isTrue);
        expect(state.y.isFinite, isTrue);
        expect(state.z, 0.0);
      }

      final sim3d = GraphLayoutSimulation(graph: graph, is3D: true);
      var steps3d = 0;
      while (sim3d.isActive && steps3d < 400) {
        sim3d.step();
        steps3d++;
      }
      expect(sim3d.isActive, isFalse);
      for (final state in sim3d.states.values) {
        expect(state.x.isFinite, isTrue);
        expect(state.y.isFinite, isTrue);
        expect(state.z.isFinite, isTrue);
      }

      final projected = sim3d.project3D(
        yaw: 0.6,
        pitch: 0.3,
        distance: 620,
        viewport: const Size(800, 600),
      );
      expect(projected.length, graph.nodes.length);
      for (var i = 1; i < projected.length; i++) {
        expect(projected[i - 1].zRotated <= projected[i].zRotated, isTrue);
      }
    },
  );

  test('computeBlockDiagramLayout places every block without any overlap', () {
    final graph = service.buildGraph(
      collections: collections,
      items: items,
      youtubeEnabled: true,
      chromeEnabled: true,
    );

    final layout = computeBlockDiagramLayout(graph);
    expect(layout.blocks.length, graph.nodes.length);
    for (final block in layout.blocks) {
      expect(block.rect.width, greaterThan(0));
      expect(block.rect.height, greaterThan(0));
    }

    for (var i = 0; i < layout.blocks.length; i++) {
      for (var j = i + 1; j < layout.blocks.length; j++) {
        expect(
          layout.blocks[i].rect.overlaps(layout.blocks[j].rect),
          isFalse,
          reason:
              '${layout.blocks[i].node.id} overlaps ${layout.blocks[j].node.id}',
        );
      }
    }
  });

  test('expands only selected collection items on demand and preserves previous 3D positions', () {
    final cleanGraph = service.buildGraph(
      collections: collections,
      items: items,
      youtubeEnabled: true,
      chromeEnabled: true,
      options: const GraphFilterOptions(showItems: false),
    );
    expect(cleanGraph.nodes.any((n) => n.kind == GraphNodeKind.item), isFalse);

    final expandedGraph = service.buildGraph(
      collections: collections,
      items: items,
      youtubeEnabled: true,
      chromeEnabled: true,
      options: const GraphFilterOptions(showItems: false, maxNodes: 6),
      expandedCollectionId: 'yt_2',
    );
    final itemNodes = expandedGraph.nodes
        .where((n) => n.kind == GraphNodeKind.item)
        .toList();
    expect(itemNodes.map((n) => n.itemId).toSet(), <String>{
      'i_yt_2',
      'i_yt_3',
    });
    expect(itemNodes.every((n) => n.subtitle == 'Veritasium'), isTrue);

    final simBefore = GraphLayoutSimulation(graph: cleanGraph, is3D: true);
    final yt2Before =
        simBefore.states[WorkspaceGraphService.collectionNodeId('yt_2')]!;
    final simAfter = GraphLayoutSimulation(
      graph: expandedGraph,
      is3D: true,
      previousStates: simBefore.states,
    );
    final yt2After =
        simAfter.states[WorkspaceGraphService.collectionNodeId('yt_2')]!;
    expect(yt2After.x, yt2Before.x);
    expect(yt2After.y, yt2Before.y);
    expect(yt2After.z, yt2Before.z);
  });
}
