import 'package:flutter/material.dart';

/// Breathing + pulsing logo used as a full-screen loader (lifted from
/// OneChat). Without [imagePath] it pulses a spinner instead, so it works
/// before you have a logo asset.
class AppLoadingIndicator extends StatefulWidget {
  const AppLoadingIndicator({super.key, this.imagePath, this.size = 96});

  final String? imagePath;
  final double size;

  @override
  State<AppLoadingIndicator> createState() => _AppLoadingIndicatorState();
}

class _AppLoadingIndicatorState extends State<AppLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  )..repeat(reverse: true);
  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: 1.25,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.65,
    end: 1,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.imagePath == null
        ? SizedBox.square(
            dimension: widget.size / 2,
            child: const CircularProgressIndicator(strokeWidth: 3),
          )
        : Image.asset(
            widget.imagePath!,
            width: widget.size,
            height: widget.size,
            fit: BoxFit.contain,
          );
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, c) => Transform.scale(
        scale: _scale.value,
        child: Opacity(opacity: _opacity.value, child: c),
      ),
      child: child,
    );
  }
}
