import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/app_numeric_keypad.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('groupThousandsText groups each number, keeps decimals and operators', () {
    expect(groupThousandsText('12768999.81'), '12,768,999.81');
    expect(groupThousandsText('1234 + 2000.5'), '1,234 + 2,000.5');
    expect(groupThousandsText('999'), '999');
    expect(groupThousandsText('1,234,5'), '12,345');
    expect(groupThousandsText('0.'), '0.');
  });

  test('parseAmountText ignores commas', () {
    expect(parseAmountText('12,768,999.81'), 12768999.81);
    expect(parseAmountText('abc'), null);
    expect(parseAmountText(null), null);
  });

  test('formatter groups while typing and keeps the caret at the end', () {
    const f = ThousandsFormatter();
    var v = const TextEditingValue();
    for (final ch in '1234567.5'.split('')) {
      final t = v.text + ch;
      v = f.formatEditUpdate(
          v,
          TextEditingValue(
              text: t, selection: TextSelection.collapsed(offset: t.length)));
    }
    expect(v.text, '1,234,567.5');
    expect(v.selection.baseOffset, v.text.length);
  });

  test('expression evaluator reads grouped numbers', () {
    expect(ExpressionEvaluator.evaluate('1,000 + 2,500'), 3500);
    expect(ExpressionEvaluator.formatResult(1234567), '1,234,567');
  });
}
