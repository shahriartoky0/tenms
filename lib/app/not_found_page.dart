import 'package:flutter/material.dart';

import 'router.dart';

/// Shown for an unknown route or a deep link whose data can't be resolved.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Page not found'),
          TextButton(onPressed: AppNavigation.toRoot, child: Text('Go home')),
        ],
      ),
    ),
  );
}
