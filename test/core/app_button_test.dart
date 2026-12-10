import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/widgets/app_button.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('debounces rapid taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(AppButton(label: 'Pay', onPressed: () => taps++)),
    );
    await tester.tap(find.text('Pay'));
    await tester.tap(find.text('Pay'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('loading shows a spinner and blocks taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(AppButton(label: 'Pay', isLoading: true, onPressed: () => taps++)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Pay'), findsNothing);
    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
  });

  testWidgets('disabled ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(AppButton(label: 'Pay', isEnabled: false, onPressed: () => taps++)),
    );
    await tester.tap(find.text('Pay'));
    expect(taps, 0);
  });
}
