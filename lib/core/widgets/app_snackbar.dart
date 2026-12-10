import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// App root's ScaffoldMessenger — lets non-widget code (session expiry, push
/// handlers) show a snackbar without a BuildContext.
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Success / error / info snackbars with one look across the app.
abstract final class AppSnackbar {
  static void success(String message, {BuildContext? context}) =>
      _show(message, AppColors.success, Icons.check_circle_rounded, context);

  static void error(String message, {BuildContext? context}) =>
      _show(message, AppColors.error, Icons.error_rounded, context);

  static void info(String message, {BuildContext? context}) =>
      _show(message, AppColors.info, Icons.info_rounded, context);

  static void _show(
    String message,
    Color color,
    IconData icon,
    BuildContext? context,
  ) {
    final messenger = context != null
        ? ScaffoldMessenger.maybeOf(context)
        : rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
