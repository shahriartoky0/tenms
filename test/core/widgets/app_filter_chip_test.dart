import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/theme/app_palette.dart';
import 'package:tenms/core/widgets/app_count_badge.dart';
import 'package:tenms/core/widgets/app_filter_chip.dart';

import 'widget_test_helpers.dart';

Color _fillOf(WidgetTester tester) => tester
    .widget<Material>(
      find.descendant(
        of: find.byType(AppFilterChip),
        matching: find.byType(Material),
      ),
    )
    .color!;

void main() {
  for (final MapEntry(key: mode, value: theme) in appThemes.entries) {
    group('AppFilterChip ($mode)', () {
      testWidgets('selected uses the text-safe primary fill', (tester) async {
        await tester.pumpWidget(
          wrapInApp(
            AppFilterChip(label: 'All', selected: true, onTap: () {}),
            theme: theme,
          ),
        );
        expect(_fillOf(tester), theme.extension<AppPalette>()!.primaryFill);
      });

      testWidgets('unselected uses the surface fill', (tester) async {
        await tester.pumpWidget(
          wrapInApp(
            AppFilterChip(label: 'Exams', selected: false, onTap: () {}),
            theme: theme,
          ),
        );
        expect(_fillOf(tester), theme.colorScheme.surface);
      });
    });
  }

  testWidgets('badge only when a label is given', (tester) async {
    await tester.pumpWidget(
      wrapInApp(
        Column(
          children: [
            AppFilterChip(
              label: 'Unread',
              selected: false,
              badge: '2',
              onTap: () {},
            ),
            AppFilterChip(label: 'None', selected: false, onTap: () {}),
          ],
        ),
      ),
    );
    expect(find.byType(AppCountBadge), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('hit area is at least 48 dp tall, tappable beside the pill', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrapInApp(
        AppFilterChip(label: 'All', selected: false, onTap: () => taps++),
      ),
    );
    final target = tester.getSize(find.byType(AppFilterChip));
    expect(target.height, greaterThanOrEqualTo(48));
    final pill = tester.getRect(
      find.descendant(
        of: find.byType(AppFilterChip),
        matching: find.byType(Material),
      ),
    );
    expect(pill.height, lessThan(48)); // looks the same as before
    await tester.tapAt(pill.topCenter - const Offset(0, 6)); // just above it
    expect(taps, 1);
  });

  testWidgets('tap fires onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrapInApp(
        AppFilterChip(label: 'All', selected: false, onTap: () => taps++),
      ),
    );
    await tester.tap(find.text('All'));
    expect(taps, 1);
  });
}
