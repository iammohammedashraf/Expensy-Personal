// One separator pair, shown at both sizes it is drawn at.
//
// The ledger row and the entry card looked like they disagreed about the
// thousands and decimal marks. They do not: both write U+002C and U+002E, the
// pair D-001 settled on. What differs is the size the same characters are
// drawn at, and a frame that puts them side by side is the only thing that
// shows it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';
import 'support/frame_locale.dart';

void main() {
  testWidgets('the same separators on the row and on the card', (tester) async {
    await loadTestFonts();
    useFrameLocale('en', arabicDigits: true);
    final row = signedAmount(-1840, 'EGP', '-');
    final card = formatAmount(1455, 'EGP');
    // The characters, so the frame cannot be read as two different rules.
    expect(row.contains('\u002c') || row.contains('\u002e'), isTrue);
    expect(row.contains('\u066c'), isFalse,
        reason: 'the row must not carry the Arabic thousands mark');
    expect(row.contains('\u066b'), isFalse,
        reason: 'the row must not carry the Arabic decimal mark');
    expect(card.contains('\u066c'), isFalse);
    expect(card.contains('\u066b'), isFalse);

    await tester.pumpWidget(MaterialApp(
      theme: testTheme(),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: RepaintBoundary(
          key: shotKey,
          child: Scaffold(
            backgroundColor: Ember.bg,
            body: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('the row, as the ledger draws it',
                      style: TextStyle(fontSize: 9, color: Ember.muted)),
                  EmberMoney(row, size: 13.5),
                  const SizedBox(height: 10),
                  const Text('the same row figure at the card\'s size',
                      style: TextStyle(fontSize: 9, color: Ember.muted)),
                  EmberMoney(row, size: 40),
                  const SizedBox(height: 18),
                  const Text('the card, as the entry form draws it',
                      style: TextStyle(fontSize: 9, color: Ember.muted)),
                  EmberAmountDisplay(
                    text: '1,455.00',
                    currency: Numerals.currency('EGP'),
                    accent: Ember.income,
                    size: 40,
                    variant: EmberMoneyVariant.hero,
                  ),
                  const SizedBox(height: 10),
                  const Text('the same card figure at the row\'s size',
                      style: TextStyle(fontSize: 9, color: Ember.muted)),
                  EmberAmountDisplay(
                    text: '1,455.00',
                    currency: Numerals.currency('EGP'),
                    accent: Ember.income,
                    size: 13.5,
                  ),
                  const SizedBox(height: 6),
                  Text(card, style: const TextStyle(fontSize: 9, color: Ember.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
    await settle(tester);
    await captureFrame(tester, 'money-separators-ar');
  });
}
