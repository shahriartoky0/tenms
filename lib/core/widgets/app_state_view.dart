import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/animate_x.dart';
import '../utils/extensions.dart';

/// Which disc colour an [AppStateView] uses.
enum AppStateTone { neutral, error }

/// Centered empty / error state with an optional [action].
class AppStateView extends StatelessWidget {
  const AppStateView({
    required this.illustration,
    required this.title,
    required this.message,
    super.key,
    this.tone = AppStateTone.neutral,
    this.action,
  });

  final Widget illustration;
  final String title;
  final String message;
  final AppStateTone tone;
  final Widget? action;

  static const _stagger = Duration(milliseconds: 80);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.stateIllustration,
              height: AppSizes.stateIllustration,
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tone == AppStateTone.error
                    ? colors.errorContainer
                    : colors.primaryContainer,
              ),
              child: ExcludeSemantics(child: illustration),
            ).scaleIn(from: 0.85, fade: true, duration: AppDurations.slow),
            const SizedBox(height: AppSpacing.lg),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                children: [
                  Text(
                    title,
                    style: text.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    message,
                    style: text.bodyMedium?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ).slideFadeIn(
              offset: 0.2,
              duration: AppDurations.slow,
              delay: _stagger,
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!.fadeIn(duration: AppDurations.slow, delay: _stagger * 2),
            ],
          ],
        ),
      ),
    );
  }
}
