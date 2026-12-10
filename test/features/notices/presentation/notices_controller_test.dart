import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/di/injection.dart';
import 'package:tenms/features/notices/domain/entities/notice.dart';
import 'package:tenms/features/notices/presentation/providers/notices_controller.dart';
import 'package:tenms/features/notices/presentation/providers/notices_state.dart';

import '../notices_fakes.dart';
import 'notices_test_app.dart';

void main() {
  late FakeNoticesRepository repo;
  late ProviderContainer container;

  setUp(() async {
    repo = FakeNoticesRepository(await seedFeed());
    registerNoticesFakes(repo);
    container = ProviderContainer();
    addTearDown(container.dispose);
    // Keep the auto-dispose provider alive between reads, as the screen does.
    container.listen(noticesControllerProvider, (_, _) {});
  });

  tearDown(sl.reset);

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  NoticesState state() => container.read(noticesControllerProvider).value!;
  Notice notice(String id) => state().notices.firstWhere((n) => n.id == id);

  Future<void> load() => container.read(noticesControllerProvider.future);

  test('loads the feed with the server clock', () async {
    await load();
    expect(state().notices, hasLength(12));
    expect(state().unreadCount, 5);
    expect(state().serverTime, DateTime(2026, 12, 10, 12));
  });

  test('a failed load surfaces as an error, and retry recovers', () async {
    await load();
    repo.failNextLoad = true;
    container.invalidate(noticesControllerProvider);
    await expectLater(load(), throwsA(anything));
    expect(container.read(noticesControllerProvider).hasError, isTrue);

    await controller().retry();
    expect(state().notices, hasLength(12));
  });

  test('mark read is optimistic, then saved', () async {
    await load();
    repo.saveGate = Completer<void>();
    final save = controller().markRead('n_001');
    expect(notice('n_001').isRead, isTrue); // before the save finishes
    expect(state().unreadCount, 4);
    repo.saveGate!.complete();
    expect(await save, isNull);
    expect(notice('n_001').isRead, isTrue);
  });

  test('a failed save rolls back exactly that notice', () async {
    await load();
    repo.failNextSave = true;
    final failure = await controller().markRead('n_001');
    expect(failure, isNotNull);
    expect(notice('n_001').isRead, isFalse);
    expect(state().unreadCount, 5);
  });

  test('double taps while saving send one request', () async {
    await load();
    repo.saveGate = Completer<void>();
    final first = controller().markRead('n_001');
    final second = controller().markRead('n_001');
    expect(await second, isNull);
    repo.saveGate!.complete();
    await first;
    expect(repo.calls.where((c) => c == 'read:n_001'), hasLength(1));
  });

  test('an opposite change (undo) waits for the save in flight', () async {
    await load();
    repo.saveGate = Completer<void>();
    final read = controller().markRead('n_001');
    final undo = controller().markUnread('n_001');
    repo.saveGate!.complete();
    await read;
    await undo;
    expect(repo.calls, containsAllInOrder(['read:n_001', 'unread:n_001']));
    expect(notice('n_001').isRead, isFalse);
  });

  test('mark unread saves the other way', () async {
    await load();
    expect(await controller().markUnread('n_005'), isNull);
    expect(notice('n_005').isRead, isFalse);
    expect(state().unreadCount, 6);
  });

  test('mark all read flips every unread, guarded while running', () async {
    await load();
    repo.saveGate = Completer<void>();
    final all = controller().markAllRead();
    expect(state().unreadCount, 0);
    expect(state().markingAll, isTrue);
    expect(await controller().markAllRead(), isNull); // ignored
    repo.saveGate!.complete();
    expect(await all, isNull);
    expect(state().markingAll, isFalse);
    expect(repo.calls.where((c) => c == 'readAll'), hasLength(1));
  });

  test('a failed mark all read restores every one of them', () async {
    await load();
    repo.failNextSave = true;
    expect(await controller().markAllRead(), isNotNull);
    expect(state().unreadCount, 5);
    expect(notice('n_005').isRead, isTrue); // was read before: untouched
  });

  test('refresh keeps the list when it fails', () async {
    await load();
    repo.failNextLoad = true;
    expect(await controller().refresh(), isNotNull);
    expect(state().notices, hasLength(12));
  });

  test('a refresh during mark all read keeps them read', () async {
    await load();
    repo.saveGate = Completer<void>();
    final all = controller().markAllRead();
    expect(await controller().refresh(), isNull); // server still says unread
    expect(state().unreadCount, 0);
    repo.saveGate!.complete();
    expect(await all, isNull);
    expect(state().unreadCount, 0);
  });
}
