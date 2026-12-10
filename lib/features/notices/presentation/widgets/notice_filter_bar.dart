import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_values.dart';
import '../../../../core/widgets/app_filter_chip.dart';
import '../models/notice_filter.dart';

/// All / Unread / category chips (Figma "Nav - Notice filters"). The Unread
/// chip carries the unread count badge.
class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
    super.key,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final digits = NumberFormat.decimalPattern(context.locale.toLanguageTag());
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final filter in NoticeFilter.values)
          AppFilterChip(
            label: 'notices.filter.${filter.name}'.tr(),
            selected: filter == selected,
            badge: filter == NoticeFilter.unread && unreadCount > 0
                ? digits.format(unreadCount)
                : null,
            onTap: () => onSelected(filter),
          ),
      ],
    );
  }
}
