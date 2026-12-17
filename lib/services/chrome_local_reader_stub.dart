import 'chrome_profile_file.dart';

class ChromeLocalReader {
  const ChromeLocalReader();

  bool isPermissionError(Object error) => false;

  String? defaultChromeUserDataDirectory() => null;

  Future<ChromeProfileDiscoveryResult>
  discoverLocalChromeProfilesDetailed() async =>
      const ChromeProfileDiscoveryResult(profiles: <ChromeProfileFile>[]);

  Future<List<ChromeProfileFile>> discoverLocalChromeProfiles() async =>
      const <ChromeProfileFile>[];

  Future<ChromeProfileDiscoveryResult> discoverProfilesInPath(
    String selectedPath, {
    String browserName = 'Chrome',
  }) async =>
      const ChromeProfileDiscoveryResult(profiles: <ChromeProfileFile>[]);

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
