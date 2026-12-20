import 'package:flutter/material.dart';

class AppSettings {

  final ThemeMode themeMode;
  final bool isGridView;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.isGridView = false,
  });

  // Create updated settings
  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? isGridView,
  }) {

    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      isGridView: isGridView ?? this.isGridView,
    );
  }
}
