import 'package:flutter/material.dart';

import '../utils/extensions.dart';

/// Short primary-coloured tag, e.g. "New" on an unread card. Uses the
/// text-safe primary so it stays readable at 12 sp.
class AppStatusLabel extends StatelessWidget {
  const AppStatusLabel({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.textTheme.labelSmall?.copyWith(
        color: context.palette.primaryText,
      ),
    );
  }
}
