import 'package:dartz/dartz.dart' show Either;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/notice.dart';
import '../../domain/usecases/get_notices.dart';
import '../../domain/usecases/mark_all_notices_read.dart';
import '../../domain/usecases/mark_notice_read.dart';
import '../../domain/usecases/mark_notice_unread.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

Duration? _noAutoRetry(int retryCount, Object error) => null;

/// The notices screen's state: load, refresh, and optimistic read changes
/// with rollback.
///
/// Saves are optimistic — the list changes at once, then the save runs; if it
/// fails, exactly the notices it changed go back and the [Failure] is
/// returned so the page can offer Retry. A repeated tap while a notice is
/// saving is ignored; an opposite change (e.g. Undo) waits for it first.
///
/// Riverpod's automatic retry is off: a failed load must stay on the error
/// view until the user taps Retry (brief → Error state).
@Riverpod(retry: _noAutoRetry)
class NoticesController extends _$NoticesController {
  /// Saves in flight, by notice id.
  final _inFlight = <String, Future<Failure?>>{};

  /// Ids "Mark all read" is saving; a refresh keeps them read meanwhile.
  Set<String> _markingAllIds = const {};

  @override
  Future<NoticesState> build() async {
    final result = await sl<GetNotices>()(false);
    return result.fold(
      (failure) => throw failure,
      (feed) =>
          NoticesState(serverTime: feed.serverTime, notices: feed.notices),
    );
  }

  /// Loads again from scratch (the error view's Retry).
  Future<void> retry() async {
    ref.invalidateSelf();
    await future.then((_) {}, onError: (Object _) {});
  }

  /// Pull to refresh: fetches again but keeps the list on screen. Returns the
  /// failure, if any — the current list stays.
  Future<Failure?> refresh() async {
    final result = await sl<GetNotices>()(false);
    if (!ref.mounted) return null;
    return result.fold((failure) => failure, (feed) {
      final current = state.value;
      // A save still in flight keeps its optimistic value.
      final shown = {
        for (final n in current?.notices ?? const <Notice>[]) n.id: n.isRead,
      };
      state = AsyncData(
        NoticesState(
          serverTime: feed.serverTime,
          notices: [
            for (final n in feed.notices)
              if (_markingAllIds.contains(n.id))
                n.copyWith(isRead: true)
              else if (_inFlight.containsKey(n.id) && shown.containsKey(n.id))
                n.copyWith(isRead: shown[n.id]!)
              else
                n,
          ],
          markingAll: current?.markingAll ?? false,
        ),
      );
      return null;
    });
  }

  Future<Failure?> markRead(String id) => _setRead(id, read: true);

  Future<Failure?> markUnread(String id) => _setRead(id, read: false);

  /// Marks every unread notice read at once; on failure they all go back.
  Future<Failure?> markAllRead() async {
    final current = state.value;
    if (current == null || current.markingAll) return null;
    final ids = {
      for (final n in current.notices)
        if (!n.isRead) n.id,
    };
    if (ids.isEmpty) return null;

    state = AsyncData(
      current.copyWith(
        markingAll: true,
        notices: _withRead(current.notices, ids, read: true),
      ),
    );
    _markingAllIds = ids;
    final Either<Failure, int> result;
    try {
      result = await sl<MarkAllNoticesRead>()(const NoParams());
    } finally {
      _markingAllIds = const {};
    }
    if (!ref.mounted) return null;

    final failure = result.fold((f) => f, (_) => null);
    final now = state.value;
    if (now != null) {
      state = AsyncData(
        now.copyWith(
          markingAll: false,
          notices: failure == null
              ? now.notices
              : _withRead(now.notices, ids, read: false),
        ),
      );
    }
    return failure;
  }

  Future<Failure?> _setRead(String id, {required bool read}) async {
    final pending = _inFlight[id];
    if (pending != null) {
      if (_find(id)?.isRead == read) return null; // double tap
      await pending; // opposite change: let the first one settle
      if (!ref.mounted) return null;
      return _setRead(id, read: read);
    }

    final current = state.value;
    final notice = _find(id);
    if (current == null || notice == null || notice.isRead == read) {
      return null;
    }

    state = AsyncData(
      current.copyWith(notices: _withRead(current.notices, {id}, read: read)),
    );
    final save = _save(id, read: read);
    _inFlight[id] = save;
    try {
      return await save;
    } finally {
      // (not `remove`, which hands back the future and trips the lint)
      _inFlight.removeWhere((key, _) => key == id);
    }
  }

  Future<Failure?> _save(String id, {required bool read}) async {
    final result = await (read
        ? sl<MarkNoticeRead>()(id)
        : sl<MarkNoticeUnread>()(id));
    if (!ref.mounted) return null;
    final failure = result.fold((f) => f, (_) => null);
    final now = state.value;
    if (failure != null && now != null) {
      // Roll back exactly this notice.
      state = AsyncData(
        now.copyWith(notices: _withRead(now.notices, {id}, read: !read)),
      );
    }
    return failure;
  }

  Notice? _find(String id) {
    for (final n in state.value?.notices ?? const <Notice>[]) {
      if (n.id == id) return n;
    }
    return null;
  }

  static List<Notice> _withRead(
    List<Notice> notices,
    Set<String> ids, {
    required bool read,
  }) => [
    for (final n in notices) ids.contains(n.id) ? n.copyWith(isRead: read) : n,
  ];
}
