import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart' show Either, Left, Right, Unit, unit;
import 'package:tenms/core/error/failures.dart';
import 'package:tenms/core/network/connectivity_service.dart';
import 'package:tenms/core/storage/local_cache.dart';
import 'package:tenms/features/notices/data/models/notice_feed_model.dart';
import 'package:tenms/features/notices/domain/entities/notice_feed.dart';
import 'package:tenms/features/notices/domain/repositories/notices_repository.dart';

/// The bundled seed, as the app ships it.
Future<String> loadSeed() => File('assets/mock/notices.json').readAsString();

/// The seed parsed straight into the domain feed (times not rebased:
/// `serverTime` is the seed's 2026-12-10 12:00, so n_001 is "2 h ago").
Future<NoticeFeed> seedFeed() async => NoticeFeedModel.fromJson(
  jsonDecode(await loadSeed()) as Map<String, dynamic>,
).toEntity();

class InMemoryLocalCache implements LocalCache {
  final values = <String, String>{};

  @override
  Future<void> init() async {}
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
  @override
  Future<void> clear() async => values.clear();
}

class FakeConnectivity implements ConnectivityService {
  FakeConnectivity({this.online = true});
  bool online;

  @override
  bool get isOnline => online;
  @override
  Stream<bool> get onlineChanges => const Stream.empty();
  @override
  Future<bool> refresh() async => online;
  @override
  Future<void> dispose() async {}
}

/// In-memory [NoticesRepository] with switches for failures and gates to hold
/// a load or a save open (to see loading / in-flight states).
class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository(this.feed);

  NoticeFeed feed;
  bool failNextLoad = false;
  bool failNextSave = false;

  /// While set, loads / saves wait for it to complete.
  Completer<void>? loadGate;
  Completer<void>? saveGate;

  final calls = <String>[];

  Failure get _failure => ServerFailure('Mock failure');

  @override
  Future<Either<Failure, NoticeFeed>> getNotices({
    bool unreadOnly = false,
  }) async {
    calls.add('load');
    await loadGate?.future;
    if (failNextLoad) {
      failNextLoad = false;
      return Left(_failure);
    }
    return Right(feed);
  }

  @override
  Future<Either<Failure, Unit>> markRead(String id) =>
      _save('read:$id', {id}, read: true);

  @override
  Future<Either<Failure, Unit>> markUnread(String id) =>
      _save('unread:$id', {id}, read: false);

  @override
  Future<Either<Failure, int>> markAllRead() async {
    final ids = {
      for (final n in feed.notices)
        if (!n.isRead) n.id,
    };
    final result = await _save('readAll', ids, read: true);
    return result.map((_) => ids.length);
  }

  Future<Either<Failure, Unit>> _save(
    String call,
    Set<String> ids, {
    required bool read,
  }) async {
    calls.add(call);
    await saveGate?.future;
    if (failNextSave) {
      failNextSave = false;
      return Left(_failure);
    }
    feed = feed.copyWith(
      notices: [
        for (final n in feed.notices)
          ids.contains(n.id) ? n.copyWith(isRead: read) : n,
      ],
    );
    return const Right(unit);
  }
}
