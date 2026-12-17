import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';

import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../utils/date_format_utils.dart';
import '../utils/url_utils.dart';

class ChromeBookmarkParser {
  const ChromeBookmarkParser();

  ({List<BookmarkCollection> collections, List<BookmarkItem> items})
  parseChromeJson(String jsonText) {
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid Chrome Bookmarks JSON root.');
    }

    final roots = decoded['roots'];
    if (roots is! Map<String, dynamic>) {
      throw const FormatException('Missing roots in Chrome Bookmarks JSON.');
    }

    final collections = <BookmarkCollection>[];
    final items = <BookmarkItem>[];
    final seenColIds = <String>{};
    final seenItemIds = <String>{};
    var colOrder = 0;

    void walkFolder(
      Map<String, dynamic> node, {
      String? parentId,
      String? fallbackId,
      String? fallbackTitle,
    }) {
      final rawId = (node['id'] as String?) ?? fallbackId ?? 'root_$colOrder';
      final colId = 'chr_col_$rawId';
      if (!seenColIds.add(colId)) return;
      final title = (node['name'] as String?) ?? fallbackTitle ?? 'Bookmarks';
      final createdAt =
          DateFormatUtils.fromChromeWebKitTimestamp(
            node['date_added'] as String?,
          ) ??
          DateTime.now().toUtc();
      final updatedAt =
          DateFormatUtils.fromChromeWebKitTimestamp(
            node['date_modified'] as String?,
          ) ??
          createdAt;

      collections.add(
        BookmarkCollection(
          id: colId,
          section: BookmarkSection.chrome,
          parentId: parentId,
          title: title,
          externalId: rawId,
          order: colOrder++,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );

      final children = node['children'];
      if (children is! List) return;

      var itemOrder = 0;
      for (final child in children) {
        if (child is! Map<String, dynamic>) continue;
        final type = child['type'] as String?;
        if (type == 'folder') {
          walkFolder(child, parentId: colId);
        } else if (type == 'url') {
          final rawUrl = (child['url'] as String?) ?? '';
          if (rawUrl.isEmpty) continue;
          final itemRawId =
              (child['id'] as String?) ?? '${rawId}_${items.length}';
          final itemId = 'chr_item_$itemRawId';
          if (!seenItemIds.add(itemId)) continue;
          final added =
              DateFormatUtils.fromChromeWebKitTimestamp(
                child['date_added'] as String?,
              ) ??
              createdAt;
          final lastUsed =
              DateFormatUtils.fromChromeWebKitTimestamp(
                child['date_last_used'] as String?,
              ) ??
              added;
          items.add(
            BookmarkItem(
              id: itemId,
              section: BookmarkSection.chrome,
              collectionId: colId,
              title: (child['name'] as String?) ?? rawUrl,
              url: rawUrl,
              subtitle: UrlUtils.extractHost(rawUrl),
              order: itemOrder++,
              addedAt: added,
              updatedAt: lastUsed.isAfter(added) ? lastUsed : added,
              externalId: itemRawId,
            ),
          );
        }
      }
    }

    const rootDefinitions = <({String key, String fallbackTitle})>[
      (key: 'bookmark_bar', fallbackTitle: 'Bookmarks Bar'),
      (key: 'other', fallbackTitle: 'Other Bookmarks'),
      (key: 'synced', fallbackTitle: 'Mobile Bookmarks'),
    ];

    for (final def in rootDefinitions) {
      final node = roots[def.key];
      if (node is Map<String, dynamic>) {
        final hasChildren =
            (node['children'] is List) && (node['children'] as List).isNotEmpty;
        if (hasChildren || def.key == 'bookmark_bar') {
          walkFolder(
            node,
            fallbackId: def.key,
            fallbackTitle: def.fallbackTitle,
          );
        }
      }
    }

    return (collections: collections, items: items);
  }

  String serializeChromeJson({
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
    String? originalJson,
  }) {
    Map<String, dynamic> base = <String, dynamic>{};
    if (originalJson != null && originalJson.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(originalJson);
        if (decoded is Map<String, dynamic>) {
          base = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        base = <String, dynamic>{};
      }
    }

    final chromeCollections =
        collections.where((c) => c.section == BookmarkSection.chrome).toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final chromeItems =
        items.where((i) => i.section == BookmarkSection.chrome).toList()
          ..sort((a, b) => a.order.compareTo(b.order));

    final originalById = <String, Map<String, dynamic>>{};
    final origRoots = base['roots'];
    if (origRoots is Map<String, dynamic>) {
      void indexOriginalNode(Map<String, dynamic> node) {
        final id = node['id'];
        if (id is String && id.isNotEmpty) {
          originalById.putIfAbsent(id, () => node);
        }
        final children = node['children'];
        if (children is List) {
          for (final child in children) {
            if (child is Map<String, dynamic>) {
              indexOriginalNode(child);
            }
          }
        }
      }

      for (final rootNode in origRoots.values) {
        if (rootNode is Map<String, dynamic>) {
          indexOriginalNode(rootNode);
        }
      }
    }

    var maxNumericId = 3;
    void scanNumeric(String? raw) {
      if (raw == null) return;
      final parsed = int.tryParse(raw);
      if (parsed != null && parsed > maxNumericId) {
        maxNumericId = parsed;
      }
    }

    for (final c in chromeCollections) {
      scanNumeric(c.externalId);
    }
    for (final i in chromeItems) {
      scanNumeric(i.externalId);
    }
    for (final id in originalById.keys) {
      scanNumeric(id);
    }

    var nextNumericId = maxNumericId + 1;
    final usedIds = <String>{};
    final guidRng = math.Random.secure();

    String allocId(
      BookmarkCollection? col,
      BookmarkItem? item, {
      String? fallbackId,
    }) {
      final raw = col?.externalId ?? item?.externalId ?? fallbackId;
      if (raw != null && int.tryParse(raw) != null && usedIds.add(raw)) {
        return raw;
      }
      while (usedIds.contains(nextNumericId.toString())) {
        nextNumericId++;
      }
      final allocated = (nextNumericId++).toString();
      usedIds.add(allocated);
      return allocated;
    }

    Map<String, dynamic> buildFolderNode(
      BookmarkCollection folder,
      Set<String> visited, {
      String? fallbackId,
      String? defaultGuid,
    }) {
      visited.add(folder.id);
      final folderId = allocId(folder, null, fallbackId: fallbackId);
      final orig = originalById[folderId];
      final out = orig != null
          ? (Map<String, dynamic>.from(orig)..remove('children'))
          : <String, dynamic>{};

      final children = <Map<String, dynamic>>[];

      final directItems =
          chromeItems.where((i) => i.collectionId == folder.id).toList()
            ..sort((a, b) => a.order.compareTo(b.order));
      for (final item in directItems) {
        final itemId = allocId(null, item);
        final origItem = originalById[itemId];
        final itemOut = origItem != null
            ? Map<String, dynamic>.from(origItem)
            : <String, dynamic>{};
        itemOut['date_added'] = DateFormatUtils.toChromeWebKitTimestamp(
          item.addedAt,
        );
        itemOut['date_last_used'] = DateFormatUtils.toChromeWebKitTimestamp(
          item.updatedAt,
        );
        itemOut['guid'] = (itemOut['guid'] as String?) ?? _generateGuid(guidRng);
        itemOut['id'] = itemId;
        itemOut['name'] = item.title;
        itemOut['type'] = 'url';
        itemOut['url'] = item.url;
        children.add(itemOut);
      }

      final childFolders =
          chromeCollections
              .where((c) => c.parentId == folder.id && !visited.contains(c.id))
              .toList()
            ..sort((a, b) => a.order.compareTo(b.order));
      for (final sub in childFolders) {
        children.add(buildFolderNode(sub, visited));
      }

      out['children'] = children;
      out['date_added'] = DateFormatUtils.toChromeWebKitTimestamp(
        folder.createdAt,
      );
      out['date_last_used'] = (out['date_last_used'] as String?) ?? '0';
      out['date_modified'] = DateFormatUtils.toChromeWebKitTimestamp(
        folder.updatedAt,
      );
      out['guid'] =
          (out['guid'] as String?) ?? defaultGuid ?? _generateGuid(guidRng);
      out['id'] = folderId;
      out['name'] = folder.title;
      out['type'] = 'folder';
      return out;
    }

    final roots = <String, dynamic>{};
    final topLevel = chromeCollections
        .where((c) => c.parentId == null)
        .toList();
    final visited = <String>{};

    BookmarkCollection? findRoot(
      String externalId,
      String altExternalId,
      String titleHint,
    ) {
      for (final col in topLevel) {
        if (col.externalId == externalId ||
            col.externalId == altExternalId ||
            col.title.toLowerCase() == titleHint.toLowerCase()) {
          return col;
        }
      }
      return null;
    }

    final barCol =
        findRoot('1', 'bookmark_bar', 'Bookmarks Bar') ??
        findRoot('bookmark_bar', '1', 'Панель закладок');
    final otherCol =
        findRoot('2', 'other', 'Other Bookmarks') ??
        findRoot('other', '2', 'Другие закладки');
    final syncedCol =
        findRoot('3', 'synced', 'Mobile Bookmarks') ??
        findRoot('synced', '3', 'Мобильные закладки');

    const barGuid = '0bc5d13f-2cba-5d74-951f-3f233fe6c908';
    const otherGuid = '82b081ec-3dd3-529c-8475-ab6c344590dd';
    const syncedGuid = '4cf2e351-0e85-532b-bb37-df045d8f8d0f';

    final barNode = barCol != null
        ? buildFolderNode(
            barCol,
            visited,
            fallbackId: '1',
            defaultGuid: barGuid,
          )
        : <String, dynamic>{
            'children': <Map<String, dynamic>>[],
            'date_added': DateFormatUtils.toChromeWebKitTimestamp(
              DateTime.now().toUtc(),
            ),
            'date_last_used': '0',
            'date_modified': DateFormatUtils.toChromeWebKitTimestamp(
              DateTime.now().toUtc(),
            ),
            'guid': barGuid,
            'id': '1',
            'name': 'Bookmarks Bar',
            'type': 'folder',
          };

    final otherNode = otherCol != null
        ? buildFolderNode(
            otherCol,
            visited,
            fallbackId: '2',
            defaultGuid: otherGuid,
          )
        : <String, dynamic>{
            'children': <Map<String, dynamic>>[],
            'date_added': DateFormatUtils.toChromeWebKitTimestamp(
              DateTime.now().toUtc(),
            ),
            'date_last_used': '0',
            'date_modified': DateFormatUtils.toChromeWebKitTimestamp(
              DateTime.now().toUtc(),
            ),
            'guid': otherGuid,
            'id': '2',
            'name': 'Other Bookmarks',
            'type': 'folder',
          };

    final syncedNode = syncedCol != null
        ? buildFolderNode(
            syncedCol,
            visited,
            fallbackId: '3',
            defaultGuid: syncedGuid,
          )
        : <String, dynamic>{
            'children': <Map<String, dynamic>>[],
            'date_added': DateFormatUtils.toChromeWebKitTimestamp(
              DateTime.now().toUtc(),
            ),
            'date_last_used': '0',
            'date_modified': DateFormatUtils.toChromeWebKitTimestamp(
              DateTime.now().toUtc(),
            ),
            'guid': syncedGuid,
            'id': '3',
            'name': 'Mobile Bookmarks',
            'type': 'folder',
          };

    // Place any remaining unvisited extra top-level folders inside Other Bookmarks
    // AFTER all three roots have already claimed their own trees in `visited`.
    final otherChildren = (otherNode['children'] as List)
        .cast<Map<String, dynamic>>();
    for (final extra in topLevel) {
      if (!visited.contains(extra.id)) {
        otherChildren.add(buildFolderNode(extra, visited));
      }
    }

    if (visited.length != chromeCollections.length ||
        chromeItems.any((item) => !visited.contains(item.collectionId))) {
      throw const FormatException('Unreachable Chrome folders or bookmarks.');
    }
    roots['bookmark_bar'] = barNode;
    roots['other'] = otherNode;
    roots['synced'] = syncedNode;

    final checksum = _computeChromeChecksum(roots);

    final out = <String, dynamic>{
      ...base,
      'checksum': checksum,
      'roots': roots,
      'version': (base['version'] as int?) ?? 1,
    };

    return const JsonEncoder.withIndent('   ').convert(out);
  }

  String _computeChromeChecksum(Map<String, dynamic> roots) {
    final digest = AccumulatorSink<Digest>();
    final sink = md5.startChunkedConversion(digest);

    void updateFolder(Map<String, dynamic> node) {
      final id = (node['id'] as String?) ?? '';
      final name = (node['name'] as String?) ?? '';
      sink.add(utf8.encode(id));
      sink.add(_encodeUtf16Le(name));
      if (node['type'] == 'url') {
        sink.add(utf8.encode('url'));
        sink.add(utf8.encode((node['url'] as String?) ?? ''));
      } else {
        sink.add(utf8.encode('folder'));
        final children = node['children'];
        if (children is List) {
          for (final child in children) {
            if (child is Map<String, dynamic>) {
              updateFolder(child);
            }
          }
        }
      }
    }

    for (final key in const <String>['bookmark_bar', 'other', 'synced']) {
      final node = roots[key];
      if (node is Map<String, dynamic>) {
        updateFolder(node);
      }
    }

    sink.close();
    return digest.events.single.toString();
  }

  List<int> _encodeUtf16Le(String input) {
    final codeUnits = input.codeUnits;
    final bytes = <int>[];
    for (final unit in codeUnits) {
      bytes.add(unit & 0xFF);
      bytes.add((unit >> 8) & 0xFF);
    }
    return bytes;
  }

  String _generateGuid(math.Random rng) {
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;
    String hex(int start, int end) => bytes
        .sublist(start, end)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }

  ({List<BookmarkCollection> collections, List<BookmarkItem> items})
  parseNetscapeHtml(String htmlText) {
    final collections = <BookmarkCollection>[];
    final items = <BookmarkItem>[];
    final folderStack = <String>[];
    final itemCounters = <String, int>{};

    final now = DateTime.now().toUtc();
    var colOrder = 0;

    String ensureDefaultFolder() {
      if (folderStack.isNotEmpty) return folderStack.last;
      final existing = collections.where((c) => c.id == 'chr_html_root');
      if (existing.isEmpty) {
        collections.add(
          BookmarkCollection(
            id: 'chr_html_root',
            section: BookmarkSection.chrome,
            title: 'Imported Bookmarks',
            order: colOrder++,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      return 'chr_html_root';
    }

    final lines = const LineSplitter().convert(htmlText);
    final h3Regex = RegExp(r'<H3([^>]*)>(.*?)</H3>', caseSensitive: false);
    final aRegex = RegExp(r'<A([^>]*)>(.*?)</A>', caseSensitive: false);
    final attrRegex = RegExp(r'([A-Z_]+)="([^"]*)"', caseSensitive: false);

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (RegExp(r'</DL>', caseSensitive: false).hasMatch(line)) {
        if (folderStack.isNotEmpty) {
          folderStack.removeLast();
        }
        continue;
      }

      final h3Match = h3Regex.firstMatch(line);
      if (h3Match != null) {
        final attrsText = h3Match.group(1) ?? '';
        final title = _unescapeHtml((h3Match.group(2) ?? '').trim());
        final attrs = <String, String>{};
        for (final m in attrRegex.allMatches(attrsText)) {
          attrs[m.group(1)!.toUpperCase()] = m.group(2)!;
        }
        final addSec = int.tryParse(attrs['ADD_DATE'] ?? '');
        final modSec = int.tryParse(attrs['LAST_MODIFIED'] ?? '');
        final createdAt = addSec != null
            ? DateTime.fromMillisecondsSinceEpoch(addSec * 1000, isUtc: true)
            : now;
        final updatedAt = modSec != null
            ? DateTime.fromMillisecondsSinceEpoch(modSec * 1000, isUtc: true)
            : createdAt;

        final id = 'chr_html_col_${colOrder + 1}';
        collections.add(
          BookmarkCollection(
            id: id,
            section: BookmarkSection.chrome,
            parentId: folderStack.isNotEmpty ? folderStack.last : null,
            title: title.isEmpty ? 'Folder' : title,
            order: colOrder++,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        );
        folderStack.add(id);
        continue;
      }

      final aMatch = aRegex.firstMatch(line);
      if (aMatch != null) {
        final attrsText = aMatch.group(1) ?? '';
        final title = _unescapeHtml((aMatch.group(2) ?? '').trim());
        final attrs = <String, String>{};
        for (final m in attrRegex.allMatches(attrsText)) {
          attrs[m.group(1)!.toUpperCase()] = m.group(2)!;
        }
        final href = _unescapeHtml(attrs['HREF'] ?? '');
        if (href.isEmpty) continue;
        final addSec = int.tryParse(attrs['ADD_DATE'] ?? '');
        final addedAt = addSec != null
            ? DateTime.fromMillisecondsSinceEpoch(addSec * 1000, isUtc: true)
            : now;
        final parentId = ensureDefaultFolder();
        final order = itemCounters[parentId] ?? 0;
        itemCounters[parentId] = order + 1;

        items.add(
          BookmarkItem(
            id: 'chr_html_item_${items.length + 1}',
            section: BookmarkSection.chrome,
            collectionId: parentId,
            title: title.isEmpty ? href : title,
            url: href,
            subtitle: UrlUtils.extractHost(href),
            order: order,
            addedAt: addedAt,
            updatedAt: addedAt,
          ),
        );
      }
    }

    return (collections: collections, items: items);
  }

  String exportNetscapeHtml(
    List<BookmarkCollection> collections,
    List<BookmarkItem> items,
  ) {
    final buffer = StringBuffer()
      ..writeln('<!DOCTYPE NETSCAPE-Bookmark-file-1>')
      ..writeln('<!-- This is an automatically generated file.')
      ..writeln('     It will be read and overwritten.')
      ..writeln('     DO NOT EDIT! -->')
      ..writeln(
        '<META HTTP-EQUIV="Content-Type" CONTENT="text/html; charset=UTF-8">',
      )
      ..writeln('<TITLE>Bookmarks</TITLE>')
      ..writeln('<H1>Bookmarks</H1>')
      ..writeln('<DL><p>');

    final chromeCols =
        collections.where((c) => c.section == BookmarkSection.chrome).toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final chromeItems =
        items.where((i) => i.section == BookmarkSection.chrome).toList()
          ..sort((a, b) => a.order.compareTo(b.order));

    void writeFolder(BookmarkCollection folder, int indent) {
      final pad = '    ' * indent;
      final addSec = folder.createdAt.toUtc().millisecondsSinceEpoch ~/ 1000;
      final modSec = folder.updatedAt.toUtc().millisecondsSinceEpoch ~/ 1000;
      buffer.writeln(
        '$pad<DT><H3 ADD_DATE="$addSec" LAST_MODIFIED="$modSec">${_escapeHtml(folder.title)}</H3>',
      );
      buffer.writeln('$pad<DL><p>');

      final directItems =
          chromeItems.where((i) => i.collectionId == folder.id).toList()
            ..sort((a, b) => a.order.compareTo(b.order));
      for (final item in directItems) {
        final itemSec = item.addedAt.toUtc().millisecondsSinceEpoch ~/ 1000;
        buffer.writeln(
          '$pad    <DT><A HREF="${_escapeHtml(item.url)}" ADD_DATE="$itemSec">${_escapeHtml(item.title)}</A>',
        );
      }

      final children = chromeCols.where((c) => c.parentId == folder.id).toList()
        ..sort((a, b) => a.order.compareTo(b.order));
      for (final sub in children) {
        writeFolder(sub, indent + 1);
      }
      buffer.writeln('$pad</DL><p>');
    }

    for (final root in chromeCols.where((c) => c.parentId == null)) {
      writeFolder(root, 1);
    }

    buffer.writeln('</DL><p>');
    return buffer.toString();
  }

  /// Parses Chromium `Local State` JSON and returns `{profileDirName: email}`.
  Map<String, String> extractProfileEmailsFromLocalState(
    String localStateJson,
  ) {
    final result = <String, String>{};
    try {
      final decoded = jsonDecode(localStateJson);
      if (decoded is! Map<String, dynamic>) return result;
      final profile = decoded['profile'];
      if (profile is! Map<String, dynamic>) return result;
      final infoCache = profile['info_cache'];
      if (infoCache is! Map<String, dynamic>) return result;

      for (final entry in infoCache.entries) {
        final value = entry.value;
        if (value is! Map<String, dynamic>) continue;
        final email = (value['user_name'] as String?)?.trim() ?? '';
        if (email.isNotEmpty) {
          result[entry.key] = email;
        }
      }
    } catch (_) {
      // Ignore malformed Local State.
    }
    return result;
  }

  String _escapeHtml(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  String _unescapeHtml(String value) => value
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&');
}

class AccumulatorSink<T> implements Sink<T> {
  final List<T> events = <T>[];

  @override
  void add(T data) => events.add(data);

  @override
  void close() {}
}
