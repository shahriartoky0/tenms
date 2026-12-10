import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Spacing scale — matches the Figma file (4 / 8 / 12 / 16 / 24). Screen
/// padding is 24 vertical, 16 horizontal; section gap 16; list gap 12.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

/// Corner radii from Figma.
abstract final class AppRadius {
  static const xs = 6.0; // toast action
  static const md = 12.0; // icon tile, toast
  static const lg = 16.0; // notice card
  static const pill = 999.0; // chips, buttons, badges
}

/// Fixed component sizes from Figma.
abstract final class AppSizes {
  static const iconTile = 44.0;
  static const stateIllustration = 96.0;
  static const badgeMinWidth = 20.0;
}

abstract final class AppShadows {
  /// Save-failed toast: 0 4 6 -4 and 0 10 15 -3, both 10% black.
  static const toast = [
    BoxShadow(
      color: AppColors.shadow,
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: AppColors.shadow,
      offset: Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
  ];
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
}
