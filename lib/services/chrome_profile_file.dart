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
