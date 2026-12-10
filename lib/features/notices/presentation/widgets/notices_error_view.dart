import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/widgets/app_asset_image.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_state_view.dart';

/// Load failed: friendly message and Retry, never the raw error.
class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    // Scrolls when it doesn't fit (large text, landscape) instead of
    // overflowing; centred otherwise.
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppStateView(
            tone: AppStateTone.error,
            illustration: const AppAssetImage(
              AppAssets.illustrationWarning,
              width: AppSizes.stateIllustration,
              height: AppSizes.stateIllustration,
              dimInDark: true,
            ),
            title: 'notices.error.title'.tr(),
            message: 'notices.error.message'.tr(),
            action: AppButton(label: 'common.retry'.tr(), onPressed: onRetry),
          ),
        ),
      ],
    );
  }
}
