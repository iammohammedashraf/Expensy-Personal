// The count guard exempts money from its sweep, on the grounds that a figure
// goes through formatAmount and has its own rule. This is that rule, in the
// direction the exemption depends on: the same call writes Arabic-Indic digits
// on an Arabic screen and Latin digits on an English one, and a screen drawn in
// Arabic carries them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';

final RegExp _latin = RegExp(r'[0-9]');
final RegExp _eastern = RegExp(r'[\u0660-\u0669]');

void main() {
  tearDown(() => Numerals.setLanguageCode('en'));

  test('a figure is Arabic-Indic when the app is drawing Arabic', () {
    Numerals.setLanguageCode('ar');
    final figure = formatAmount(1234.5, 'EGP');
    // The unit comes first in Arabic and the figure keeps its own direction
    // inside a bidi isolate, so the run is checked by what it holds and by
    // where the unit sits, not by where the string begins.
    expect(figure.contains('١,٢٣٤.٥٠'), isTrue,
        reason: 'the digits, the group mark and the decimals in one run, got '
            '"$figure"');
    expect(figure.indexOf('ج.م'), lessThan(figure.indexOf('١')),
        reason: 'the unit follows the language, and Arabic puts it first: '
            '"$figure"');
    expect(_eastern.hasMatch(figure), isTrue);
    expect(_latin.hasMatch(figure), isFalse,
        reason: 'a Latin digit on an Arabic screen is the defect this covers');
  });

  test('the same figure is Latin when the app is drawing English', () {
    Numerals.setLanguageCode('en');
    final figure = formatAmount(1234.5, 'EGP');
    expect(figure.contains('1,234.50'), isTrue, reason: 'got "$figure"');
    expect(figure.indexOf('1'), lessThan(figure.indexOf('EGP')),
        reason: 'English puts the figure first: "$figure"');
    expect(_eastern.hasMatch(figure), isFalse);
  });

  test('a negative figure keeps its sign in front of the digits', () {
    Numerals.setLanguageCode('ar');
    final figure = formatAmount(-1234.5, 'EGP');
    // The sign and the figure are one left-to-right run inside a bidi
    // isolate, so the minus stays in front of the digits on an Arabic line.
    // The app draws a true minus sign, not a hyphen.
    expect(figure.contains('−١,٢٣٤.٥٠'), isTrue, reason: 'got "$figure"');
    expect(figure.indexOf('−'), lessThan(figure.indexOf('١')),
        reason: 'the minus drifted behind the digits: "$figure"');
  });

  testWidgets('an Arabic screen draws the figure in Arabic-Indic digits',
      (tester) async {
    Numerals.setLanguageCode('ar');
    final figure = formatAmount(1234.5, 'EGP');
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Center(child: Text(figure))),
    ));
    expect(find.text(figure), findsOneWidget);
    expect(find.textContaining(_eastern), findsOneWidget);
    expect(find.textContaining(_latin), findsNothing,
        reason: 'the figure reached the screen with a Latin digit in it');
  });
}
