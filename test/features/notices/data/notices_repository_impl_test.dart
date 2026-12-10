import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tenms/core/error/failures.dart';
import 'package:tenms/core/network/exceptions/exceptions.dart';
import 'package:tenms/features/notices/data/datasources/notices_local_data_source.dart';
import 'package:tenms/features/notices/data/datasources/notices_remote_data_source.dart';
import 'package:tenms/features/notices/data/models/notice_feed_model.dart';
import 'package:tenms/features/notices/data/repositories/notices_repository_impl.dart';

import '../notices_fakes.dart';

class _MockRemote extends Mock implements NoticesRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late InMemoryLocalCache cache;
  late NoticesRepositoryImpl repository;
  late NoticeFeedModel seed;

  setUpAll(() async {
    seed = NoticeFeedModel.fromJson(
      jsonDecode(await loadSeed()) as Map<String, dynamic>,
    );
  });

  setUp(() {
    remote = _MockRemote();
    cache = InMemoryLocalCache();
    repository = NoticesRepositoryImpl(
      remote: remote,
      local: NoticesLocalDataSource(cache),
    );
    when(() => remote.fetchNotices()).thenAnswer((_) async => seed);
  });

  Map<String, dynamic> stored() =>
      jsonDecode(cache.values[NoticesLocalDataSource.key]!)
          as Map<String, dynamic>;

  Future<Map<String, bool>> loadedReadState({bool unreadOnly = false}) async {
    final result = await repository.getNotices(unreadOnly: unreadOnly);
    final feed = result.fold(
      (f) => fail('load failed: ${f.message}'),
      (f) => f,
    );
    return {for (final n in feed.notices) n.id: n.isRead};
  }

  test('saved read state wins over the server answer', () async {
    cache.values[NoticesLocalDataSource.key] = jsonEncode({
      'n_001': true, // server: unread
      'n_005': false, // server: read
    });
    final read = await loadedReadState();
    expect(read['n_001'], isTrue);
    expect(read['n_005'], isFalse);
  });

  test('unreadOnly filters after the merge', () async {
    cache.values[NoticesLocalDataSource.key] = jsonEncode({'n_005': false});
    final result = await repository.getNotices(unreadOnly: true);
    final ids = result.fold(
      (_) => <String>[],
      (f) => f.notices.map((n) => n.id),
    );
    expect(ids, containsAll(['n_001', 'n_005']));
    expect(ids, isNot(contains('n_006')));
  });

  test('a confirmed save is stored', () async {
    when(() => remote.markRead('n_001')).thenAnswer((_) async {});
    when(() => remote.markUnread('n_005')).thenAnswer((_) async {});
    expect((await repository.markRead('n_001')).isRight(), isTrue);
    expect((await repository.markUnread('n_005')).isRight(), isTrue);
    expect(stored(), {'n_001': true, 'n_005': false});
  });

  test('a failed save returns a Failure and stores nothing', () async {
    when(
      () => remote.markRead('n_001'),
    ).thenThrow(ServiceUnavailableException(message: 'down'));
    final result = await repository.markRead('n_001');
    expect(result.isLeft(), isTrue);
    expect(cache.values, isEmpty);
  });

  test('a failed load returns a retryable connectivity Failure', () async {
    when(
      () => remote.fetchNotices(),
    ).thenThrow(NetworkException(message: 'No internet connection.'));
    final result = await repository.getNotices();
    final failure = result.fold((f) => f, (_) => null) as ServerFailure;
    expect(failure.isConnectivity, isTrue);
    expect(failure.isRetryable, isTrue);
  });

  test('mark all read stores every loaded notice as read', () async {
    when(() => remote.markAllRead()).thenAnswer((_) async => 5);
    await repository.getNotices();
    final result = await repository.markAllRead();
    expect(result.fold((_) => null, (n) => n), 5);
    expect(stored(), hasLength(12));
    expect(stored().values.every((read) => read == true), isTrue);
  });

  test('a confirmed save whose device write fails still succeeds', () async {
    final failingCache = _FailingWriteCache();
    final repo = NoticesRepositoryImpl(
      remote: remote,
      local: NoticesLocalDataSource(failingCache),
    );
    when(() => remote.markRead('n_001')).thenAnswer((_) async {});
    // The server kept it: reporting a failure would roll back a real change.
    expect((await repo.markRead('n_001')).isRight(), isTrue);
  });

  test('saves landing together both stay stored', () async {
    when(() => remote.markRead(any())).thenAnswer((_) async {});
    await Future.wait([
      repository.markRead('n_001'),
      repository.markRead('n_003'),
    ]);
    expect(stored(), {'n_001': true, 'n_003': true});
  });
}

class _FailingWriteCache extends InMemoryLocalCache {
  @override
  Future<void> write(String key, String value) async =>
      throw StateError('disk full');
}
