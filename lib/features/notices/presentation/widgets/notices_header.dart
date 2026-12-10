import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_values.dart';
import '../../../../core/theme/theme_preferences.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/app_screen_header.dart';

/// Title row. The theme and language toggles are always there (also on the
/// loading, empty and error views); Mark all read only when there are notices.
class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    super.key,
    this.showActions = false,
    this.canMarkAllRead = false,
    this.themeMode = ThemeMode.system,
    this.onMarkAllRead,
    this.onToggleLanguage,
    this.onToggleTheme,
  });

  /// Shows Mark all read (there are notices to mark).
  final bool showActions;
  final bool canMarkAllRead;

  /// The current theme choice, shown by the theme toggle's icon.
  final ThemeMode themeMode;
  final VoidCallback? onMarkAllRead;
  final VoidCallback? onToggleLanguage;

  /// Cycles system → light → dark.
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return AppScreenHeader(
      leading: const AppLogo(size: 28),
      title: 'notices.title'.tr(),
      actions: [
        AppButton(
          label: '',
          icon: switch (themeMode) {
            ThemeMode.system => Icons.brightness_auto_outlined,
            ThemeMode.light => Icons.light_mode_outlined,
            ThemeMode.dark => Icons.dark_mode_outlined,
          },
          semanticLabel: 'app.theme.toggle'.tr(
            namedArgs: {
              'mode': 'app.theme.${themeMode.name}'.tr(),
              'next': 'app.theme.${ThemePreferences.next(themeMode).name}'.tr(),
            },
          ),
          variant: const MutedButtonVariant(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          onPressed: onToggleTheme,
        ),
        AppButton(
          label: 'app.languageToggle'.tr(),
          semanticLabel: 'app.switchLanguage'.tr(),
          variant: const MutedButtonVariant(),
          onPressed: onToggleLanguage,
        ),
        if (showActions)
          AppButton(
            label: 'notices.markAllRead'.tr(),
            variant: const TertiaryButtonVariant(),
            // Transparent button: trimming its invisible side padding is
            // what lets English fit on one row at 360 dp.
            padding: const EdgeInsets.all(AppSpacing.xs),
            isEnabled: canMarkAllRead,
            onPressed: onMarkAllRead,
          ),
      ],
    );
  }
}
