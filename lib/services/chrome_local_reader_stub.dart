import 'chrome_profile_file.dart';

class ChromeLocalReader {
  const ChromeLocalReader();

  Future<List<ChromeProfileFile>> discoverLocalChromeProfiles() async =>
      const <ChromeProfileFile>[];

  Future<ChromeProfileFile?> findProfileForEmail(String email) async => null;

  Future<String> readProfileFile(String path) async {
    throw UnsupportedError('Local Chrome profile reading is IO-only.');
  }

  Future<void> writeProfileFileWithBackup(
    String path,
    String updatedJson,
  ) async {
    throw UnsupportedError('Local Chrome profile writing is IO-only.');
  }
}
