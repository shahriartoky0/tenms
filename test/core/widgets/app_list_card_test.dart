import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/theme/app_palette.dart';
import 'package:tenms/core/widgets/app_list_card.dart';

import 'widget_test_helpers.dart';

AppListCard _card({
  bool emphasized = true,
  bool expanded = false,
  VoidCallback? onTap,
}) => AppListCard(
  leading: const Icon(Icons.event),
  title: 'Exam routine published',
  subtitle: '2 h ago · Exams',
  emphasized: emphasized,
  expanded: expanded,
  body: const Text('Body copy'),
  onTap: onTap ?? () {},
);

BorderSide _borderOf(WidgetTester tester) {
  final material = tester.widget<Material>(
    find.descendant(
      of: find.byType(AppListCard),
      matching: find.byType(Material),
    ),
  );
  return (material.shape! as RoundedRectangleBorder).side;
}

void main() {
  for (final MapEntry(key: mode, value: theme) in appThemes.entries) {
    group('AppListCard ($mode)', () {
      testWidgets('body hidden until expanded', (tester) async {
        await tester.pumpWidget(wrapInApp(_card(), theme: theme));
        expect(find.text('Body copy'), findsNothing);
        expect(_borderOf(tester).color, theme.extension<AppPalette>()!.border);

        await tester.pumpWidget(wrapInApp(_card(expanded: true), theme: theme));
        await tester.pumpAndSettle();
        expect(find.text('Body copy'), findsOneWidget);
        expect(_borderOf(tester).color, theme.colorScheme.primary);
      });

      testWidgets('read card title uses the secondary text colour', (
        tester,
      ) async {
        await tester.pumpWidget(
          wrapInApp(_card(emphasized: false), theme: theme),
        );
        await tester.pumpAndSettle();
        final style = DefaultTextStyle.of(
          tester.element(find.text('Exam routine published')),
        ).style;
        expect(style.color, theme.extension<AppPalette>()!.textSecondary);
      });
    });
  }

  testWidgets('tap fires onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(wrapInApp(_card(onTap: () => taps++)));
    await tester.tap(find.byType(AppListCard));
    expect(taps, 1);
  });
}
