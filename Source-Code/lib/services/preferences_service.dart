import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService._(this._prefs);
  final SharedPreferences _prefs;

  static const _kThemeMode = 'theme_mode';
  static const _kCurrency = 'currency_symbol';
  static const _kCompareIds = 'compare_product_ids';
  static const _kSeededDemo = 'seeded_demo_v1';

  static Future<PreferencesService> load() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService._(prefs);
  }

  ThemeMode get themeMode {
    final raw = _prefs.getString(_kThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_kThemeMode, mode.name);
  }

  String get currencySymbol => _prefs.getString(_kCurrency) ?? '₹';

  Future<void> setCurrencySymbol(String symbol) async {
    await _prefs.setString(_kCurrency, symbol);
  }

  List<String> get compareProductIds =>
      _prefs.getStringList(_kCompareIds) ?? const [];

  Future<void> setCompareProductIds(List<String> ids) async {
    await _prefs.setStringList(_kCompareIds, ids);
  }

  bool get hasSeededDemo => _prefs.getBool(_kSeededDemo) ?? false;

  Future<void> markSeededDemo() async {
    await _prefs.setBool(_kSeededDemo, true);
  }
}
