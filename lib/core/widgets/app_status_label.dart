import 'package:flutter/material.dart';

import '../utils/extensions.dart';

/// Short primary-coloured tag, e.g. "New" on an unread card. Gives the
/// unread state a text cue, so it isn't shown by colour alone.
class AppStatusLabel extends StatelessWidget {
  const AppStatusLabel({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.textTheme.labelSmall?.copyWith(
        color: context.colors.primary,
      ),
    );
  }
}
