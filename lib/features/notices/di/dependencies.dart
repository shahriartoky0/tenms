import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../../core/config/app_environment.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/di/injection.dart';
import '../data/datasources/mock/mock_notices_adapter.dart';
import '../data/datasources/notices_local_data_source.dart';
import '../data/datasources/notices_remote_data_source.dart';
import '../data/repositories/notices_repository_impl.dart';
import '../domain/repositories/notices_repository.dart';
import '../domain/usecases/get_notices.dart';
import '../domain/usecases/mark_all_notices_read.dart';
import '../domain/usecases/mark_notice_read.dart';
import '../domain/usecases/mark_notice_unread.dart';

/// Registers the notices feature. Called from `configureDependencies` after
/// core. When [env] uses the mock API, the mock adapter is installed on the
/// ONE Dio, so every notices request is answered locally (ADR 0006).
void setupNoticesDependencies(AppEnvironment env) {
  sl
    ..registerLazySingleton<NoticesRemoteDataSource>(
      () => NoticesRemoteDataSource(sl(), sl()),
    )
    ..registerLazySingleton<NoticesLocalDataSource>(
      () => NoticesLocalDataSource(sl()),
    )
    ..registerLazySingleton<NoticesRepository>(
      () => NoticesRepositoryImpl(remote: sl(), local: sl(), logger: sl()),
    )
    ..registerLazySingleton(() => GetNotices(sl()))
    ..registerLazySingleton(() => MarkNoticeRead(sl()))
    ..registerLazySingleton(() => MarkNoticeUnread(sl()))
    ..registerLazySingleton(() => MarkAllNoticesRead(sl()));

  if (env.useMockApi) {
    sl.registerLazySingleton(
      () => MockNoticesAdapter(
        loadSeed: () => rootBundle.loadString(AppAssets.mockNotices),
        failures: sl(),
        connectivity: sl(),
      ),
    );
    sl<Dio>().httpClientAdapter = sl<MockNoticesAdapter>();
  }
}
