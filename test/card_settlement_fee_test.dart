// The bank's charge for paying a credit card from an account.
//
// The payment is a transfer, and a transfer owns its fee: one row inside the
// payment, in the extra-fees category, charged to the account that paid it.
// Money out, so the funding account carries the payment and the charge.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/providers/app_provider.dart';

import 'support/publish_ledger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'en'}),
    });
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('a fee on a card payment is a row inside it, on the paying account',
      () async {
    final app = await seedPublishLedger();
    final card = app.accountById('acc_card')!;
    final from = app.accountById('acc_cib')!;
    final fromBefore = from.balance;
    // A credit card carries its debt as a negative balance, so paying it moves
    // the figure up by the bill.
    final cardBefore = card.balance;

    await app.settleCreditCard(
      cardAccount: card,
      fromAccount: from,
      amount: 500,
      feeAmount: 7.5,
    );

    // A transfer's fee links to the transfer group rather than to one leg, so
    // it is found by its category, and the link is what makes it part of the
    // payment rather than a row of its own.
    final fee = app.transactions
        .firstWhere((t) => t.categoryId == 'sys_transfer_fee');

    expect(fee.amount, 7.5);
    expect(fee.feeGroupId, isNotNull,
        reason: 'the fee belongs to the payment it was charged with');
    expect(fee.categoryId, 'sys_transfer_fee');
    expect(fee.accountId, 'acc_cib',
        reason: 'the charge leaves the account that paid the bill');
    expect(app.accountById('acc_cib')!.balance - fromBefore, closeTo(-507.5, 0.01),
        reason: 'money out, so the payment and its fee both leave');
    expect(app.accountById('acc_card')!.balance - cardBefore, closeTo(500, 0.01),
        reason: 'the card is settled for the bill, not for the bill plus the '
            'bank charge');
  });
}
