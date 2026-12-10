import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// 44×44 rounded square behind a list item's icon (Figma "Background" in
/// the notice cards). [emphasized] uses the tinted container colour (unread);
/// otherwise the muted tile colour (read).
class AppIconTile extends StatelessWidget {
  const AppIconTile({required this.child, super.key, this.emphasized = true});

  final Widget child;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.iconTile,
      height: AppSizes.iconTile,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: emphasized
            ? context.colors.primaryContainer
            : context.palette.iconTileRead,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: IconTheme(
        data: IconThemeData(color: context.colors.onPrimaryContainer, size: 24),
        child: child,
      ),
    );
  }
}
