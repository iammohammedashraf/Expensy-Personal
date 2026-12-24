// test/bank_pairing_test.dart
//
// His rule, in code: money leaving one of his accounts and money arriving in
// another, for the same amount, inside the gap, is one transfer. And the case
// he added: a near match goes to him, marked, not decided.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/services/bank_message_parser.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<AppProvider> seeded({int gap = 180}) async {
    final app = AppProvider();
    await app.load();
    app.settings.bankTransferGapMinutes = gap;
    await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB Current',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
      cardNumberLast4: '1234',
    ));
    await app.addAccount(Account(
      id: 'acc_fawry',
      name: 'Fawry+',
      type: 'wallet',
      balance: 300,
      currency: 'EGP',
      colorValue: 0xFF00897B,
      cardNumberLast4: '5555',
    ));
    await app.load();
    app.settings.bankTransferGapMinutes = gap;
    return app;
  }

  Future<void> store(AppProvider app, String id, String body, DateTime at) async {
    final parse = BankMessageParser.read(body, receivedAt: at);
    await db.customStatement(
      'INSERT INTO bank_messages '
      '(id, sender, body, received_at, stored_at, state, parse_json) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        'CIB',
        body,
        at.toIso8601String(),
        at.toIso8601String(),
        'pending',
        jsonEncode(parse.toJson()),
      ],
    );
    await app.loadBankMessages();
  }

  test('25 out of CIB and 25 into Fawry is one transfer, as he described',
      () async {
    final app = await seeded();
    await store(app, 'sms:out',
        'CIB: Purchase of EGP 25.00 on card ending 1234 on 23/12 10:05',
        DateTime(2026, 12, 23, 10, 5));
    await store(app, 'sms:in',
        'Payment received of EGP 25.00 on card ending 5555 on 23/12 10:40',
        DateTime(2026, 12, 23, 10, 40));

    final pairs = app.pendingTransferPairs;

    expect(pairs.length, 1);
    expect(pairs.first.from.id, 'acc_cib');
    expect(pairs.first.to.id, 'acc_fawry');
    expect(pairs.first.amount, 25.00);

    final outcome = await app.decideTransferPair(pairs.first, accept: true);

    expect(outcome, BankDecision.transferWritten);
    final legs =
        app.transactions.where((t) => t.categoryId == 'sys_transfer').toList();
    expect(legs.length, 2);
    expect(legs.map((t) => t.accountId).toSet(), {'acc_cib', 'acc_fawry'});
    // Both messages are settled by the one decision.
    expect(app.bankMessages.every((m) => m.isAccepted), isTrue);
  });

  test('the same two legs beyond the gap are not paired', () async {
    final app = await seeded(gap: 180);
    await store(app, 'sms:out',
        'CIB: Purchase of EGP 25.00 on card ending 1234 on 23/12 08:00',
        DateTime(2026, 12, 23, 8, 0));
    await store(app, 'sms:in',
        'Payment received of EGP 25.00 on card ending 5555 on 23/12 14:00',
        DateTime(2026, 12, 23, 14, 0));

    expect(app.pendingTransferPairs, isEmpty);
  });

  test('a wider gap pairs them', () async {
    final app = await seeded(gap: 720);
    await store(app, 'sms:out',
        'CIB: Purchase of EGP 25.00 on card ending 1234 on 23/12 08:00',
        DateTime(2026, 12, 23, 8, 0));
    await store(app, 'sms:in',
        'Payment received of EGP 25.00 on card ending 5555 on 23/12 14:00',
        DateTime(2026, 12, 23, 14, 0));

    expect(app.pendingTransferPairs.length, 1);
  });

  test('money out and in on the same account is not a transfer', () async {
    final app = await seeded();
    await store(app, 'sms:out',
        'CIB: Purchase of EGP 25.00 on card ending 1234 on 23/12 10:05',
        DateTime(2026, 12, 23, 10, 5));
    await store(app, 'sms:in',
        'Payment received of EGP 25.00 on card ending 1234 on 23/12 10:40',
        DateTime(2026, 12, 23, 10, 40));

    expect(app.pendingTransferPairs, isEmpty);
  });

  test('a near match is a probable transfer, and it is his to confirm',
      () async {
    final app = await seeded();
    await store(app, 'sms:out',
        'CIB: Purchase of EGP 25.00 on card ending 1234 on 23/12 10:05',
        DateTime(2026, 12, 23, 10, 5));
    await store(app, 'sms:in',
        'Payment received of EGP 24.00 on card ending 5555 on 23/12 10:40',
        DateTime(2026, 12, 23, 10, 40));

    expect(app.pendingTransferPairs, isEmpty,
        reason: 'a difference of a pound is not the same amount');
    final probable = app.probableTransferPairs;
    expect(probable.length, 1);
    expect(probable.first.probableFee, 1.00);
    expect(app.transactions, isEmpty,
        reason: 'nothing is decided before he confirms it');

    final outcome = await app.decideTransferPair(probable.first, accept: true);
    expect(outcome, BankDecision.transferWritten);
    final fee = app.transactions
        .where((t) => t.categoryId == 'sys_transfer_fee')
        .toList();
    expect(fee.length, 1);
    expect(fee.first.amount, 1.00, reason: 'the difference is the fee');
  });

  test('the near-match window has a floor, so a small transfer surfaces',
      () async {
    final app = await seeded();
    // 25 out, 20 in: a five-pound fee on a twenty-five pound transfer is 20%,
    // and a percentage alone would hide it.
    await store(app, 'sms:out',
        'CIB: Purchase of EGP 25.00 on card ending 1234 on 23/12 10:05',
        DateTime(2026, 12, 23, 10, 5));
    await store(app, 'sms:in',
        'Payment received of EGP 20.00 on card ending 5555 on 23/12 10:40',
        DateTime(2026, 12, 23, 10, 40));

    final probable = app.probableTransferPairs;
    expect(probable.length, 1);
    expect(probable.first.probableFee, 5.00);
  });

  test('a difference beyond the window is not offered', () async {
    final app = await seeded();
    // 200 out and 100 in is a difference of 100, which is neither 5% of 200
    // nor inside the 25 floor.
    await store(app, 'sms:out',
        'CIB: Purchase of EGP 200.00 on card ending 1234 on 23/12 10:05',
        DateTime(2026, 12, 23, 10, 5));
    await store(app, 'sms:in',
        'Payment received of EGP 100.00 on card ending 5555 on 23/12 10:40',
        DateTime(2026, 12, 23, 10, 40));

    expect(app.probableTransferPairs, isEmpty);
  });

  test('a pair is never half written when rejected', () async {
    final app = await seeded();
    await store(app, 'sms:out',
        'CIB: Purchase of EGP 25.00 on card ending 1234 on 23/12 10:05',
        DateTime(2026, 12, 23, 10, 5));
    await store(app, 'sms:in',
        'Payment received of EGP 25.00 on card ending 5555 on 23/12 10:40',
        DateTime(2026, 12, 23, 10, 40));
    final pair = app.pendingTransferPairs.first;

    final outcome = await app.decideTransferPair(pair, accept: false);

    expect(outcome, BankDecision.rejected);
    expect(app.transactions, isEmpty);
    expect(app.bankMessages.every((m) => m.isRejected), isTrue);
  });
}
