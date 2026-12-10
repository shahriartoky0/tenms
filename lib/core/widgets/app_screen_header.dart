import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// Screen title row with optional compact actions. Not an AppBar: the
/// design has no bar.
///
/// Title left, actions right on ONE line at normal text sizes — callers keep
/// their actions narrow enough to fit beside the title at 360 dp (the
/// notices header does, in English and Bangla). Only when they can't (large
/// accessibility text, very narrow phones) do the actions move to a line of
/// their own under the title, and wrap again if they must, instead of
/// overflowing.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    required this.title,
    super.key,
    this.leading,
    this.actions = const [],
  });

  final String title;

  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: AppSpacing.xs,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  // One step under headlineMedium, so the title and its
                  // actions share a row on a 360 dp phone.
                  style: context.textTheme.headlineSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty)
          Wrap(
            // Flush: every AppButton already has a 48 dp tap area around a
            // smaller pill, which spaces them visually.
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          ),
      ],
    );
  }
}
