import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// Tappable card that expands in place to show [body].
///
/// [emphasized] gives the full-strength look; pair it with a text [trailing]
/// so the state isn't shown by colour alone.
class AppListCard extends StatelessWidget {
  const AppListCard({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
    this.trailing,
    this.emphasized = true,
    this.expanded = false,
    this.body,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool emphasized;
  final bool expanded;
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;
    final text = context.textTheme;
    final showBody = expanded && body != null;

    return Semantics(
      button: true,
      expanded: body == null ? null : expanded,
      child: Material(
        color: emphasized ? colors.surface : palette.surfaceDim,
        animationDuration: AppDurations.fast,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: expanded ? colors.primary : palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AnimatedSize(
              duration: AppDurations.normal,
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      leading,
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: AppDurations.fast,
                              style: text.titleMedium!.copyWith(
                                color: emphasized
                                    ? colors.onSurface
                                    : palette.textSecondary,
                              ),
                              child: Text(title),
                            ),
                            Text(
                              subtitle,
                              style: text.bodySmall?.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedSize(
                        duration: AppDurations.fast,
                        child: AnimatedSwitcher(
                          duration: AppDurations.fast,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: animation,
                                  child: child,
                                ),
                              ),
                          child: trailing == null
                              ? const SizedBox.shrink()
                              : Padding(
                                  key: const ValueKey('trailing'),
                                  padding: const EdgeInsetsDirectional.only(
                                    start: AppSpacing.md,
                                  ),
                                  child: trailing,
                                ),
                        ),
                      ),
                    ],
                  ),
                  if (showBody) ...[
                    const SizedBox(height: AppSpacing.md),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: palette.border)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: DefaultTextStyle.merge(
                          style: text.bodyMedium,
                          child: body!,
                        ),
                      ),
                    ),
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
