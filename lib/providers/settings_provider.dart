import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider handling user preferences and configuration settings.
class SettingsProvider with ChangeNotifier {
  static const String _keyThemeMode = 'settings_theme_mode';
  static const String _keyUnit = 'settings_temp_unit';
  static const String _keyLang = 'settings_language';

  ThemeMode _themeMode = ThemeMode.system;
  String _tempUnit = 'C'; // 'C' or 'F'
  Locale _locale = const Locale('id'); // Default to Indonesian

  ThemeMode get themeMode => _themeMode;
  String get tempUnit => _tempUnit;
  Locale get locale => _locale;

  SettingsProvider() {
    _loadPreferences();
  }

  /// Initialize user settings from cache.
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load theme
    final themeString = prefs.getString(_keyThemeMode);
    if (themeString != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (e) => e.toString() == themeString,
        orElse: () => ThemeMode.system,
      );
    }

    // Load temperature unit
    _tempUnit = prefs.getString(_keyUnit) ?? 'C';

    // Load language
    final langCode = prefs.getString(_keyLang) ?? 'id';
    _locale = Locale(langCode);

    notifyListeners();
  }

  /// Update and persist Theme Mode.
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, mode.toString());
  }

  /// Update and persist Temperature Unit.
  Future<void> toggleTemperatureUnit(String unit) async {
    if (unit == 'C' || unit == 'F') {
      _tempUnit = unit;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUnit, unit);
    }
  }

  /// Update and persist Language.
  Future<void> setLanguage(String languageCode) async {
    _locale = Locale(languageCode);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLang, languageCode);
  }
}
