// The Save button's label has to be readable on the surface it sits on.
//
// It was not, once. The button's fill went from a slab of the record's own
// colour to the dark surface, with the colour kept on its edge, and the
// default label ink stayed the old dark one: a Save that was there, tappable
// and invisible. Nothing caught it, because a widget test that looks for the
// button by key finds it whether or not anyone can read it.
//
// So this file walks the (fill, ink) pairs the app actually passes through
// EmberSaveButton, draws each one, reads the colour the label is really
// painted in, and holds it to the 3:1 contrast floor against the surface. The
// rule lives here rather than inside the button: a form that passes ink too
// dark for the surface should fail a test, not be silently corrected into a
// different design.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/theme/ember.dart';

/// One call site's pair, and the file it comes from, so a failure names the
/// form to open rather than a colour.
class _Pair {
  final String where;
  final Color fill;
  final Color ink;
  const _Pair(this.where, this.fill, this.ink);
}

/// Every pair the app passes today. `add_transaction_screen.dart`'s non
/// transfer branch is the one that used to pass [Ember.saveText] here; it is
/// being changed to the light ink in the same PR this test lands with, so the
/// list carries the pair it is meant to have, not the one it had.
const List<_Pair> _pairs = [
  _Pair('entry_card default', Ember.saveExpense, Ember.text),
  _Pair('person and record forms', Ember.saveIncome, Ember.text),
  _Pair('preset_sheet', Ember.saveTransfer, Colors.white),
  _Pair('payment_sheets', Ember.income, Colors.white),
  _Pair('entry_fee_sheet', Ember.accent, Colors.white),
  _Pair('credit_card_settlement_sheet', Ember.transfer, Colors.white),
  _Pair('card_instalments_section', Ember.transfer, Colors.white),
  _Pair('recurring_screen', Ember.saveIncome, Colors.white),
  _Pair('gam3ya_screen', Ember.saveIncome, Ember.text),
  _Pair('accounts_screen', Ember.accent, Colors.white),
  _Pair('add_transaction_screen transfer', Ember.saveTransfer,
      Color(0xFFF6F5FF)),
  _Pair('add_transaction_screen save', Ember.saveExpense, Ember.text),
  _Pair('debt payment view (close)', Ember.muted, Ember.text),
];

/// WCAG relative luminance.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) * ((v + 0.055) / 1.055);
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('every Save pair the app passes clears 3:1 on the button surface', () {
    for (final p in _pairs) {
      final ratio = _contrast(p.ink, Ember.surface);
      expect(ratio, greaterThanOrEqualTo(3.0),
          reason: '${p.where}: a label in ${p.ink} on ${Ember.surface} reads at '
              '${ratio.toStringAsFixed(2)}:1. The fill is the dark surface now, '
              'so the ink has to be light: pass Ember.text, or a white.');
    }
  });

  test('the ink this round removed is the ink the rule rejects', () {
    // The default used to be Ember.saveText on a coral fill, which read fine.
    // On the dark fill it does not, which is why the default moved; if someone
    // moves it back, this is the test that says why they cannot.
    final ratio = _contrast(Ember.saveText, Ember.surface);
    expect(ratio, lessThan(3.0),
        reason: 'Ember.saveText on the dark surface now reads '
            '${ratio.toStringAsFixed(2)}:1. If this passes the floor, the '
            'reason the default changed has gone and this test should be '
            'rewritten, not deleted.');
  });

  for (final p in _pairs) {
    testWidgets('the label is painted in the ink it was given: ${p.where}',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          backgroundColor: Ember.bg,
          body: Center(
            child: EmberSaveButton(
              label: 'Save',
              color: p.fill,
              labelColor: p.ink,
              onPressed: () {},
            ),
          ),
        ),
      ));
      final text = tester.widget<Text>(find.text('Save'));
      expect(text.style?.color, p.ink,
          reason: '${p.where} passes ${p.ink} and the button painted '
              '${text.style?.color}: the label colour is a knob that has to be '
              'wired to the paint, or every call site that sets it is lying.');
    });
  }
}
