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

  testWidgets('a small button still has a 48 dp hit area', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        AppButton(
          label: 'বাং',
          variant: const MutedButtonVariant(),
          onPressed: () => taps++,
        ),
      ),
    );
    final target = tester.getSize(find.byType(AppButton));
    expect(target.height, greaterThanOrEqualTo(48));
    expect(target.width, greaterThanOrEqualTo(48));
    final pill = tester.getRect(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(Material),
      ),
    );
    expect(pill.height, 26); // unchanged look
    await tester.tapAt(pill.bottomCenter + const Offset(0, 8)); // below it
    expect(taps, 1);
  });

  testWidgets('large text grows the button instead of clipping', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: AppButton(
            label: 'Retry',
            variant: const MutedButtonVariant(),
            onPressed: () {},
          ),
        ),
      ),
    );
    final pill = tester.getRect(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(Material),
      ),
    );
    final label = tester.getRect(find.text('Retry'));
    expect(pill.height, greaterThan(26));
    expect(pill.top, lessThanOrEqualTo(label.top));
    expect(pill.bottom, greaterThanOrEqualTo(label.bottom));
  });

  testWidgets('an empty label with an icon is an icon-only button', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        AppButton(
          label: '',
          icon: Icons.dark_mode_outlined,
          semanticLabel: 'Theme',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    expect(find.byType(Text), findsNothing);
    await tester.tap(find.byType(AppButton));
    expect(taps, 1);
  });
}
