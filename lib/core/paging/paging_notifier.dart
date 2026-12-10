import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'paging_state.dart';

/// Generic infinite-list notifier — the Riverpod counterpart of the kit's
/// PagingBloc. Owns the page fetch so paging rules live in one place.
///
/// ```dart
/// final postsProvider = NotifierProvider.autoDispose<PagingNotifier<Post>, PagingState<Post>>(
///   () => PagingNotifier<Post>((page) => sl<GetPosts>()(GetPostsParams(page: page))),
/// );
/// ```
class PagingNotifier<T> extends Notifier<PagingState<T>> {
  PagingNotifier(this._fetch, {this.pageSize = 20});

  final PageFetcher<T> _fetch;
  final int pageSize;
  Future<void>? _inFlight;

  @override
  PagingState<T> build() {
    Future.microtask(refresh);
    return PagingState<T>.initial();
  }

  /// Reload from page 1. Waits for an in-flight page first (no races).
  Future<void> refresh() => _load(1);

  Future<void> loadNextPage() async {
    if (!state.canLoadMore || state.items.isEmpty) return;
    await _load(state.nextPage);
  }

  Future<void> _load(int page) async {
    final previous = _inFlight;
    if (previous != null) {
      if (page != 1) return; // a page is already loading
      await previous;
      if (!ref.mounted) return;
    }
    final completer = Completer<void>();
    _inFlight = completer.future;
    try {
      state = state.copyWith(
        status: PagingStatus.loading,
        endOfList: page == 1 ? false : null,
      );
      final result = await _fetch(page);
      if (!ref.mounted) return;
      state = state.afterLoad(result, page: page, pageSize: pageSize);
    } finally {
      _inFlight = null;
      completer.complete();
    }
  }
}
