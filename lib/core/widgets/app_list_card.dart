import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// Tappable card that expands in place (Figma card-notice-unread / -read /
/// -expanded). Knows nothing about notices — callers fill the slots.
///
/// * [emphasized] (unread): title in the main text colour, surface fill.
///   Otherwise (read): title in the secondary colour, dimmer fill in dark.
///   Pair it with a text [trailing] (e.g. "New") so the state isn't shown by
///   colour alone.
/// * [expanded]: 1 px primary border and [body] revealed under a divider.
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
                            Text(
                              title,
                              style: text.titleMedium?.copyWith(
                                color: emphasized
                                    ? colors.onSurface
                                    : palette.textSecondary,
                              ),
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
                      if (trailing != null) ...[
                        const SizedBox(width: AppSpacing.md),
                        trailing!,
                      ],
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
