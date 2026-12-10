import 'package:flutter/material.dart';

/// Gives a small control a hit area of at least [minSize] (48 dp, the
/// Material / Android accessibility minimum) without changing how it looks:
/// the control stays its own size, centred in the larger box, and a tap
/// anywhere in that box counts.
///
/// Taps on the control itself still reach its own InkWell (ripple, semantics);
/// the surrounding area calls [onTap]. Pass the same handler the control uses,
/// or null when it is disabled.
class AppTapTarget extends StatelessWidget {
  const AppTapTarget({
    required this.onTap,
    required this.child,
    super.key,
    this.minSize = kMinInteractiveDimension,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double minSize;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    // The control already describes itself; this only widens the hit area.
    excludeFromSemantics: true,
    onTap: onTap,
    child: ConstrainedBox(
      constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    ),
  );
}
