import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  Account mkAcc(String id) => Account(
        id: id,
        name: id,
        type: 'bank',
        balance: 0,
        currency: 'USD',
        colorValue: 0xFF1976D2,
        createdAt: DateTime(2026, 1, 1),
      );

  AppTransaction mkTx(String id, String accountId,
          {String? transferGroupId, String? feeGroupId}) =>
      AppTransaction(
        id: id,
        type: 'expense',
        amount: 10,
        description: id,
        accountId: accountId,
        categoryId: 'cat',
        date: DateTime(2026, 3, 10),
        transferGroupId: transferGroupId,
        feeGroupId: feeGroupId,
      );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('F-21: account cascade removes splits, fees and transfer legs',
      () async {
    await db.insertAccount(mkAcc('a'));
    await db.insertAccount(mkAcc('b'));
    // Transfer a -> b with a fee on b, plus an account-split tx on a.
    await db.insertTransaction(mkTx('t1', 'a', transferGroupId: 'g1'));
    await db.insertTransaction(mkTx('t2', 'b', transferGroupId: 'g1'));
    await db.insertTransaction(mkTx('fee1', 'b', feeGroupId: 'xfee:t1'));
    await db.insertTransaction(mkTx('t3', 'a'));
    await db.saveTransactionSplits('t3', [
      TransactionSplit(
          id: 's1', transactionId: 't3', categoryId: 'cat', amount: 10),
    ]);
    await db.insertMap('transaction_account_splits', {
      'id': 'as1',
      'transaction_id': 't3',
      'account_id': 'a',
      'amount': 10.0,
    });

    await db.deleteAccountCascade('a');

    final txs = await db.getTransactions();
    expect(txs, isEmpty,
        reason: 'transfer leg and fee on the other account go too');
    expect(await db.getAllSplits(), isEmpty);
    expect(await db.getAllAccountSplits(), isEmpty);
    expect((await db.getAccounts()).map((x) => x.id), ['b']);
  });

  test('F-21: deleting a lended person removes their payment rows', () async {
    await db.insertLendedPerson(LendedPerson(
        id: 'p1', name: 'Person', colorValue: 0xFF123456));
    await db.insertLended(LendedMoney(
      id: 'l1',
      personId: 'p1',
      amount: 100,
      type: 'lent',
      date: DateTime(2026, 2, 1),
    ));
    await db.insertLendedPayment(LendedPayment(
        id: 'lp1', lendedId: 'l1', amount: 40, date: DateTime(2026, 2, 5)));

    await db.deleteLendedPerson('p1');

    expect(await db.getLended(), isEmpty);
    expect(await db.getLendedPayments(), isEmpty);
    expect(await db.getLendedPeople(), isEmpty);
  });
}
