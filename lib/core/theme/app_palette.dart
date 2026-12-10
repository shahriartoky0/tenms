import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Mode-specific colours [ColorScheme] has no slot for. Read with
/// `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.surfaceDim,
    required this.surfaceMuted,
    required this.iconTileRead,
    required this.textSecondary,
    required this.border,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.toastBackground,
    required this.toastForeground,
    required this.toastBorder,
    required this.toastAction,
    required this.primaryText,
    required this.primaryFill,
  });

  /// Primary-coloured text on a surface (e.g. "New", "Mark all read"),
  /// readable at small sizes in this mode.
  final Color primaryText;

  /// A primary fill that carries `onPrimary` text (selected chip, Retry).
  final Color primaryFill;

  /// Read notice card (dimmer than an unread card in dark mode).
  final Color surfaceDim;

  final Color surfaceMuted;

  /// Icon tile behind a read notice's icon.
  final Color iconTileRead;

  final Color textSecondary;

  final Color border;

  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color toastBackground;
  final Color toastForeground;

  /// Transparent in light mode (no outline there).
  final Color toastBorder;
  final Color toastAction;

  static const light = AppPalette(
    surfaceDim: AppColors.surfaceDim,
    surfaceMuted: AppColors.surfaceMuted,
    iconTileRead: AppColors.iconTileRead,
    textSecondary: AppColors.textSecondary,
    border: AppColors.border,
    skeletonBase: AppColors.skeletonBase,
    skeletonHighlight: AppColors.skeletonHighlight,
    toastBackground: AppColors.toastBackground,
    toastForeground: AppColors.toastForeground,
    toastBorder: Color(0x00000000),
    toastAction: AppColors.warning,
    primaryText: AppColors.primaryStrong,
    primaryFill: AppColors.primaryStrong,
  );

  static const dark = AppPalette(
    surfaceDim: AppColors.surfaceDimDark,
    surfaceMuted: AppColors.surfaceMutedDark,
    iconTileRead: AppColors.iconTileReadDark,
    textSecondary: AppColors.textSecondaryDark,
    border: AppColors.borderDark,
    skeletonBase: AppColors.skeletonBaseDark,
    skeletonHighlight: AppColors.skeletonHighlightDark,
    toastBackground: AppColors.toastBackgroundDark,
    toastForeground: AppColors.toastForegroundDark,
    toastBorder: AppColors.toastBorderDark,
    toastAction: AppColors.warning,
    // On the dark surfaces the brand primary already reads at 4.7:1.
    primaryText: AppColors.primary,
    primaryFill: AppColors.primaryStrong,
  );

  @override
  AppPalette copyWith({
    Color? surfaceDim,
    Color? surfaceMuted,
    Color? iconTileRead,
    Color? textSecondary,
    Color? border,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? toastBackground,
    Color? toastForeground,
    Color? toastBorder,
    Color? toastAction,
    Color? primaryText,
    Color? primaryFill,
  }) {
    return AppPalette(
      surfaceDim: surfaceDim ?? this.surfaceDim,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      iconTileRead: iconTileRead ?? this.iconTileRead,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      toastBackground: toastBackground ?? this.toastBackground,
      toastForeground: toastForeground ?? this.toastForeground,
      toastBorder: toastBorder ?? this.toastBorder,
      toastAction: toastAction ?? this.toastAction,
      primaryText: primaryText ?? this.primaryText,
      primaryFill: primaryFill ?? this.primaryFill,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      surfaceDim: Color.lerp(surfaceDim, other.surfaceDim, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      iconTileRead: Color.lerp(iconTileRead, other.iconTileRead, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      toastBackground: Color.lerp(toastBackground, other.toastBackground, t)!,
      toastForeground: Color.lerp(toastForeground, other.toastForeground, t)!,
      toastBorder: Color.lerp(toastBorder, other.toastBorder, t)!,
      toastAction: Color.lerp(toastAction, other.toastAction, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      primaryFill: Color.lerp(primaryFill, other.primaryFill, t)!,
    );
  }
}
