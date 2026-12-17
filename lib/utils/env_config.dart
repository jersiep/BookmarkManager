import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  const EnvConfig({
    this.webClientId = '',
    this.iosClientId = '',
    this.desktopClientId = '',
    this.desktopClientSecret = '',
  });

  final String webClientId;
  final String iosClientId;
  final String desktopClientId;
  final String desktopClientSecret;

  bool get hasDesktopCredentials => desktopClientId.trim().isNotEmpty;

  static Future<EnvConfig> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      try {
        await dotenv.load(fileName: '.env.example');
      } catch (_) {
        // Environment file is optional; dart-define values still apply.
      }
    }

    String readKey(String key, String dartDefine) {
      if (dartDefine.isNotEmpty) return dartDefine;
      if (!dotenv.isInitialized) return '';
      return (dotenv.env[key] ?? '').trim();
    }

    return EnvConfig(
      webClientId: readKey(
        'GOOGLE_WEB_CLIENT_ID',
        const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
      ),
      iosClientId: readKey(
        'GOOGLE_IOS_CLIENT_ID',
        const String.fromEnvironment('GOOGLE_IOS_CLIENT_ID'),
      ),
      desktopClientId: readKey(
        'GOOGLE_DESKTOP_CLIENT_ID',
        const String.fromEnvironment('GOOGLE_DESKTOP_CLIENT_ID'),
      ),
      desktopClientSecret: readKey(
        'GOOGLE_DESKTOP_CLIENT_SECRET',
        const String.fromEnvironment('GOOGLE_DESKTOP_CLIENT_SECRET'),
      ),
    );
  }
}
