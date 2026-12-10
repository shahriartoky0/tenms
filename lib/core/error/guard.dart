import 'package:dartz/dartz.dart' show Either, Left, Right;

import 'failures.dart';

/// Runs [body] and wraps the outcome: a value becomes `Right`, anything thrown
/// becomes `Left(ServerFailure.from(error))`. Use it at the repository
/// boundary so exceptions never cross into domain/presentation:
///
/// ```dart
/// @override
/// Future<Either<Failure, List<Post>>> getPosts(int page) =>
///     guard(() async => (await _remote.fetchPosts(page)).map((m) => m.toEntity()).toList());
/// ```
Future<Either<Failure, T>> guard<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } on Failure catch (f) {
    return Left(f);
  } catch (e) {
    return Left(ServerFailure.from(e));
  }
}
