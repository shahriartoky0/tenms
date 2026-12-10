import 'package:flutter/material.dart';

import '../widgets/app_button.dart';
import 'paging_state.dart';

/// Renders a [PagingState]: first-load spinner, empty and error states,
/// pull-to-refresh, and "load more" when the user nears the end.
/// State-management agnostic — the caller wires [onLoadMore]/[onRefresh] to
/// its controller (PagingBloc / PagingNotifier / PagingController).
class PagingListView<T> extends StatefulWidget {
  const PagingListView({
    super.key,
    required this.state,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.onRefresh,
    this.emptyMessage = 'Nothing here yet.',
    this.padding,
    this.separator,
  });

  final PagingState<T> state;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final String emptyMessage;
  final EdgeInsetsGeometry? padding;
  final Widget? separator;

  @override
  State<PagingListView<T>> createState() => _PagingListViewState<T>();
}

class _PagingListViewState<T> extends State<PagingListView<T>> {
  static const _loadMoreThreshold = 300.0;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < _loadMoreThreshold &&
        widget.state.canLoadMore) {
      widget.onLoadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    if (s.isFirstLoad) return const Center(child: CircularProgressIndicator());

    if (s.items.isEmpty) {
      final isError = s.status == PagingStatus.error;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isError
                    ? (s.errorMessage ?? 'Something went wrong.')
                    : widget.emptyMessage,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Try again',
                shrinkWrap: true,
                onPressed: widget.onRefresh,
              ),
            ],
          ),
        ),
      );
    }

    final showFooter = !s.endOfList || s.status == PagingStatus.error;
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ListView.separated(
          padding: widget.padding,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: s.items.length + (showFooter ? 1 : 0),
          separatorBuilder: (_, _) =>
              widget.separator ?? const SizedBox.shrink(),
          itemBuilder: (context, i) {
            if (i < s.items.length) {
              return widget.itemBuilder(context, s.items[i], i);
            }
            if (s.status == PagingStatus.error) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: widget.onLoadMore,
                  child: const Text('Couldn’t load more — retry'),
                ),
              );
            }
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
