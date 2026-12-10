import 'package:flutter/material.dart';

import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// Loading placeholder list (Figma "Main - Loading notices"): [count] rows of
/// a 48 px rounded block and two pill bars, gently pulsing between the
/// skeleton colours. Holds still when the OS asks for reduced motion.
class AppSkeletonList extends StatefulWidget {
  const AppSkeletonList({super.key, this.count = 5, this.semanticLabel});

  final int count;

  /// Announced once for the whole list (e.g. "Loading notices").
  final String? semanticLabel;

  @override
  State<AppSkeletonList> createState() => _AppSkeletonListState();
}

class _AppSkeletonListState extends State<AppSkeletonList>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow * 2,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: widget.semanticLabel,
      container: true,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_controller.value);
            final base = Color.lerp(
              palette.skeletonBase,
              palette.skeletonHighlight,
              t,
            )!;
            final highlight = Color.lerp(
              palette.skeletonHighlight,
              palette.skeletonBase,
              t,
            )!;
            return Column(
              children: [
                for (var i = 0; i < widget.count; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.md),
                  _SkeletonItem(base: base, highlight: highlight),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SkeletonItem extends StatelessWidget {
  const _SkeletonItem({required this.base, required this.highlight});

  final Color base;
  final Color highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          _Block(width: 48, height: 48, radius: AppRadius.md, color: base),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Block(
                    width: constraints.maxWidth * 0.8,
                    height: 14,
                    radius: AppRadius.pill,
                    color: base,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _Block(
                    width: constraints.maxWidth * 0.4,
                    height: 14,
                    radius: AppRadius.pill,
                    color: highlight,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.width,
    required this.height,
    required this.radius,
    required this.color,
  });

  final double width;
  final double height;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
