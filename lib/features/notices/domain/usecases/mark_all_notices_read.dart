import 'package:dartz/dartz.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/notices_repository.dart';

/// Saves every notice as read; returns how many the server updated.
class MarkAllNoticesRead implements UseCase<int, NoParams> {
  const MarkAllNoticesRead(this._repository);
  final NoticesRepository _repository;

  @override
  Future<Either<Failure, int>> call(NoParams params) =>
      _repository.markAllRead();
}
