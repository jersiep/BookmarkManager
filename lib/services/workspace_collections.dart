import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import 'workspace_cleanup_service.dart';
import 'workspace_draft.dart';

class WorkspaceCollections {
  WorkspaceCollections(this._draft);
  final WorkspaceDraft _draft;

  List<BookmarkCollection> _ordered(BookmarkSection section) =>
      _draft.index.orderedCollectionsBySection[section] ?? const [];

  BookmarkCollection createCollection({
    required BookmarkSection section,
    required String title,
    String description = '',
    String? parentId,
  }) {
    final now = DateTime.now().toUtc();
    final existing = _draft.collections
        .where((c) => c.section == section)
        .toList();
    final nextOrder = existing.isEmpty
        ? 0
        : existing.map((c) => c.order).reduce((a, b) => a > b ? a : b) + 1;

    final created = BookmarkCollection(
      id: 'col_${section.name}_${now.microsecondsSinceEpoch}_${_draft.nextLocalId()}',
      section: section,
      parentId: section == BookmarkSection.chrome ? parentId : null,
      title: title.trim(),
      description: description.trim(),
      order: nextOrder,
      createdAt: now,
      updatedAt: now,
    );

    _draft.collections = <BookmarkCollection>[..._draft.collections, created];
    return created;
  }

  List<BookmarkCollection> validParentsFor(BookmarkCollection collection) {
    final candidates = _ordered(collection.section);
    final excluded = WorkspaceCleanupService.subtreeIds(
      collection.id,
      candidates,
    );
    return candidates.where((c) => !excluded.contains(c.id)).toList();
  }

  void updateCollection({
    required String collectionId,
    required String title,
    String? description,
    String? parentId,
    bool updateParentId = false,
  }) {
    final now = DateTime.now().toUtc();
    _draft.collections = _draft.collections.map((c) {
      if (c.id != collectionId) return c;
      if (updateParentId &&
          parentId != null &&
          !validParentsFor(c).any((parent) => parent.id == parentId)) {
        return c;
      }
      return c.copyWith(
        title: title.trim(),
        description: description?.trim() ?? c.description,
        parentId: updateParentId && c.section == BookmarkSection.chrome
            ? parentId
            : c.parentId,
        clearParentId:
            updateParentId &&
            parentId == null &&
            c.section == BookmarkSection.chrome,
        updatedAt: now,
      );
    }).toList();
  }

  Set<String> deleteCollection(String collectionId) {
    final target = _draft.collections
        .where((c) => c.id == collectionId)
        .firstOrNull;
    if (target == null) return {};

    final toRemove = WorkspaceCleanupService.subtreeIds(
      collectionId,
      _ordered(target.section),
    );

    _draft.collections = _draft.collections
        .where((c) => !toRemove.contains(c.id))
        .toList();
    _draft.items = _draft.items
        .where((i) => !toRemove.contains(i.collectionId))
        .toList();
    normalizeOrders(target.section);
    return toRemove;
  }

  void reorderCollections(
    BookmarkSection section,
    List<BookmarkCollection> visible,
    int oldIndex,
    int newIndex,
  ) {
    if (oldIndex < 0 ||
        oldIndex >= visible.length ||
        newIndex < 0 ||
        newIndex >= visible.length ||
        oldIndex == newIndex) {
      return;
    }

    final list = List<BookmarkCollection>.from(_ordered(section));
    final moved = visible[oldIndex];
    final targetAnchor = visible[newIndex];
    final fullOldIndex = list.indexWhere((c) => c.id == moved.id);
    final fullNewIndex = list.indexWhere((c) => c.id == targetAnchor.id);
    if (fullOldIndex < 0 || fullNewIndex < 0) return;

    list.removeAt(fullOldIndex);
    list.insert(fullNewIndex, moved);

    applyOrder(list);
  }

  void applyOrder(List<BookmarkCollection> list) {
    final orderMap = <String, int>{
      for (var i = 0; i < list.length; i++) list[i].id: i,
    };
    _draft.collections = _draft.collections.map((c) {
      final order = orderMap[c.id];
      return order == null ? c : c.copyWith(order: order);
    }).toList();
  }

  int mergeCollections({
    required BookmarkSection section,
    required List<String> sourceCollectionIds,
    required String targetCollectionId,
    bool deleteSources = true,
  }) {
    final targetCol = _draft.collections
        .where((c) => c.section == section && c.id == targetCollectionId)
        .firstOrNull;
    if (targetCol == null) return 0;

    final sectionColMap = <String, BookmarkCollection>{
      for (final c in _draft.collections)
        if (c.section == section) c.id: c,
    };

    final validSourceIds = <String>{};
    for (final id in sourceCollectionIds) {
      if (id != targetCollectionId && sectionColMap.containsKey(id)) {
        validSourceIds.add(id);
      }
    }
    if (validSourceIds.isEmpty) return 0;

    final now = DateTime.now().toUtc();
    final deletableSourceIds = deleteSources
        ? validSourceIds.where((id) {
            final col = sectionColMap[id]!;
            return !col.isPinnedSystemCollection &&
                !WorkspaceCleanupService.isProtectedChromeRoot(col);
          }).toSet()
        : <String>{};

    // Determine safe fallback parent for target if one of its ancestors is deleted.
    String? safeTargetParentId = targetCol.parentId;
    final seenTargetAncestors = <String>{targetCollectionId};
    var ancestor = targetCol.parentId;
    while (ancestor != null && seenTargetAncestors.add(ancestor)) {
      final parent = sectionColMap[ancestor]?.parentId;
      if (deletableSourceIds.contains(ancestor)) safeTargetParentId = parent;
      ancestor = parent;
    }

    if (deletableSourceIds.isNotEmpty) {
      _draft.collections = _draft.collections
          .where((c) => !deletableSourceIds.contains(c.id))
          .map((c) {
            if (c.section != section) return c;
            if (c.id == targetCollectionId) {
              if (safeTargetParentId == c.parentId) return c;
              return c.copyWith(
                parentId: safeTargetParentId,
                clearParentId: safeTargetParentId == null,
                updatedAt: now,
              );
            }
            if (c.parentId != null && deletableSourceIds.contains(c.parentId)) {
              return c.copyWith(parentId: targetCollectionId, updatedAt: now);
            }
            return c;
          })
          .toList();
    }

    final seenKeys = _draft.items
        .where((i) => i.collectionId == targetCollectionId)
        .map(WorkspaceCleanupService.canonicalDedupeKey)
        .toSet();
    var nextOrder = _draft.nextItemOrder(targetCollectionId);

    final colOrderById = <String, int>{
      for (final c in sectionColMap.values) c.id: c.order,
    };
    final sourceItems =
        _draft.items
            .where((i) => validSourceIds.contains(i.collectionId))
            .toList()
          ..sort((a, b) {
            final colCmp = (colOrderById[a.collectionId] ?? 0).compareTo(
              colOrderById[b.collectionId] ?? 0,
            );
            return colCmp != 0 ? colCmp : a.order.compareTo(b.order);
          });

    if (deleteSources) {
      final dropIds = <String>{};
      final remappedById = <String, BookmarkItem>{};
      for (final item in sourceItems) {
        final key = WorkspaceCleanupService.canonicalDedupeKey(item);
        if (!seenKeys.add(key)) {
          dropIds.add(item.id);
        } else {
          remappedById[item.id] = item.copyWith(
            collectionId: targetCollectionId,
            order: nextOrder++,
            updatedAt: now,
          );
        }
      }
      _draft.items = _draft.items
          .where((i) => !dropIds.contains(i.id))
          .map((i) => remappedById[i.id] ?? i)
          .toList();
    } else {
      final copied = <BookmarkItem>[];
      for (final item in sourceItems) {
        final key = WorkspaceCleanupService.canonicalDedupeKey(item);
        if (!seenKeys.add(key)) continue;
        copied.add(
          item.copyWith(
            id: 'item_${section.name}_${now.microsecondsSinceEpoch}_${_draft.nextLocalId()}',
            collectionId: targetCollectionId,
            order: nextOrder++,
            clearExternalId: true,
            updatedAt: now,
          ),
        );
      }
      if (copied.isNotEmpty) {
        _draft.items = <BookmarkItem>[..._draft.items, ...copied];
      }
    }

    normalizeOrders(section);
    _draft.normalizeItemOrders(targetCollectionId);
    return validSourceIds.length;
  }

  Map<String, String> mergeDuplicates(
    BookmarkSection section,
    Map<String, List<String>> groups,
  ) {
    final now = DateTime.now().toUtc();
    final dupToKeep = <String, String>{};
    groups.forEach((keepId, dupIds) {
      for (final dupId in dupIds) {
        dupToKeep[dupId] = keepId;
      }
    });

    // Re-parent any child folders under merged collections to the kept folder.
    _draft.collections = _draft.collections
        .where((c) => !dupToKeep.containsKey(c.id))
        .map((c) {
          final nextParent = c.parentId != null
              ? (dupToKeep[c.parentId!] ?? c.parentId)
              : null;
          return nextParent == c.parentId
              ? c
              : c.copyWith(parentId: nextParent, updatedAt: now);
        })
        .toList();

    // Keep canonical items in each target folder and drop duplicates moved in.
    final seenKeysByTarget = <String, Set<String>>{};
    final nextOrderByTarget = <String, int>{};
    for (final keepId in groups.keys) {
      final existingInKeep = _draft.items
          .where((i) => i.collectionId == keepId)
          .toList();
      seenKeysByTarget[keepId] = existingInKeep
          .map(WorkspaceCleanupService.canonicalDedupeKey)
          .toSet();
      nextOrderByTarget[keepId] = _draft.nextItemOrder(keepId);
    }

    final updatedItems = <BookmarkItem>[];
    for (final item in _draft.items) {
      final targetKeepId = dupToKeep[item.collectionId];
      if (targetKeepId == null) {
        updatedItems.add(item);
        continue;
      }
      final seenKeys = seenKeysByTarget[targetKeepId]!;
      final dedupeKey = WorkspaceCleanupService.canonicalDedupeKey(item);
      if (!seenKeys.add(dedupeKey)) {
        continue;
      }
      final nextOrder = nextOrderByTarget[targetKeepId]!;
      nextOrderByTarget[targetKeepId] = nextOrder + 1;
      updatedItems.add(
        item.copyWith(
          collectionId: targetKeepId,
          order: nextOrder,
          updatedAt: now,
        ),
      );
    }
    _draft.items = updatedItems;
    normalizeOrders(section);
    for (final keepId in groups.keys) {
      _draft.normalizeItemOrders(keepId);
    }
    return dupToKeep;
  }

  List<BookmarkCollection> mergeImported({
    required BookmarkSection section,
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
    bool replaceSection = false,
  }) {
    if (replaceSection) {
      _draft.collections = _draft.collections
          .where((c) => c.section != section)
          .toList();
      _draft.items = _draft.items.where((i) => i.section != section).toList();
    }

    final existingColIds = _draft.collections.map((c) => c.id).toSet();
    final existingItemIds = _draft.items.map((i) => i.id).toSet();
    final now = DateTime.now().toUtc();

    final colIdRemap = <String, String>{};
    var colOrder = _draft.collections.where((c) => c.section == section).length;

    final newCols = <BookmarkCollection>[];
    for (final col in collections) {
      var targetId = col.id;
      if (existingColIds.contains(targetId)) {
        targetId = '${col.id}_${now.microsecondsSinceEpoch}_${newCols.length}';
      }
      colIdRemap[col.id] = targetId;
      existingColIds.add(targetId);
      newCols.add(
        col.copyWith(
          id: targetId,
          parentId: col.parentId != null ? colIdRemap[col.parentId!] : null,
          order: colOrder++,
        ),
      );
    }

    final newItems = <BookmarkItem>[];
    for (final item in items) {
      final mappedColId = colIdRemap[item.collectionId] ?? item.collectionId;
      var targetId = item.id;
      if (existingItemIds.contains(targetId)) {
        targetId =
            '${item.id}_${now.microsecondsSinceEpoch}_${newItems.length}';
      }
      existingItemIds.add(targetId);
      newItems.add(item.copyWith(id: targetId, collectionId: mappedColId));
    }

    _draft.collections = <BookmarkCollection>[
      ..._draft.collections,
      ...newCols,
    ];
    _draft.items = <BookmarkItem>[..._draft.items, ...newItems];
    return newCols;
  }

  void normalizeOrders(BookmarkSection section) {
    final cols = _draft.collections.where((c) => c.section == section).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    applyOrder(cols);
  }
}
