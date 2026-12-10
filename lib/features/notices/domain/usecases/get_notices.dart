import 'package:dartz/dartz.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/notice_feed.dart';
import '../repositories/notices_repository.dart';

/// Loads the notice feed. Pass `true` for unread only.
class GetNotices implements UseCase<NoticeFeed, bool> {
  const GetNotices(this._repository);
  final NoticesRepository _repository;

  @override
  Future<Either<Failure, NoticeFeed>> call(bool unreadOnly) =>
      _repository.getNotices(unreadOnly: unreadOnly);
}
