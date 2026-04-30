// ─────────────────────────────────────────────────────────────────────────────
// theme_cubit.dart
// Simple Cubit to toggle between light and dark themes.
// Persists the choice in SharedPreferences.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';

/// Manages the app-wide [ThemeMode] and persists it across sessions.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);

  /// Loads the stored theme preference on startup.
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(AppConstants.keyThemeMode) ?? 'light';
    emit(stored == 'dark' ? ThemeMode.dark : ThemeMode.light);
  }

  /// Toggles between light and dark and persists the new value.
  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    emit(newMode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyThemeMode,
      newMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  /// Returns [true] if the current theme is dark.
  bool get isDark => state == ThemeMode.dark;
}
