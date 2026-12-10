import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/theme/app_theme.dart';
import 'package:tenms/core/widgets/app_count_badge.dart';
import 'package:tenms/core/widgets/app_skeleton.dart';
import 'package:tenms/features/notices/presentation/pages/notices_page.dart';

import 'notices_test_app.dart';

final _now = DateTime(2026, 12, 10, 12);

Future<void> _pumpPage(
  WidgetTester tester, {
  NoticesStatus status = NoticesStatus.ready,
  Locale locale = const Locale('en'),
  ThemeData? theme,
  bool empty = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 884));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpLocalized(
    tester,
    noticesTestApp(
      NoticesPage(
        status: status,
        now: _now,
        initialNotices: empty ? const [] : null,
      ),
      locale: locale,
      theme: theme,
    ),
  );
}

String _badge(WidgetTester tester) =>
    tester.widget<AppCountBadge>(find.byType(AppCountBadge)).label;

void main() {
  setUpAll(setUpLocalization);

  for (final MapEntry(key: mode, value: theme) in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    testWidgets('list renders with unread cues ($mode)', (tester) async {
      await _pumpPage(tester, theme: theme);
      expect(find.text('Notices'), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);
      expect(find.text('New'), findsAtLeastNWidgets(4));
      expect(_badge(tester), '5');
      expect(find.text('Exam routine published'), findsOneWidget);
      expect(find.text('2 h ago · Exams'), findsOneWidget);
    });
  }

  testWidgets('tapping a notice opens it in place and marks it read', (
    tester,
  ) async {
    await _pumpPage(tester);
    await tester.tap(find.text('Exam routine published'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Room 304'), findsOneWidget);
    expect(find.text('View attachment'), findsOneWidget);
    expect(_badge(tester), '4');

    await tester.tap(find.text('Exam routine published'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Room 304'), findsNothing);
  });

  testWidgets('mark all read clears every unread cue', (tester) async {
    await _pumpPage(tester);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNothing);
    expect(find.byType(AppCountBadge), findsNothing);
  });

  testWidgets('unread filter shows only unread, then caught up', (
    tester,
  ) async {
    await _pumpPage(tester);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text('Holiday notice'), findsNothing);
    expect(find.text('Exam routine published'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('swipe toggles read with an undo', (tester) async {
    await _pumpPage(tester);
    await tester.drag(
      find.text('Exam routine published'),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Marked as read'), findsOneWidget);
    expect(_badge(tester), '4');

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(_badge(tester), '5');
  });

  testWidgets('loading shows skeletons and the title only', (tester) async {
    await _pumpPage(tester, status: NoticesStatus.loading);
    expect(find.byType(AppSkeletonList), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('error shows a friendly message and Retry works', (tester) async {
    await _pumpPage(tester, status: NoticesStatus.error);
    expect(find.text("Couldn't load notices"), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Exam routine published'), findsOneWidget);
  });

  testWidgets('empty shows "No notices yet"', (tester) async {
    await _pumpPage(tester, empty: true);
    expect(find.text('No notices yet'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('Bangla locale translates UI, content and digits', (
    tester,
  ) async {
    await _pumpPage(tester, locale: const Locale('bn'));
    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('পরীক্ষার রুটিন প্রকাশিত'), findsOneWidget);
    expect(_badge(tester), '৫');
  });
}
