import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Round (or rounded-square) icon button with a border. Lifted from OneChat.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor,
    this.backgroundColor = Colors.transparent,
    this.borderColor = AppColors.border,
    this.borderWidth = 1,
    this.size = 48,
    this.iconSize = 24,
    this.padding = EdgeInsets.zero,
    this.borderRadius,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final double size;
  final double iconSize;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(size / 2);
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          width: size,
          height: size,
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: radius,
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: iconColor ?? Theme.of(context).colorScheme.onSurface,
            size: iconSize,
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
