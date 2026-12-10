import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/widgets/app_button.dart';
import 'package:tenms/core/widgets/app_state_view.dart';

import 'widget_test_helpers.dart';

Color? _discColor(WidgetTester tester) {
  final disc = tester.widget<Container>(
    find
        .descendant(
          of: find.byType(AppStateView),
          matching: find.byType(Container),
        )
        .first,
  );
  return (disc.decoration! as BoxDecoration).color;
}

void main() {
  for (final MapEntry(key: mode, value: theme) in appThemes.entries) {
    group('AppStateView ($mode)', () {
      testWidgets('neutral tone, no action', (tester) async {
        await tester.pumpWidget(
          wrapInApp(
            const AppStateView(
              illustration: Icon(Icons.inbox),
              title: 'No notices yet',
              message: 'New notices from your school show up here',
            ),
            theme: theme,
          ),
        );
        expect(_discColor(tester), theme.colorScheme.primaryContainer);
        expect(find.byType(AppButton), findsNothing);
      });

      testWidgets('error tone with a Retry action', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          wrapInApp(
            AppStateView(
              illustration: const Icon(Icons.wifi_off),
              title: "Couldn't load notices",
              message: 'Check your connection and try again.',
              tone: AppStateTone.error,
              action: AppButton(label: 'Retry', onPressed: () => taps++),
            ),
            theme: theme,
          ),
        );
        expect(_discColor(tester), theme.colorScheme.errorContainer);
        await tester.tap(find.text('Retry'));
        expect(taps, 1);
      });
    });
  }
}
