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

  test(
    'undo shows at once while the save is in flight; saves keep order',
    () async {
      await load();
      repo.saveGate = Completer<void>();
      final read = controller().markRead('n_001');
      final undo = controller().markUnread('n_001');
      expect(notice('n_001').isRead, isFalse); // no waiting for the first save
      expect(state().unreadCount, 5);
      repo.saveGate!.complete();
      expect(await read, isNull);
      expect(await undo, isNull);
      expect(repo.calls, containsAllInOrder(['read:n_001', 'unread:n_001']));
      expect(notice('n_001').isRead, isFalse);
    },
  );

  test(
    'a failed save that undo replaced neither rolls back nor reports',
    () async {
      await load();
      repo
        ..saveGate = Completer<void>()
        ..failNextSave = true;
      final read = controller().markRead('n_001');
      final undo = controller().markUnread('n_001');
      repo.saveGate!.complete();
      expect(
        await read,
        isNull,
      ); // no "Couldn't mark as read" for an undone change
      expect(await undo, isNull);
      expect(notice('n_001').isRead, isFalse);
    },
  );

  test(
    'read, unread, read in a row ends read and skips the replaced save',
    () async {
      await load();
      repo.saveGate = Completer<void>();
      final saves = [
        controller().markRead('n_001'),
        controller().markUnread('n_001'),
        controller().markRead('n_001'),
      ];
      expect(notice('n_001').isRead, isTrue);
      repo.saveGate!.complete();
      await Future.wait(saves);
      expect(notice('n_001').isRead, isTrue);
      expect(repo.calls.where((c) => c.endsWith(':n_001')), [
        'read:n_001',
        'read:n_001',
      ]);
    },
  );

  test('a failed retry-able save rolls back to what the server has', () async {
    await load();
    expect(await controller().markRead('n_001'), isNull); // server: read
    repo
      ..saveGate = Completer<void>()
      ..failNextSave = true;
    final unread = controller().markUnread('n_001');
    expect(notice('n_001').isRead, isFalse);
    repo.saveGate!.complete();
    expect(await unread, isNotNull);
    expect(notice('n_001').isRead, isTrue);
  });

  test('a save that fails while mark all read succeeds ends read', () async {
    await load();
    repo
      ..saveGate = Completer<void>()
      ..failNextSave = true; // hits the single save, sent first
    final single = controller().markRead('n_001');
    final all = controller().markAllRead(); // skips n_001: already shows read
    repo.saveGate!.complete();
    await single;
    expect(await all, isNull);
    // The server's read-all made it read; the screen agrees.
    expect(repo.feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
    expect(notice('n_001').isRead, isTrue);
    expect(state().unreadCount, 0);
  });

  test(
    'a failed mark all read leaves a notice changed meanwhile alone',
    () async {
      await load();
      repo
        ..saveGate = Completer<void>()
        ..failNextSave = true; // hits mark all read
      final all = controller().markAllRead();
      final unread = controller().markUnread('n_001'); // user swipes it back
      final read = controller().markRead('n_001'); // ...and again
      repo.saveGate!.complete();
      expect(await all, isNotNull);
      await unread;
      await read;
      expect(notice('n_001').isRead, isTrue); // the user's last word
      expect(notice('n_003').isRead, isFalse); // untouched: restored
    },
  );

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

  test(
    'a save answering while the debug error screen shows keeps the error',
    () async {
      await load();
      repo.saveGate = Completer<void>();
      final all = controller().markAllRead();
      repo.failNextLoad = true;
      expect(await controller().refresh(showErrorScreen: true), isNotNull);
      expect(container.read(noticesControllerProvider).hasError, isTrue);
      repo.saveGate!.complete();
      expect(await all, isNull); // belongs to the list that was replaced
      expect(container.read(noticesControllerProvider).hasError, isTrue);
    },
  );

  test('no save starts while the error screen shows', () async {
    await load();
    repo.failNextLoad = true;
    await controller().refresh(showErrorScreen: true);
    expect(await controller().markRead('n_001'), isNull);
    expect(await controller().markAllRead(), isNull);
    expect(repo.calls.where((c) => c != 'load'), isEmpty);
  });

  test('a save from before Retry does not touch the new load', () async {
    await load();
    repo
      ..saveGate = Completer<void>()
      ..failNextSave = true;
    final unread = controller().markUnread('n_005');
    expect(notice('n_005').isRead, isFalse);
    await controller().retry(); // new load: the server still says read
    expect(notice('n_005').isRead, isTrue);
    repo.saveGate!.complete();
    expect(await unread, isNull); // its failure is not this list's to report
    expect(notice('n_005').isRead, isTrue);
  });

  test(
    'a failed mark all read where nothing went back reports nothing',
    () async {
      repo.feed = repo.feed.copyWith(
        notices: [
          for (final n in repo.feed.notices)
            n.copyWith(isRead: n.id != 'n_001'),
        ],
      );
      await load();
      repo
        ..saveGate = Completer<void>()
        ..failNextSave = true; // hits mark all read, sent first
      final all = controller().markAllRead();
      final unread = controller().markUnread(
        'n_001',
      ); // its only notice, changed
      repo.saveGate!.complete();
      expect(await all, isNull); // no rollback happened: no Retry toast
      expect(await unread, isNull);
      expect(notice('n_001').isRead, isFalse);
    },
  );
}
