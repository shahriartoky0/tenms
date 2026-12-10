import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/theme_mode_notifier.dart';

/// Root [ProviderScope]. Add `overrides:` here for tests/flavours.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ProviderScope(child: child);
}

/// Rebuilds [builder] when the theme mode changes.
class ThemeModeBuilder extends ConsumerWidget {
  const ThemeModeBuilder({super.key, required this.builder});
  final Widget Function(BuildContext context, ThemeMode mode) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      builder(context, ref.watch(themeModeProvider));
}

/// Cycles system → light → dark.
void cycleThemeMode(WidgetRef ref) =>
    ref.read(themeModeProvider.notifier).cycle();
