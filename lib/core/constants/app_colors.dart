import 'package:flutter/material.dart';

/// Colour tokens from the Notice 101 Figma file (plumb_tokens over all 12
/// screens), except the brand colours `primary` and `error`, which follow the
/// assessment brief (ADR 0005).
///
/// Widgets don't read these directly — use `Theme.of(context).colorScheme` or
/// `context.palette` (AppPalette) so light/dark switch automatically. These
/// constants exist to build the theme and for the few mode-independent cases.
abstract final class AppColors {
  // Brand (brief) — same in both modes.
  static const primary = Color(0xFF0891B2);
  static const onPrimary = Color(0xFFFFFFFF);
  static const error = Color(0xFFE5484D);
  static const onError = Color(0xFFFFFFFF);

  // Status
  static const warning = Color(0xFFFBBF24); // Figma: toast "RETRY" action
  static const success = Color(0xFF16A34A); // not in Figma — kit default
  static const info = Color(0xFF0284C7); // not in Figma — kit default

  // ── Light (Figma) ─────────────────────────────────────────────────────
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

  // ── Dark (Figma) ──────────────────────────────────────────────────────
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

  /// Toast drop shadow colour (10% black).
  static const shadow = Color(0x1A000000);
}
