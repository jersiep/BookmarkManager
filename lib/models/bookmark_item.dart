import 'package:flutter/foundation.dart';

import 'bookmark_section.dart';

class BookmarkItem {
  const BookmarkItem({
    required this.id,
    required this.section,
    required this.collectionId,
    required this.title,
    required this.url,
    this.subtitle = '',
    this.thumbnailUrl,
    this.notes = '',
    this.tags = const <String>[],
    required this.order,
    required this.addedAt,
    required this.updatedAt,
    this.publishedAt,
    this.durationSeconds,
    this.externalId,
  });

  final String id;
  final BookmarkSection section;
  final String collectionId;
  final String title;
  final String url;
  final String subtitle;
  final String? thumbnailUrl;
  final String notes;
  final List<String> tags;
  final int order;
  final DateTime addedAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;
  final int? durationSeconds;
  final String? externalId;

  BookmarkItem copyWith({
    String? id,
    BookmarkSection? section,
    String? collectionId,
    String? title,
    String? url,
    String? subtitle,
    String? thumbnailUrl,
    bool clearThumbnailUrl = false,
    String? notes,
    List<String>? tags,
    int? order,
    DateTime? addedAt,
    DateTime? updatedAt,
    DateTime? publishedAt,
    bool clearPublishedAt = false,
    int? durationSeconds,
    bool clearDurationSeconds = false,
    String? externalId,
    bool clearExternalId = false,
  }) {
    return BookmarkItem(
      id: id ?? this.id,
      section: section ?? this.section,
      collectionId: collectionId ?? this.collectionId,
      title: title ?? this.title,
      url: url ?? this.url,
      subtitle: subtitle ?? this.subtitle,
      thumbnailUrl: clearThumbnailUrl
          ? null
          : (thumbnailUrl ?? this.thumbnailUrl),
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      order: order ?? this.order,
      addedAt: addedAt ?? this.addedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      publishedAt: clearPublishedAt ? null : (publishedAt ?? this.publishedAt),
      durationSeconds: clearDurationSeconds
          ? null
          : (durationSeconds ?? this.durationSeconds),
      externalId: clearExternalId ? null : (externalId ?? this.externalId),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'section': section.name,
      'collectionId': collectionId,
      'title': title,
      'url': url,
      'subtitle': subtitle,
      'thumbnailUrl': thumbnailUrl,
      'notes': notes,
      'tags': tags,
      'order': order,
      'addedAt': addedAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'publishedAt': publishedAt?.toUtc().toIso8601String(),
      'durationSeconds': durationSeconds,
      'externalId': externalId,
    };
  }

  factory BookmarkItem.fromMap(Map<String, dynamic> map) {
    final now = DateTime.now().toUtc();
    final publishedRaw = map['publishedAt'] as String?;
    final rawTags = map['tags'];
    return BookmarkItem(
      id: (map['id'] as String?) ?? '',
      section:
          BookmarkSection.values.asNameMap()[map['section'] as String?] ??
          BookmarkSection.chrome,
      collectionId: (map['collectionId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      url: (map['url'] as String?) ?? '',
      subtitle: (map['subtitle'] as String?) ?? '',
      thumbnailUrl: map['thumbnailUrl'] as String?,
      notes: (map['notes'] as String?) ?? '',
      tags: rawTags is List
          ? rawTags.whereType<String>().toList(growable: false)
          : const <String>[],
      order: (map['order'] as num?)?.toInt() ?? 0,
      addedAt: DateTime.tryParse((map['addedAt'] as String?) ?? '') ?? now,
      updatedAt: DateTime.tryParse((map['updatedAt'] as String?) ?? '') ?? now,
      publishedAt: publishedRaw != null
          ? DateTime.tryParse(publishedRaw)
          : null,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt(),
      externalId: map['externalId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is BookmarkItem &&
            other.id == id &&
            other.section == section &&
            other.collectionId == collectionId &&
            other.title == title &&
            other.url == url &&
            other.subtitle == subtitle &&
            other.thumbnailUrl == thumbnailUrl &&
            other.notes == notes &&
            listEquals(other.tags, tags) &&
            other.order == order &&
            other.addedAt == addedAt &&
            other.updatedAt == updatedAt &&
            other.publishedAt == publishedAt &&
            other.durationSeconds == durationSeconds &&
            other.externalId == externalId);
  }

  @override
  int get hashCode => Object.hash(
    id,
    section,
    collectionId,
    title,
    url,
    subtitle,
    thumbnailUrl,
    notes,
    Object.hashAll(tags),
    order,
    addedAt,
    updatedAt,
    publishedAt,
    durationSeconds,
    externalId,
  );
}
