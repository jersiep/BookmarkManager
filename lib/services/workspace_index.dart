import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';

class WorkspaceIndex {
  WorkspaceIndex({
    required this.collectionById,
    required this.collectionDepthById,
    required this.parentCollectionIds,
    required this.expandableSections,
    required this.orderedCollectionsBySection,
    required this.pinnedCollectionsBySection,
    required this.collectionTitlesBySection,
    required this.lowerTitleByCollectionId,
    required this.lowerDescriptionByCollectionId,
    required this.directItemCountByCollectionId,
    required this.subtreeItemCountByCollectionId,
    required this.latestDateByCollectionId,
    required this.subtreeLatestDateByCollectionId,
    required this.subtreeLatestPublishedByCollectionId,
    required this.totalItemsBySection,
    required this.itemsBySection,
    required this.itemsByCollectionId,
  });

  factory WorkspaceIndex.build(
    List<BookmarkCollection> collections,
    List<BookmarkItem> items,
  ) {
    final collectionById = <String, BookmarkCollection>{};
    final rawColsBySection = <BookmarkSection, List<BookmarkCollection>>{
      BookmarkSection.youtube: <BookmarkCollection>[],
      BookmarkSection.chrome: <BookmarkCollection>[],
    };
    final childrenById = <String, List<String>>{};
    final parentCollectionIds = <String>{};
    final lowerTitleByCollectionId = <String, String>{};
    final lowerDescriptionByCollectionId = <String, String>{};

    for (final col in collections) {
      collectionById[col.id] = col;
      rawColsBySection[col.section]!.add(col);
      lowerTitleByCollectionId[col.id] = col.title.toLowerCase();
      lowerDescriptionByCollectionId[col.id] = col.description.toLowerCase();
      final parentId = col.parentId;
      if (parentId != null) {
        (childrenById[parentId] ??= <String>[]).add(col.id);
      }
    }

    final expandableSections = <BookmarkSection>{};
    for (final col in collections) {
      if (childrenById.containsKey(col.id)) {
        parentCollectionIds.add(col.id);
        expandableSections.add(col.section);
      }
    }

    final collectionDepthById = <String, int>{};
    for (final col in collections) {
      if (col.section != BookmarkSection.chrome) {
        collectionDepthById[col.id] = 0;
        continue;
      }
      var depth = 0;
      var currentParentId = col.parentId;
      final seen = <String>{col.id};
      while (currentParentId != null && depth < 6) {
        if (!seen.add(currentParentId)) break;
        if (!collectionById.containsKey(currentParentId)) break;
        depth++;
        currentParentId = collectionById[currentParentId]?.parentId;
      }
      collectionDepthById[col.id] = depth;
    }

    final orderedCollectionsBySection =
        <BookmarkSection, List<BookmarkCollection>>{};
    final pinnedCollectionsBySection =
        <BookmarkSection, List<BookmarkCollection>>{};
    final collectionTitlesBySection = <BookmarkSection, Map<String, String>>{};

    for (final section in BookmarkSection.values) {
      final all = rawColsBySection[section]!
        ..sort((a, b) => a.order.compareTo(b.order));
      List<BookmarkCollection> ordered;
      if (section != BookmarkSection.chrome) {
        ordered = all;
      } else {
        ordered = <BookmarkCollection>[];
        final visited = <String>{};
        void visit(String? parentId) {
          for (final col in all) {
            if (col.parentId == parentId && visited.add(col.id)) {
              ordered.add(col);
              visit(col.id);
            }
          }
        }

        visit(null);
        for (final orphan in all) {
          if (visited.add(orphan.id)) {
            ordered.add(orphan);
          }
        }
      }

      orderedCollectionsBySection[section] =
          List<BookmarkCollection>.unmodifiable(ordered);

      final pinned =
          ordered
              .where((c) => c.isPinnedSystemCollection)
              .toList(growable: false)
            ..sort((a, b) {
              final aRank = a.isLikedVideos ? 0 : 1;
              final bRank = b.isLikedVideos ? 0 : 1;
              final rankCompare = aRank.compareTo(bRank);
              return rankCompare != 0
                  ? rankCompare
                  : a.order.compareTo(b.order);
            });
      pinnedCollectionsBySection[section] =
          List<BookmarkCollection>.unmodifiable(pinned);

      collectionTitlesBySection[section] = Map<String, String>.unmodifiable(
        <String, String>{for (final col in ordered) col.id: col.title},
      );
    }

    final directCounts = <String, int>{};
    final latestDates = <String, DateTime>{};
    final latestPublishedDates = <String, DateTime>{};
    final totalBySection = <BookmarkSection, int>{
      BookmarkSection.youtube: 0,
      BookmarkSection.chrome: 0,
    };
    final rawItemsBySection = <BookmarkSection, List<BookmarkItem>>{
      BookmarkSection.youtube: <BookmarkItem>[],
      BookmarkSection.chrome: <BookmarkItem>[],
    };
    final rawItemsByCollection = <String, List<BookmarkItem>>{};

    for (final item in items) {
      totalBySection[item.section] = (totalBySection[item.section] ?? 0) + 1;
      rawItemsBySection[item.section]!.add(item);
      (rawItemsByCollection[item.collectionId] ??= <BookmarkItem>[]).add(item);
      directCounts[item.collectionId] =
          (directCounts[item.collectionId] ?? 0) + 1;
      final existingLatest = latestDates[item.collectionId];
      if (existingLatest == null || item.addedAt.isAfter(existingLatest)) {
        latestDates[item.collectionId] = item.addedAt;
      }
      final pubDate = item.publishedAt ?? item.addedAt;
      final existingPub = latestPublishedDates[item.collectionId];
      if (existingPub == null || pubDate.isAfter(existingPub)) {
        latestPublishedDates[item.collectionId] = pubDate;
      }
    }

    final itemsBySection = <BookmarkSection, List<BookmarkItem>>{
      for (final entry in rawItemsBySection.entries)
        entry.key: List<BookmarkItem>.unmodifiable(entry.value),
    };
    final itemsByCollectionId = <String, List<BookmarkItem>>{
      for (final entry in rawItemsByCollection.entries)
        entry.key: List<BookmarkItem>.unmodifiable(entry.value),
    };

    final subtreeCounts = <String, int>{};
    final computingCounts = <String>{};
    int computeSubtreeCount(String collectionId) {
      final cached = subtreeCounts[collectionId];
      if (cached != null) return cached;
      if (!computingCounts.add(collectionId)) return 0;
      var sum = directCounts[collectionId] ?? 0;
      final children = childrenById[collectionId];
      if (children != null) {
        for (final childId in children) {
          sum += computeSubtreeCount(childId);
        }
      }
      computingCounts.remove(collectionId);
      subtreeCounts[collectionId] = sum;
      return sum;
    }

    final subtreeLatestDates = <String, DateTime>{};
    final computingLatest = <String>{};
    DateTime? computeSubtreeLatest(String collectionId) {
      if (subtreeLatestDates.containsKey(collectionId)) {
        return subtreeLatestDates[collectionId];
      }
      if (!computingLatest.add(collectionId)) return latestDates[collectionId];
      var best = latestDates[collectionId];
      final children = childrenById[collectionId];
      if (children != null) {
        for (final childId in children) {
          final childBest = computeSubtreeLatest(childId);
          if (childBest != null && (best == null || childBest.isAfter(best))) {
            best = childBest;
          }
        }
      }
      computingLatest.remove(collectionId);
      if (best != null) {
        subtreeLatestDates[collectionId] = best;
      }
      return best;
    }

    final subtreeLatestPublished = <String, DateTime>{};
    final computingPub = <String>{};
    DateTime? computeSubtreePublished(String collectionId) {
      if (subtreeLatestPublished.containsKey(collectionId)) {
        return subtreeLatestPublished[collectionId];
      }
      if (!computingPub.add(collectionId)) {
        return latestPublishedDates[collectionId];
      }
      var best = latestPublishedDates[collectionId];
      final children = childrenById[collectionId];
      if (children != null) {
        for (final childId in children) {
          final childBest = computeSubtreePublished(childId);
          if (childBest != null && (best == null || childBest.isAfter(best))) {
            best = childBest;
          }
        }
      }
      computingPub.remove(collectionId);
      if (best != null) {
        subtreeLatestPublished[collectionId] = best;
      }
      return best;
    }

    for (final col in collections) {
      computeSubtreeCount(col.id);
      computeSubtreeLatest(col.id);
      computeSubtreePublished(col.id);
    }

    return WorkspaceIndex(
      collectionById: collectionById,
      collectionDepthById: collectionDepthById,
      parentCollectionIds: parentCollectionIds,
      expandableSections: expandableSections,
      orderedCollectionsBySection: orderedCollectionsBySection,
      pinnedCollectionsBySection: pinnedCollectionsBySection,
      collectionTitlesBySection: collectionTitlesBySection,
      lowerTitleByCollectionId: lowerTitleByCollectionId,
      lowerDescriptionByCollectionId: lowerDescriptionByCollectionId,
      directItemCountByCollectionId: directCounts,
      subtreeItemCountByCollectionId: subtreeCounts,
      latestDateByCollectionId: latestDates,
      subtreeLatestDateByCollectionId: subtreeLatestDates,
      subtreeLatestPublishedByCollectionId: subtreeLatestPublished,
      totalItemsBySection: totalBySection,
      itemsBySection: itemsBySection,
      itemsByCollectionId: itemsByCollectionId,
    );
  }

  final Map<String, BookmarkCollection> collectionById;
  final Map<String, int> collectionDepthById;
  final Set<String> parentCollectionIds;
  final Set<BookmarkSection> expandableSections;
  final Map<BookmarkSection, List<BookmarkCollection>>
  orderedCollectionsBySection;
  final Map<BookmarkSection, List<BookmarkCollection>>
  pinnedCollectionsBySection;
  final Map<BookmarkSection, Map<String, String>> collectionTitlesBySection;
  final Map<String, String> lowerTitleByCollectionId;
  final Map<String, String> lowerDescriptionByCollectionId;
  final Map<String, int> directItemCountByCollectionId;
  final Map<String, int> subtreeItemCountByCollectionId;
  final Map<String, DateTime> latestDateByCollectionId;
  final Map<String, DateTime> subtreeLatestDateByCollectionId;
  final Map<String, DateTime> subtreeLatestPublishedByCollectionId;
  final Map<BookmarkSection, int> totalItemsBySection;
  final Map<BookmarkSection, List<BookmarkItem>> itemsBySection;
  final Map<String, List<BookmarkItem>> itemsByCollectionId;
}
