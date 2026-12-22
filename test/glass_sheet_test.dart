// The blur is a property of the route a sheet is pushed on, not of the sheet.
// A sheet pushed with showGlassSheet sits on a GlassBackdrop, which is a
// full-screen BackdropFilter; a sheet pushed with showModalBottomSheet gets
// Material's dim and nothing else. His screenshot showed a debt payment sheet
// that was dimmed and not blurred, and the cause was exactly that: it was
// pushed the plain way.
//
// These tests push a real modal route through a navigator and look for the
// filter in the tree, so they prove the glass rather than the dim.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/theme/glass.dart';

Widget _host({required bool glass}) => MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              key: const Key('open'),
              onPressed: () {
                if (glass) {
                  showGlassSheet<void>(
                    context,
                    builder: (_) => const SizedBox(
                      height: 200,
                      child: Center(child: Text('sheet body')),
                    ),
                  );
                } else {
                  showModalBottomSheet<void>(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const SizedBox(
                      height: 200,
                      child: Center(child: Text('sheet body')),
                    ),
                  );
                }
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('a glass sheet carries the blurred backdrop behind it',
      (tester) async {
    await tester.pumpWidget(_host(glass: true));
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();

    expect(find.text('sheet body'), findsOneWidget);
    expect(find.byType(GlassBackdrop), findsOneWidget,
        reason: 'the sheet must sit on the blurred backdrop');
    expect(find.byType(BackdropFilter), findsWidgets,
        reason: 'the blur is a filter, not a dim');
    expect(find.byType(GlassPane), findsOneWidget,
        reason: 'the sheet surface itself is frosted and clipped');
  });

  testWidgets('a plain sheet has no glass behind it', (tester) async {
    await tester.pumpWidget(_host(glass: false));
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();

    expect(find.text('sheet body'), findsOneWidget);
    expect(find.byType(GlassBackdrop), findsNothing);
    expect(find.byType(GlassPane), findsNothing);
  });
}
