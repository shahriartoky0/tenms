import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_state_view.dart';

/// Load failed (Figma "Notices — Error"): friendly message and Retry. Never
/// shows the raw error.
class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppStateView(
      tone: AppStateTone.error,
      illustration: Icon(
        Icons.warning_amber_rounded,
        size: 44,
        color: context.isDark ? colors.onErrorContainer : colors.error,
      ),
      title: 'notices.error.title'.tr(),
      message: 'notices.error.message'.tr(),
      action: AppButton(label: 'common.retry'.tr(), onPressed: onRetry),
    );
  }
}
