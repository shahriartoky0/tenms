import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_state_view.dart';

/// No notices at all ("No notices yet"), or none unread under the Unread
/// filter ("You're all caught up"). Still pull-to-refresh-able.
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
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: AppStateView(
              illustration: Icon(
                caughtUp ? Icons.done_all_rounded : Icons.campaign_outlined,
                size: 44,
                color: context.colors.onPrimaryContainer,
              ),
              title: '$key.title'.tr(),
              message: '$key.message'.tr(),
            ),
          ),
        ),
      ),
    );
  }
}
