import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_values.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../models/notice_filter.dart';
import '../models/notice_item.dart';
import '../sample/sample_notices.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notices_empty_view.dart';
import '../widgets/notices_error_view.dart';
import '../widgets/notices_header.dart';
import '../widgets/notices_list.dart';
import '../widgets/notices_loading_view.dart';

/// Which top-level state the screen is in.
enum NoticesStatus { loading, error, ready }

/// The one screen: notices with filters, open-in-place, mark read.
///
/// PRESENTATION ONLY for now: the screen runs on [sampleNotices] and keeps
/// its state locally. When the data/domain layers land, a Riverpod provider
/// replaces this State (load, optimistic save + rollback, persistence); the
/// widgets below already take plain data + callbacks so they don't change.
class NoticesPage extends StatefulWidget {
  const NoticesPage({
    super.key,
    this.status = NoticesStatus.ready,
    this.initialNotices,
    this.now,
  });

  /// Starting state — lets tests and screenshots show loading / error.
  final NoticesStatus status;

  /// Overrides the sample list (e.g. `[]` for the empty state).
  final List<NoticeItem>? initialNotices;

  /// Fixed clock for tests; defaults to `DateTime.now()`.
  final DateTime? now;

  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends State<NoticesPage> {
  late NoticesStatus _status = widget.status;
  late DateTime _now = widget.now ?? DateTime.now();
  late List<NoticeItem> _notices = widget.initialNotices ?? sampleNotices(_now);
  NoticeFilter _filter = NoticeFilter.all;
  String? _openId;

  int get _unreadCount => _notices.where((n) => !n.isRead).length;

  void _setRead(String id, {required bool read}) => _notices = [
    for (final n in _notices) n.id == id ? n.copyWith(isRead: read) : n,
  ];

  void _onTap(String id) {
    setState(() {
      if (_openId == id) {
        _openId = null;
        return;
      }
      _openId = id;
      _setRead(id, read: true); // opening marks it read straight away
    });
  }

  void _onToggleRead(String id) {
    final read = !_notices.firstWhere((n) => n.id == id).isRead;
    setState(() => _setRead(id, read: read));
    AppSnackbar.info(
      (read ? 'notices.markedRead' : 'notices.markedUnread').tr(),
      context: context,
      actionLabel: 'common.undo'.tr(),
      onAction: () {
        if (mounted) setState(() => _setRead(id, read: !read));
      },
    );
  }

  void _onMarkAllRead() => setState(
    () => _notices = [for (final n in _notices) n.copyWith(isRead: true)],
  );

  void _onToggleLanguage() => context.setLocale(
    Locale(context.locale.languageCode == 'bn' ? 'en' : 'bn'),
  );

  Future<void> _onRefresh() async => setState(() {
    _now = widget.now ?? DateTime.now();
    _notices = widget.initialNotices ?? sampleNotices(_now);
    _openId = null;
  });

  void _onRetry() => setState(() => _status = NoticesStatus.ready);

  @override
  Widget build(BuildContext context) {
    final hasNotices = _status == NoticesStatus.ready && _notices.isNotEmpty;
    final visible = applyFilter(_notices, _filter, openId: _openId);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NoticesHeader(
                showActions: hasNotices,
                canMarkAllRead: _unreadCount > 0,
                onMarkAllRead: _onMarkAllRead,
                onToggleLanguage: _onToggleLanguage,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (hasNotices) ...[
                NoticeFilterBar(
                  selected: _filter,
                  unreadCount: _unreadCount,
                  onSelected: (f) => setState(() {
                    _filter = f;
                    _openId = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Expanded(
                child: switch (_status) {
                  NoticesStatus.loading => const NoticesLoadingView(),
                  NoticesStatus.error => NoticesErrorView(onRetry: _onRetry),
                  NoticesStatus.ready when _notices.isEmpty => NoticesEmptyView(
                    onRefresh: _onRefresh,
                  ),
                  NoticesStatus.ready when visible.isEmpty => NoticesEmptyView(
                    caughtUp: _filter == NoticeFilter.unread,
                    onRefresh: _onRefresh,
                  ),
                  NoticesStatus.ready => NoticesList(
                    notices: visible,
                    now: _now,
                    openId: _openId,
                    onRefresh: _onRefresh,
                    onTap: _onTap,
                    onToggleRead: _onToggleRead,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
