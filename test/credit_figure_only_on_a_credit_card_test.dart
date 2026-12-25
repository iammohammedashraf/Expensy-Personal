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

    test('a paylater card is not a credit card, whatever limit it carries', () {
      // Fawry+ is money owed to a shop, not room a bank gave him. Even with a
      // limit typed against it, there is no credit figure to show.
      final withLimit = _acc(type: 'paylater', balance: -2000, creditLimit: 10000);
      expect(withLimit.isPaylater, isTrue);
      expect(withLimit.showsCreditAvailable, isFalse);

      final withoutLimit = _acc(type: 'paylater', balance: -2000);
      expect(withoutLimit.showsCreditAvailable, isFalse);
    });

    test('a credit card with no limit has no figure, and none is invented', () {
      final acc = _acc(type: 'credit', balance: -2000);
      expect(acc.showsCreditAvailable, isFalse);
      // This is the fault the frame showed: it used to answer -2000 here, and
      // the card page printed it under "Credit available".
      expect(acc.availableCredit, isNull);
    });

    test('every other kind of account is out, limit or no limit', () {
      // The getter is a limit calculation and says nothing about the kind of
      // account; showsCreditAvailable is the rule, and it is false for all of
      // these, so no screen can print a figure for them.
      for (final type in ['bank', 'cash', 'savings', 'wallet', 'gold']) {
        expect(_acc(type: type, balance: 500, creditLimit: 10000)
            .showsCreditAvailable, isFalse, reason: type);
        expect(_acc(type: type, balance: 500).availableCredit, isNull,
            reason: type);
      }
    });
  });
}
