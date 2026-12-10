import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_asset_image.dart';
import '../../../../core/widgets/app_refresh_scroll_view.dart';
import '../../../../core/widgets/app_state_view.dart';

/// "No notices yet", or "You're all caught up" under the Unread filter.
class NoticesEmptyView extends StatelessWidget {
  const NoticesEmptyView({
    required this.onRefresh,
    super.key,
    this.caughtUp = false,
  });

  final bool caughtUp;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final key = caughtUp ? 'notices.caughtUp' : 'notices.empty';
    return AppRefreshScrollView(
      onRefresh: onRefresh,
      refreshLabel: 'notices.refreshing'.tr(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppStateView(
            illustration: caughtUp
                ? Icon(
                    Icons.done_all_rounded,
                    size: 44,
                    color: context.colors.onPrimaryContainer,
                  )
                : const AppAssetImage(
                    AppAssets.illustrationMegaphone,
                    width: AppSizes.stateIllustration,
                    height: AppSizes.stateIllustration,
                    dimInDark: true,
                  ),
            title: '$key.title'.tr(),
            message: '$key.message'.tr(),
          ),
        ),
      ],
    );
  }
}
