import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's theme choice. Shared by whichever state-management
/// controller exposes the theme (ThemeCubit / themeModeProvider / ThemeNotifier).
abstract final class ThemePreferences {
  static const _key = 'app.theme_mode';

  static Future<ThemeMode> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemeMode.values.asNameMap()[prefs.getString(_key)] ??
        ThemeMode.system;
  }

  static Future<void> save(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  /// system → light → dark → system.
  static ThemeMode next(ThemeMode current) => switch (current) {
    ThemeMode.system => ThemeMode.light,
    ThemeMode.light => ThemeMode.dark,
    ThemeMode.dark => ThemeMode.system,
  };
}
