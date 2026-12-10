import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:tenms/core/config/app_environment.dart';
import 'package:tenms/core/network/exceptions/exceptions.dart';
import 'package:tenms/core/network/mock/mock_failure_switch.dart';
import 'package:tenms/features/notices/data/datasources/mock/mock_notices_adapter.dart';
import 'package:tenms/features/notices/data/datasources/notices_remote_data_source.dart';

import '../notices_fakes.dart';

/// The mock API through the real datasource on a real Dio — the same path the
/// app uses — so this also checks the brief's contract end to end.
void main() {
  final now = DateTime(2027, 3, 1, 9);
  late MockFailureSwitch failures;
  late FakeConnectivity connectivity;
  late NoticesRemoteDataSource api;

  setUp(() {
    failures = MockFailureSwitch();
    connectivity = FakeConnectivity();
    final dio = Dio(BaseOptions(baseUrl: AppEnvironment.dev.baseUrl))
      ..httpClientAdapter = MockNoticesAdapter(
        loadSeed: loadSeed,
        failures: failures,
        connectivity: connectivity,
        latency: Duration.zero,
        clock: () => now,
      );
    api = NoticesRemoteDataSource(dio, Logger(level: Level.off));
  });

  test('GET /notices returns all 12 with server_time = now', () async {
    final feed = await api.fetchNotices();
    expect(feed.notices, hasLength(12));
    expect(feed.serverTime.toLocal(), now);
  });

  test('times are rebased so ages match the seed', () async {
    final feed = await api.fetchNotices();
    final first = feed.notices.firstWhere((n) => n.id == 'n_001');
    // Seeded 2 h before the seed server_time.
    expect(
      now.difference(first.publishedAt.toLocal()),
      const Duration(hours: 2),
    );
  });

  test('filter=unread returns only unread notices', () async {
    final feed = await api.fetchNotices(unreadOnly: true);
    expect(feed.notices.map((n) => n.id), [
      'n_001',
      'n_002',
      'n_003',
      'n_004',
      'n_009',
    ]);
    expect(feed.notices.every((n) => !n.isRead), isTrue);
  });

  test('a successful read is reflected by the next GET', () async {
    await api.markRead('n_001');
    final feed = await api.fetchNotices(unreadOnly: true);
    expect(feed.notices.map((n) => n.id), isNot(contains('n_001')));

    await api.markUnread('n_001');
    final again = await api.fetchNotices(unreadOnly: true);
    expect(again.notices.map((n) => n.id), contains('n_001'));
  });

  test('read-all reports how many changed and clears unread', () async {
    expect(await api.markAllRead(), 5);
    expect((await api.fetchNotices(unreadOnly: true)).notices, isEmpty);
    expect(await api.markAllRead(), 0);
  });

  test('fail next load fails exactly once', () async {
    failures.failNextLoad = true;
    await expectLater(
      api.fetchNotices(),
      throwsA(isA<ServiceUnavailableException>()),
    );
    expect(failures.failNextLoad, isFalse);
    expect((await api.fetchNotices()).notices, hasLength(12));
  });

  test('fail next save fails once and does not change the flag', () async {
    failures.failNextSave = true;
    await expectLater(
      api.markRead('n_001'),
      throwsA(isA<ServiceUnavailableException>()),
    );
    final feed = await api.fetchNotices(unreadOnly: true);
    expect(feed.notices.map((n) => n.id), contains('n_001'));
    await api.markRead('n_001'); // next save succeeds
  });

  group('with a real delay', () {
    late NoticesRemoteDataSource slowApi;

    setUp(() {
      final dio = Dio(BaseOptions(baseUrl: AppEnvironment.dev.baseUrl))
        ..httpClientAdapter = MockNoticesAdapter(
          loadSeed: loadSeed,
          failures: failures,
          connectivity: connectivity,
          latency: const Duration(milliseconds: 50),
          clock: () => now,
        );
      slowApi = NoticesRemoteDataSource(dio, Logger(level: Level.off));
    });

    test('the load switch stays armed until the answer is sent', () async {
      failures.failNextLoad = true;
      final load = slowApi.fetchNotices();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(failures.failNextLoad, isTrue);

      await expectLater(load, throwsA(isA<ServiceUnavailableException>()));
      expect(failures.failNextLoad, isFalse);
    });

    test('the save switch stays armed until the answer is sent', () async {
      failures.failNextSave = true;
      final save = slowApi.markRead('n_001');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(failures.failNextSave, isTrue);

      await expectLater(save, throwsA(isA<ServiceUnavailableException>()));
      expect(failures.failNextSave, isFalse);
    });

    test('disarming during the wait cancels the failure', () async {
      failures.failNextLoad = true;
      final load = slowApi.fetchNotices();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      failures.failNextLoad = false;

      expect((await load).notices, hasLength(12));
    });
  });

  test('offline fails at once with a network error', () async {
    connectivity.online = false;
    await expectLater(api.fetchNotices(), throwsA(isA<NetworkException>()));
  });

  test('an unknown notice id is a 404', () async {
    await expectLater(api.markRead('nope'), throwsA(isA<NotFoundException>()));
  });
}
