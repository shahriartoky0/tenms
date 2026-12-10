import 'package:dartz/dartz.dart' show Either, Unit, unit;
import 'package:logger/logger.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/notice_feed.dart';
import '../../domain/repositories/notices_repository.dart';
import '../datasources/notices_local_data_source.dart';
import '../datasources/notices_remote_data_source.dart';

/// Remote notices with the locally saved read state merged over them.
///
/// The read state stored on the device is what the user last saved
/// successfully, so it wins over the server's answer per notice: it is what
/// survives an app restart while the mock API starts again from its seed.
/// A save is stored only after the server confirms it.
///
/// Once the server has confirmed, the save has happened: a failed local write
/// is logged, never reported as a failed save (that would roll back a change
/// the server kept).
class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl({
    required NoticesRemoteDataSource remote,
    required NoticesLocalDataSource local,
    Logger? logger,
  }) : _remote = remote,
       _local = local,
       _logger = logger;

  final NoticesRemoteDataSource _remote;
  final NoticesLocalDataSource _local;
  final Logger? _logger;

  /// Ids from the last load — what "mark all read" stores locally.
  Set<String> _knownIds = {};

  @override
  Future<Either<Failure, NoticeFeed>> getNotices({bool unreadOnly = false}) =>
      guard(() async {
        // Always fetch everything: a notice the server thinks is read may be
        // unread on this device, so filtering happens after the merge.
        final feed = (await _remote.fetchNotices()).toEntity();
        final saved = await _local.readStates();
        final notices = [
          for (final n in feed.notices)
            saved.containsKey(n.id) ? n.copyWith(isRead: saved[n.id]!) : n,
        ];
        _knownIds = {for (final n in notices) n.id};
        return feed.copyWith(
          notices: unreadOnly
              ? notices.where((n) => !n.isRead).toList()
              : notices,
        );
      });

  @override
  Future<Either<Failure, Unit>> markRead(String id) => guard(() async {
    await _remote.markRead(id);
    await _persist({id: true});
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> markUnread(String id) => guard(() async {
    await _remote.markUnread(id);
    await _persist({id: false});
    return unit;
  });

  @override
  Future<Either<Failure, int>> markAllRead() => guard(() async {
    final updated = await _remote.markAllRead();
    await _persist({for (final id in _knownIds) id: true});
    return updated;
  });

  Future<void> _persist(Map<String, bool> states) async {
    try {
      await _local.saveStates(states);
    } on Object catch (error, stackTrace) {
      _logger?.w(
        'Saving read state on the device failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
