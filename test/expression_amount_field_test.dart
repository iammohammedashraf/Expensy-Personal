import 'package:expensy/widgets/expression_amount_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(TextEditingController c, {double width = 220}) => MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: ExpressionAmountField(
              controller: c,
              decoration: const InputDecoration(
                prefixText: 'EGP ',
                helperText: '= 53.00 EGP',
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  test('font size steps down with length and has a floor', () {
    expect(expressionFontSize('12'), 28);
    expect(expressionFontSize('32.00 + 10 + 11'), 25);
    expect(expressionFontSize('1,000 + 2,000 + 3,000 + 4'), 19);
    expect(expressionFontSize('x' * 200), 19);
    expect(expressionFontSize('x' * 200, base: 20, min: 18), 18);
  });

  testWidgets('long expression stays on one line and the box keeps its height',
      (tester) async {
    final c = TextEditingController(text: '32.00 + 10 + 11');
    await tester.pumpWidget(_host(c));
    final tf = tester.widget<TextField>(find.byType(TextField));
    expect(tf.maxLines, 1, reason: 'must not wrap onto a second line');
    expect(tester.getSize(find.byType(TextField)).height, 76);

    c.text = '32.00 + 10 + 11 + 1,250,000 + 38,500 + 2,000 + 777 + 90 + 5 ';
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(TextField)).height, 76);
    // One line only: a single text line is far shorter than the 76px box.
    final editable = tester.renderObject<RenderBox>(find.byType(EditableText));
    expect(editable.size.height, lessThan(50));
  });

  testWidgets('caret follows the end and the field scrolls to the newest input',
      (tester) async {
    final c = TextEditingController(text: '5');
    await tester.pumpWidget(_host(c, width: 180));
    // The keypad rewrites the whole text; selection becomes invalid.
    for (final piece in ['5 + ', '5 + 1,000,000 + ', '5 + 1,000,000 + 2,500,000 + 77']) {
      c.text = piece;
      await tester.pump();
      await tester.pump();
      expect(c.selection.isCollapsed, isTrue);
      expect(c.selection.baseOffset, c.text.length);
    }
    final pos = tester
        .state<ScrollableState>(find.descendant(
            of: find.byType(TextField), matching: find.byType(Scrollable)))
        .position;
    expect(pos.pixels, greaterThan(0),
        reason: 'overflowing text must scroll sideways');
    expect(pos.pixels, closeTo(pos.maxScrollExtent, 1.0));
  });
}
