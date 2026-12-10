import 'package:flutter/material.dart';

import '../constants/app_text_styles.dart';
import '../constants/app_values.dart';
import '../theme/app_palette.dart';

/// App root's ScaffoldMessenger — lets non-widget code show a snackbar
/// without a BuildContext.
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Floating toasts in the Figma "toast-error" style: message on the left,
/// optional amber action ("RETRY") on the right. Background, text colour and
/// shape come from the theme's `snackBarTheme`; the action from [AppPalette].
abstract final class AppSnackbar {
  /// Failure toast, e.g. "Couldn't mark as read" with a Retry action.
  static void error(
    String message, {
    BuildContext? context,
    String? actionLabel,
    VoidCallback? onAction,
  }) => _show(message, context, actionLabel: actionLabel, onAction: onAction);

  static void success(String message, {BuildContext? context}) =>
      _show(message, context);

  /// Neutral toast, optionally with an action (e.g. "UNDO").
  static void info(
    String message, {
    BuildContext? context,
    String? actionLabel,
    VoidCallback? onAction,
  }) => _show(message, context, actionLabel: actionLabel, onAction: onAction);

  static void _show(
    String message,
    BuildContext? context, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = context != null
        ? ScaffoldMessenger.maybeOf(context)
        : rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;
    final palette =
        Theme.of(messenger.context).extension<AppPalette>() ?? AppPalette.light;
    final hasAction = actionLabel != null && onAction != null;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          content: Row(
            children: [
              Expanded(child: Text(message)),
              if (hasAction) ...[
                const SizedBox(width: AppSpacing.md),
                Semantics(
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    onTap: () {
                      messenger.hideCurrentSnackBar();
                      onAction();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: Text(
                        actionLabel,
                        style: AppTextStyles.toastAction.copyWith(
                          color: palette.toastAction,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
  }
}
