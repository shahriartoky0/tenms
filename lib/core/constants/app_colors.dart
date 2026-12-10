import 'package:flutter/material.dart';

/// Raw colour tokens (ADR 0005), used to build the theme. Widgets read
/// `context.colors` / `context.palette` instead.
abstract final class AppColors {
  static const primary = Color(0xFF0891B2);

  /// Darker shade of [primary] for text: white on it, and it on white, are
  /// 5.4:1 (WCAG AA). [primary] itself is only 3.7:1 — fine for fills,
  /// borders and icons, too light for small text.
  static const primaryStrong = Color(0xFF0E7490);
  static const onPrimary = Color(0xFFFFFFFF);
  static const error = Color(0xFFE5484D);
  static const onError = Color(0xFFFFFFFF);

  static const warning = Color(0xFFFBBF24); // Figma: toast "RETRY" action
  static const success = Color(0xFF16A34A); // not in Figma — kit default
  static const info = Color(0xFF0284C7); // not in Figma — kit default

  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFFFFFF); // cards, chips
  static const surfaceDim = Color(0xFFFFFFFF); // read card
  static const surfaceMuted = Color(0xFFF4F6F8); // lang toggle, debug button
  static const iconTileRead = Color(0xFFF4F6F8);
  static const primaryContainer = Color(0xFFE6F6FA); // unread tile, badge
  static const onPrimaryContainer = Color(0xFF003543);
  static const textPrimary = Color(0xFF0F2530); // ink
  static const textSecondary = Color(0xFF556065);
  static const border = Color(0xFFD9E4EA);
  static const skeletonBase = Color(0xFFE2E8F0);
  static const skeletonHighlight = Color(0xFFEAEEF1);
  static const errorContainer = Color(0xFFFFEDEA);
  static const toastBackground = Color(0xFF0F2530);
  static const toastForeground = Color(0xFFFFFFFF);

  static const backgroundDark = Color(0xFF0F1416);
  static const surfaceDark = Color(0xFF171C1E);
  static const surfaceDimDark = Color(0xFF0A0F11);
  static const surfaceMutedDark = Color(0xFF171C1E);
  static const iconTileReadDark = Color(0xFF1B2022);
  static const primaryContainerDark = Color(0xFF004E61);
  static const onPrimaryContainerDark = Color(0xFFE6F6FA);
  static const textPrimaryDark = Color(0xFFDFE3E6);
  static const textSecondaryDark = Color(0xFFA2ADB2);
  static const borderDark = Color(0xFF3E484D);
  static const skeletonBaseDark = Color(0xFF262B2D);
  static const skeletonHighlightDark = Color(0xFF1B2022);
  static const errorContainerDark = Color(0xFF93000A);
  static const toastBackgroundDark = Color(0xFF262B2D);
  static const toastForegroundDark = Color(0xFFDFE3E6);
  static const toastBorderDark = Color(0xFF3E484D);

  static const shadow = Color(0x1A000000);
}
