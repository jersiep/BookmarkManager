import 'dart:io';

import 'package:path/path.dart' as p;

import '../utils/app_logger.dart';
import 'chrome_bookmark_parser.dart';
import 'chrome_profile_file.dart';

class ChromeLocalReader {
  const ChromeLocalReader({
    ChromeBookmarkParser parser = const ChromeBookmarkParser(),
  }) : _parser = parser;

  final ChromeBookmarkParser _parser;

  bool isPermissionError(Object error) {
    if (error is PathAccessException) return true;
    if (error is! FileSystemException) return false;
    final code = error.osError?.errorCode;
    if (code == 1 || code == 13) return true;
    final msg = error.message.toLowerCase();
    final osMsg = (error.osError?.message ?? '').toLowerCase();
    return msg.contains('operation not permitted') ||
        msg.contains('permission denied') ||
        osMsg.contains('operation not permitted') ||
        osMsg.contains('permission denied');
  }

  String? defaultChromeUserDataDirectory() {
    final candidates = _candidateBrowserUserDataDirs();
    for (final entry in candidates) {
      try {
        if (Directory(entry.path).existsSync()) {
          return entry.path;
        }
      } catch (_) {
        // Ignore stat failures while probing fallback picker directory.
      }
    }
    if (candidates.isNotEmpty) {
      final parent = Directory(p.dirname(candidates.first.path));
      try {
        if (parent.existsSync()) return parent.path;
      } catch (_) {}
    }
    return null;
  }

  Future<ChromeProfileDiscoveryResult>
  discoverLocalChromeProfilesDetailed() async {
    final userDataDirs = _candidateBrowserUserDataDirs();
    final found = <ChromeProfileFile>[];
    final blockedPaths = <String>[];
    var accessDenied = false;
    String? diagnostic;

    for (final entry in userDataDirs) {
      final rootDir = Directory(entry.path);
      bool exists;
      try {
        exists = await rootDir.exists();
      } catch (e) {
        if (isPermissionError(e)) {
          accessDenied = true;
          blockedPaths.add(entry.path);
          diagnostic ??= e.toString();
        } else {
          appLogger.w('Failed checking ${entry.path}: $e');
        }
        continue;
      }
      if (!exists) continue;

      final emailResult = await _readEmailMapDetailed(rootDir);
      if (emailResult.accessDenied) {
        accessDenied = true;
        blockedPaths.add(entry.path);
        diagnostic ??= emailResult.errorMessage;
      }

      try {
        await for (final entity in rootDir.list(followLinks: false)) {
          if (entity is! Directory) continue;
          final dirName = p.basename(entity.path);
          final isProfileDir =
              dirName == 'Default' ||
              dirName.startsWith('Profile ') ||
              dirName == 'Guest Profile';
          if (!isProfileDir) continue;

          final bookmarksFile = File(p.join(entity.path, 'Bookmarks'));
          try {
            if (!await bookmarksFile.exists()) continue;
          } catch (e) {
            if (isPermissionError(e)) {
              accessDenied = true;
              blockedPaths.add(bookmarksFile.path);
              diagnostic ??= e.toString();
            }
            continue;
          }

          found.add(
            _buildProfileEntry(
              browserName: entry.browserName,
              dirName: dirName,
              bookmarksPath: bookmarksFile.path,
              email: emailResult.emails[dirName],
            ),
          );
        }
      } catch (e) {
        if (isPermissionError(e)) {
          accessDenied = true;
          blockedPaths.add(entry.path);
          diagnostic ??= e.toString();
        }
        appLogger.w('Failed scanning ${entry.path}: $e');
      }
    }

    return ChromeProfileDiscoveryResult(
      profiles: found,
      accessDenied: accessDenied,
      blockedPaths: blockedPaths,
      diagnosticMessage: diagnostic,
    );
  }

  Future<List<ChromeProfileFile>> discoverLocalChromeProfiles() async {
    final result = await discoverLocalChromeProfilesDetailed();
    return result.profiles;
  }

  Future<ChromeProfileDiscoveryResult> discoverProfilesInPath(
    String selectedPath, {
    String browserName = 'Chrome',
  }) async {
    final trimmed = selectedPath.trim();
    if (trimmed.isEmpty) {
      return const ChromeProfileDiscoveryResult(profiles: <ChromeProfileFile>[]);
    }

    final resolvedBrowser = _inferBrowserName(trimmed, fallback: browserName);

    try {
      final type = await FileSystemEntity.type(trimmed, followLinks: true);
      if (type == FileSystemEntityType.file) {
        await _verifyFileReadable(trimmed);
        final parentDir = p.dirname(trimmed);
        final profileDirName = p.basename(parentDir);
        final userDataDir = Directory(p.dirname(parentDir));
        final emailResult = await _readEmailMapDetailed(userDataDir);
        return ChromeProfileDiscoveryResult(
          profiles: <ChromeProfileFile>[
            _buildProfileEntry(
              browserName: resolvedBrowser,
              dirName: profileDirName.isNotEmpty
                  ? profileDirName
                  : p.basename(trimmed),
              bookmarksPath: trimmed,
              email: emailResult.emails[profileDirName],
            ),
          ],
        );
      }

      if (type != FileSystemEntityType.directory) {
        return const ChromeProfileDiscoveryResult(
          profiles: <ChromeProfileFile>[],
        );
      }

      final selectedDir = Directory(trimmed);
      final directBookmarks = File(p.join(trimmed, 'Bookmarks'));
      if (await directBookmarks.exists()) {
        await _verifyFileReadable(directBookmarks.path);
        final profileDirName = p.basename(trimmed);
        final parentUserDataDir = Directory(p.dirname(trimmed));
        final emailResult = await _readEmailMapDetailed(parentUserDataDir);
        return ChromeProfileDiscoveryResult(
          profiles: <ChromeProfileFile>[
            _buildProfileEntry(
              browserName: resolvedBrowser,
              dirName: profileDirName,
              bookmarksPath: directBookmarks.path,
              email: emailResult.emails[profileDirName],
            ),
          ],
        );
      }

      final emailResult = await _readEmailMapDetailed(selectedDir);
      final found = <ChromeProfileFile>[];
      final blockedPaths = <String>[];
      var accessDenied = emailResult.accessDenied;
      String? diagnostic = emailResult.errorMessage;
      if (accessDenied) {
        blockedPaths.add(trimmed);
      }

      await for (final entity in selectedDir.list(followLinks: false)) {
        if (entity is! Directory) continue;
        final dirName = p.basename(entity.path);
        final bookmarksFile = File(p.join(entity.path, 'Bookmarks'));
        try {
          if (!await bookmarksFile.exists()) continue;
          await _verifyFileReadable(bookmarksFile.path);
          found.add(
            _buildProfileEntry(
              browserName: resolvedBrowser,
              dirName: dirName,
              bookmarksPath: bookmarksFile.path,
              email: emailResult.emails[dirName],
            ),
          );
        } catch (e) {
          if (isPermissionError(e)) {
            accessDenied = true;
            blockedPaths.add(bookmarksFile.path);
            diagnostic ??= e.toString();
          }
        }
      }

      return ChromeProfileDiscoveryResult(
        profiles: found,
        accessDenied: accessDenied,
        blockedPaths: blockedPaths,
        diagnosticMessage: diagnostic,
      );
    } catch (e) {
      if (isPermissionError(e)) {
        return ChromeProfileDiscoveryResult(
          profiles: const <ChromeProfileFile>[],
          accessDenied: true,
          blockedPaths: <String>[trimmed],
          diagnosticMessage: e.toString(),
        );
      }
      appLogger.w('Failed scanning selected path $trimmed: $e');
      return ChromeProfileDiscoveryResult(
        profiles: const <ChromeProfileFile>[],
        diagnosticMessage: e.toString(),
      );
    }
  }

  Future<ChromeProfileFile?> findProfileForEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    final profiles = await discoverLocalChromeProfiles();
    for (final profile in profiles) {
      if ((profile.email ?? '').trim().toLowerCase() == normalized) {
        try {
          final content = await readProfileFile(profile.path);
          final parsed = _parser.parseChromeJson(content);
          if (parsed.items.isNotEmpty || parsed.collections.length > 1) {
            return profile;
          }
        } catch (e) {
          appLogger.w('Could not inspect Chrome profile ${profile.path}: $e');
        }
      }
    }
    return null;
  }

  Future<String> readProfileFile(String path) async {
    return File(path).readAsString();
  }

  Future<void> writeProfileFileWithBackup(
    String path,
    String updatedJson,
  ) async {
    final target = File(path);
    if (await target.exists()) {
      final backup = File('$path.bookmark_manager.bak');
      await target.copy(backup.path);
    }
    final tempFile = File('$path.tmp');
    await tempFile.writeAsString(updatedJson, flush: true);
    await tempFile.rename(target.path);
  }

  Future<void> _verifyFileReadable(String path) async {
    final raf = await File(path).open(mode: FileMode.read);
    await raf.close();
  }

  ChromeProfileFile _buildProfileEntry({
    required String browserName,
    required String dirName,
    required String bookmarksPath,
    String? email,
  }) {
    final label = email != null && email.isNotEmpty
        ? '$browserName — $dirName ($email)'
        : '$browserName — $dirName';
    return ChromeProfileFile(
      browserName: browserName,
      profileDirName: dirName,
      label: label,
      path: bookmarksPath,
      email: email,
    );
  }

  String _inferBrowserName(String path, {required String fallback}) {
    final lower = path.toLowerCase();
    if (lower.contains('chromium')) return 'Chromium';
    if (lower.contains('microsoft edge') || lower.contains('microsoft-edge')) {
      return 'Microsoft Edge';
    }
    if (lower.contains('brave')) return 'Brave';
    if (lower.contains('google/chrome') ||
        lower.contains('google\\chrome') ||
        lower.contains('google-chrome')) {
      return 'Google Chrome';
    }
    return fallback;
  }

  Future<({Map<String, String> emails, bool accessDenied, String? errorMessage})>
  _readEmailMapDetailed(Directory userDataDir) async {
    final localStateFile = File(p.join(userDataDir.path, 'Local State'));
    try {
      if (!await localStateFile.exists()) {
        return (
          emails: const <String, String>{},
          accessDenied: false,
          errorMessage: null,
        );
      }
      final text = await localStateFile.readAsString();
      return (
        emails: _parser.extractProfileEmailsFromLocalState(text),
        accessDenied: false,
        errorMessage: null,
      );
    } catch (e) {
      if (isPermissionError(e)) {
        return (
          emails: const <String, String>{},
          accessDenied: true,
          errorMessage: e.toString(),
        );
      }
      return (
        emails: const <String, String>{},
        accessDenied: false,
        errorMessage: null,
      );
    }
  }

  List<({String browserName, String path})> _candidateBrowserUserDataDirs() {
    final result = <({String browserName, String path})>[];
    if (Platform.isWindows) {
      final localAppData = Platform.environment['LOCALAPPDATA'] ?? '';
      if (localAppData.isEmpty) return result;
      result.add((
        browserName: 'Google Chrome',
        path: p.join(localAppData, 'Google', 'Chrome', 'User Data'),
      ));
      result.add((
        browserName: 'Chromium',
        path: p.join(localAppData, 'Chromium', 'User Data'),
      ));
      result.add((
        browserName: 'Microsoft Edge',
        path: p.join(localAppData, 'Microsoft', 'Edge', 'User Data'),
      ));
      result.add((
        browserName: 'Brave',
        path: p.join(
          localAppData,
          'BraveSoftware',
          'Brave-Browser',
          'User Data',
        ),
      ));
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'] ?? '';
      if (home.isEmpty) return result;
      final appSupport = p.join(home, 'Library', 'Application Support');
      result.add((
        browserName: 'Google Chrome',
        path: p.join(appSupport, 'Google', 'Chrome'),
      ));
      result.add((
        browserName: 'Chromium',
        path: p.join(appSupport, 'Chromium'),
      ));
      result.add((
        browserName: 'Microsoft Edge',
        path: p.join(appSupport, 'Microsoft Edge'),
      ));
      result.add((
        browserName: 'Brave',
        path: p.join(appSupport, 'BraveSoftware', 'Brave-Browser'),
      ));
    } else if (Platform.isLinux) {
      final home = Platform.environment['HOME'] ?? '';
      if (home.isEmpty) return result;
      final configHome =
          Platform.environment['XDG_CONFIG_HOME'] ?? p.join(home, '.config');
      result.add((
        browserName: 'Google Chrome',
        path: p.join(configHome, 'google-chrome'),
      ));
      result.add((
        browserName: 'Chromium',
        path: p.join(configHome, 'chromium'),
      ));
      result.add((
        browserName: 'Microsoft Edge',
        path: p.join(configHome, 'microsoft-edge'),
      ));
      result.add((
        browserName: 'Brave',
        path: p.join(configHome, 'BraveSoftware', 'Brave-Browser'),
      ));
    }
    return result;
  }
}
