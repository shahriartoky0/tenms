import 'package:flutter/material.dart';

/// Type scale from the Notice 101 Figma file. Headings are Lexend, everything
/// else Inter; Noto Sans Bengali is the fallback so Bangla glyphs render the
/// same on every device (bundled — see pubspec `fonts:` and ADR 0005).
///
/// `height` is Figma's line-height ÷ font-size. Colours are left unset — the
/// theme applies them per mode. Prefer `Theme.of(context).textTheme` in
/// widgets; the two extra styles (`debugLabel`, `toastAction`) have no
/// Material role.
abstract final class AppTextStyles {
  static const _inter = 'Inter';
  static const _lexend = 'Lexend';
  static const _fallback = ['NotoSansBengali'];

  /// "Notices" screen title — Lexend 700 28/34, -0.25.
  static const headlineMedium = TextStyle(
    fontFamily: _lexend,
    fontFamilyFallback: _fallback,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.21,
    letterSpacing: -0.25,
  );

  /// Empty / error state heading — Lexend 700 22/28, -0.15.
  static const titleLarge = TextStyle(
    fontFamily: _lexend,
    fontFamilyFallback: _fallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.27,
    letterSpacing: -0.15,
  );

  /// Notice card title — Lexend 600 16/22.
  static const titleMedium = TextStyle(
    fontFamily: _lexend,
    fontFamilyFallback: _fallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.38,
  );

  /// Notice body, toast message, state message — Inter 400 14/21.
  static const bodyMedium = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  /// Card meta ("2 h ago · Exams") — Inter 400 13/18.
  static const bodySmall = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.38,
  );

  /// Chips, buttons, "Mark all read" — Inter 600 14/18.
  static const labelLarge = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.29,
  );

  /// Same as [labelLarge]; kept for existing core widgets.
  static const labelMedium = labelLarge;

  /// "New" badge, chip-with-icon, language toggle — Inter 600 12/16, +0.1.
  static const labelSmall = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: 0.1,
  );

  /// Debug "Fail next save" toggle — Inter 600 12/16, +0.2.
  static const debugLabel = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: 0.2,
  );

  /// Toast action ("RETRY") — Inter 600 14/18, +0.35.
  static const toastAction = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.29,
    letterSpacing: 0.35,
  );

  static const textTheme = TextTheme(
    headlineMedium: headlineMedium,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
