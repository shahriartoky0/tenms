import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';
import 'app_tap_target.dart';

/// Tinted pill with an icon and a small label. Hit area at least 48 dp.
class AppIconChip extends StatelessWidget {
  const AppIconChip({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = colors.onPrimaryContainer;
    return AppTapTarget(
      onTap: onTap,
      child: Semantics(
        button: true,
        child: Material(
          color: colors.primaryContainer,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: fg),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    label,
                    style: context.textTheme.labelSmall?.copyWith(color: fg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
