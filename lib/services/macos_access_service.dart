import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class MacOSAccessService {
  const MacOSAccessService();

  static const MethodChannel _channel = MethodChannel(
    'bookmark_manager/macos_access',
  );

  static bool get isMacOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  Future<bool> openFilesAndFoldersSettings() => _openPrivacyPane(
    method: 'openFilesAndFoldersSettings',
    fallbackUri:
        'x-apple.systempreferences:com.apple.preference.security?Privacy_FilesAndFolders',
  );

  Future<bool> openFullDiskAccessSettings() => _openPrivacyPane(
    method: 'openFullDiskAccessSettings',
    fallbackUri:
        'x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles',
  );

  Future<bool> _openPrivacyPane({
    required String method,
    required String fallbackUri,
  }) async {
    if (!isMacOS) return false;
    try {
      final opened = await _channel.invokeMethod<bool>(method);
      if (opened == true) return true;
    } on MissingPluginException {
      // Fallback to url_launcher when running in tests or without plugin.
    } on PlatformException {
      // Fallback to url_launcher if native call fails.
    }
    return launchUrl(
      Uri.parse(fallbackUri),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<bool> revealAppInFinder() async {
    if (!isMacOS) return false;
    try {
      return (await _channel.invokeMethod<bool>('revealAppInFinder')) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<String?> getAppBundlePath() async {
    if (!isMacOS) return null;
    try {
      return await _channel.invokeMethod<String>('getAppBundlePath');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<({String path, bool isDirectory})?> pickChromeFolderOrFile({
    String? initialDirectory,
    String? title,
    String? message,
  }) async {
    if (!isMacOS) return null;
    try {
      final args = <String, Object?>{
        'initialDirectory': ?initialDirectory,
        'title': ?title,
        'message': ?message,
      };
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
        'pickChromeFolderOrFile',
        args,
      );
      if (raw == null) return null;
      final path = raw['path'] as String?;
      if (path == null || path.isEmpty) return null;
      final isDirectory = (raw['isDirectory'] as bool?) ?? false;
      return (path: path, isDirectory: isDirectory);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
