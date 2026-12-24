// The fee on a gam3ya payout: money in, so the charge comes off what arrived.
//
// The payout still reads as the money that came in - the bank's charge is a
// row inside it, not a smaller payout, so the circle's own figure does not
// move and the ledger explains the difference.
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

  Gam3ya circle() => Gam3ya(
        id: 'g1',
        name: 'Family circle',
        monthlyAmount: 1000,
        durationMonths: 6,
        startDate: DateTime(2026, 1, 1),
        accountId: 'acc_cib',
        currency: 'EGP',
        memberCount: 6,
      );

  test('a fee on a payout is a row inside it, and the account nets the charge',
      () async {
    final app = await seedPublishLedger();
    final g = circle();
    await app.addGam3ya(g);
    final before = app.accountById('acc_cib')!.balance;

    await app.receiveGam3yaPayout(g,
        accountId: 'acc_cib',
        date: DateTime(2026, 12, 24),
        feeAmount: 25,
        feeAccountId: 'acc_cib');

    final payout = app.transactions.firstWhere(
        (t) => t.categoryId == 'sys_gam3ya_payout' && t.feeGroupId == null);
    final fee = app.transactions.firstWhere(
        (t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(payout.id));

    expect(payout.amount, g.payoutAmount,
        reason: 'the payout is what arrived, not what arrived minus the charge');
    expect(fee.amount, 25);
    expect(fee.categoryId, 'sys_transfer_fee');
    expect(app.accountById('acc_cib')!.balance - before, closeTo(5975, 0.01),
        reason: 'money in, so the charge comes off what arrived');
  });

  test('editing the payout keeps its fee instead of deleting it', () async {
    final app = await seedPublishLedger();
    final g = circle();
    await app.addGam3ya(g);
    await app.receiveGam3yaPayout(g,
        accountId: 'acc_cib',
        date: DateTime(2026, 12, 24),
        feeAmount: 25,
        feeAccountId: 'acc_cib');

    // The edit replaces the payout's transaction, and the fee row goes with the
    // old one, so the fee has to be handed to the new payout.
    await app.editGam3yaPayout(app.gam3yas.first,
        accountId: 'acc_cib',
        date: DateTime(2026, 12, 25),
        amount: 6000,
        feeAmount: 25,
        feeAccountId: 'acc_cib');

    final payout = app.transactions.firstWhere(
        (t) => t.categoryId == 'sys_gam3ya_payout' && t.feeGroupId == null);
    expect(
        app.transactions.where(
            (t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(payout.id)),
        hasLength(1),
        reason: 'the edited payout still carries exactly one fee');
  });
}
