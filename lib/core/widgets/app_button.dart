import 'package:flutter/material.dart';

import '../constants/app_text_styles.dart';
import '../constants/app_values.dart';
import '../utils/extensions.dart';

/// The app's one button, styled from the Figma file (pill shapes).
///
/// * ignores repeat taps within 500 ms (no double-submits),
/// * scales to 0.96 while pressed,
/// * swaps label ↔ spinner with [isLoading] (and blocks taps meanwhile),
/// * 50 % opacity and no taps when [isEnabled] is false or [onPressed] is null,
/// * look and size come from a [variant]; any field can be overridden per call.
///
/// Variants (Figma frame → here): button-primary "Retry" →
/// [PrimaryButtonVariant]; button-tertiary "Mark all read" →
/// [TertiaryButtonVariant]; language toggle / debug toggle →
/// [MutedButtonVariant].
class AppButton extends StatefulWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.isEnabled = true,
    this.fullWidth = false,
    this.width,
    this.height,
    this.borderRadius = AppRadius.pill,
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    this.prefixIcon,
    this.icon,
    this.iconColor,
    this.suffixIcon,
    this.padding,
    this.semanticLabel,
    this.variant = const PrimaryButtonVariant(),
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;

  /// Stretch to the available width instead of hugging the label.
  final bool fullWidth;
  final double? width;

  /// Defaults to the variant's Figma height.
  final double? height;
  final double borderRadius;
  final TextStyle? textStyle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderSide? borderSide;
  final Widget? prefixIcon;

  /// Shorthand for a 16 px [Icon] prefix. Wins over [prefixIcon].
  final IconData? icon;
  final Color? iconColor;

  /// Drawn after the label (6 px gap), e.g. an expand caret.
  final Widget? suffixIcon;

  /// Defaults to the variant's Figma padding.
  final EdgeInsetsGeometry? padding;

  /// Read by screen readers instead of [label] (e.g. "Switch to Bangla"
  /// for a "বাং" toggle).
  final String? semanticLabel;
  final AppButtonVariant variant;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  static const _debounce = Duration(milliseconds: 500);
  static const _pressOut = Duration(milliseconds: 150);
  static const _switch = Duration(milliseconds: 180);

  DateTime? _lastTapAt;
  bool _pressed = false;

  bool get _enabled => widget.isEnabled && widget.onPressed != null;
  bool get _interactive => _enabled && !widget.isLoading;

  void _handleTap() {
    if (!_interactive) return;
    final now = DateTime.now();
    if (_lastTapAt != null && now.difference(_lastTapAt!) < _debounce) return;
    _lastTapAt = now;
    widget.onPressed!();
  }

  void _setPressed(bool value) {
    if (!_interactive || _pressed == value) return;
    setState(() => _pressed = value);
  }

  void _releaseNextFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _setPressed(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.variant.resolve(context);
    final bg = widget.backgroundColor ?? style.backgroundColor;
    final fg = widget.foregroundColor ?? style.foregroundColor;
    final border = widget.borderSide ?? style.borderSide;
    final textStyle = (widget.textStyle ?? style.textStyle).copyWith(color: fg);
    final height = widget.height ?? style.height;

    return Semantics(
      button: true,
      enabled: _interactive,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: Opacity(
        opacity: _enabled ? 1 : 0.5,
        child: AnimatedScale(
          scale: _interactive && _pressed ? 0.96 : 1,
          duration: _pressed ? Duration.zero : _pressOut,
          curve: Curves.easeOutBack,
          child: Material(
            color: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              side: border ?? BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: Listener(
              onPointerDown: _interactive ? (_) => _setPressed(true) : null,
              onPointerUp: _interactive ? (_) => _releaseNextFrame() : null,
              onPointerCancel: _interactive ? (_) => _releaseNextFrame() : null,
              child: InkWell(
                onTap: _interactive ? _handleTap : null,
                onTapCancel: _interactive ? _releaseNextFrame : null,
                splashColor: fg.withValues(alpha: 0.12),
                highlightColor: fg.withValues(alpha: 0.06),
                child: Container(
                  width: widget.fullWidth ? double.infinity : widget.width,
                  height: height,
                  padding: widget.padding ?? style.padding,
                  // widthFactor 1: hug the label unless a width is given —
                  // a bare `alignment` would stretch to the parent's width.
                  child: Center(
                    widthFactor: widget.fullWidth || widget.width != null
                        ? null
                        : 1,
                    child: AnimatedSwitcher(
                      duration: _switch,
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: widget.isLoading
                          ? SizedBox(
                              key: const ValueKey('loading'),
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(fg),
                              ),
                            )
                          : _ButtonLabel(
                              key: const ValueKey('label'),
                              label: widget.label,
                              textStyle: textStyle,
                              color: fg,
                              prefix: widget.icon != null
                                  ? Icon(
                                      widget.icon,
                                      size: 16,
                                      color: widget.iconColor ?? fg,
                                    )
                                  : widget.prefixIcon,
                              suffix: widget.suffixIcon,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({
    required this.label,
    required this.textStyle,
    required this.color,
    this.prefix,
    this.suffix,
    super.key,
  });

  final String label;
  final TextStyle textStyle;
  final Color color;
  final Widget? prefix;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: textStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (prefix == null && suffix == null) return text;
    return IconTheme(
      data: IconThemeData(color: color),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (prefix != null) ...[
            prefix!,
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(child: text),
          if (suffix != null) ...[const SizedBox(width: 6), suffix!],
        ],
      ),
    );
  }
}

/// Resolves the colours, text and size of a button for the current theme.
abstract class AppButtonVariant {
  const AppButtonVariant();
  AppButtonStyle resolve(BuildContext context);
}

class AppButtonStyle {
  const AppButtonStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.textStyle,
    required this.height,
    required this.padding,
    this.borderSide,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final TextStyle textStyle;
  final double height;
  final EdgeInsetsGeometry padding;
  final BorderSide? borderSide;
}

/// Figma button-primary ("Retry"): primary fill, 34 px, 24×8 padding.
class PrimaryButtonVariant extends AppButtonVariant {
  const PrimaryButtonVariant();
  @override
  AppButtonStyle resolve(BuildContext context) {
    final colors = context.colors;
    return AppButtonStyle(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      textStyle: AppTextStyles.labelLarge,
      height: 34,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.sm,
      ),
    );
  }
}

/// Figma button-tertiary ("Mark all read"): text only, primary colour,
/// 26 px, 8×4 padding.
class TertiaryButtonVariant extends AppButtonVariant {
  const TertiaryButtonVariant();
  @override
  AppButtonStyle resolve(BuildContext context) => AppButtonStyle(
    backgroundColor: Colors.transparent,
    foregroundColor: context.colors.primary,
    textStyle: AppTextStyles.labelLarge,
    height: 26,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
  );
}

/// Figma language toggle ("বাং") / debug toggle: muted fill, 1 px border,
/// 26 px, 8×4 padding, small label.
class MutedButtonVariant extends AppButtonVariant {
  const MutedButtonVariant();
  @override
  AppButtonStyle resolve(BuildContext context) {
    final palette = context.palette;
    return AppButtonStyle(
      backgroundColor: palette.surfaceMuted,
      foregroundColor: context.colors.onSurface,
      textStyle: AppTextStyles.labelSmall,
      height: 26,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      borderSide: BorderSide(color: palette.border),
    );
  }
}
