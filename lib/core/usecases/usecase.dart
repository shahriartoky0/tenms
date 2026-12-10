import 'package:dartz/dartz.dart' show Either;

import '../error/failures.dart';

/// One business action. Presentation calls use cases; use cases call
/// repository interfaces (domain), never datasources or Dio.
abstract class UseCase<R, Params> {
  Future<Either<Failure, R>> call(Params params);
}

class NoParams {
  const NoParams();
}
