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
/// Every change shows at once. Its save then runs in order behind any earlier
/// save of the same notice (an Undo never waits to show). Each change bumps
/// the notice's version, so a late answer knows whether it is still the
/// latest: a failure rolls back only if nothing newer replaced it, and it rolls
/// back to what the server last confirmed, not to a guess. A repeated tap
/// that asks for what is already shown does nothing.
///
/// Each load starts a new generation. Anything started under an older one —
/// or before the debug error screen took over — is dropped when it answers,
/// so a late save can't bring back a list the screen has moved on from. While
/// the error screen shows, no save starts. A failure is returned only when it
/// visibly rolled something back, so the page never offers Retry for nothing.
///
/// Riverpod's automatic retry is off: a failed load must stay on the error
/// view until the user taps Retry (brief → Error state).
@Riverpod(retry: _noAutoRetry)
class NoticesController extends _$NoticesController {
  /// Per notice: bumped by every change to it.
  final _version = <String, int>{};

  /// Per notice: the read state the server last confirmed.
  final _confirmed = <String, bool>{};

  /// Per notice: the end of its save queue.
  final _queue = <String, Future<void>>{};

  /// Per notice: changes not yet answered (queued or in flight).
  final _pending = <String, int>{};

  /// Bumped by every load and by the debug error screen. Riverpod keeps this
  /// notifier across rebuilds (Retry), so work from before must be told apart.
  int _generation = 0;

  @override
  Future<NoticesState> build() async {
    _startGeneration();
    final result = await sl<GetNotices>()(false);
    return result.fold((failure) => throw failure, (feed) {
      _confirmed
        ..clear()
        ..addAll({for (final n in feed.notices) n.id: n.isRead});
      return NoticesState(serverTime: feed.serverTime, notices: feed.notices);
    });
  }

  /// Loads again from scratch (the error view's Retry).
  Future<void> retry() async {
    ref.invalidateSelf();
    await future.then((_) {}, onError: (Object _) {});
  }

  /// Pull to refresh: fetches again but keeps the list on screen. Returns the
  /// failure, if any — the current list stays, unless [showErrorScreen] asks
  /// for the full error view instead (a failure armed with the debug switch).
  Future<Failure?> refresh({bool showErrorScreen = false}) async {
    final generation = _generation;
    final versionsBefore = Map.of(_version);
    final result = await sl<GetNotices>()(false);
    if (!_isCurrent(generation)) return null;
    return result.fold(
      (failure) {
        if (showErrorScreen) {
          // Saves still in flight belong to the list being replaced.
          _startGeneration();
          state = AsyncError(failure, StackTrace.current);
        }
        return failure;
      },
      (feed) {
        final current = _data;
        final shown = {
          for (final n in current?.notices ?? const <Notice>[]) n.id: n.isRead,
        };
        // A notice changed since the request went out, or still saving, keeps
        // what is shown: the answer may predate that change.
        bool touched(String id) =>
            (_pending[id] ?? 0) > 0 || _version[id] != versionsBefore[id];
        state = AsyncData(
          NoticesState(
            serverTime: feed.serverTime,
            notices: [
              for (final n in feed.notices)
                if (touched(n.id) && shown.containsKey(n.id))
                  n.copyWith(isRead: shown[n.id]!)
                else
                  n,
            ],
            markingAll: current?.markingAll ?? false,
          ),
        );
        for (final n in feed.notices) {
          if (!touched(n.id)) _confirmed[n.id] = n.isRead;
        }
        return null;
      },
    );
  }

  Future<Failure?> markRead(String id) => _setRead(id, read: true);

  Future<Failure?> markUnread(String id) => _setRead(id, read: false);

  /// Marks every unread notice read at once; on failure the ones nobody has
  /// touched since go back to what the server last confirmed.
  Future<Failure?> markAllRead() async {
    final current = _data;
    if (current == null || current.markingAll) return null;
    final generation = _generation;
    final ids = {
      for (final n in current.notices)
        if (!n.isRead) n.id,
    };
    if (ids.isEmpty) return null;

    for (final id in ids) {
      _bump(id);
    }
    // Every notice's version as this request leaves: after it, the ones still
    // at that version are the ones nobody has touched since.
    final versions = {
      for (final n in current.notices) n.id: _version[n.id] ?? 0,
    };
    bool untouched(String id) => (_version[id] ?? 0) == versions[id];
    for (final id in ids) {
      _pending.update(id, (c) => c + 1, ifAbsent: () => 1);
    }
    state = AsyncData(
      current.copyWith(
        markingAll: true,
        notices: _withRead(current.notices, {for (final id in ids) id: true}),
      ),
    );
    final Either<Failure, int> result;
    try {
      result = await sl<MarkAllNoticesRead>()(const NoParams());
    } finally {
      if (generation == _generation) ids.forEach(_settle);
    }
    if (!_isCurrent(generation)) return null;

    final failure = result.fold((f) => f, (_) => null);
    final now = _data;
    if (now == null) return null;
    final Map<String, bool> settled;
    if (failure == null) {
      // The server now has every notice read — including one whose own save
      // failed and rolled back meanwhile. Only later changes keep theirs.
      settled = {
        for (final n in now.notices)
          if (untouched(n.id)) n.id: true,
      };
      _confirmed.addAll(settled);
    } else {
      settled = {
        for (final id in ids)
          if (untouched(id)) id: _confirmed[id] ?? false,
      };
    }
    state = AsyncData(
      now.copyWith(markingAll: false, notices: _withRead(now.notices, settled)),
    );
    // Every one of them changed again meanwhile: nothing went back, so there
    // is nothing to report or retry.
    if (failure != null && !_changesAny(now.notices, settled)) return null;
    return failure;
  }

  Future<Failure?> _setRead(String id, {required bool read}) {
    final current = _data;
    final notice = _find(id);
    if (current == null || notice == null || notice.isRead == read) {
      return Future.value(); // nothing to change (e.g. a double tap)
    }

    final version = _bump(id);
    final generation = _generation;
    state = AsyncData(
      current.copyWith(notices: _withRead(current.notices, {id: read})),
    );

    _pending.update(id, (c) => c + 1, ifAbsent: () => 1);
    // Sent at once when nothing is queued; otherwise after the earlier one.
    final earlier = _queue[id];
    Future<Failure?> send() =>
        _save(id, read: read, version: version, generation: generation);
    final save = earlier == null ? send() : earlier.then((_) => send());
    _queue[id] = save;
    return save.whenComplete(() {
      if (generation != _generation) return; // a new load reset the books
      _settle(id);
      if (identical(_queue[id], save)) _queue.remove(id);
    });
  }

  Future<Failure?> _save(
    String id, {
    required bool read,
    required int version,
    required int generation,
  }) async {
    // Replaced before it was sent (by a newer change or a new load).
    if (!_isCurrent(generation) || _version[id] != version) return null;
    final result = await (read
        ? sl<MarkNoticeRead>()(id)
        : sl<MarkNoticeUnread>()(id));
    if (!_isCurrent(generation)) return null;
    return result.fold(
      (failure) {
        // Replaced while in flight: the newer change decides.
        if (_version[id] != version) return null;
        final back = _confirmed[id] ?? !read;
        final shown = _find(id);
        // Gone after a refresh, or already showing what the server has (e.g.
        // Mark all read landed meanwhile): nothing to roll back or retry.
        if (shown == null || shown.isRead == back) return null;
        final now = _data!;
        state = AsyncData(
          now.copyWith(notices: _withRead(now.notices, {id: back})),
        );
        return failure;
      },
      (_) {
        _confirmed[id] = read;
        return null;
      },
    );
  }

  /// The list on screen, or null while the error (or first load) shows.
  NoticesState? get _data => state.hasError ? null : state.value;

  bool _isCurrent(int generation) => ref.mounted && generation == _generation;

  void _startGeneration() {
    _generation++;
    _version.clear();
    _pending.clear();
    _queue.clear();
    _confirmed.clear();
  }

  static bool _changesAny(List<Notice> before, Map<String, bool> read) =>
      before.any((n) => read.containsKey(n.id) && read[n.id] != n.isRead);

  int _bump(String id) => _version[id] = (_version[id] ?? 0) + 1;

  void _settle(String id) {
    final left = (_pending[id] ?? 1) - 1;
    if (left <= 0) {
      _pending.remove(id);
    } else {
      _pending[id] = left;
    }
  }

  Notice? _find(String id) {
    for (final n in _data?.notices ?? const <Notice>[]) {
      if (n.id == id) return n;
    }
    return null;
  }

  static List<Notice> _withRead(List<Notice> notices, Map<String, bool> read) =>
      [
        for (final n in notices)
          read.containsKey(n.id) ? n.copyWith(isRead: read[n.id]!) : n,
      ];
}
