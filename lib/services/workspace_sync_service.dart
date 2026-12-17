import 'package:dio/dio.dart';

import '../api/youtube_api.dart';
import '../generated/l10n.dart';
import '../models/auth_user.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/workspace_diff.dart';
import '../utils/url_utils.dart';
import 'chrome_bookmark_parser.dart';
import 'chrome_local_reader.dart';
import 'workspace_draft.dart';

class WorkspaceSyncService {
  WorkspaceSyncService(this._youtube, this._reader, this._parser, this._draft);

  final YouTubeApi _youtube;
  final ChromeLocalReader _reader;
  final ChromeBookmarkParser _parser;
  final WorkspaceDraft _draft;
  int _generation = 0;
  bool _requiresReload = false;

  void reset() {
    _generation++;
    _requiresReload = false;
  }

  Future<void> save(BookmarkSection section, AuthUser user) async {
    final generation = _generation;
    final target = _draft.snapshot(section);
    final profile = _draft.pendingChromeProfile;
    if (!user.isDemo && section == BookmarkSection.youtube) {
      if (_requiresReload) throw FormatException(S.current.youtubeWriteUnknown);
      final save = _YouTubeSave(
        _youtube,
        _draft,
        target,
        () => generation == _generation,
      );
      try {
        await save.run();
      } on UnconfirmedYouTubeWrite {
        if (generation == _generation) _requiresReload = true;
        throw FormatException(S.current.youtubeWriteUnknown);
      }
      return;
    }
    if (!user.isDemo && section == BookmarkSection.chrome) {
      final path = profile?.profile.path ?? user.chromeProfilePath;
      final original = profile?.raw ?? _draft.originalChromeJson;
      if (path != null &&
          path.isNotEmpty &&
          _draft.diffFor(section).isNotEmpty) {
        final raw = await _reader.readProfileFile(path);
        if (generation != _generation) return;
        if (original != null && raw != original) {
          throw FormatException(S.current.chromeFileChanged);
        }
        final updated = _parser.serializeChromeJson(
          collections: target.collections,
          items: target.items,
          originalJson: raw,
        );
        await _reader.writeProfileFileWithBackup(path, updated);
        if (generation != _generation) return;
        _draft.originalChromeJson = updated;
      } else if (profile != null) {
        _draft.originalChromeJson = profile.raw;
      }
    }
    if (section == BookmarkSection.chrome &&
        profile == _draft.pendingChromeProfile) {
      _draft.pendingChromeProfile = null;
    }
    _draft.commit(section, target);
  }

  Future<void> reload(BookmarkSection section, AuthUser user) async {
    final generation = _generation;
    if (user.isDemo) {
      _draft.cancel(section);
    } else if (section == BookmarkSection.youtube) {
      final liked = _draft.committedCollections
          .where((c) => c.isLikedVideos)
          .firstOrNull;
      final loaded = await _youtube.fetchAllPlaylistsAndItems(
        likesPlaylistId: liked?.externalId,
      );
      if (generation != _generation) return;
      _draft.replace(section, loaded);
      _requiresReload = false;
    } else {
      final path = user.chromeProfilePath;
      if (path == null || path.isEmpty) return;
      final raw = await _reader.readProfileFile(path);
      if (generation != _generation) return;
      final parsed = _parser.parseChromeJson(raw);
      _draft.originalChromeJson = raw;
      _draft.replace(section, (
        collections: parsed.collections,
        items: parsed.items,
      ));
    }
  }
}

// Simulate only acknowledged writes so retries can diff against actual playlist positions.
class _YouTubeSave {
  _YouTubeSave(this._api, this._draft, this._target, this._current);

  final YouTubeApi _api;
  final WorkspaceDraft _draft;
  final SectionSnapshot _target;
  final bool Function() _current;
  final _playlists = <String, BookmarkCollection>{};
  final _items = <String, BookmarkItem>{};
  final _order = <String, List<String>>{};
  late final _targetIds = _target.items.map((i) => i.id).toSet();
  final _playlistIds = <String, String>{};
  final _itemIds = <String, String>{};
  bool _changed = false;

  Future<void> run() async {
    const section = BookmarkSection.youtube;
    final diff = _draft.diffFor(section);
    final before = _draft.snapshot(section, committed: true);
    for (final col in before.collections) {
      _playlists[col.id] = col;
    }
    for (final item in before.items) {
      _items[item.id] = item;
      (_order[item.collectionId] ??= []).add(item.id);
    }
    for (final ids in _order.values) {
      ids.sort((a, b) => _items[a]!.order.compareTo(_items[b]!.order));
    }

    final (inserts, affected) = _validate(diff);
    try {
      for (final col in diff.addedCollections) {
        if (!_current()) return;
        final id = await _insert(
          () => _api.createPlaylist(
            title: col.title,
            description: col.description,
          ),
        );
        _playlistIds[col.id] = id;
        _playlists[col.id] = col.copyWith(externalId: id);
        _changed = true;
      }
      for (final col in diff.updatedCollections) {
        if (!_current()) return;
        final id = _playlists[col.id]!.externalId!;
        await _api.updatePlaylist(
          playlistId: id,
          title: col.title,
          description: col.description,
        );
        _playlists[col.id] = col.copyWith(externalId: id);
        _changed = true;
      }
      for (final item in diff.deletedItems) {
        if (!_current()) return;
        await _delete(() => _api.deletePlaylistItem(item.externalId!));
        _items.remove(item.id);
        _order[item.collectionId]!.remove(item.id);
        _changed = true;
      }
      for (final item in inserts) {
        if (!_current()) return;
        await _insertItem(item);
      }
      if (!_current()) return;
      await _restoreOrder(affected);
      for (final col in diff.deletedCollections) {
        if (!_current()) return;
        await _delete(() => _api.deletePlaylist(col.externalId!));
        _playlists.remove(col.id);
        _changed = true;
      }
    } catch (_) {
      if (_current() && _changed) {
        _draft.confirmYouTube(
          (
            collections: _playlists.values.toList(),
            items: [
              for (final ids in _order.values)
                for (final (position, id) in ids.indexed)
                  _items[id]!.copyWith(order: position),
            ],
          ),
          _playlistIds,
          _itemIds,
        );
      }
      rethrow;
    }

    if (!_current()) return;
    _draft.confirmYouTube(
      (
        collections: [
          for (final c in _target.collections)
            c.copyWith(externalId: _playlists[c.id]?.externalId),
        ],
        items: [
          for (final i in _target.items)
            i.copyWith(externalId: _items[i.id]?.externalId),
        ],
      ),
      _playlistIds,
      _itemIds,
    );
  }

  (List<BookmarkItem>, Set<String>) _validate(WorkspaceDiff diff) {
    final newPlaylists = diff.addedCollections.map((c) => c.id).toSet();
    final inserts = <BookmarkItem>[
      ...diff.addedItems,
      ...diff.movedItems,
      for (final item in diff.updatedItems)
        if (_items[item.id]!.url != item.url &&
            UrlUtils.extractYouTubeVideoId(_items[item.id]!.url) !=
                UrlUtils.extractYouTubeVideoId(item.url))
          item,
    ]..sort((a, b) => a.order.compareTo(b.order));
    for (final c in [...diff.updatedCollections, ...diff.deletedCollections]) {
      if (_playlists[c.id]?.externalId?.isNotEmpty != true) {
        throw FormatException(S.current.youtubeMissingId);
      }
    }
    for (final item in diff.deletedItems) {
      if (item.externalId?.isNotEmpty != true) {
        throw FormatException(S.current.youtubeMissingId);
      }
    }
    final affected = {
      for (final item in [...inserts, ...diff.reorderedItems])
        item.collectionId,
    };
    final edited = diff.updatedItems.map((item) => item.id).toSet();
    for (final item in _target.items) {
      if (!affected.contains(item.collectionId) && !edited.contains(item.id)) {
        continue;
      }
      if (UrlUtils.extractYouTubeVideoId(item.url) == null) {
        throw FormatException(S.current.invalidYouTubeVideo(item.title));
      }
      final old = _items[item.id];
      if ((old != null && old.externalId?.isNotEmpty != true) ||
          (!newPlaylists.contains(item.collectionId) &&
              _playlists[item.collectionId]?.externalId?.isNotEmpty != true)) {
        throw FormatException(S.current.youtubeMissingId);
      }
    }
    return (inserts, affected);
  }

  Future<void> _insertItem(BookmarkItem item) async {
    final old = _items[item.id];
    final dest = _order[item.collectionId] ??= [];
    final position = item.order.clamp(0, dest.length);
    final remoteId = await _insert(
      () => _api.addVideoToPlaylist(
        playlistId: _playlists[item.collectionId]!.externalId!,
        videoId: UrlUtils.extractYouTubeVideoId(item.url)!,
        position: position,
      ),
    );
    _changed = true;
    _itemIds[item.id] = remoteId;
    _items[item.id] = item.copyWith(externalId: remoteId);
    if (old == null) {
      dest.insert(position, item.id);
      return;
    }
    // A failed delete leaves two real entries. Only the old one needs deletion on retry.
    final source = _order[old.collectionId]!;
    var previousId = 'previous_${old.externalId}';
    while (_items.containsKey(previousId) || _targetIds.contains(previousId)) {
      previousId = '_$previousId';
    }
    source[source.indexOf(old.id)] = previousId;
    _items[previousId] = old.copyWith(id: previousId);
    dest.insert(position, item.id);
    if (!_current()) return;
    await _delete(() => _api.deletePlaylistItem(old.externalId!));
    source.remove(previousId);
    _items.remove(previousId);
  }

  Future<void> _restoreOrder(Set<String> affected) async {
    final desired = <String, List<BookmarkItem>>{};
    for (final item in _target.items) {
      if (affected.contains(item.collectionId)) {
        (desired[item.collectionId] ??= []).add(item);
      }
    }
    for (final entry in desired.entries) {
      final actual = _order[entry.key]!;
      final sorted = entry.value..sort((a, b) => a.order.compareTo(b.order));
      for (var position = sorted.length - 1; position >= 0; position--) {
        if (!_current()) return;
        final item = sorted[position];
        if (actual[position] == item.id) continue;
        await _api.updatePlaylistItemPosition(
          playlistItemId: _items[item.id]!.externalId!,
          playlistId: _playlists[entry.key]!.externalId!,
          videoId: UrlUtils.extractYouTubeVideoId(item.url)!,
          position: position,
        );
        actual.remove(item.id);
        actual.insert(position, item.id);
        _changed = true;
      }
    }
  }

  Future<String> _insert(Future<String> Function() send) async {
    try {
      final id = await send();
      if (id.isEmpty) throw const UnconfirmedYouTubeWrite();
      return id;
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.badCertificate) {
        rethrow;
      }
      final status = error.response?.statusCode;
      if (status == null || status >= 500 || status == 408) {
        throw const UnconfirmedYouTubeWrite();
      }
      rethrow;
    }
  }

  Future<void> _delete(Future<void> Function() send) async {
    try {
      await send();
    } on DioException catch (error) {
      if (error.response?.statusCode != 404) rethrow;
    }
  }
}
