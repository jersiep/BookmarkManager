import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SharedPreferences? prefs}) : _prefs = prefs;

  static const _themeKey = 'bm_theme_mode';
  static const _localeKey = 'bm_locale_code';
  static const _compactKey = 'bm_compact_view';
  static const _collectionPaneWidthKey = 'bm_collection_pane_width';

  final SharedPreferences? _prefs;

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;
  bool _compactView = false;
  double? _collectionPaneWidth;

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;
  bool get compactView => _compactView;
  double? get collectionPaneWidth => _collectionPaneWidth;

  Future<void> initialize() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final themeName = prefs.getString(_themeKey);
    if (themeName != null) {
      _themeMode = ThemeMode.values.asNameMap()[themeName] ?? ThemeMode.system;
    }

    final localeCode = prefs.getString(_localeKey);
    if (localeCode != null && localeCode.isNotEmpty) {
      _locale = Locale(localeCode);
    }

    _compactView = prefs.getBool(_compactKey) ?? false;
    _collectionPaneWidth = prefs.getDouble(_collectionPaneWidthKey);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<void> setLocale(Locale? locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, locale.languageCode);
    }
  }

  Future<void> setCompactView(bool value) async {
    if (_compactView == value) return;
    _compactView = value;
    notifyListeners();
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool(_compactKey, value);
  }

  Future<void> setCollectionPaneWidth(double? width) async {
    if (_collectionPaneWidth == width) return;
    _collectionPaneWidth = width;
    notifyListeners();
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    if (width == null) {
      await prefs.remove(_collectionPaneWidthKey);
    } else {
      await prefs.setDouble(_collectionPaneWidthKey, width);
    }
  }
}
