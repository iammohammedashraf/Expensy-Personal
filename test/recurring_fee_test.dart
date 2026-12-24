// The extra fee on a recurring payment: where it lands, and what happens when
// there is nowhere to put it.
//
// The fee is not a column and not a transaction of its own - it is a second
// row linked to the payment by `feeGroupId`, in the extra-fees category, and
// the account carries both the payment and the charge. A payment that posts
// nothing (cash, or a plan-side mark) has no account to charge, so it must
// refuse the fee rather than accept it and drop it.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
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

  RecurringPayment plan(String accountId, {double amount = 500}) =>
      RecurringPayment(
        id: 'rec_fee',
        name: 'Internet',
        accountId: accountId,
        categoryId: '',
        amount: amount,
        paymentType: 'expense',
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 1, 24),
        nextDate: DateTime(2026, 12, 24),
        paidPayments: 0,
        reminderEnabled: false,
        reminderTime: '09:00',
        earlyReminderEnabled: false,
        notes: '',
        recurringType: 'subscription',
        autoPayEnabled: false,
        autoPayTime: '09:00',
      );

  test('a fee on a recurring payment is a line inside it, and the account pays both',
      () async {
    final app = await seedPublishLedger();
    final r = plan('acc_cib');
    await app.addRecurring(r);
    final before = app.accountById('acc_cib')!.balance;

    await app.markRecurringPaid(r,
        paidAt: r.nextDate, feeAmount: 12.5, feeAccountId: 'acc_cib');

    final payment = app.transactions.firstWhere(
        (t) => t.recurringId == r.id && t.feeGroupId == null);
    final fee = app.transactions.firstWhere(
        (t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(payment.id));

    expect(fee.amount, 12.5,
        reason: 'the fee is its own row, linked to the payment');
    expect(fee.categoryId, 'sys_transfer_fee',
        reason: 'every fee lands in the extra-fees category, whatever carried '
            'it');
    expect(fee.accountId, 'acc_cib',
        reason: 'the fee is charged to the account it was given');
    expect(before - app.accountById('acc_cib')!.balance, closeTo(512.5, 0.01),
        reason: 'the payment and its fee both leave the account');
  });

  test('a fee with no transaction is refused, not dropped', () async {
    final app = await seedPublishLedger();
    final r = plan('acc_cib');
    await app.addRecurring(r);
    final before = app.accountById('acc_cib')!.balance;

    await expectLater(
      () => app.markRecurringPaid(r,
          paidAt: r.nextDate,
          noTransaction: true,
          feeAmount: 10,
          feeAccountId: 'acc_cib'),
      throwsA(isA<FeeWithoutTransactionException>()),
      reason: 'a cash payment has no account to charge, so the fee has nowhere '
          'to go and accepting it would be a silent drop',
    );
    expect(app.transactions.where((t) => t.recurringId == r.id), isEmpty);
    expect(app.accountById('acc_cib')!.balance, before);
  });

  test('no fee leaves the account with the payment alone', () async {
    final app = await seedPublishLedger();
    final r = plan('acc_cib');
    await app.addRecurring(r);
    final before = app.accountById('acc_cib')!.balance;

    await app.markRecurringPaid(r, paidAt: r.nextDate);

    expect(before - app.accountById('acc_cib')!.balance, closeTo(500, 0.01));
    expect(app.transactions.where((t) => t.feeGroupId != null), isEmpty,
        reason: 'no fee was asked for, so no fee row exists at all - a fee row '
            'carries no recurringId, so it can only be found by its link');
  });
}
