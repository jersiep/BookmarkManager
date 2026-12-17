import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/services/workspace_diff_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const diffService = WorkspaceDiffService();
  final now = DateTime.utc(2026, 12, 1);

  final colA = BookmarkCollection(
    id: 'c1',
    section: BookmarkSection.youtube,
    title: 'Playlist A',
    order: 0,
    createdAt: now,
    updatedAt: now,
  );
  final colB = BookmarkCollection(
    id: 'c2',
    section: BookmarkSection.youtube,
    title: 'Playlist B',
    order: 1,
    createdAt: now,
    updatedAt: now,
  );

  final item1 = BookmarkItem(
    id: 'i1',
    section: BookmarkSection.youtube,
    collectionId: 'c1',
    title: 'Video 1',
    url: 'https://www.youtube.com/watch?v=1xipg02Wu8s',
    order: 0,
    addedAt: now,
    updatedAt: now,
  );

  test('detects empty diff when working matches committed', () {
    final diff = diffService.computeDiff(
      section: BookmarkSection.youtube,
      committedCollections: <BookmarkCollection>[colA, colB],
      committedItems: <BookmarkItem>[item1],
      workingCollections: <BookmarkCollection>[colA, colB],
      workingItems: <BookmarkItem>[item1],
    );
    expect(diff.isEmpty, isTrue);
    expect(diff.totalChanges, 0);
  });

  test('detects added, updated, moved, reordered, and deleted entries', () {
    final colC = colA.copyWith(id: 'c3', title: 'Playlist C', order: 2);
    final item2 = item1.copyWith(id: 'i2', title: 'Added Video');
    final movedItem1 = item1.copyWith(collectionId: 'c2', order: 0);

    final diff = diffService.computeDiff(
      section: BookmarkSection.youtube,
      committedCollections: <BookmarkCollection>[colA, colB],
      committedItems: <BookmarkItem>[item1],
      workingCollections: <BookmarkCollection>[
        colA.copyWith(title: 'Playlist A Renamed'),
        colC,
      ],
      workingItems: <BookmarkItem>[movedItem1, item2],
    );

    expect(diff.addedCollections.length, 1);
    expect(diff.updatedCollections.length, 1);
    expect(diff.deletedCollections.length, 1);
    expect(diff.movedItems.length, 1);
    expect(diff.addedItems.length, 1);
    expect(diff.totalChanges, 5);
  });
}
