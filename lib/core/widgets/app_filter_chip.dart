import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';
import 'app_count_badge.dart';
import 'app_tap_target.dart';

/// Pill toggle; a non-null [badge] shows an [AppCountBadge] after the label.
/// Hit area at least 48 dp ([AppTapTarget]).
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
    this.badge,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  /// Formatted count to show in a badge; null hides it.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? palette.primaryFill : palette.border),
    );

    return AppTapTarget(
      onTap: onTap,
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? palette.primaryFill : colors.surface,
          animationDuration: AppDurations.fast,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: AppDurations.fast,
                    style: context.textTheme.labelLarge!.copyWith(
                      color: selected ? colors.onPrimary : colors.onSurface,
                    ),
                    child: Text(label),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    AppCountBadge(label: badge!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
