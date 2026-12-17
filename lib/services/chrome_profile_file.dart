class ChromeProfileFile {
  const ChromeProfileFile({
    required this.browserName,
    required this.profileDirName,
    required this.label,
    required this.path,
    this.email,
  });

  final String browserName;
  final String profileDirName;
  final String label;
  final String path;
  final String? email;
}

class ChromeProfileDiscoveryResult {
  const ChromeProfileDiscoveryResult({
    required this.profiles,
    this.accessDenied = false,
    this.blockedPaths = const <String>[],
    this.diagnosticMessage,
  });

  final List<ChromeProfileFile> profiles;
  final bool accessDenied;
  final List<String> blockedPaths;
  final String? diagnosticMessage;
}
