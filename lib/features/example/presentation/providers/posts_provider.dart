import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/paging/paging_notifier.dart';
import '../../../../core/paging/paging_state.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/get_posts.dart';

const _pageSize = 20;

/// Paged posts. autoDispose: the list is dropped when the screen closes.
/// Use cases still come from get_it (`sl`) so the data layer is identical
/// whichever state-management option the app uses.
final postsProvider =
    NotifierProvider.autoDispose<PagingNotifier<Post>, PagingState<Post>>(
      () => PagingNotifier<Post>(
        (page) =>
            sl<GetPosts>()(GetPostsParams(page: page, pageSize: _pageSize)),
        pageSize: _pageSize,
      ),
    );
