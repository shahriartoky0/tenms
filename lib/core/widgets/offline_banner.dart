import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_text_styles.dart';
import '../network/connectivity_service.dart';

/// Slides a "No internet connection" strip over the top of the app while the
/// device is offline. Requests made meanwhile wait and replay automatically
/// (ConnectivityInterceptor), so the user never has to "try again".
///
/// Wrap it around the app in `MaterialApp.builder`.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({
    super.key,
    required this.connectivity,
    required this.message,
    required this.child,
  });

  final ConnectivityService connectivity;

  /// Translated "No internet connection" text.
  final String message;
  final Widget child;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  late bool _online = widget.connectivity.isOnline;
  StreamSubscription<bool>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.connectivity.onlineChanges.listen(
      (online) => setState(() => _online = online),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        widget.child,
        AnimatedPositioned(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          top: _online ? -(top + 48) : 0,
          left: 0,
          right: 0,
          child: Material(
            color: Theme.of(context).colorScheme.error,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, top + 8, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.wifi_off_rounded,
                    color: Theme.of(context).colorScheme.onError,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.message,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: Theme.of(context).colorScheme.onError,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
