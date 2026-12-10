import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../config/app_environment.dart';
import '../config/app_logger.dart';
import '../network/connectivity_service.dart';
import '../network/dio_client.dart';
import '../network/mock/mock_failure_switch.dart';
import '../storage/app_local_cache.dart';
import '../storage/local_cache.dart';

import '../../features/notices/di/dependencies.dart';

// kit:feature-imports

/// The service locator. Data-layer objects (Dio, datasources, repositories,
/// use cases) are registered here; Riverpod providers pull their use cases
/// from [sl].
final sl = GetIt.instance;

/// Registers core first, then every feature. Order matters only in that
/// features may depend on core.
Future<void> configureDependencies(AppEnvironment env) async {
  // ── core ──────────────────────────────────────────────────────────────────
  sl
    ..registerSingleton<AppEnvironment>(env)
    ..registerSingleton<Logger>(createAppLogger(enabled: env.enableLogging))
    ..registerSingleton<ConnectivityService>(ConnectivityPlusService())
    ..registerLazySingleton<Dio>(
      () => DioClient.create(env: env, connectivity: sl()),
    );

  final cache = AppLocalCache();
  await cache.init();
  sl.registerSingleton<LocalCache>(cache);

  // Restored before any feature loads, so a "fail next load" armed before a
  // restart hits the first load.
  final failures = MockFailureSwitch(store: cache);
  await failures.restore();
  sl.registerSingleton<MockFailureSwitch>(failures);

  // ── features ──────────────────────────────────────────────────────────────
  setupNoticesDependencies(env);
  // kit:feature-setup
}
