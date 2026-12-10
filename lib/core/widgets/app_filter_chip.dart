import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';
import 'app_count_badge.dart';

/// Figma chip-filter / chip-filter-selected / chip-action: a pill toggle.
/// Selected = primary fill with white text; otherwise surface fill with a
/// 1 px border. A non-null [badge] shows an [AppCountBadge] after the label.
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
    final shape = StadiumBorder(
      side: BorderSide(
        color: selected ? colors.primary : context.palette.border,
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.surface,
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
                Text(
                  label,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: selected ? colors.onPrimary : colors.onSurface,
                  ),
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
    );
  }
}
