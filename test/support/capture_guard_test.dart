// Proves the capture's guards actually fire.
//
// A guard nobody tests is a guard that can be dead and still look green: the
// calendar round found day-sheet frames drawing the screen underneath them
// while the gate passed. Each test here breaks one rule on purpose and requires
// the capture to refuse the frame.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'capture.dart';
import 'test_theme.dart';

Widget _screen(String text) => MaterialApp(
      theme: testTheme(),
      home: RepaintBoundary(
        key: shotKey,
        child: Scaffold(body: Center(child: Text(text))),
      ),
    );

/// A boundary small enough that its PNG is under the size floor. Centred, so
/// the boundary keeps the 4x4 it asks for instead of being stretched by the
/// app's own constraints.
Widget _tiny() => MaterialApp(
      theme: testTheme(),
      home: const Center(
        child: RepaintBoundary(
          key: shotKey,
          child: SizedBox(width: 4, height: 4),
        ),
      ),
    );

void main() {
  // The registry is per run: without this, a frame in one test would be
  // compared against a frame from the test before it.
  setUp(resetFrames);

  testWidgets('two frames that are the same picture fail', (tester) async {
    await tester.pumpWidget(_screen('the same screen'));
    await tester.pump();
    await captureFrame(tester, 'first');

    // Same widget, same size, same pixels: the second frame is the first one
    // again, so one of the two names is lying about what it draws.
    await expectLater(
      captureFrame(tester, 'second'),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('two frames that differ pass', (tester) async {
    await tester.pumpWidget(_screen('one screen'));
    await tester.pump();
    await captureFrame(tester, 'one');

    await tester.pumpWidget(_screen('a different screen'));
    await tester.pump();
    await captureFrame(tester, 'two');
  });

  testWidgets('a frame below the size floor fails', (tester) async {
    await tester.pumpWidget(_tiny());
    await tester.pump();
    await expectLater(
      captureFrame(tester, 'tiny'),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('a frame whose subject is not on stage fails', (tester) async {
    await tester.pumpWidget(_screen('the list underneath'));
    await tester.pump();

    // What a sheet frame looks like when the sheet never arrived: the capture
    // succeeds and writes the screen below it, which is how the calendar round
    // shipped the wrong picture under a green gate.
    await expectLater(
      captureFrame(tester, 'sheet', onStage: find.byType(AlertDialog)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('the registry resets between tests', (tester) async {
    // The first test in this file captured this exact screen as "first"; the
    // reset in setUp is what lets this one capture it again.
    await tester.pumpWidget(_screen('the same screen'));
    await tester.pump();
    await captureFrame(tester, 'first-again');
  });
}
