import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings_model.dart';
import '../services/settings_service.dart';

// 1. Settings Service Provider
final settingsServiceProvider =
Provider<SettingsService>((ref) {
  return SettingsService();
});

// 2. Settings ViewModel Provider
final settingsViewModelProvider =
AsyncNotifierProvider<SettingsViewModel, AppSettings>(
  SettingsViewModel.new,
);

// 3. Settings ViewModel
class SettingsViewModel extends AsyncNotifier<AppSettings> {

  // Initial settings load
  @override
  Future<AppSettings> build() async {

    final service = ref.watch(settingsServiceProvider);

    return service.loadSettings();
  }

  // 4. Update Theme Mode
  Future<void> updateThemeMode(ThemeMode mode) async {

    final service = ref.read(settingsServiceProvider);

    // Save theme to local storage
    await service.saveThemeMode(mode);

    // Get latest settings
    final currentSettings = state.value;

    if (currentSettings == null) return;

    // Update Riverpod state
    state = AsyncData(
      currentSettings.copyWith(
        themeMode: mode,
      ),
    );
  }

  // 5. Update Grid/List View
  Future<void> updateGridView(bool isGridView) async {

    final service = ref.read(settingsServiceProvider);

    // Save preference to local storage
    await service.saveGridView(isGridView);

    // Get latest settings
    final currentSettings = state.value;

    if (currentSettings == null) return;

    // Update Riverpod state
    state = AsyncData(
      currentSettings.copyWith(
        isGridView: isGridView,
      ),
    );
  }
}
