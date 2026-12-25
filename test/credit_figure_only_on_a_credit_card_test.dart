// He installed 1.22.11.4.158 and found a Fawry card showing "Credit available".
// It is not a credit card, and the figure was not even a credit figure: with no
// limit set, availableCredit fell back to the card's balance, so the page
// printed a number about money that meant nothing - and the home total added it
// to the cards it summed.
//
// The rule these tests hold: a credit figure belongs to a credit card that has
// a limit, and to nothing else.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/models/models.dart';

Account _acc({
  required String type,
  double balance = 0,
  double? creditLimit,
}) =>
    Account(
      id: 'acc_$type',
      name: 'Card',
      type: type,
      balance: balance,
      colorValue: 0xFF000000,
      creditLimit: creditLimit,
    );

void main() {
  group('a credit figure belongs to a credit card with a limit', () {
    test('a credit card with a limit has one, and it is the limit less what '
        'it owes', () {
      final acc = _acc(type: 'credit', balance: -2000, creditLimit: 10000);
      expect(acc.showsCreditAvailable, isTrue);
      expect(acc.availableCredit, 8000);
    });

    test('a paylater card with a limit keeps its figure, one without has none',
        () {
      // Fawry+ and Valu are credit facilities in this app: limit, statement
      // day, due day, and their balances count as owed. So the figure stays
      // where there is a limit to report against - and a paylater card with no
      // limit has nothing to show, exactly like a credit card without one.
      final withLimit =
          _acc(type: 'paylater', balance: -2000, creditLimit: 10000);
      expect(withLimit.showsCreditAvailable, isTrue);
      expect(withLimit.availableCredit, 8000);

      final withoutLimit = _acc(type: 'paylater', balance: -2000);
      expect(withoutLimit.showsCreditAvailable, isFalse);
      expect(withoutLimit.availableCredit, isNull);
    });

    test('a credit card with no limit has no figure, and none is invented', () {
      final acc = _acc(type: 'credit', balance: -2000);
      expect(acc.showsCreditAvailable, isFalse);
      // This is the fault the frame showed: it used to answer -2000 here, and
      // the card page printed it under "Credit available".
      expect(acc.availableCredit, isNull);
    });

    test('a non-card account with a limit is out; a card without one is out',
        () {
      // The rule is about the limit, not the kind of account: no limit, no
      // figure. (A bank account is never drawn with a credit figure anyway -
      // no card surface renders it - so the rule does not need to name kinds.)
      for (final type in ['bank', 'cash', 'savings', 'wallet', 'gold']) {
        expect(_acc(type: type, balance: 500).showsCreditAvailable, isFalse,
            reason: type);
        expect(_acc(type: type, balance: 500).availableCredit, isNull,
            reason: type);
      }
    });
  });
}
