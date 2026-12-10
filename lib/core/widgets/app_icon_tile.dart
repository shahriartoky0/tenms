import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// Rounded square behind a list item's icon or picture; tinted when
/// [emphasized], faded back when not (read items).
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
      child: Opacity(
        opacity: emphasized ? 1 : 0.5,
        child: IconTheme(
          data: IconThemeData(
            color: context.colors.onPrimaryContainer,
            size: 24,
          ),
          child: child,
        ),
      ),
    );
  }
}
