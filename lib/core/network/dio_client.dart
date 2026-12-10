import 'package:dio/dio.dart';

import '../config/app_environment.dart';
import 'connectivity_service.dart';
import 'interceptors/connectivity_interceptor.dart';
import 'interceptors/platform_header_interceptor.dart';

/// Builds the app's ONE configured [Dio]. Registered once in DI; every remote
/// datasource gets it injected. Interceptors are added here, once — never
/// cleared/re-added per call.
///
/// Order: platform header → offline wait/retry. There is no auth interceptor
/// (the app has no login, ADR 0004) and no logging interceptor: API traffic is
/// logged in one place, `BaseRemoteDataSource.callApi` (ADR 0008).
abstract final class DioClient {
  static BaseOptions _options(AppEnvironment env) => BaseOptions(
    baseUrl: env.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: {'Accept': 'application/json'},
    contentType: Headers.jsonContentType,
  );

  /// A Dio with only the platform header — for replaying requests from inside
  /// interceptors (no recursion).
  static Dio bare(AppEnvironment env) =>
      Dio(_options(env))..interceptors.add(PlatformHeaderInterceptor());

  static Dio create({
    required AppEnvironment env,
    required ConnectivityService connectivity,
  }) {
    final dio = Dio(_options(env));
    dio.interceptors.addAll([
      PlatformHeaderInterceptor(),
      ConnectivityInterceptor(
        connectivity: connectivity,
        retryClient: bare(env),
      ),
    ]);
    return dio;
  }
}
