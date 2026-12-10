import 'package:dartz/dartz.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/notices_repository.dart';

/// Saves one notice as read. Takes the notice id.
class MarkNoticeRead implements UseCase<Unit, String> {
  const MarkNoticeRead(this._repository);
  final NoticesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) => _repository.markRead(id);
}
