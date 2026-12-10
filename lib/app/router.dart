import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/notices/presentation/pages/notices_page.dart';
import 'not_found_page.dart';

/// The app's ONE router (go_router). Every route is declared here; screens
/// navigate through [AppNavigation] so they don't depend on the router type.
///
/// The product is one screen: notices expand in place, so there is no detail
/// route (brief).
final rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class AppRoutes {
  static const home = '/';
}

final appRouterConfig = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.home,
  errorBuilder: (_, _) => const NotFoundPage(),
  routes: [
    GoRoute(path: AppRoutes.home, builder: (_, _) => const NoticesPage()),
  ],
);

/// Navigation actions used by screens.
abstract final class AppNavigation {
  static void toRoot() => appRouterConfig.go(AppRoutes.home);
}
