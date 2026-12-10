import '../../../core/di/injection.dart';
import '../data/datasources/post_remote_data_source.dart';
import '../data/repositories/post_repository_impl.dart';
import '../domain/repositories/post_repository.dart';
import '../domain/usecases/get_posts.dart';

/// Data + domain registrations for the example feature. Called from
/// `configureDependencies()` in core/di/injection.dart.
void setupExampleDependencies() {
  sl
    ..registerLazySingleton(() => PostRemoteDataSource(sl()))
    ..registerLazySingleton<PostRepository>(
      () => PostRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => GetPosts(sl()));
}
