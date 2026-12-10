import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/get_posts.dart';

/// First page of posts. autoDispose: the list is dropped when the screen
/// closes. Use cases still come from get_it (`sl`). A [Failure] is thrown so
/// the page renders it through `AsyncValue.error`.
final postsProvider = FutureProvider.autoDispose<List<Post>>((ref) async {
  final result = await sl<GetPosts>()(const GetPostsParams(page: 1));
  return result.fold((failure) => throw failure, (posts) => posts);
});
