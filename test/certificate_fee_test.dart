// The bank's charge for buying a certificate.
//
// The deposit is money out, so the charge rides inside it: the principal keeps
// the amount he invested, and the fee is a row under it, in the extra-fees
// category, charged to the account that paid.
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

  test('a fee on a certificate deposit is a row inside it', () async {
    final app = await seedPublishLedger();
    final before = app.accountById('acc_cib')!.balance;
    final cert = Certificate(
      id: 'cert_1',
      name: '18 month',
      amount: 10000,
      currency: 'EGP',
      startDate: DateTime(2026, 12, 24),
      endDate: DateTime(2028, 6, 24),
      interestRate: 22,
      collectionType: 'monthly',
      collectionDay: 1,
      customPayoutAmount: 0,
      accountId: 'acc_cib',
      reminderEnabled: false,
      reminderTime: '09:00',
      reminderEarlyEnabled: false,
      notes: '',
      createdAt: DateTime(2026, 12, 24),
    );

    await app.addCertificate(cert, feeAmount: 40, feeAccountId: 'acc_cib');

    final principal = app.transactions.firstWhere(
        (t) => t.description.startsWith('Certificate Principal:'));
    final fee = app.transactions
        .firstWhere((t) => t.categoryId == 'sys_transfer_fee');

    expect(principal.amount, 10000,
        reason: 'the principal is what he invested, not what it cost him');
    expect(fee.amount, 40);
    expect(fee.feeGroupId, AppProvider.xfeeGroupIdFor(principal.id),
        reason: 'the fee belongs to the deposit it was charged with');
    expect(before - app.accountById('acc_cib')!.balance, closeTo(10040, 0.01),
        reason: 'money out, so the deposit and its charge both leave');
  });

  test('editing the certificate keeps the charge it already carried', () async {
    final app = await seedPublishLedger();
    final cert = Certificate(
      id: 'cert_2',
      name: '12 month',
      amount: 8000,
      currency: 'EGP',
      startDate: DateTime(2026, 12, 24),
      endDate: DateTime(2027, 12, 24),
      interestRate: 20,
      collectionType: 'monthly',
      collectionDay: 1,
      customPayoutAmount: 0,
      accountId: 'acc_cib',
      reminderEnabled: false,
      reminderTime: '09:00',
      reminderEarlyEnabled: false,
      notes: '',
      createdAt: DateTime(2026, 12, 24),
    );
    await app.addCertificate(cert, feeAmount: 40, feeAccountId: 'acc_cib');

    // Correcting the amount rewrites the deposit, and the rewrite deletes the
    // fee row unless the charge is handed back with it.
    final stored = app.certificates.firstWhere((c) => c.id == cert.id);
    await app.updateCertificate(stored.copyWith(amount: 9000));

    final principal = app.transactions.firstWhere(
        (t) => t.description.startsWith('Certificate Principal:'));
    final fees = app.transactions
        .where((t) => t.categoryId == 'sys_transfer_fee')
        .toList();

    expect(principal.amount, 9000, reason: 'the correction landed');
    expect(fees, hasLength(1),
        reason: 'the charge survives the edit; it used to be deleted and the '
            'money put back with no chip to restore it');
    expect(fees.first.amount, 40);
    expect(fees.first.accountId, 'acc_cib');
    expect(fees.first.feeGroupId, AppProvider.xfeeGroupIdFor(principal.id),
        reason: 'the charge still belongs to the deposit it was taken with');
  });

  test('a charge added on an edit with nothing else changed is written',
      () async {
    final app = await seedPublishLedger();
    final cert = Certificate(
      id: 'cert_3',
      name: '9 month',
      amount: 5000,
      currency: 'EGP',
      startDate: DateTime(2026, 12, 24),
      endDate: DateTime(2027, 9, 24),
      interestRate: 18,
      collectionType: 'monthly',
      collectionDay: 1,
      customPayoutAmount: 0,
      accountId: 'acc_cib',
      reminderEnabled: false,
      reminderTime: '09:00',
      reminderEarlyEnabled: false,
      notes: '',
      createdAt: DateTime(2026, 12, 24),
    );
    await app.addCertificate(cert);
    final stored = app.certificates.firstWhere((c) => c.id == cert.id);

    // The fee-only path: the amount and the account are untouched, so a
    // rewrite that keys off those alone skips the deposit and drops the charge
    // he just typed, with nothing on screen to say so.
    await app.updateCertificate(stored,
        feeAmount: 40, feeAccountId: 'acc_cib');

    final principal = app.transactions.firstWhere(
        (t) => t.description.startsWith('Certificate Principal:'));
    final fees = app.transactions
        .where((t) => t.categoryId == 'sys_transfer_fee')
        .toList();

    expect(principal.amount, 5000, reason: 'the deposit is unchanged');
    expect(fees, hasLength(1),
        reason: 'the charge added on the edit is recorded, not dropped');
    expect(fees.first.amount, 40);
    expect(fees.first.accountId, 'acc_cib');
    expect(fees.first.feeGroupId, AppProvider.xfeeGroupIdFor(principal.id));
  });
}
