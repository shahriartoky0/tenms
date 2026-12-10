import 'package:flutter/material.dart';

import '../constants/app_text_styles.dart';
import '../constants/app_values.dart';
import '../theme/app_palette.dart';
import 'app_tap_target.dart';

/// App root's ScaffoldMessenger — lets non-widget code show a snackbar
/// without a BuildContext.
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Floating toasts with an optional action (e.g. RETRY, UNDO).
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
    // One-shot: the action stays tappable while the toast animates out, and a
    // second tap would run it again (e.g. two refreshes).
    var acted = false;
    void act() {
      if (acted) return;
      acted = true;
      messenger.hideCurrentSnackBar();
      onAction!();
    }

    // A screen-reader user can't reach an action that times out, so with an
    // action it stays until used or replaced (what SnackBarAction does).
    final persist =
        hasAction &&
        (MediaQuery.maybeAccessibleNavigationOf(messenger.context) ?? false);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: persist
              ? const Duration(days: 1)
              : const Duration(seconds: 4),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          content: Row(
            children: [
              Expanded(child: Text(message)),
              if (hasAction) ...[
                const SizedBox(width: AppSpacing.md),
                AppTapTarget(
                  onTap: act,
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      onTap: act,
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
                ),
              ],
            ],
          ),
        ),
      );
  }
}
