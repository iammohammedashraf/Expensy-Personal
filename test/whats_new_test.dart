import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/screens/whats_new_screen.dart';

void main() {
  testWidgets('changelog pages through to the signature, expands items, offers a skippable tour',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(), home: const WhatsNewScreen()));
    await tester.pumpAndSettle();
    expect(find.text("What's new"), findsOneWidget);
    // Expand the first item of the first release.
    await tester.tap(find.byKey(Key('change_${kReleaseNotes.first.version}_0')));
    await tester.pumpAndSettle();
    expect(find.text(kReleaseNotes.first.items.first.detail), findsOneWidget);
    for (var i = 0; i < kReleaseNotes.length; i++) {
      await tester.tap(find.byKey(const Key('whatsNewNext')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('whatsNewSignature')), findsOneWidget);
    expect(find.text(kSignature), findsOneWidget);
    await tester.tap(find.byKey(const Key('whatsNewTour')));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tourNext')));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tourSkip')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whatsNewSignature')), findsOneWidget);
  });
}
