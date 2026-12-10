import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/connectivity_service.dart';
import '../../../../../core/network/mock/mock_failure_switch.dart';

/// How long the mock API takes to answer — long enough to see the loading
/// skeleton (brief: 5 s; ADR 0003). The one latency constant.
const kMockLatency = Duration(seconds: 5);

/// The fake backend: a Dio [HttpClientAdapter] installed on the app's ONE
/// Dio, so the real datasource → repository path runs unchanged (ADR 0006).
///
/// Serves the brief's contract from the bundled seed JSON:
/// - `GET /notices[?filter=unread]` → `{server_time, notices: [...]}`
/// - `POST /notices/{id}/read` → `{id, is_read: true}`
/// - `POST /notices/{id}/unread` → `{id, is_read: false}` (swipe-to-unread)
/// - `POST /notices/read-all` → `{updated: <count>}`
///
/// Read flags live in memory here, so the next `GET` reflects a save. No
/// random errors: [MockFailureSwitch] fails the next load or save once.
/// Offline (no network interface) fails at once like a real request would.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required Future<String> Function() loadSeed,
    required MockFailureSwitch failures,
    required ConnectivityService connectivity,
    this.latency = kMockLatency,
    DateTime Function()? clock,
  }) : _loadSeed = loadSeed,
       _failures = failures,
       _connectivity = connectivity,
       _clock = clock ?? DateTime.now;

  final Future<String> Function() _loadSeed;
  final MockFailureSwitch _failures;
  final ConnectivityService _connectivity;
  final DateTime Function() _clock;
  final Duration latency;

  /// Seed notices with `published_at` rebased to the first load, in order.
  List<Map<String, dynamic>>? _notices;

  /// The server's in-memory read flags, by id.
  final Map<String, bool> _readFlags = {};

  static final _readPath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!await _connectivity.refresh()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No network (mock API)',
      );
    }
    final isGet = options.method.toUpperCase() == 'GET';

    await Future<void>.delayed(latency);
    await _ensureSeeded();

    // Used up when the answer is sent, not when the request starts: the debug
    // button stays armed for the whole loading time and clears as the error
    // or rollback appears. Disarming it during the wait cancels the failure.
    final fail = isGet ? _failures.consumeLoad() : _failures.consumeSave();

    if (fail) {
      return _json(503, {
        'message': 'Mock API: failure armed by the debug switch.',
      });
    }

    final path = options.uri.path;
    if (isGet && path == ApiEndpoints.notices) {
      final unreadOnly =
          options.uri.queryParameters[ApiEndpoints.filterQuery] ==
          ApiEndpoints.filterUnread;
      return _json(200, _feed(unreadOnly: unreadOnly));
    }
    if (!isGet && path == ApiEndpoints.noticesReadAll) {
      var updated = 0;
      for (final id in _readFlags.keys) {
        if (_readFlags[id] == false) updated++;
        _readFlags[id] = true;
      }
      return _json(200, {'updated': updated});
    }
    final match = _readPath.firstMatch(path);
    if (!isGet && match != null) {
      final id = match.group(1)!;
      if (!_readFlags.containsKey(id)) {
        return _json(404, {'message': 'Notice $id not found.'});
      }
      final read = match.group(2) == 'read';
      _readFlags[id] = read;
      return _json(200, {'id': id, 'is_read': read});
    }
    return _json(404, {
      'message': 'No mock route for ${options.method} $path.',
    });
  }

  Map<String, dynamic> _feed({required bool unreadOnly}) => {
    'server_time': _clock().toUtc().toIso8601String(),
    'notices': [
      for (final n in _notices!)
        if (!unreadOnly || _readFlags[n['id']] == false)
          {...n, 'is_read': _readFlags[n['id']]},
    ],
  };

  /// Loads the seed once and shifts every `published_at` by (now − seed
  /// `server_time`), so "2 h ago" / "Yesterday" stay true on any day.
  Future<void> _ensureSeeded() async {
    if (_notices != null) return;
    final seed = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    final shift = _clock().difference(
      DateTime.parse(seed['server_time'] as String),
    );
    _notices = [
      for (final raw in seed['notices'] as List<dynamic>)
        {
          ...raw as Map<String, dynamic>,
          'published_at': DateTime.parse(
            raw['published_at'] as String,
          ).add(shift).toUtc().toIso8601String(),
        },
    ];
    for (final n in _notices!) {
      _readFlags[n['id'] as String] = n['is_read'] as bool;
    }
  }

  ResponseBody _json(int status, Map<String, dynamic> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
