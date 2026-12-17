import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/auth_user.dart';
import '../utils/app_logger.dart';
import 'workspace_cache_models.dart';

class WorkspaceCacheService {
  WorkspaceCacheService({
    Future<Directory?> Function()? cacheDirectoryResolver,
  }) : _cacheDirectoryResolver = cacheDirectoryResolver;

  final Future<Directory?> Function()? _cacheDirectoryResolver;

  Future<Directory?> _resolveDirectory() async {
    final customResolver = _cacheDirectoryResolver;
    if (customResolver != null) {
      return customResolver();
    }

    try {
      final dir = await getApplicationCacheDirectory();
      return Directory(p.join(dir.path, 'workspace_cache'));
    } catch (_) {
      // Fall back to OS environment cache folders when platform channels are unavailable.
    }

    final env = Platform.environment;
    if (Platform.isWindows) {
      final localAppData = env['LOCALAPPDATA'];
      if (localAppData != null && localAppData.isNotEmpty) {
        return Directory(
          p.join(localAppData, 'bookmark_manager', 'workspace_cache'),
        );
      }
    } else if (Platform.isMacOS) {
      final home = env['HOME'];
      if (home != null && home.isNotEmpty) {
        return Directory(
          p.join(home, 'Library', 'Caches', 'bookmark_manager'),
        );
      }
    } else {
      final xdgCache = env['XDG_CACHE_HOME'];
      if (xdgCache != null && xdgCache.isNotEmpty) {
        return Directory(p.join(xdgCache, 'bookmark_manager'));
      }
      final home = env['HOME'];
      if (home != null && home.isNotEmpty) {
        return Directory(p.join(home, '.cache', 'bookmark_manager'));
      }
    }

    return Directory(p.join(Directory.systemTemp.path, 'bookmark_manager_cache'));
  }

  Future<File?> _cacheFileForUser(String userId) async {
    final normalized = userId.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    final dir = await _resolveDirectory();
    if (dir == null) return null;
    final hash = sha256.convert(utf8.encode(normalized)).toString().substring(0, 16);
    return File(p.join(dir.path, 'workspace_cache_$hash.json'));
  }

  Future<CachedWorkspaceSnapshot?> load(AuthUser user) async {
    final trimmed = user.id.trim();
    if (trimmed.isEmpty) return null;

    try {
      final file = await _cacheFileForUser(trimmed);
      if (file == null || !await file.exists()) return null;

      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;

      final snapshot = await compute(decodeWorkspaceCacheSnapshot, (raw, user));
      if (snapshot == null) return null;
      if (snapshot.schemaVersion !=
              CachedWorkspaceSnapshot.currentSchemaVersion ||
          snapshot.user.id != trimmed) {
        return null;
      }
      return snapshot;
    } catch (e) {
      appLogger.w('Failed loading workspace cache: $e');
      return null;
    }
  }

  Future<void> _writes = Future.value();

  Future<void> save(CachedWorkspaceSnapshot snapshot) =>
      _writes = _writes.then((_) => _save(snapshot));

  Future<void> _save(CachedWorkspaceSnapshot snapshot) async {
    if (snapshot.user.isDemo || snapshot.user.id.trim().isEmpty) return;

    try {
      final file = await _cacheFileForUser(snapshot.user.id);
      if (file == null) return;

      await file.parent.create(recursive: true);
      final encoded = await compute(encodeWorkspaceCacheSnapshot, snapshot);
      final tempFile = File('${file.path}.tmp');
      await tempFile.writeAsString(encoded, flush: true);
      await tempFile.rename(file.path);
    } catch (e) {
      appLogger.w('Failed saving workspace cache: $e');
    }
  }

  Future<void> clear(String userId) =>
      _writes = _writes.then((_) => _clear(userId));

  Future<void> _clear(String userId) async {
    if (userId.trim().isEmpty) return;

    try {
      final file = await _cacheFileForUser(userId);
      if (file != null && await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      appLogger.w('Failed clearing workspace cache: $e');
    }
  }
}
