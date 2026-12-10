import 'dart:async';

import '../network/token_store.dart';

/// Ends the session exactly once when the backend says it is over.
///
/// The network layer calls [expire]; the app root listens to [onExpired] and
/// shows the message + navigates to the start/login route. Neither side knows
/// about the other — core never imports a feature or a page.
class SessionExpiryHandler {
  SessionExpiryHandler(this._tokens);

  final TokenStore _tokens;
  final _expired = StreamController<void>.broadcast();
  bool _expiring = false;

  Stream<void> get onExpired => _expired.stream;

  /// Clears the tokens and notifies listeners. Concurrent calls (several
  /// requests failing at once) collapse into one notification.
  Future<void> expire() async {
    if (_expiring) return;
    _expiring = true;
    try {
      await _tokens.clear();
      _expired.add(null);
    } finally {
      // Allow a later session (after a new login) to expire again.
      Future<void>.delayed(const Duration(seconds: 2), () => _expiring = false);
    }
  }
}
