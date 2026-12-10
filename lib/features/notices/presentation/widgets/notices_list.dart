import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_values.dart';
import '../../../../core/utils/animate_x.dart';
import '../../../../core/widgets/app_refresh_scroll_view.dart';
import '../../domain/entities/notice.dart';
import 'notice_card.dart';

/// Scrolling notice list with pull-down refresh.
class NoticesList extends StatelessWidget {
  const NoticesList({
    required this.notices,
    required this.now,
    required this.openId,
    required this.onRefresh,
    required this.onTap,
    required this.onToggleRead,
    super.key,
    this.animateEntrance = false,
  });

  final List<Notice> notices;
  final DateTime now;
  final String? openId;
  final Future<void> Function() onRefresh;
  final ValueChanged<Notice> onTap;
  final ValueChanged<Notice> onToggleRead;

  /// Stagger the first cards in. Only for the first load: replaying it on
  /// scroll or a filter change would be noise.
  final bool animateEntrance;

  static const _staggeredItems = 8;

  @override
  Widget build(BuildContext context) {
    return AppRefreshScrollView(
      onRefresh: onRefresh,
      refreshLabel: 'notices.refreshing'.tr(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          sliver: SliverList.separated(
            itemCount: notices.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) {
              final notice = notices[i];
              final card = NoticeCard(
                key: ValueKey(notice.id),
                notice: notice,
                now: now,
                expanded: notice.id == openId,
                onTap: () => onTap(notice),
                onToggleRead: () => onToggleRead(notice),
              );
              if (i >= _staggeredItems) return card;
              // Same wrapper either way, so flipping [animateEntrance] off
              // never rebuilds a card mid-animation.
              return card.slideFadeIn(
                offset: 0.15,
                duration: animateEntrance ? AppDurations.slow : Duration.zero,
                delay: animateEntrance
                    ? staggerDelay(i, step: const Duration(milliseconds: 40))
                    : Duration.zero,
              );
            },
          ),
        ),
      ],
    );
  }
}
