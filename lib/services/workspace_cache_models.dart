import 'dart:convert';

import '../models/auth_user.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';

class CachedWorkspaceSnapshot {
  static const int currentSchemaVersion = 1;

  const CachedWorkspaceSnapshot({
    this.schemaVersion = currentSchemaVersion,
    required this.user,
    required this.collections,
    required this.items,
    required this.cachedAt,
  });

  final int schemaVersion;
  final AuthUser user;
  final List<BookmarkCollection> collections;
  final List<BookmarkItem> items;
  final DateTime cachedAt;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'schemaVersion': schemaVersion,
      'userId': user.id,
      'collections': collections
          .map((c) => c.toMap())
          .toList(growable: false),
      'items': items.map((i) => i.toMap()).toList(growable: false),
      'cachedAt': cachedAt.toUtc().toIso8601String(),
    };
  }

  static CachedWorkspaceSnapshot? fromMap(
    Map<String, dynamic> map,
    AuthUser user,
  ) {
    final version = (map['schemaVersion'] as num?)?.toInt();
    if (version != currentSchemaVersion) return null;

    final legacy = map['user'];
    final id = map['userId'] ?? (legacy is Map ? legacy['id'] : null);
    final collectionsRaw = map['collections'];
    final itemsRaw = map['items'];
    final cachedAtRaw = map['cachedAt'];
    if (id != user.id || collectionsRaw is! List || itemsRaw is! List) {
      return null;
    }

    final collections = <BookmarkCollection>[];
    for (final entry in collectionsRaw) {
      if (entry is! Map) return null;
      collections.add(
        BookmarkCollection.fromMap(Map<String, dynamic>.from(entry)),
      );
    }

    final items = <BookmarkItem>[];
    for (final entry in itemsRaw) {
      if (entry is! Map) return null;
      items.add(BookmarkItem.fromMap(Map<String, dynamic>.from(entry)));
    }

    final parsedDate = cachedAtRaw is String
        ? DateTime.tryParse(cachedAtRaw)?.toUtc()
        : null;

    return CachedWorkspaceSnapshot(
      schemaVersion: version!,
      user: user,
      collections: collections,
      items: items,
      cachedAt: parsedDate ?? DateTime.now().toUtc(),
    );
  }
}

String encodeWorkspaceCacheSnapshot(CachedWorkspaceSnapshot snapshot) {
  return jsonEncode(snapshot.toMap());
}

CachedWorkspaceSnapshot? decodeWorkspaceCacheSnapshot(
  (String, AuthUser) input,
) {
  try {
    final decoded = jsonDecode(input.$1);
    if (decoded is! Map) return null;
    return CachedWorkspaceSnapshot.fromMap(
      Map<String, dynamic>.from(decoded),
      input.$2,
    );
  } catch (_) {
    return null;
  }
}
