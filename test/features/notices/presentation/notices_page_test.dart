import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/constants/app_values.dart';
import 'package:tenms/core/di/injection.dart';
import 'package:tenms/core/network/mock/mock_failure_switch.dart';
import 'package:tenms/core/theme/app_theme.dart';
import 'package:tenms/core/widgets/app_count_badge.dart';
import 'package:tenms/core/widgets/app_logo_loader.dart';
import 'package:tenms/core/widgets/app_skeleton.dart';
import 'package:tenms/features/notices/domain/entities/notice_feed.dart';
import 'package:tenms/features/notices/presentation/pages/notices_page.dart';

import '../notices_fakes.dart';
import 'notices_test_app.dart';

void main() {
  late NoticeFeed seed;
  late FakeNoticesRepository repo;
  late MockFailureSwitch failures;

  setUpAll(() async {
    await setUpLocalization();
    seed = await seedFeed();
  });

  setUp(() {
    repo = FakeNoticesRepository(seed);
    failures = registerNoticesFakes(repo);
  });

  tearDown(sl.reset);

  Future<void> pumpPage(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 884));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpLocalized(
      tester,
      noticesTestApp(const NoticesPage(), locale: locale, theme: theme),
    );
    await tester.pumpAndSettle();
  }

  String badge(WidgetTester tester) =>
      tester.widget<AppCountBadge>(find.byType(AppCountBadge)).label;

  for (final MapEntry(key: mode, value: theme) in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    testWidgets('list renders with unread cues ($mode)', (tester) async {
      await pumpPage(tester, theme: theme);
      expect(find.text('Notices'), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);
      expect(find.text('New'), findsAtLeastNWidgets(4));
      expect(badge(tester), '5');
      expect(find.text('Exam routine published'), findsOneWidget);
      expect(find.text('2 h ago · Exams'), findsOneWidget);
    });
  }

  testWidgets('tapping a notice opens it in place and marks it read', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.tap(find.text('Exam routine published'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Room 304'), findsOneWidget);
    expect(find.text('View attachment'), findsOneWidget);
    expect(badge(tester), '4');
    expect(repo.calls, contains('read:n_001'));

    await tester.tap(find.text('Exam routine published'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Room 304'), findsNothing);
  });

  testWidgets('a failed save rolls back and offers RETRY', (tester) async {
    await pumpPage(tester);
    repo.failNextSave = true;
    await tester.tap(find.text('Exam routine published'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(badge(tester), '5'); // back to unread
    expect(find.textContaining('Room 304'), findsNothing); // closed again

    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();
    expect(badge(tester), '4');
  });

  testWidgets('mark all read clears every unread cue', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNothing);
    expect(find.byType(AppCountBadge), findsNothing);
  });

  testWidgets('unread filter shows only unread, then caught up', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text('Holiday notice'), findsNothing);
    expect(find.text('Exam routine published'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('swipe toggles read with an undo', (tester) async {
    await pumpPage(tester);
    await tester.drag(
      find.text('Exam routine published'),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Marked as read'), findsOneWidget);
    expect(badge(tester), '4');

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(badge(tester), '5');
    expect(repo.calls, containsAllInOrder(['read:n_001', 'unread:n_001']));
  });

  testWidgets('loading shows skeletons and the title only', (tester) async {
    repo.loadGate = Completer<void>();
    await pumpLocalized(tester, noticesTestApp(const NoticesPage()));
    expect(find.byType(AppSkeletonList), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('error shows a friendly message and Retry works', (tester) async {
    repo.failNextLoad = true;
    await pumpPage(tester);
    expect(find.text("Couldn't load notices"), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Exam routine published'), findsOneWidget);
  });

  testWidgets('Retry shows the skeleton while it reloads', (tester) async {
    repo.failNextLoad = true;
    await pumpPage(tester);
    repo.loadGate = Completer<void>();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    // Cross-fade out of the error view: the ticker's first tick is a frame
    // after it starts, and the outgoing child is dropped a frame after that.
    await tester.pump(AppDurations.normal);
    await tester.pump(AppDurations.normal);
    await tester.pump();
    expect(find.byType(AppSkeletonList), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    repo.loadGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Exam routine published'), findsOneWidget);
  });

  testWidgets('pulling the list down refreshes with the logo loader', (
    tester,
  ) async {
    await pumpPage(tester);
    repo.loadGate = Completer<void>();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pump();
    expect(find.byType(AppLogoLoader), findsOneWidget);
    expect(repo.calls.where((c) => c == 'load'), hasLength(2));
    repo.loadGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AppLogoLoader), findsNothing);
  });

  testWidgets('empty shows "No notices yet"', (tester) async {
    repo.feed = seed.copyWith(notices: const []);
    await pumpPage(tester);
    expect(find.text('No notices yet'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('debug footer arms the next save failure', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Fail next save'));
    await tester.pump();
    expect(failures.failNextSave, isTrue);
  });

  testWidgets('arming both debug toggles moves and resizes nothing', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpPage(tester);
    final toggles = [find.text('Fail next load'), find.text('Fail next save')];
    Rect rect(Finder f) => tester.getRect(f);
    final before = toggles.map(rect).toList();

    failures
      ..failNextLoad = true
      ..failNextSave = true;
    await tester.pump();

    // Armed only recolours: no toggle grows, so none wraps to a new line.
    expect(toggles.map(rect).toList(), before);
  });

  testWidgets('Bangla locale translates UI, content and digits', (
    tester,
  ) async {
    await pumpPage(tester, locale: const Locale('bn'));
    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('পরীক্ষার রুটিন প্রকাশিত'), findsOneWidget);
    expect(badge(tester), '৫');
  });
}
