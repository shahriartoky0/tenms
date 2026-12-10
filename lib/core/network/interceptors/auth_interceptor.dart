import 'package:dio/dio.dart';

import '../../services/session_expiry_handler.dart';
import '../token_refresh_service.dart';

/// Attaches `Authorization: Bearer <token>` (refreshing first if it is about
/// to expire) and recovers from a 401 by refreshing once and retrying.
///
/// This is the ONE place on the HTTP stack that can end the session, and only
/// after a refresh was actually attempted and the server rejected it
/// ([SessionExpiredException]). A refresh that fails on no internet, a 429 or
/// a 5xx keeps the session — the request just fails.
///
/// Pass `Options(extra: {AuthInterceptor.skipAuth: true})` for public calls.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenRefreshService refreshService,
    required SessionExpiryHandler sessionExpiry,
    required Dio retryClient,
  }) : _refresh = refreshService,
       _sessionExpiry = sessionExpiry,
       _retryClient = retryClient;

  static const skipAuth = 'skipAuth';
  static const _retried = 'authRetried';

  final TokenRefreshService _refresh;
  final SessionExpiryHandler _sessionExpiry;

  /// A Dio without this interceptor, used to replay a request after refresh so
  /// a second 401 can't loop back in here.
  final Dio _retryClient;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuth] == true) return handler.next(options);
    try {
      final token = await _refresh.validAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    } on SessionExpiredException {
      await _sessionExpiry.expire();
    } catch (_) {
      // Proactive refresh failed (offline, 5xx): send with the current token
      // and let onError deal with a 401.
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        options.extra[skipAuth] == true ||
        options.extra[_retried] == true) {
      return handler.next(err);
    }

    final String token;
    try {
      token = await _refresh.refresh();
    } on SessionExpiredException {
      await _sessionExpiry.expire();
      return handler.next(err);
    } catch (_) {
      return handler.next(err);
    }

    try {
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_retried] = true;
      return handler.resolve(await _retryClient.fetch<dynamic>(options));
    } on DioException catch (retryErr) {
      // A 401 straight after a successful refresh: the session is dead.
      if (retryErr.response?.statusCode == 401) await _sessionExpiry.expire();
      return handler.next(retryErr);
    }
  }
}
