// One figure, one name. The card page used to print two different numbers and
// call both of them "Available": the issuer's room (limit minus posted debt)
// and what is left once the instalments already committed are set aside. The
// issuer's figure is "Credit available" now, and "Available" means the second.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('the two card figures are named differently, in both languages', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      final l10n = lookupAppLocalizations(locale);
      expect(l10n.creditCard_availableCredit,
          isNot(l10n.creditCard_availableAfterInstalments),
          reason: 'two numbers on one panel cannot share one name ($locale)');
      expect(l10n.accounts_cardsAvailableLabel, l10n.creditCard_availableCredit,
          reason: 'the cards header names the same figure the same way');
    }
  });

  test('the instalment tile names the month it is showing', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(l10n.card_instalmentsDueInMonth('January 2027'),
        contains('January 2027'),
        reason: '"Due this month" over a month that is not this one');
  });

  test('a picker shows what is left after the instalments, not the limit', () {
    final app = AppProvider();
    final card = Account(
      id: 'cc',
      name: 'Fawry Credit Card',
      type: 'credit',
      balance: 0,
      creditLimit: 5000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    );
    app.accounts = [card];
    app.recurring = [
      RecurringPayment(
        id: 'p1',
        name: 'TNT H7 Mirror',
        accountId: 'cc',
        categoryId: 'c1',
        amount: 200.98,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 11, 1),
        nextDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 1, 1),
        paidPayments: 2,
        recurringType: 'installment',
      ),
    ];

    final committed = app.cardCommitment('cc').stillToBeBilled;
    expect(committed, closeTo(200.98, 0.01));
    expect(app.getPickerDisplayBalance(card),
        closeTo(card.availableCredit! - committed, 0.01),
        reason: 'the picker asks what is left, not what the limit is');
    expect(app.getPickerDisplayBalance(card), closeTo(4799.02, 0.01));
  });
}
