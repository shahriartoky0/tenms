import 'package:flutter/material.dart';

import '../../../../core/constants/app_values.dart';
import '../models/notice_item.dart';
import 'notice_card.dart';

/// The scrolling notice list with pull to refresh (Figma "Main", gap 12).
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

  final List<NoticeItem> notices;
  final DateTime now;
  final String? openId;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onToggleRead;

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
            onTap: () => onTap(notice.id),
            onToggleRead: () => onToggleRead(notice.id),
          );
        },
      ),
    );
  }
}
