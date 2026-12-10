import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../../../app/router.dart';
import '../../../../core/error/failures.dart';
import '../providers/posts_provider.dart';
import '../widgets/post_tile.dart';

/// Example list screen: [postsProvider] (a FutureProvider fed by GetPosts).
class PostsPage extends ConsumerWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postsProvider);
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
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(postsProvider.future),
        child: posts.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  error is Failure ? error.message : 'Something went wrong.',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          data: (items) => ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => PostTile(
              post: items[i],
              onTap: () => AppNavigation.openPostDetail(context, items[i]),
            ),
          ),
        ),
      ),
    );
  }
}
