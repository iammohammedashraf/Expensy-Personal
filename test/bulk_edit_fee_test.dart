// Editing a transfer from the bulk edit sheet reaches what the transfer
// actually is: the amount it moved, the fee it carried, and the account that
// fee came out of. The two legs always move together, and a fee that was never
// charged is not invented by an edit.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/utils/transfer_pairs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.addAccount(Account(
        id: 'cash',
        name: 'Cash',
        type: 'cash',
        balance: 500,
        colorValue: 0xFF1565C0));
    await app.addAccount(Account(
        id: 'cib',
        name: 'CIB',
        type: 'bank',
        balance: 20000,
        colorValue: 0xFF2A9D8F));
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('the transfer amount moves both legs, and the fee stays put', () async {
    await app.addTransfer(
        fromId: 'cib',
        toId: 'cash',
        fromAmount: 100,
        feeAmount: 5.5,
        feeAccountId: 'cash',
        date: DateTime(2026, 12, 20, 9, 0));
    final pair = pairTransfers(app.transactions).values.single;

    await app.bulkEditTransactions([pair.out.id], amount: 250);

    final after = pairTransfers(app.transactions).values.single;
    expect(after.out.amount, 250, reason: 'the money out follows the edit');
    expect(after.inn.amount, 250, reason: 'and so does the money in');
    expect(after.feeAmount, 5.5, reason: 'the fee is not the transfer amount');
    expect(after.fee!.accountId, 'cash');
    expect(app.transactions.length, 3);
  });

  test('the fee amount and the fee account change on the fee row alone',
      () async {
    await app.addTransfer(
        fromId: 'cib',
        toId: 'cash',
        fromAmount: 100,
        feeAmount: 5.5,
        feeAccountId: 'cash',
        date: DateTime(2026, 12, 20, 9, 0));
    final pair = pairTransfers(app.transactions).values.single;

    await app.bulkEditTransactions([pair.out.id],
        feeAmount: 7.25, feeAccountId: 'cib');

    final after = pairTransfers(app.transactions).values.single;
    expect(after.feeAmount, 7.25, reason: 'what the fee came to');
    expect(after.fee!.accountId, 'cib', reason: 'the account it came out of');
    expect(after.out.amount, 100, reason: 'the transfer itself is untouched');
    expect(after.inn.amount, 100);
    expect(app.transactions.length, 3, reason: 'still one fee row');
  });

  test('the balances follow the fee when its account changes', () async {
    await app.addTransfer(
        fromId: 'cib',
        toId: 'cash',
        fromAmount: 100,
        feeAmount: 10,
        feeAccountId: 'cash',
        date: DateTime(2026, 12, 20, 9, 0));
    final pair = pairTransfers(app.transactions).values.single;
    final cashBefore = app.accountById('cash')!.balance;
    final cibBefore = app.accountById('cib')!.balance;

    await app.bulkEditTransactions([pair.out.id], feeAccountId: 'cib');

    expect(app.accountById('cash')!.balance, cashBefore + 10,
        reason: 'the fee no longer comes out of cash');
    expect(app.accountById('cib')!.balance, cibBefore - 10,
        reason: 'it comes out of the bank instead');
  });

  test('a transfer with no fee gets none invented by an edit', () async {
    await app.addTransfer(
        fromId: 'cib',
        toId: 'cash',
        fromAmount: 100,
        feeAmount: 0,
        date: DateTime(2026, 12, 20, 9, 0));
    final pair = pairTransfers(app.transactions).values.single;
    expect(pair.fees, isEmpty);

    await app.bulkEditTransactions([pair.out.id],
        feeAmount: 3, feeAccountId: 'cib');

    final after = pairTransfers(app.transactions).values.single;
    expect(after.fees, isEmpty, reason: 'no fee row appears');
    expect(after.out.amount, 100);
    expect(app.transactions.length, 2);
  });
}
