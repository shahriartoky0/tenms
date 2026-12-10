import 'package:dartz/dartz.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/notices_repository.dart';

/// Saves one notice as unread again (swipe / undo). Takes the notice id.
class MarkNoticeUnread implements UseCase<Unit, String> {
  const MarkNoticeUnread(this._repository);
  final NoticesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) => _repository.markUnread(id);
}
