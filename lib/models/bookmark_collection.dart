import 'bookmark_section.dart';

class BookmarkCollection {
  const BookmarkCollection({
    required this.id,
    required this.section,
    this.parentId,
    required this.title,
    this.description = '',
    this.externalId,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final BookmarkSection section;
  final String? parentId;
  final String title;
  final String description;
  final String? externalId;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isLikedVideos {
    if (section != BookmarkSection.youtube) return false;
    final ext = (externalId ?? '').toUpperCase();
    final lower = title.trim().toLowerCase();
    return ext == 'LL' || lower == 'liked videos' || lower == 'понравившиеся';
  }

  bool get isWatchLater {
    if (section != BookmarkSection.youtube) return false;
    final ext = (externalId ?? '').toUpperCase();
    final lower = title.trim().toLowerCase();
    return ext == 'WL' ||
        ext == 'PL_DEMO_WATCH_LATER' ||
        lower == 'watch later' ||
        lower.startsWith('watch later') ||
        lower == 'смотреть позже';
  }

  bool get isPinnedSystemCollection => isLikedVideos || isWatchLater;

  BookmarkCollection copyWith({
    String? id,
    BookmarkSection? section,
    String? parentId,
    bool clearParentId = false,
    String? title,
    String? description,
    String? externalId,
    bool clearExternalId = false,
    int? order,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookmarkCollection(
      id: id ?? this.id,
      section: section ?? this.section,
      parentId: clearParentId ? null : (parentId ?? this.parentId),
      title: title ?? this.title,
      description: description ?? this.description,
      externalId: clearExternalId ? null : (externalId ?? this.externalId),
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'section': section.name,
      'parentId': parentId,
      'title': title,
      'description': description,
      'externalId': externalId,
      'order': order,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory BookmarkCollection.fromMap(Map<String, dynamic> map) {
    final now = DateTime.now().toUtc();
    return BookmarkCollection(
      id: (map['id'] as String?) ?? '',
      section:
          BookmarkSection.values.asNameMap()[map['section'] as String?] ??
          BookmarkSection.chrome,
      parentId: map['parentId'] as String?,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      externalId: map['externalId'] as String?,
      order: (map['order'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ?? now,
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ?? now,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is BookmarkCollection &&
            other.id == id &&
            other.section == section &&
            other.parentId == parentId &&
            other.title == title &&
            other.description == description &&
            other.externalId == externalId &&
            other.order == order &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt);
  }

  @override
  int get hashCode => Object.hash(
    id,
    section,
    parentId,
    title,
    description,
    externalId,
    order,
    createdAt,
    updatedAt,
  );
}
