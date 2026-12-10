import 'package:dartz/dartz.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

class GetPostsParams {
  const GetPostsParams({required this.page, this.pageSize = 20});
  final int page;
  final int pageSize;
}

class GetPosts implements UseCase<List<Post>, GetPostsParams> {
  GetPosts(this._repository);
  final PostRepository _repository;

  @override
  Future<Either<Failure, List<Post>>> call(GetPostsParams params) =>
      _repository.getPosts(page: params.page, pageSize: params.pageSize);
}
