import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// Small pill holding a count.
class AppCountBadge extends StatelessWidget {
  const AppCountBadge({required this.label, super.key});

  /// The count, already formatted for the locale (e.g. Bangla digits).
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppSizes.badgeMinWidth,
        minHeight: AppSizes.badgeMinWidth,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 5.5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: AnimatedSwitcher(
        duration: AppDurations.fast,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: Text(
          label,
          key: ValueKey(label),
          style: context.textTheme.labelLarge?.copyWith(
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
