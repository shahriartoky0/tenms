import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/widgets/app_logo_loader.dart';

import 'widget_test_helpers.dart';

double? _ringValue(WidgetTester tester) => tester
    .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
    .value;

void main() {
  testWidgets('a progress fills the ring and stays still', (tester) async {
    await tester.pumpWidget(
      wrapInApp(const AppLogoLoader(semanticLabel: 'Refreshing', progress: .4)),
    );
    expect(_ringValue(tester), closeTo(AppLogoLoader.arcSweep * .4, 1e-9));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('without progress it spins', (tester) async {
    await tester.pumpWidget(
      wrapInApp(const AppLogoLoader(semanticLabel: 'Refreshing')),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // The same arc a full pull draws, now turning — no jump on release.
    expect(_ringValue(tester), AppLogoLoader.arcSweep);
    expect(tester.hasRunningAnimations, isTrue);
    expect(find.bySemanticsLabel('Refreshing'), findsOneWidget);
  });

  testWidgets('reduced motion shows a still ring', (tester) async {
    await tester.pumpWidget(
      wrapInApp(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: AppLogoLoader(semanticLabel: 'Refreshing'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(_ringValue(tester), AppLogoLoader.arcSweep);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('stays a circle when the parent forces a wide box', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapInApp(
        const Center(
          child: SizedBox(
            width: 400,
            height: 40,
            child: AppLogoLoader(semanticLabel: 'Refreshing', progress: 1),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(CircularProgressIndicator)),
      const Size.square(40),
    );
  });
}
