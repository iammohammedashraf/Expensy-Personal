import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/widgets/shared_widgets.dart';

void main() {
  testWidgets('pinned bottom stays on screen while content scrolls', (t) async {
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Align(
                alignment: Alignment.bottomCenter,
                child: SheetShell(
                  pinnedBottom: const SizedBox(
                      height: 50, child: Text('APPLY', key: Key('apply'))),
                  children: [
                    for (var i = 0; i < 60; i++)
                      SizedBox(height: 40, child: Text('row $i')),
                  ],
                )))));
    expect(find.byKey(const Key('apply')), findsOneWidget);
    final y = t.getTopLeft(find.byKey(const Key('apply'))).dy;
    expect(y, lessThan(600));
    await t.drag(find.text('row 3'), const Offset(0, -400));
    await t.pump();
    expect(t.getTopLeft(find.byKey(const Key('apply'))).dy, y);
    expect(tester(t), isNull);
  });
}
dynamic tester(WidgetTester t) => t.takeException();
