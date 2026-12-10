import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_values.dart';

/// The app's one button. Lifted from OneChat's `AppButton`:
///
/// * ignores repeat taps within 500 ms (no double-submits),
/// * scales to 0.96 while pressed,
/// * swaps label ↔ spinner with [isLoading] (and blocks taps meanwhile),
/// * 50 % opacity and no taps when [isEnabled] is false or [onPressed] is null,
/// * look comes from a [variant]; any field can be overridden per call.
///
/// Variants (OneChat name → here): Primary → [PrimaryButtonVariant],
/// Secondary → [SecondaryButtonVariant], SecondaryOutlined →
/// [OutlinedButtonVariant], plus [GhostButtonVariant] for text-only actions.
/// OneChat's "PrimaryOutlined" was actually filled, so it is folded into
/// Secondary.
class AppButton extends StatefulWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.isEnabled = true,
    this.width,
    this.height = 48,
    this.borderRadius = AppRadius.md,
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    this.prefixIcon,
    this.icon,
    this.iconColor,
    this.suffixIcon,
    this.shrinkWrap = false,
    this.padding,
    this.variant = const PrimaryButtonVariant(),
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final double? width;
  final double height;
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

  /// Size to content instead of filling the available width.
  final bool shrinkWrap;
  final EdgeInsetsGeometry? padding;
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

    return Semantics(
      button: true,
      enabled: _interactive,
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
                  width: widget.shrinkWrap
                      ? null
                      : (widget.width ?? double.infinity),
                  height: widget.height,
                  padding:
                      widget.padding ??
                      (widget.shrinkWrap
                          ? const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            )
                          : EdgeInsets.zero),
                  alignment: Alignment.center,
                  child: AnimatedSwitcher(
                    duration: _switch,
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: widget.isLoading
                        ? SizedBox(
                            key: const ValueKey('loading'),
                            width: 18,
                            height: 18,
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
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(child: text),
          if (suffix != null) ...[const SizedBox(width: 6), suffix!],
        ],
      ),
    );
  }
}

/// Resolves the colours/text of a button for the current theme.
abstract class AppButtonVariant {
  const AppButtonVariant();
  AppButtonStyle resolve(BuildContext context);
}

class AppButtonStyle {
  const AppButtonStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.textStyle,
    this.borderSide,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final TextStyle textStyle;
  final BorderSide? borderSide;
}

class PrimaryButtonVariant extends AppButtonVariant {
  const PrimaryButtonVariant();
  @override
  AppButtonStyle resolve(BuildContext context) => const AppButtonStyle(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.onPrimary,
    textStyle: AppTextStyles.labelLarge,
  );
}

class SecondaryButtonVariant extends AppButtonVariant {
  const SecondaryButtonVariant();
  @override
  AppButtonStyle resolve(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppButtonStyle(
      backgroundColor: dark ? AppColors.surfaceDark : AppColors.surfaceMuted,
      foregroundColor: dark ? AppColors.textPrimaryDark : AppColors.textPrimary,
      textStyle: AppTextStyles.labelLarge,
    );
  }
}

class OutlinedButtonVariant extends AppButtonVariant {
  const OutlinedButtonVariant();
  @override
  AppButtonStyle resolve(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return AppButtonStyle(
      backgroundColor: Colors.transparent,
      foregroundColor: color,
      textStyle: AppTextStyles.labelMedium,
      borderSide: BorderSide(color: color, width: 1.2),
    );
  }
}

class GhostButtonVariant extends AppButtonVariant {
  const GhostButtonVariant();
  @override
  AppButtonStyle resolve(BuildContext context) => const AppButtonStyle(
    backgroundColor: Colors.transparent,
    foregroundColor: AppColors.primary,
    textStyle: AppTextStyles.labelMedium,
  );
}
