import 'package:flutter/foundation.dart';

import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/workspace_diff.dart';

class WorkspaceDiffService {
  const WorkspaceDiffService();

  WorkspaceDiff computeDiff({
    required BookmarkSection section,
    required List<BookmarkCollection> committedCollections,
    required List<BookmarkItem> committedItems,
    required List<BookmarkCollection> workingCollections,
    required List<BookmarkItem> workingItems,
  }) {
    final cCols = <String, BookmarkCollection>{
      for (final c in committedCollections)
        if (c.section == section) c.id: c,
    };
    final wCols = <String, BookmarkCollection>{
      for (final c in workingCollections)
        if (c.section == section) c.id: c,
    };

    final addedCollections = <BookmarkCollection>[];
    final updatedCollections = <BookmarkCollection>[];
    final deletedCollections = <BookmarkCollection>[];
    final reorderedCollectionIds = <String>[];

    for (final entry in wCols.entries) {
      final prev = cCols[entry.key];
      final curr = entry.value;
      if (prev == null) {
        addedCollections.add(curr);
      } else {
        final contentChanged =
            prev.title != curr.title ||
            prev.description != curr.description ||
            prev.parentId != curr.parentId;
        if (contentChanged) {
          updatedCollections.add(curr);
        } else if (prev.order != curr.order) {
          reorderedCollectionIds.add(curr.id);
        }
      }
    }

    for (final entry in cCols.entries) {
      if (!wCols.containsKey(entry.key)) {
        deletedCollections.add(entry.value);
      }
    }

    final cItems = <String, BookmarkItem>{
      for (final i in committedItems)
        if (i.section == section) i.id: i,
    };
    final wItems = <String, BookmarkItem>{
      for (final i in workingItems)
        if (i.section == section) i.id: i,
    };

    final addedItems = <BookmarkItem>[];
    final updatedItems = <BookmarkItem>[];
    final movedItems = <BookmarkItem>[];
    final reorderedItems = <BookmarkItem>[];
    final deletedItems = <BookmarkItem>[];

    for (final entry in wItems.entries) {
      final prev = cItems[entry.key];
      final curr = entry.value;
      if (prev == null) {
        addedItems.add(curr);
      } else {
        final moved = prev.collectionId != curr.collectionId;
        final contentChanged =
            prev.title != curr.title ||
            prev.url != curr.url ||
            prev.subtitle != curr.subtitle ||
            prev.notes != curr.notes ||
            !listEquals(prev.tags, curr.tags) ||
            prev.addedAt != curr.addedAt;
        final reordered = prev.order != curr.order;

        if (moved) {
          movedItems.add(curr);
        } else if (contentChanged) {
          updatedItems.add(curr);
        } else if (reordered) {
          reorderedItems.add(curr);
        }
      }
    }

    for (final entry in cItems.entries) {
      if (!wItems.containsKey(entry.key)) {
        deletedItems.add(entry.value);
      }
    }

    return WorkspaceDiff(
      addedCollections: addedCollections,
      updatedCollections: updatedCollections,
      deletedCollections: deletedCollections,
      reorderedCollectionIds: reorderedCollectionIds,
      addedItems: addedItems,
      updatedItems: updatedItems,
      movedItems: movedItems,
      reorderedItems: reorderedItems,
      deletedItems: deletedItems,
    );
  }
}
