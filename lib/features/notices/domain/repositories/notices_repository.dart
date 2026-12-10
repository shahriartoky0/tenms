import 'package:dartz/dartz.dart' show Either, Unit;

import '../../../../core/error/failures.dart';
import '../entities/notice_feed.dart';

/// Where notices come from and where read state is saved. Implemented in
/// `data/`; presentation only reaches it through the use cases.
abstract interface class NoticesRepository {
  /// Notices with the read state the user last saved (it survives a restart).
  Future<Either<Failure, NoticeFeed>> getNotices({bool unreadOnly = false});

  Future<Either<Failure, Unit>> markRead(String id);

  Future<Either<Failure, Unit>> markUnread(String id);

  /// Returns how many notices the server marked read.
  Future<Either<Failure, int>> markAllRead();
}
