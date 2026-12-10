import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// Screen title row from Figma "Header": a large title on the left and
/// optional compact actions on the right (4 px apart). Not a Material
/// AppBar — the design has no bar, just this row inside the page padding.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    required this.title,
    super.key,
    this.leading,
    this.actions = const [],
  });

  final String title;

  /// Optional widget before the title (e.g. the app logo).
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.textTheme.headlineMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.xs),
          actions[i],
        ],
      ],
    );
  }
}
