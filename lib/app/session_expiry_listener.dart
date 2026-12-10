import 'dart:async';

import 'package:flutter/material.dart';

import '../core/di/injection.dart';
import '../core/services/session_expiry_handler.dart';
import '../core/widgets/app_snackbar.dart';
import 'router.dart';

/// Reacts to [SessionExpiryHandler.onExpired]: tells the user and sends them
/// back to the start of the app. When you add a login flow, point
/// `AppNavigation.toRoot()` (app/router.dart) at the login route.
class SessionExpiryListener extends StatefulWidget {
  const SessionExpiryListener({super.key, required this.child});
  final Widget child;

  @override
  State<SessionExpiryListener> createState() => _SessionExpiryListenerState();
}

class _SessionExpiryListenerState extends State<SessionExpiryListener> {
  StreamSubscription<void>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = sl<SessionExpiryHandler>().onExpired.listen((_) {
      AppSnackbar.info('Your session has expired. Please sign in again.');
      AppNavigation.toRoot();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
