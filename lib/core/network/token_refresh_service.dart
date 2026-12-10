import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import 'api_endpoints.dart';
import 'token_store.dart';

/// Tokens returned by the refresh endpoint.
class TokenPair {
  const TokenPair({required this.accessToken, this.refreshToken});
  final String accessToken;

  /// A rotated refresh token, or null when the server keeps the old one.
  final String? refreshToken;
}

/// Calls the backend's refresh endpoint. Must throw [SessionExpiredException]
/// when the server rejects the refresh token, [RefreshUnavailableException]
/// for any other non-2xx, and let network errors propagate.
typedef RefreshCall = Future<TokenPair> Function(String refreshToken);

/// The session is over: the refresh endpoint rejected the token, or there is
/// nothing to refresh with. The ONLY refresh failure that logs the user out.
class SessionExpiredException implements Exception {
  const SessionExpiredException();
  @override
  String toString() => 'Session expired. Please log in again.';
}

/// The refresh endpoint kept failing (429, 5xx, odd body) for the whole retry
/// window. The session is still valid — never log out for this.
class RefreshUnavailableException implements Exception {
  const RefreshUnavailableException(this.statusCode, {this.retryAfter});
  final int statusCode;
  final Duration? retryAfter;
  @override
  String toString() =>
      'Could not refresh the session (HTTP $statusCode). Please try again.';
}

/// The single, app-wide owner of "refresh the access token".
///
/// * **Single-flight.** Only one refresh is ever in flight. Concurrent callers
///   await the same future. Refresh tokens usually rotate on every refresh, and
///   presenting a spent one can make the backend revoke the whole session —
///   two parallel refreshes would do exactly that.
/// * **Proactive.** [validAccessToken] refreshes [refreshBuffer] before expiry
///   (read from the JWT `exp` claim) so most requests never see a 401.
/// * **Retries the same refresh token** on network errors / 429 / 5xx within
///   [retryWindow], with backoff or the server's `Retry-After`.
/// * **A late answer never clobbers a newer session.** If the stored refresh
///   token changed while we were refreshing (logout, or a new login), the
///   result is discarded.
///
/// Extracted from OneChat's TokenRefreshService with the app-specific bits
/// (user cache, client secret, URL) replaced by [TokenStore] and [RefreshCall].
class TokenRefreshService {
  TokenRefreshService({
    required TokenStore store,
    required RefreshCall refreshCall,
    this.refreshBuffer = const Duration(seconds: 30),
    this.retryWindow = const Duration(seconds: 30),
  }) : _store = store,
       _refreshCall = refreshCall;

  final TokenStore _store;
  final RefreshCall _refreshCall;
  final Duration refreshBuffer;
  final Duration retryWindow;

  Completer<String>? _inFlight;

  /// The access token to send now: the stored one, refreshed first if it is
  /// about to expire. Null when there is no session.
  Future<String?> validAccessToken() async {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight.future;

    final token = await _store.readAccessToken();
    if (token == null || token.isEmpty) return null;

    final expiry = jwtExpiry(token);
    if (expiry == null || expiry.difference(DateTime.now()) > refreshBuffer) {
      return token;
    }
    return refresh();
  }

  /// Refreshes now (deduped). Throws [SessionExpiredException],
  /// [RefreshUnavailableException] or the last network error.
  Future<String> refresh() {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight.future;

    final completer = Completer<String>();
    // The first caller gets the error from the returned future; without this a
    // failure with no other waiter is also reported as unhandled.
    completer.future.ignore();
    _inFlight = completer;

    () async {
      try {
        completer.complete(await _performRefresh());
      } catch (e, s) {
        completer.completeError(e, s);
      } finally {
        _inFlight = null;
      }
    }();
    return completer.future;
  }

  Future<String> _performRefresh() async {
    final used = await _store.readRefreshToken();
    if (used == null || used.isEmpty) throw const SessionExpiredException();

    final deadline = DateTime.now().add(retryWindow);
    var backoff = const Duration(seconds: 1);

    while (true) {
      Object failure;
      Duration? wait;
      try {
        final pair = await _refreshCall(used);
        if (await _store.readRefreshToken() != used) {
          return await _currentSessionToken();
        }
        await _store.save(
          accessToken: pair.accessToken,
          refreshToken: pair.refreshToken,
        );
        return pair.accessToken;
      } on SessionExpiredException {
        // A rejection for a session a new login already replaced must not
        // sign the new session out.
        if (await _store.readRefreshToken() != used) {
          return await _currentSessionToken();
        }
        rethrow;
      } on RefreshUnavailableException catch (e) {
        failure = e;
        wait = e.retryAfter;
      } on DioException catch (e) {
        if (!_isConnectivity(e)) rethrow;
        failure = e;
      } on SocketException catch (e) {
        failure = e;
      } on TimeoutException catch (e) {
        failure = e;
      }

      if (await _store.readRefreshToken() != used) {
        return _currentSessionToken();
      }
      final delay = wait ?? backoff;
      if (DateTime.now().add(delay).isAfter(deadline)) throw failure;
      await Future<void>.delayed(delay);
      backoff *= 2;
    }
  }

  Future<String> _currentSessionToken() async {
    final token = await _store.readAccessToken();
    if (token == null || token.isEmpty) throw const SessionExpiredException();
    return token;
  }

  static bool _isConnectivity(DioException e) =>
      e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.receiveTimeout;

  /// The `exp` claim of a JWT, or null when it can't be read.
  static DateTime? jwtExpiry(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = utf8.decode(base64Url.decode(base64.normalize(parts[1])));
      final exp = (jsonDecode(payload) as Map<String, dynamic>)['exp'];
      return exp is int
          ? DateTime.fromMillisecondsSinceEpoch(exp * 1000)
          : null;
    } catch (_) {
      return null;
    }
  }
}

/// Default [RefreshCall]: `POST ApiEndpoints.refreshToken {refresh_token}` on a
/// bare Dio (no auth interceptor, so it can't recurse). Accepts the tokens at
/// the top level or under `data`. Adjust the body/parsing to your backend.
class DioRefreshCall {
  DioRefreshCall(this._dio);
  final Dio _dio;

  Future<TokenPair> call(String refreshToken) async {
    final Response<dynamic> res;
    try {
      res = await _dio.post<dynamic>(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
        options: Options(validateStatus: (_) => true),
      );
    } on DioException {
      rethrow;
    }

    final code = res.statusCode ?? -1;
    if (code == 401 || code == 403) throw const SessionExpiredException();
    if (code < 200 || code >= 300) {
      final ra = int.tryParse(res.headers.value('retry-after') ?? '');
      throw RefreshUnavailableException(
        code,
        retryAfter: ra == null ? null : Duration(seconds: ra),
      );
    }

    final body = res.data;
    final map = body is Map && body['data'] is Map ? body['data'] as Map : body;
    final access = map is Map ? map['access_token'] : null;
    if (access is! String || access.isEmpty) {
      throw RefreshUnavailableException(code);
    }
    final rotated = map['refresh_token'];
    return TokenPair(
      accessToken: access,
      refreshToken: rotated is String && rotated.isNotEmpty ? rotated : null,
    );
  }
}
