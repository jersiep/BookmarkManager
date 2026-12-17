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

  Future<List<ChromeProfileFile>> discoverLocalChromeProfiles() async {
    final userDataDirs = _candidateBrowserUserDataDirs();
    final found = <ChromeProfileFile>[];

    for (final entry in userDataDirs) {
      final rootDir = Directory(entry.path);
      if (!await rootDir.exists()) continue;

      final emailMap = await _readEmailMap(rootDir);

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
          if (!await bookmarksFile.exists()) continue;

          final email = emailMap[dirName];
          final label = email != null && email.isNotEmpty
              ? '${entry.browserName} — $dirName ($email)'
              : '${entry.browserName} — $dirName';

          found.add(
            ChromeProfileFile(
              browserName: entry.browserName,
              profileDirName: dirName,
              label: label,
              path: bookmarksFile.path,
              email: email,
            ),
          );
        }
      } catch (e) {
        appLogger.w('Failed scanning ${entry.path}: $e');
      }
    }

    return found;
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
    if (await target.exists()) {
      await target.delete();
    }
    await tempFile.rename(target.path);
  }

  Future<Map<String, String>> _readEmailMap(Directory userDataDir) async {
    final localStateFile = File(p.join(userDataDir.path, 'Local State'));
    if (!await localStateFile.exists()) return const <String, String>{};
    try {
      final text = await localStateFile.readAsString();
      return _parser.extractProfileEmailsFromLocalState(text);
    } catch (_) {
      return const <String, String>{};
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
