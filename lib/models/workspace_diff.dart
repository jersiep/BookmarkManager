import 'bookmark_collection.dart';
import 'bookmark_item.dart';

class WorkspaceDiff {
  const WorkspaceDiff({
    this.addedCollections = const <BookmarkCollection>[],
    this.updatedCollections = const <BookmarkCollection>[],
    this.deletedCollections = const <BookmarkCollection>[],
    this.reorderedCollectionIds = const <String>[],
    this.addedItems = const <BookmarkItem>[],
    this.updatedItems = const <BookmarkItem>[],
    this.movedItems = const <BookmarkItem>[],
    this.reorderedItems = const <BookmarkItem>[],
    this.deletedItems = const <BookmarkItem>[],
  });

  final List<BookmarkCollection> addedCollections;
  final List<BookmarkCollection> updatedCollections;
  final List<BookmarkCollection> deletedCollections;
  final List<String> reorderedCollectionIds;

  final List<BookmarkItem> addedItems;
  final List<BookmarkItem> updatedItems;
  final List<BookmarkItem> movedItems;
  final List<BookmarkItem> reorderedItems;
  final List<BookmarkItem> deletedItems;

  int get addedCount => addedCollections.length + addedItems.length;
  int get updatedCount => updatedCollections.length + updatedItems.length;
  int get movedCount => movedItems.length;
  int get reorderedCount =>
      reorderedCollectionIds.length + reorderedItems.length;
  int get deletedCount => deletedCollections.length + deletedItems.length;

  int get totalChanges =>
      addedCount + updatedCount + movedCount + reorderedCount + deletedCount;

  bool get isEmpty => totalChanges == 0;
  bool get isNotEmpty => totalChanges > 0;
}
