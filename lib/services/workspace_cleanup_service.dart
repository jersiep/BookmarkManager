import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../utils/url_utils.dart';

enum CleanupActionId {
  removeUnavailableVideos,
  removeDuplicateItems,
  removeEmptyCollections,
  mergeDuplicateCollections,
  cleanTrackingUrls,
  upgradeHttpToHttps,
  sortBySourceAndLock,
}

class CleanupAnalysis {
  CleanupAnalysis({
    this.unavailableVideoIds = const <String>[],
    this.duplicateItemIds = const <String>[],
    this.emptyCollectionIds = const <String>[],
    this.duplicateCollectionGroups = const <String, List<String>>{},
    this.cleanableUrls = const <String, String>{},
    this.upgradableHttpUrls = const <String, String>{},
    this.sortableCollectionCount = 0,
    this.orderByItemId = const <String, int>{},
  });

  final List<String> unavailableVideoIds;
  final List<String> duplicateItemIds;
  final List<String> emptyCollectionIds;
  final Map<String, List<String>> duplicateCollectionGroups;
  final Map<String, String> cleanableUrls;
  final Map<String, String> upgradableHttpUrls;
  final int sortableCollectionCount;
  final Map<String, int> orderByItemId;

  int get duplicateCollectionsToRemoveCount => duplicateCollectionGroups.values
      .fold(0, (sum, list) => sum + list.length);

  late final int totalActionableCount =
      <String>{
        ...unavailableVideoIds,
        ...duplicateItemIds,
        ...cleanableUrls.keys,
        ...upgradableHttpUrls.keys,
      }.length +
      <String>{
        ...emptyCollectionIds,
        ...duplicateCollectionGroups.values.expand((ids) => ids),
      }.length;
}

class WorkspaceCleanupService {
  const WorkspaceCleanupService();

  static const Set<String> _unavailableTitles = <String>{
    'deleted video',
    'private video',
    'unavailable video',
    'удалённое видео',
    'удаленное видео',
    'видео с ограниченным доступом',
    'недоступное видео',
  };

  static const Set<String> _unavailableNotes = <String>{
    'this video is unavailable.',
    'this video is private.',
  };

  static const Set<String> _trackingQueryParams = <String>{
    'fbclid',
    'gclid',
    'yclid',
    'mc_cid',
    'mc_eid',
    'si',
    'ref',
    'ref_src',
    '_hsenc',
    '_hsmi',
    'igshid',
    'spm',
  };

  static bool isUnavailableYouTubeVideo(BookmarkItem item) {
    if (item.section != BookmarkSection.youtube) return false;
    final title = item.title.trim().toLowerCase();
    final notes = item.notes.trim().toLowerCase();
    return _unavailableTitles.contains(title) ||
        _unavailableNotes.contains(notes);
  }

  static bool isProtectedChromeRoot(BookmarkCollection col) {
    if (col.section != BookmarkSection.chrome || col.parentId != null) {
      return false;
    }
    const rootExternalIds = <String>{'1', '2', '3'};
    const rootTitles = <String>{
      'bookmarks bar',
      'other bookmarks',
      'mobile bookmarks',
      'панель закладок',
      'другие закладки',
      'мобильные закладки',
    };
    return (col.externalId != null &&
            rootExternalIds.contains(col.externalId)) ||
        rootTitles.contains(col.title.trim().toLowerCase());
  }

  static String cleanUrl(String rawUrl, {required BookmarkSection section}) {
    if (section == BookmarkSection.youtube) {
      final videoId = UrlUtils.extractYouTubeVideoId(rawUrl);
      if (videoId != null) {
        return UrlUtils.youtubeWatchUrl(videoId);
      }
      return rawUrl;
    }

    try {
      final uri = Uri.tryParse(rawUrl.trim());
      if (uri == null || !uri.hasScheme) return rawUrl;
      final scheme = uri.scheme.toLowerCase();
      if (scheme != 'http' && scheme != 'https') return rawUrl;
      final params = uri.queryParametersAll;
      if (params.isEmpty) return rawUrl;

      var removedAny = false;
      final kept = <String, List<String>>{};
      params.forEach((key, values) {
        final lowerKey = key.toLowerCase();
        if (lowerKey.startsWith('utm_') ||
            _trackingQueryParams.contains(lowerKey)) {
          removedAny = true;
        } else {
          kept[key] = values;
        }
      });
      if (!removedAny) return rawUrl;

      if (kept.isEmpty) {
        return Uri(
          scheme: uri.scheme,
          userInfo: uri.userInfo.isEmpty ? null : uri.userInfo,
          host: uri.host,
          port: uri.hasPort ? uri.port : null,
          path: uri.path,
          fragment: uri.hasFragment ? uri.fragment : null,
        ).toString();
      }
      return uri.replace(queryParameters: kept).toString();
    } catch (_) {
      return rawUrl;
    }
  }

  static String? tryUpgradeHttpToHttps(String rawUrl) {
    try {
      final uri = Uri.tryParse(rawUrl.trim());
      if (uri == null || uri.scheme.toLowerCase() != 'http') return null;
      final host = uri.host.toLowerCase();
      if (host.isEmpty) return null;
      if (_isLocalOrPrivateHost(host)) return null;
      return uri.replace(scheme: 'https').toString();
    } catch (_) {
      return null;
    }
  }

  static bool _isLocalOrPrivateHost(String host) {
    if (host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '0.0.0.0' ||
        host == '::1' ||
        host.endsWith('.local')) {
      return true;
    }
    final parts = host.split('.');
    if (parts.length == 4) {
      final octets = parts.map(int.tryParse).toList();
      if (octets.every((o) => o != null)) {
        final a = octets[0]!;
        final b = octets[1]!;
        if (a == 10) return true;
        if (a == 192 && b == 168) return true;
        if (a == 172 && b >= 16 && b <= 31) return true;
      }
    }
    return false;
  }

  static String canonicalDedupeKey(BookmarkItem item) {
    if (item.section == BookmarkSection.youtube) {
      final videoId = UrlUtils.extractYouTubeVideoId(item.url);
      if (videoId != null) return videoId;
      return UrlUtils.normalizeUrl(item.url).toLowerCase();
    }

    final cleaned = cleanUrl(item.url, section: BookmarkSection.chrome);
    try {
      final uri = Uri.tryParse(cleaned);
      if (uri == null || !uri.hasScheme) {
        return UrlUtils.normalizeUrl(cleaned).toLowerCase();
      }
      var path = uri.path;
      if (path.length > 1 && path.endsWith('/')) {
        path = path.substring(0, path.length - 1);
      }
      final sortedParams = uri.queryParametersAll.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      final normalized = uri.replace(
        scheme: 'https',
        host: uri.host.toLowerCase(),
        path: path,
        queryParameters: sortedParams.isEmpty
            ? null
            : <String, List<String>>{
                for (final e in sortedParams) e.key: e.value,
              },
      );
      return normalized.toString();
    } catch (_) {
      return UrlUtils.normalizeUrl(cleaned).toLowerCase();
    }
  }

  static List<BookmarkItem> sortedCollectionItems(
    List<BookmarkItem> items, {
    required BookmarkSection section,
  }) {
    final sorted = List<BookmarkItem>.from(items);
    sorted.sort((a, b) {
      final srcCmp = a.subtitle.trim().toLowerCase().compareTo(
        b.subtitle.trim().toLowerCase(),
      );
      if (srcCmp != 0) return srcCmp;
      if (section == BookmarkSection.youtube) {
        final dateCmp = b.addedAt.compareTo(a.addedAt);
        if (dateCmp != 0) return dateCmp;
      }
      final titleCmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
      return titleCmp != 0 ? titleCmp : a.id.compareTo(b.id);
    });
    return sorted;
  }

  static Set<String> subtreeIds(
    String rootId,
    List<BookmarkCollection> sectionCollections,
  ) {
    final result = <String>{rootId};
    var added = true;
    while (added) {
      added = false;
      for (final col in sectionCollections) {
        if (col.parentId != null &&
            result.contains(col.parentId) &&
            result.add(col.id)) {
          added = true;
        }
      }
    }
    return result;
  }

  CleanupAnalysis analyze({
    required BookmarkSection section,
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
    String? selectedCollectionId,
    Set<String> excludedCollectionIds = const <String>{},
  }) {
    final excludeCols =
        selectedCollectionId == null && excludedCollectionIds.isNotEmpty;
    final sectionCollections =
        collections
            .where(
              (c) =>
                  c.section == section &&
                  (!excludeCols || !excludedCollectionIds.contains(c.id)),
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final colOrderById = <String, int>{
      for (var i = 0; i < sectionCollections.length; i++)
        sectionCollections[i].id: i,
    };

    final sectionItems = items.where((i) => i.section == section).toList();
    final scopedItems = selectedCollectionId == null
        ? (excludeCols
              ? sectionItems
                    .where((i) => !excludedCollectionIds.contains(i.collectionId))
                    .toList()
              : sectionItems)
        : sectionItems
              .where((i) => i.collectionId == selectedCollectionId)
              .toList();

    // 1. Unavailable YouTube videos
    final unavailableVideoIds = section == BookmarkSection.youtube
        ? scopedItems.where(isUnavailableYouTubeVideo).map((i) => i.id).toList()
        : const <String>[];

    final byCol = <String, List<BookmarkItem>>{};
    for (final item in scopedItems) {
      (byCol[item.collectionId] ??= []).add(item);
    }
    for (final list in byCol.values) {
      list.sort((a, b) => a.order.compareTo(b.order));
    }

    // 2. Duplicate items
    final duplicateItemIds = <String>[];
    if (section == BookmarkSection.youtube) {
      for (final list in byCol.values) {
        final seen = <String>{};
        for (final item in list) {
          final key = canonicalDedupeKey(item);
          if (!seen.add(key)) {
            duplicateItemIds.add(item.id);
          }
        }
      }
    } else {
      final ordered = List<BookmarkItem>.from(scopedItems)
        ..sort((a, b) {
          final colCmp = (colOrderById[a.collectionId] ?? 0).compareTo(
            colOrderById[b.collectionId] ?? 0,
          );
          return colCmp != 0 ? colCmp : a.order.compareTo(b.order);
        });
      final seen = <String>{};
      for (final item in ordered) {
        final key = canonicalDedupeKey(item);
        if (!seen.add(key)) {
          duplicateItemIds.add(item.id);
        }
      }
    }

    // 3. Empty collections
    final itemCountByCol = <String, int>{};
    for (final item in sectionItems) {
      itemCountByCol[item.collectionId] =
          (itemCountByCol[item.collectionId] ?? 0) + 1;
    }

    final selectedChromeSubtree =
        (section == BookmarkSection.chrome && selectedCollectionId != null)
        ? subtreeIds(selectedCollectionId, sectionCollections)
        : null;

    final emptyCollectionIds = <String>[];
    final candidateCols = selectedCollectionId == null
        ? sectionCollections
        : sectionCollections
              .where(
                (c) => selectedChromeSubtree != null
                    ? selectedChromeSubtree.contains(c.id)
                    : c.id == selectedCollectionId,
              )
              .toList();

    if (section == BookmarkSection.youtube) {
      for (final col in candidateCols) {
        if (col.isPinnedSystemCollection) continue;
        if ((itemCountByCol[col.id] ?? 0) == 0) {
          emptyCollectionIds.add(col.id);
        }
      }
    } else {
      final childrenByParent = <String, List<String>>{};
      for (final col in sectionCollections) {
        final parentId = col.parentId;
        if (parentId != null) {
          childrenByParent.putIfAbsent(parentId, () => <String>[]).add(col.id);
        }
      }
      final markedEmpty = <String>{};
      var changed = true;
      while (changed) {
        changed = false;
        for (final col in sectionCollections) {
          if (markedEmpty.contains(col.id) || isProtectedChromeRoot(col)) {
            continue;
          }
          if ((itemCountByCol[col.id] ?? 0) > 0) continue;
          final childIds = childrenByParent[col.id] ?? const <String>[];
          if (childIds.every(markedEmpty.contains)) {
            markedEmpty.add(col.id);
            changed = true;
          }
        }
      }
      for (final col in candidateCols) {
        if (markedEmpty.contains(col.id)) {
          emptyCollectionIds.add(col.id);
        }
      }
    }

    // 4. Duplicate collections (same title, same parentId for Chrome)
    final duplicateCollectionGroups = <String, List<String>>{};
    if (selectedCollectionId == null || selectedChromeSubtree != null) {
      final groups =
          <({String? parentId, String titleKey}), List<BookmarkCollection>>{};
      for (final col in sectionCollections) {
        if (col.isPinnedSystemCollection || isProtectedChromeRoot(col)) {
          continue;
        }
        if (selectedChromeSubtree != null &&
            (col.parentId == null ||
                !selectedChromeSubtree.contains(col.parentId))) {
          continue;
        }
        final titleKey = col.title.trim().toLowerCase();
        if (titleKey.isEmpty) continue;
        final key = (
          parentId: section == BookmarkSection.chrome ? col.parentId : null,
          titleKey: titleKey,
        );
        groups.putIfAbsent(key, () => <BookmarkCollection>[]).add(col);
      }
      for (final group in groups.values) {
        if (group.length < 2) continue;
        group.sort((a, b) => a.order.compareTo(b.order));
        duplicateCollectionGroups[group.first.id] = group
            .skip(1)
            .map((c) => c.id)
            .toList();
      }
    }

    // 5. Cleanable tracking URLs & HTTP->HTTPS upgrades
    final cleanableUrls = <String, String>{};
    final upgradableHttpUrls = <String, String>{};
    for (final item in scopedItems) {
      final cleaned = cleanUrl(item.url, section: section);
      if (cleaned != item.url) {
        cleanableUrls[item.id] = cleaned;
      }
      if (section == BookmarkSection.chrome) {
        final upgraded = tryUpgradeHttpToHttps(item.url);
        if (upgraded != null) {
          upgradableHttpUrls[item.id] = upgraded;
        }
      }
    }

    // 6. Collections whose order changes when sorted by channel/domain
    var sortableCollectionCount = 0;
    final orderByItemId = <String, int>{};
    for (final colItems in byCol.values) {
      if (colItems.length < 2) continue;
      final sorted = sortedCollectionItems(colItems, section: section);
      var differs = false;
      for (var i = 0; i < colItems.length; i++) {
        if (colItems[i].id != sorted[i].id) {
          differs = true;
          break;
        }
      }
      if (differs) {
        sortableCollectionCount++;
        for (var i = 0; i < sorted.length; i++) {
          orderByItemId[sorted[i].id] = i;
        }
      }
    }

    return CleanupAnalysis(
      unavailableVideoIds: unavailableVideoIds,
      duplicateItemIds: duplicateItemIds,
      emptyCollectionIds: emptyCollectionIds,
      duplicateCollectionGroups: duplicateCollectionGroups,
      cleanableUrls: cleanableUrls,
      upgradableHttpUrls: upgradableHttpUrls,
      sortableCollectionCount: sortableCollectionCount,
      orderByItemId: orderByItemId,
    );
  }
}
