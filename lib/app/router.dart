import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/example/domain/entities/post.dart';
import '../features/example/presentation/pages/post_detail_page.dart';
import '../features/example/presentation/pages/posts_page.dart';
import 'not_found_page.dart';

/// The app's ONE router (go_router). Every route is declared here; screens
/// navigate through [AppNavigation] so they don't depend on the router type.
final rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class AppRoutes {
  static const home = '/';
  static String postDetail(int id) => '/posts/$id';
}

final appRouterConfig = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.home,
  // Auth guard: when you add login, return '/login' here for signed-out users
  // and pass `refreshListenable:` a Listenable that fires on auth changes.
  // redirect: (context, state) => null,
  errorBuilder: (_, _) => const NotFoundPage(),
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (_, _) => const PostsPage(),
      routes: [
        GoRoute(
          path: 'posts/:id',
          // A cold deep link has no `extra`; load by id there if you need it.
          builder: (_, state) => state.extra is Post
              ? PostDetailPage(post: state.extra! as Post)
              : const NotFoundPage(),
        ),
      ],
    ),
  ],
);

/// Navigation actions used by screens and by core (session expiry).
abstract final class AppNavigation {
  static void toRoot() => appRouterConfig.go(AppRoutes.home);

  static void openPostDetail(BuildContext context, Post post) =>
      context.push(AppRoutes.postDetail(post.id), extra: post);
}
