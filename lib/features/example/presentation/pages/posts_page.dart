import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../app/router.dart';
import '../../../../core/paging/paging_list_view.dart';
import '../../domain/entities/post.dart';
import '../providers/posts_provider.dart';
import '../widgets/post_tile.dart';

/// Example list screen: [postsProvider] (a PagingNotifier fed by GetPosts).
class PostsPage extends ConsumerWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postsProvider);
    final notifier = ref.read(postsProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('10MS Notice'),
        actions: [
          IconButton(
            tooltip: 'Theme',
            icon: const Icon(Icons.brightness_6_outlined),
            onPressed: () => cycleThemeMode(ref),
          ),
        ],
      ),
      body: PagingListView<Post>(
        state: state,
        onLoadMore: notifier.loadNextPage,
        onRefresh: notifier.refresh,
        separator: const Divider(height: 1),
        itemBuilder: (context, post, _) => PostTile(
          post: post,
          onTap: () => AppNavigation.openPostDetail(context, post),
        ),
      ),
    );
  }
}
