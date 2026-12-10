import 'package:flutter/material.dart';

/// Type scale (ADR 0005): Lexend headings, Inter body, Noto Sans Bengali
/// fallback. Colours are left to the theme; widgets read
/// `context.textTheme`, except [debugLabel] and [toastAction].
abstract final class AppTextStyles {
  static const _inter = 'Inter';
  static const _lexend = 'Lexend';
  static const _fallback = ['NotoSansBengali'];

  static const headlineMedium = TextStyle(
    fontFamily: _lexend,
    fontFamilyFallback: _fallback,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.21,
    letterSpacing: -0.25,
  );

  /// The screen header title: one step under [headlineMedium] so the title
  /// and its actions share one row on a 360 dp phone.
  static const headlineSmall = TextStyle(
    fontFamily: _lexend,
    fontFamilyFallback: _fallback,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.2,
  );

  static const titleLarge = TextStyle(
    fontFamily: _lexend,
    fontFamilyFallback: _fallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.27,
    letterSpacing: -0.15,
  );

  static const titleMedium = TextStyle(
    fontFamily: _lexend,
    fontFamilyFallback: _fallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.38,
  );

  static const bodyMedium = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const bodySmall = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.38,
  );

  static const labelLarge = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.29,
  );

  static const labelSmall = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: 0.1,
  );

  static const debugLabel = TextStyle(
    fontFamily: _inter,
    fontFamilyFallback: _fallback,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: 0.2,
  );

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
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelLarge,
    labelSmall: labelSmall,
  );
}
