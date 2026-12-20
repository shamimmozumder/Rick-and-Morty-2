import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings_model.dart';

class SettingsService {

  // SharedPreferences instance
  final SharedPreferencesAsync _preferences =
  SharedPreferencesAsync();

  // Storage keys
  static const String _themeModeKey = 'theme_mode';
  static const String _gridViewKey = 'is_grid_view';


  // 1. Load all settings
  Future<AppSettings> loadSettings() async {

    final savedTheme = await _preferences.getString(
      _themeModeKey,
    );

    final savedGridView = await _preferences.getBool(
      _gridViewKey,
    );

    return AppSettings(
      themeMode: _getThemeMode(savedTheme),
      isGridView: savedGridView ?? false,
    );
  }


  // 2. Convert saved String to ThemeMode
  ThemeMode _getThemeMode(String? value) {

    switch (value) {

      case 'light':
        return ThemeMode.light;

      case 'dark':
        return ThemeMode.dark;

      case 'system':
      default:
        return ThemeMode.system;
    }
  }


  // 3. Save theme mode
  Future<void> saveThemeMode(ThemeMode mode) async {

    String value;

    switch (mode) {

      case ThemeMode.light:
        value = 'light';
        break;

      case ThemeMode.dark:
        value = 'dark';
        break;

      case ThemeMode.system:
        value = 'system';
        break;
    }

    await _preferences.setString(
      _themeModeKey,
      value,
    );
  }

  // 4. Save List/Grid preference
  Future<void> saveGridView(bool isGridView) async {

    await _preferences.setBool(
      _gridViewKey,
      isGridView,
    );
  }
}
