import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the device has a network interface up, as a value and a stream.
///
/// The one injected source of "are we online?". Inject this rather than
/// touching `connectivity_plus` directly, so work is testable with a fake and
/// there is one place to change the rule.
///
/// **An interface being up is not the same as the backend being reachable**
/// (captive portal, dead DNS, server down). A request that still fails comes
/// back as a connectivity `ServerFailure` and is retried like any other.
abstract class ConnectivityService {
  /// Last known state. `true` until the first check completes, so nothing
  /// holds back work on a guess of "offline".
  bool get isOnline;

  /// Emits only on a change of [isOnline], never a repeat.
  Stream<bool> get onlineChanges;

  /// Re-reads the platform state now.
  Future<bool> refresh();

  Future<void> dispose();
}

class ConnectivityPlusService implements ConnectivityService {
  ConnectivityPlusService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity() {
    _subscription = _connectivity.onConnectivityChanged.listen(_update);
    unawaited(refresh());
  }

  final Connectivity _connectivity;
  final _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOnline = true;

  @override
  bool get isOnline => _isOnline;

  @override
  Stream<bool> get onlineChanges => _controller.stream;

  @override
  Future<bool> refresh() async {
    try {
      _update(await _connectivity.checkConnectivity());
    } catch (_) {
      // A platform channel failure tells us nothing about the network; keep
      // the last known value rather than inventing an outage.
    }
    return _isOnline;
  }

  void _update(List<ConnectivityResult> results) {
    final online = isOnlineFor(results);
    if (online == _isOnline) return;
    _isOnline = online;
    if (!_controller.isClosed) _controller.add(online);
  }

  /// Any interface other than `none` counts. Exposed for tests.
  static bool isOnlineFor(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }
}
