import 'bookmark_section.dart';

class BookmarkDragPayload {
  const BookmarkDragPayload({required this.section, required this.itemIds});

  final BookmarkSection section;
  final List<String> itemIds;
}
