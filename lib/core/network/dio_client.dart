import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:logger/logger.dart';

import '../config/app_environment.dart';
import '../services/session_expiry_handler.dart';
import 'connectivity_service.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/connectivity_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/platform_header_interceptor.dart';
import 'token_refresh_service.dart';

/// Builds the app's ONE configured [Dio]. Registered once in DI; every remote
/// datasource gets it injected. Interceptors are added here, once — never
/// cleared/re-added per call.
///
/// Order: platform header → auth (token + 401 refresh/retry) → offline
/// wait/retry → logging (debug only, last so it sees the final headers).
abstract final class DioClient {
  static BaseOptions _options(AppEnvironment env) => BaseOptions(
    baseUrl: env.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: {'Accept': 'application/json'},
    contentType: Headers.jsonContentType,
  );

  /// A Dio with only the platform header — for the token refresh call and for
  /// replaying requests from inside interceptors (no recursion).
  static Dio bare(AppEnvironment env) =>
      Dio(_options(env))..interceptors.add(PlatformHeaderInterceptor());

  static Dio create({
    required AppEnvironment env,
    required TokenRefreshService refreshService,
    required SessionExpiryHandler sessionExpiry,
    required ConnectivityService connectivity,
    required Logger logger,
  }) {
    final retryClient = bare(env);
    final dio = Dio(_options(env));
    dio.interceptors.addAll([
      PlatformHeaderInterceptor(),
      AuthInterceptor(
        refreshService: refreshService,
        sessionExpiry: sessionExpiry,
        retryClient: retryClient,
      ),
      ConnectivityInterceptor(
        connectivity: connectivity,
        retryClient: retryClient,
      ),
      if (!kReleaseMode && env.enableLogging) LoggingInterceptor(logger),
    ]);
    return dio;
  }
}
