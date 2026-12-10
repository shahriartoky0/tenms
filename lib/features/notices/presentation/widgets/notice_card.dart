import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_values.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_icon_chip.dart';
import '../../../../core/widgets/app_icon_tile.dart';
import '../../../../core/widgets/app_list_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_status_label.dart';
import '../../domain/entities/notice.dart';
import '../formatters/notice_time_label.dart';
import 'notice_category_icon.dart';

/// One notice. Tap toggles the full text in place; swiping either way
/// toggles read/unread.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.now,
    required this.expanded,
    required this.onTap,
    required this.onToggleRead,
    super.key,
  });

  final Notice notice;

  final DateTime now;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final unread = !notice.isRead;
    // An open notice keeps the full-strength look though opening marked it
    // read; only the "New" label goes.
    final emphasized = unread || expanded;
    final subtitle = [
      NoticeTimeLabel.of(notice.publishedAt, now).format(context),
      'notices.category.${notice.category.name}'.tr(),
    ].join(' · ');

    return Dismissible(
      key: ValueKey('notice-${notice.id}'),
      confirmDismiss: (_) async {
        onToggleRead();
        return false; // swipe toggles state; the card stays in the list
      },
      background: _SwipeBackground(
        markRead: unread,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: _SwipeBackground(
        markRead: unread,
        alignment: Alignment.centerRight,
      ),
      child: AppListCard(
        leading: AppIconTile(
          emphasized: emphasized,
          child: NoticeCategoryIcon(category: notice.category),
        ),
        title: notice.title(lang),
        subtitle: subtitle,
        trailing: unread ? AppStatusLabel(text: 'notices.new'.tr()) : null,
        emphasized: emphasized,
        prominent: unread,
        semanticValue: (unread ? 'notices.a11y.unread' : 'notices.a11y.read')
            .tr(),
        // The swipe, for screen-reader users who can't swipe a card.
        semanticActions: {
          CustomSemanticsAction(
            label: (unread ? 'notices.swipeRead' : 'notices.swipeUnread').tr(),
          ): onToggleRead,
        },
        expanded: expanded,
        onTap: onTap,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notice.body(lang)),
            if (notice.link != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppIconChip(
                icon: Icons.link_rounded,
                label: 'notices.viewAttachment'.tr(),
                onTap: () => _openLink(context, notice.link!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openLink(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    final opened =
        uri != null &&
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        ).catchError((Object _) => false);
    if (!opened && context.mounted) {
      AppSnackbar.error('notices.linkFailed'.tr(), context: context);
    }
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.markRead, required this.alignment});

  final bool markRead;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            markRead
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
            color: colors.onPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            markRead ? 'notices.swipeRead'.tr() : 'notices.swipeUnread'.tr(),
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
