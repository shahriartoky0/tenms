import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../config/app_environment.dart';
import '../config/app_logger.dart';
import '../network/connectivity_service.dart';
import '../network/dio_client.dart';
import '../network/token_refresh_service.dart';
import '../network/token_store.dart';
import '../services/session_expiry_handler.dart';
import '../storage/app_local_cache.dart';
import '../storage/local_cache.dart';
import 'package:tenms/features/example/di/dependencies.dart';

// kit:feature-imports

/// The service locator. Data-layer objects (Dio, datasources, repositories,
/// use cases) are registered here; presentation controllers are created where
/// they are used (BlocProvider / provider / Riverpod provider) and pull their
/// use cases from [sl].
final sl = GetIt.instance;

/// Registers core first, then every feature. Order matters only in that
/// features may depend on core.
Future<void> configureDependencies(AppEnvironment env) async {
  // ── core ──────────────────────────────────────────────────────────────────
  sl
    ..registerSingleton<AppEnvironment>(env)
    ..registerSingleton<Logger>(createAppLogger(enabled: env.enableLogging))
    ..registerSingleton<ConnectivityService>(ConnectivityPlusService())
    ..registerLazySingleton<TokenStore>(SecureTokenStore.new)
    ..registerLazySingleton(() => SessionExpiryHandler(sl()))
    ..registerLazySingleton(
      () => TokenRefreshService(
        store: sl(),
        refreshCall: DioRefreshCall(DioClient.bare(env)).call,
      ),
    )
    ..registerLazySingleton<Dio>(
      () => DioClient.create(
        env: env,
        refreshService: sl(),
        sessionExpiry: sl(),
        connectivity: sl(),
        logger: sl(),
      ),
    );

  final cache = AppLocalCache();
  await cache.init();
  sl.registerSingleton<LocalCache>(cache);

  // ── features ──────────────────────────────────────────────────────────────
  setupExampleDependencies();
  // kit:feature-setup
}
