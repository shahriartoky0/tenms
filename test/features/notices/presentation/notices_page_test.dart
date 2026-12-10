import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/constants/app_values.dart';
import 'package:tenms/core/di/injection.dart';
import 'package:tenms/core/network/mock/mock_failure_switch.dart';
import 'package:tenms/core/theme/app_theme.dart';
import 'package:tenms/core/widgets/app_button.dart';
import 'package:tenms/core/widgets/app_count_badge.dart';
import 'package:tenms/core/widgets/app_list_card.dart';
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
    Size size = const Size(390, 884),
  }) async {
    await tester.binding.setSurfaceSize(size);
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

  testWidgets('a double tap opens a notice and keeps it open', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Exam routine published'));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.text('Exam routine published'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Room 304'), findsOneWidget);
    expect(repo.calls.where((c) => c == 'read:n_001'), hasLength(1));
  });

  for (final locale in const [Locale('en'), Locale('bn')]) {
    testWidgets('a 320 dp phone at 1.5x text never overflows ($locale)', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpLocalized(
        tester,
        noticesTestApp(const NoticesPage(), locale: locale),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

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
    expect(find.text('বাং'), findsOneWidget); // language still switchable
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

  testWidgets('a refresh failed by the debug switch shows the error screen', (
    tester,
  ) async {
    await pumpPage(tester);
    // The footer arms the switch; the fake repository stands in for the mock
    // adapter that would consume it and answer 503.
    failures.failNextLoad = true;
    repo.failNextLoad = true;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Exam routine published'), findsNothing);
    expect(find.text("Couldn't refresh notices"), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Exam routine published'), findsOneWidget);
  });

  testWidgets('a real refresh failure keeps the list and offers RETRY', (
    tester,
  ) async {
    await pumpPage(tester);
    repo.failNextLoad = true;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('Exam routine published'), findsOneWidget);
    expect(find.text("Couldn't refresh notices"), findsOneWidget);
    expect(find.text("Couldn't load notices"), findsNothing);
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

  testWidgets('unread is bold, not only coloured; read is not', (tester) async {
    await pumpPage(tester);
    FontWeight? weightOf(String title) => tester
        .widget<AnimatedDefaultTextStyle>(
          find
              .ancestor(
                of: find.text(title),
                matching: find.byType(AnimatedDefaultTextStyle),
              )
              .first,
        )
        .style
        .fontWeight;
    expect(weightOf('Exam routine published'), FontWeight.w700); // unread
    expect(weightOf('Holiday notice'), FontWeight.w500); // read
  });

  testWidgets('screen readers hear the read state and can toggle it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpPage(tester);
    const markRead = CustomSemanticsAction(label: 'Mark read');
    final card = find.byType(AppListCard).first;
    expect(
      tester.getSemantics(card),
      isSemantics(value: 'Unread', customActions: [markRead]),
    );

    final node = tester.getSemantics(card);
    node.owner!.performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(markRead),
    );
    await tester.pump();
    expect(find.text('Marked as read'), findsOneWidget);
    expect(
      tester.getSemantics(card),
      isSemantics(
        value: 'Read',
        customActions: [const CustomSemanticsAction(label: 'Mark unread')],
      ),
    );
    semantics.dispose();
  });

  for (final (locale, title, markAll) in [
    (const Locale('en'), 'Notices', 'Mark all read'),
    (const Locale('bn'), 'নোটিশ', 'সব পড়া হয়েছে'),
  ]) {
    for (final size in const [Size(360, 800), Size(390, 884)]) {
      testWidgets('header is one row, title uncut (${locale.languageCode}, '
          '${size.width.toInt()} dp)', (tester) async {
        await tester.runAsync(loadAppFonts);
        await pumpPage(tester, locale: locale, size: size);
        final titleFinder = find.text(title).first;
        final row = tester.getCenter(titleFinder).dy;
        for (final control in [
          find.byIcon(Icons.brightness_auto_outlined),
          find.text(locale.languageCode == 'en' ? 'বাং' : 'EN'),
          find.text(markAll),
        ]) {
          expect(tester.getCenter(control).dy, closeTo(row, 2));
        }
        final paragraph = tester.renderObject<RenderParagraph>(titleFinder);
        expect(paragraph.didExceedMaxLines, isFalse);
      });
    }
  }

  testWidgets('the theme toggle cycles system, light, dark', (tester) async {
    await pumpPage(tester);
    expect(find.byIcon(Icons.brightness_auto_outlined), findsOneWidget);
    for (final next in [
      Icons.light_mode_outlined,
      Icons.dark_mode_outlined,
      Icons.brightness_auto_outlined,
    ]) {
      // AppButton ignores a second tap within its debounce (wall clock).
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
      );
      await tester.tap(find.byType(AppButton).first);
      await tester.pumpAndSettle();
      expect(find.byIcon(next), findsOneWidget);
    }
  });

  testWidgets('switching language at runtime updates the whole screen', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(find.text('Notices'), findsOneWidget);
    await tester.tap(find.text('বাং'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('নোটিশ'), findsOneWidget); // header
    expect(find.text('পরীক্ষার রুটিন প্রকাশিত'), findsOneWidget); // content
    expect(find.text('Notices'), findsNothing);
    expect(find.text('Fail next save'), findsNothing); // debug footer too

    // easy_localization keeps the locale globally: switch back so later
    // tests start where they expect. Past AppButton's 500 ms repeat-tap
    // guard first (it reads the test's fake clock), or the tap is ignored.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('EN'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Notices'), findsOneWidget);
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
