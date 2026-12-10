import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_palette.dart';

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// Figma colours ColorScheme has no slot for (registered by AppTheme).
  /// The app palette; falls back to the built-in one for the brightness
  /// when a theme lacks it (e.g. a bare test MaterialApp).
  AppPalette get palette {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }

  Size get screenSize => MediaQuery.sizeOf(this);
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  void unfocus() => FocusScope.of(this).unfocus();
}

extension StringX on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
  String? get nullIfEmpty => trim().isEmpty ? null : this;
}

extension DateTimeX on DateTime {
  /// 12 Nov 2026
  String get dayMonthYear => DateFormat('d MMM y').format(toLocal());

  /// 12 Nov 2026, 14:05
  String get dayMonthYearTime => DateFormat('d MMM y, HH:mm').format(toLocal());

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
