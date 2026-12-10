import 'package:clock/clock.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_values.dart';
import '../../../../core/theme/theme_mode_notifier.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/entities/notice.dart';
import '../models/notice_filter.dart';
import '../providers/mock_failure_switch_provider.dart';
import '../providers/notices_controller.dart';
import '../providers/notices_state.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notices_debug_footer.dart';
import '../widgets/notices_empty_view.dart';
import '../widgets/notices_error_view.dart';
import '../widgets/notices_header.dart';
import '../widgets/notices_list.dart';
import '../widgets/notices_loading_view.dart';

/// The one screen: notices with filters, open-in-place, mark read.
///
/// Data and saves come from [noticesControllerProvider]; this widget keeps
/// only view state (selected filter, open card) and turns a failed save into
/// the "Couldn't mark as read · RETRY" toast.
class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  NoticeFilter _filter = NoticeFilter.all;
  String? _openId;
  bool _entrancePlayed = false;

  /// The last card tap, to ignore the second half of a double tap (it would
  /// close the card the first half just opened).
  ({String id, DateTime at})? _lastTap;

  NoticesController get _controller =>
      ref.read(noticesControllerProvider.notifier);

  void _onTap(Notice notice) {
    final now = clock.now();
    final last = _lastTap;
    _lastTap = (id: notice.id, at: now);
    if (last != null &&
        last.id == notice.id &&
        now.difference(last.at) < kDoubleTapTimeout) {
      return;
    }
    if (_openId == notice.id) {
      setState(() => _openId = null);
      return;
    }
    setState(() => _openId = notice.id);
    if (!notice.isRead) _setRead(notice.id, read: true);
  }

  Future<void> _setRead(String id, {required bool read}) async {
    final failure = await (read
        ? _controller.markRead(id)
        : _controller.markUnread(id));
    if (failure == null || !mounted) return;
    // Rolled back: close it so it reads as unread again (brief wireframe 3).
    if (read && _openId == id) setState(() => _openId = null);
    _showRetry(
      (read ? 'notices.saveFailed' : 'notices.saveUnreadFailed').tr(),
      () => _setRead(id, read: read),
    );
  }

  /// Swipe: toggle with an Undo toast right away (the change is optimistic).
  void _onToggleRead(Notice notice) {
    final read = !notice.isRead;
    AppSnackbar.info(
      (read ? 'notices.markedRead' : 'notices.markedUnread').tr(),
      context: context,
      actionLabel: 'common.undo'.tr(),
      onAction: () => _setRead(notice.id, read: !read),
    );
    _setRead(notice.id, read: read);
  }

  Future<void> _onMarkAllRead() async {
    final failure = await _controller.markAllRead();
    if (failure == null || !mounted) return;
    _showRetry('notices.markAllFailed'.tr(), _onMarkAllRead);
  }

  Future<void> _onRefresh() async {
    // A failure armed with the debug switch shows the full error state; a
    // real one keeps the list and offers Retry in a toast.
    final debugFailure =
        ref.read(mockFailureSwitchProvider)?.failNextLoad ?? false;
    final failure = await _controller.refresh(showErrorScreen: debugFailure);
    if (!mounted) return;
    if (failure != null && !debugFailure) {
      _showRetry('notices.refreshFailed'.tr(), _onRefresh);
    } else {
      setState(() => _openId = null);
    }
  }

  void _showRetry(String message, VoidCallback retry) => AppSnackbar.error(
    message,
    context: context,
    actionLabel: 'common.retryCaps'.tr(),
    onAction: retry,
  );

  void _onToggleLanguage() => context.setLocale(
    Locale(context.locale.languageCode == 'bn' ? 'en' : 'bn'),
  );

  /// The list to show, or null for the loading / error views. An error hides
  /// the list even when Riverpod still carries the previous data (a refresh
  /// failed by the debug switch, see `NoticesController.refresh`).
  static NoticesState? _shown(AsyncValue<NoticesState> notices) =>
      notices.hasError ? null : notices.value;

  /// The content under the filters. Keys change only when the kind of content
  /// (or the filter) changes, so the switcher cross-fades just those moments.
  Widget _body(AsyncValue<NoticesState> notices, List<Notice> visible) {
    final data = _shown(notices);
    if (data == null) {
      if (notices.isLoading) {
        return const NoticesLoadingView(key: ValueKey('loading'));
      }
      return NoticesErrorView(
        key: const ValueKey('error'),
        onRetry: _controller.retry,
      );
    }
    if (data.notices.isEmpty) {
      return NoticesEmptyView(
        key: const ValueKey('empty'),
        onRefresh: _onRefresh,
      );
    }
    if (visible.isEmpty) {
      return NoticesEmptyView(
        key: ValueKey('caughtUp-${_filter.name}'),
        caughtUp: _filter == NoticeFilter.unread,
        onRefresh: _onRefresh,
      );
    }
    final animateEntrance = !_entrancePlayed;
    // Marked after the frame, not here: build must stay free of side effects.
    // No setState needed — the next build just reads it.
    if (animateEntrance) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _entrancePlayed = true,
      );
    }
    return NoticesList(
      key: ValueKey('list-${_filter.name}'),
      notices: visible,
      now: data.serverTime,
      openId: _openId,
      animateEntrance: animateEntrance,
      onRefresh: _onRefresh,
      onTap: _onTap,
      onToggleRead: _onToggleRead,
    );
  }

  @override
  Widget build(BuildContext context) {
    final notices = ref.watch(noticesControllerProvider);
    final failures = ref.watch(mockFailureSwitchProvider);
    final data = _shown(notices);
    final hasNotices = data != null && data.notices.isNotEmpty;
    final visible = data == null
        ? const <Notice>[]
        : applyFilter(data.notices, _filter, openId: _openId);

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
                canMarkAllRead:
                    hasNotices && data.unreadCount > 0 && !data.markingAll,
                onMarkAllRead: _onMarkAllRead,
                onToggleLanguage: _onToggleLanguage,
                themeMode: ref.watch(themeModeProvider),
                onToggleTheme: () =>
                    ref.read(themeModeProvider.notifier).cycle(),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (hasNotices) ...[
                NoticeFilterBar(
                  selected: _filter,
                  unreadCount: data.unreadCount,
                  onSelected: (f) => setState(() {
                    _filter = f;
                    _openId = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppDurations.normal,
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, ?current],
                  ),
                  child: _body(notices, visible),
                ),
              ),
              if (failures != null) NoticesDebugFooter(failures: failures),
            ],
          ),
        ),
      ),
    );
  }
}
