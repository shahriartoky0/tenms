import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/widgets/app_snackbar.dart';

import 'widget_test_helpers.dart';

void main() {
  testWidgets('an action runs once, even if tapped again as it closes', (
    tester,
  ) async {
    var runs = 0;
    await tester.pumpWidget(
      wrapInApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AppSnackbar.error(
              'Failed',
              context: context,
              actionLabel: 'RETRY',
              onAction: () => runs++,
            ),
            child: const Text('show'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RETRY'));
    await tester.pump(const Duration(milliseconds: 50)); // still animating out
    await tester.tap(find.text('RETRY'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(runs, 1);
  });

  testWidgets('with a screen reader on, an action toast waits for the user', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(accessibleNavigation: true),
        child: wrapInApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => AppSnackbar.error(
                'Failed',
                context: context,
                actionLabel: 'RETRY',
                onAction: () {},
              ),
              child: const Text('show'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('RETRY'), findsOneWidget);
  });
}
