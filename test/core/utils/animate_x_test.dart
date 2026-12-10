import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/utils/animate_x.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Center(child: child),
  ),
);

double _opacity(WidgetTester tester) =>
    tester.widget<Opacity>(find.byType(Opacity)).opacity;

void main() {
  testWidgets('autoPlay runs to the end and calls onComplete', (tester) async {
    var done = false;
    await tester.pumpWidget(
      _app(const Text('x').fadeIn(onComplete: () => done = true)),
    );
    expect(_opacity(tester), 0);
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
    expect(done, isTrue);
  });

  testWidgets('a pending delay is cancelled on dispose', (tester) async {
    await tester.pumpWidget(
      _app(const Text('x').fadeIn(delay: const Duration(seconds: 1))),
    );
    await tester.pumpWidget(_app(const SizedBox()));
    // No "Timer is still pending" failure at teardown.
  });

  testWidgets('reduced motion shows the end state at once', (tester) async {
    await tester.pumpWidget(_app(const Text('x').fadeIn(), reduceMotion: true));
    await tester.pump();
    expect(_opacity(tester), 1);
  });

  testWidgets('reduced motion keeps repeating animations at rest', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const Icon(Icons.sync).spin(), reduceMotion: true),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('loops keep running', (tester) async {
    await tester.pumpWidget(_app(const Icon(Icons.sync).spin()));
    await tester.pump(const Duration(seconds: 5));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('a swapped controller drives the animation', (tester) async {
    final first = AnimXController();
    final second = AnimXController();
    Widget build(AnimXController c) =>
        _app(const Text('x').fadeIn(controller: c, autoPlay: false));

    await tester.pumpWidget(build(first));
    await tester.pumpWidget(build(second));
    first.play();
    await tester.pumpAndSettle();
    expect(_opacity(tester), 0);

    second.play();
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
  });

  testWidgets('flash ends visible', (tester) async {
    await tester.pumpWidget(_app(const Text('x').flash()));
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
  });

  testWidgets('a pending staggered entrance still animates when its '
      'duration drops to zero', (tester) async {
    Widget build(Duration d) => _app(
      const Text(
        'x',
      ).fadeIn(duration: d, delay: const Duration(milliseconds: 100)),
    );
    await tester.pumpWidget(build(const Duration(milliseconds: 400)));
    await tester.pumpWidget(build(Duration.zero));
    await tester.pump(const Duration(milliseconds: 100)); // delay fires
    await tester.pump(const Duration(milliseconds: 200));
    expect(_opacity(tester), allOf(greaterThan(0), lessThan(1)));
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
  });

  testWidgets('reduced motion calls onComplete after the frame, not in build', (
    tester,
  ) async {
    var done = false;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Text('$done').fadeIn(
            // An ancestor setState — illegal if this ran mid-build.
            onComplete: () => setState(() => done = true),
          ),
        ),
        reduceMotion: true,
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.pump();
    expect(find.text('true'), findsOneWidget);
  });

  testWidgets('typewriter never splits a Bangla grapheme', (tester) async {
    const word = 'ক্ষমা'; // conjunct + vowel sign
    await tester.pumpWidget(
      _app(const Text(word).typewriter(duration: const Duration(seconds: 1))),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final shown = tester.widget<Text>(find.byType(Text)).data!;
      expect(word.characters.take(shown.characters.length).toString(), shown);
    }
  });

  testWidgets('revealIn keeps its full layout size', (tester) async {
    const key = Key('box');
    await tester.pumpWidget(
      _app(const SizedBox(key: key, width: 80, height: 20).revealIn()),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getSize(find.byType(ClipRect).first), const Size(80, 20));
  });
}
