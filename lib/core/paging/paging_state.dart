import 'package:dartz/dartz.dart' show Either;

import '../error/failures.dart';

enum PagingStatus { initial, loading, success, empty, error }

/// Loads one page (1-based). Shared by every state-management flavour's
/// paging controller.
typedef PageFetcher<T> = Future<Either<Failure, List<T>>> Function(int page);

/// Immutable state of an infinite list. The same shape for bloc / riverpod /
/// provider, so `PagingListView` renders any of them.
class PagingState<T> {
  const PagingState({
    required this.items,
    required this.nextPage,
    required this.endOfList,
    required this.status,
    this.errorMessage,
  });

  factory PagingState.initial() => PagingState<T>(
    items: <T>[],
    nextPage: 1,
    endOfList: false,
    status: PagingStatus.initial,
  );

  final List<T> items;
  final int nextPage;
  final bool endOfList;
  final PagingStatus status;
  final String? errorMessage;

  bool get canLoadMore => status != PagingStatus.loading && !endOfList;
  bool get isFirstLoad =>
      items.isEmpty &&
      (status == PagingStatus.loading || status == PagingStatus.initial);

  PagingState<T> copyWith({
    List<T>? items,
    int? nextPage,
    bool? endOfList,
    PagingStatus? status,
    String? errorMessage,
  }) => PagingState<T>(
    items: items ?? this.items,
    nextPage: nextPage ?? this.nextPage,
    endOfList: endOfList ?? this.endOfList,
    status: status ?? this.status,
    errorMessage: errorMessage,
  );

  /// The state after a page load finished — shared by every controller so the
  /// paging rules live in one place.
  PagingState<T> afterLoad(
    Either<Failure, List<T>> result, {
    required int page,
    required int pageSize,
  }) => result.fold(
    (f) => copyWith(status: PagingStatus.error, errorMessage: f.message),
    (newItems) {
      final all = page == 1 ? newItems : [...items, ...newItems];
      return PagingState<T>(
        items: all,
        nextPage: page + 1,
        endOfList: newItems.length < pageSize,
        status: all.isEmpty ? PagingStatus.empty : PagingStatus.success,
      );
    },
  );
}
