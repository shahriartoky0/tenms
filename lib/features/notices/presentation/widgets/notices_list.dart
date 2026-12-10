import 'package:flutter/material.dart';

import '../../../../core/constants/app_values.dart';
import '../../domain/entities/notice.dart';
import 'notice_card.dart';

/// Scrolling notice list with pull to refresh.
class NoticesList extends StatelessWidget {
  const NoticesList({
    required this.notices,
    required this.now,
    required this.openId,
    required this.onRefresh,
    required this.onTap,
    required this.onToggleRead,
    super.key,
  });

  final List<Notice> notices;
  final DateTime now;
  final String? openId;
  final Future<void> Function() onRefresh;
  final ValueChanged<Notice> onTap;
  final ValueChanged<Notice> onToggleRead;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        itemCount: notices.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) {
          final notice = notices[i];
          return NoticeCard(
            notice: notice,
            now: now,
            expanded: notice.id == openId,
            onTap: () => onTap(notice),
            onToggleRead: () => onToggleRead(notice),
          );
        },
      ),
    );
  }
}
