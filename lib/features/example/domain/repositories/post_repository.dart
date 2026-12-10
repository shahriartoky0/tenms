import 'package:dartz/dartz.dart' show Either;

import '../../../../core/error/failures.dart';
import '../entities/post.dart';

/// Domain contract. The data layer implements it; nothing above the data
/// layer knows where posts come from.
abstract class PostRepository {
  /// One page (1-based) of posts. Falls back to the cached first page offline.
  Future<Either<Failure, List<Post>>> getPosts({
    required int page,
    required int pageSize,
  });
}
