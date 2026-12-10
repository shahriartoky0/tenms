import 'package:flutter/material.dart';

import '../utils/animate_x.dart';
import '../utils/extensions.dart';
import 'app_logo.dart';

/// The app logo inside a primary-colour ring, on a faint track.
///
/// With a [progress] (0–1, e.g. a pull distance) the arc draws round as it
/// grows and the logo grows with it. Without one that same arc spins and the
/// logo breathes slightly larger, so releasing a pull never jumps.
/// Reduced motion: the arc and logo hold still.
///
/// Always [size] × [size], centred, even when a parent forces a wider box, so
/// the ring stays a circle.
class AppLogoLoader extends StatelessWidget {
  const AppLogoLoader({
    required this.semanticLabel,
    super.key,
    this.size = 40,
    this.progress,
  });

  final String semanticLabel;
  final double size;
  final double? progress;

  /// How much of the circle the arc covers when full.
  static const arcSweep = 0.75;

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;
    final p = progress?.clamp(0.0, 1.0);

    final Widget ring = CircularProgressIndicator(
      value: arcSweep * (p ?? 1),
      strokeWidth: size / 16,
      strokeCap: StrokeCap.round,
      color: primary,
      backgroundColor: primary.withValues(alpha: 0.15),
    );
    final Widget logo = AppLogo(size: size * 0.66);

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: p == null
                      ? ring.spin(duration: const Duration(milliseconds: 900))
                      : ring,
                ),
                if (p == null)
                  logo.pulse(
                    min: 1,
                    max: 1.06,
                    duration: const Duration(milliseconds: 600),
                  )
                else
                  Transform.scale(scale: 0.6 + 0.4 * p, child: logo),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
