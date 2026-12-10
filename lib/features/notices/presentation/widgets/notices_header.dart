import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/app_screen_header.dart';

/// "Notices" title row (Figma Header). Loading, empty and error frames show
/// the title alone; the list shows the language toggle and Mark all read.
class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    super.key,
    this.showActions = false,
    this.canMarkAllRead = false,
    this.onMarkAllRead,
    this.onToggleLanguage,
  });

  final bool showActions;
  final bool canMarkAllRead;
  final VoidCallback? onMarkAllRead;
  final VoidCallback? onToggleLanguage;

  @override
  Widget build(BuildContext context) {
    return AppScreenHeader(
      leading: const AppLogo(size: 32),
      title: 'notices.title'.tr(),
      actions: showActions
          ? [
              AppButton(
                label: 'app.languageToggle'.tr(),
                semanticLabel: 'app.switchLanguage'.tr(),
                variant: const MutedButtonVariant(),
                onPressed: onToggleLanguage,
              ),
              AppButton(
                label: 'notices.markAllRead'.tr(),
                variant: const TertiaryButtonVariant(),
                isEnabled: canMarkAllRead,
                onPressed: onMarkAllRead,
              ),
            ]
          : const [],
    );
  }
}
