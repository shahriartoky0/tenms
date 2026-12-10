import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import 'app_logo_loader.dart';

/// A scroll view whose content pulls down to reveal an [AppLogoLoader] above
/// it: the ring draws round with the pull, a haptic marks the trigger point,
/// the ring spins while [onRefresh] runs, then the content springs back.
/// Bouncy on every platform, which the pull-down needs.
class AppRefreshScrollView extends StatelessWidget {
  const AppRefreshScrollView({
    required this.onRefresh,
    required this.refreshLabel,
    required this.slivers,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final String refreshLabel;
  final List<Widget> slivers;

  static const _triggerDistance = 100.0;
  static const _indicatorExtent = 72.0;
  static const _loaderSize = 48.0;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        CupertinoSliverRefreshControl(
          refreshTriggerPullDistance: _triggerDistance,
          refreshIndicatorExtent: _indicatorExtent,
          onRefresh: () {
            HapticFeedback.mediumImpact();
            return onRefresh();
          },
          builder: _buildIndicator,
        ),
        ...slivers,
      ],
    );
  }

  Widget _buildIndicator(
    BuildContext context,
    RefreshIndicatorMode mode,
    double pulledExtent,
    double triggerDistance,
    double indicatorExtent,
  ) {
    if (mode == RefreshIndicatorMode.inactive) return const SizedBox.shrink();
    final spinning =
        mode == RefreshIndicatorMode.armed ||
        mode == RefreshIndicatorMode.refresh ||
        mode == RefreshIndicatorMode.done;
    // Anchored just above the content, so it rides down with the pull and is
    // centred in the gap once it holds at [indicatorExtent]. Overflowing
    // (never squashed) while the gap is smaller than the loader; the
    // viewport clips what sticks out above the top.
    return OverflowBox(
      alignment: Alignment.bottomCenter,
      minHeight: 0,
      maxHeight: double.infinity,
      child: Padding(
        padding: const EdgeInsets.only(
          bottom: (_indicatorExtent - _loaderSize) / 2,
        ),
        child: Opacity(
          opacity: (pulledExtent / indicatorExtent).clamp(0.0, 1.0),
          child: AppLogoLoader(
            semanticLabel: refreshLabel,
            size: _loaderSize,
            progress: spinning ? null : pulledExtent / triggerDistance,
          ),
        ),
      ),
    );
  }
}
