import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/aggregations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider provider;

  Account mkAcc(String id, double balance) => Account(
        id: id,
        name: id,
        type: 'bank',
        balance: balance,
        currency: 'USD',
        colorValue: 0xFF1976D2,
        createdAt: DateTime(2026, 1, 1),
      );

  AppTransaction mkTx(String id, String accountId, double amount,
          {String type = 'expense'}) =>
      AppTransaction(
        id: id,
        type: type,
        amount: amount,
        description: 'Test $id',
        accountId: accountId,
        categoryId: 'cat_food',
        date: DateTime(2026, 3, 10),
      );

  Future<AppTransaction> addSplitTx() async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx, accountSplits: [
      AccountSplit(
          id: 's1', transactionId: 't1', accountId: 'acc_a', amount: 200),
      AccountSplit(
          id: 's2', transactionId: 't1', accountId: 'acc_b', amount: 100),
    ]);
    return tx;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();

    final accs = [mkAcc('acc_a', 1000), mkAcc('acc_b', 500)];
    for (final a in accs) {
      await db.insertAccount(a);
    }
    provider.accounts = accs;
    provider.categories = [
      AppCategory(
          id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0xFF000000),
    ];
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('split tx touches each paying account with only its own share', () async {
    final tx = await addSplitTx();

    expect(provider.txTouchesAccount(tx, 'acc_a'), isTrue);
    expect(provider.txTouchesAccount(tx, 'acc_b'), isTrue);
    expect(provider.txTouchesAccount(tx, 'acc_missing'), isFalse);

    expect(provider.txShareForAccount(tx, 'acc_a'), 200);
    expect(provider.txShareForAccount(tx, 'acc_b'), 100);
    expect(provider.txShareForAccount(tx, 'acc_missing'), 0);
  });

  test('account transaction list and totals use split shares', () async {
    await addSplitTx();

    expect(provider.getAccountTransactions('acc_b').map((t) => t.id),
        contains('t1'));
    // The whole 300 used to be reported against acc_a; now only its part.
    expect(provider.getAccountExpense('acc_a'), 200);
    expect(provider.getAccountExpense('acc_b'), 100);
  });

  test('non-split tx keeps the full amount for its account', () async {
    final tx = mkTx('t2', 'acc_a', 50, type: 'income');
    await provider.addTransaction(tx);

    expect(provider.txTouchesAccount(tx, 'acc_a'), isTrue);
    expect(provider.txShareForAccount(tx, 'acc_a'), 50);
    expect(provider.getAccountIncome('acc_a'), 50);
  });

  test('periodTotals with an account filter counts only the share', () async {
    await addSplitTx();
    final totals = FinancialAggregations.periodTotals(
      provider.transactions,
      accountId: 'acc_b',
      touchesAccount: provider.txTouchesAccount,
      accountShare: provider.txShareForAccount,
    );
    expect(totals.expense, 100);
    expect(totals.count, 1);
  });

  test('categoryTotals prorates category splits by the account share',
      () async {
    // Category-split transaction (200 food + 100 other) paid from two
    // accounts (150 acc_a + 150 acc_b): acc_b owns half of every bucket.
    provider.categories.add(AppCategory(
        id: 'cat_other',
        name: 'Other',
        type: 'expense',
        colorValue: 0xFF111111));
    final tx = mkTx('t3', 'acc_a', 300);
    await provider.addTransaction(tx, splits: [
      TransactionSplit(
          id: 'cs1', transactionId: 't3', categoryId: 'cat_food', amount: 200),
      TransactionSplit(
          id: 'cs2', transactionId: 't3', categoryId: 'cat_other', amount: 100),
    ], accountSplits: [
      AccountSplit(
          id: 'as1', transactionId: 't3', accountId: 'acc_a', amount: 150),
      AccountSplit(
          id: 'as2', transactionId: 't3', accountId: 'acc_b', amount: 150),
    ]);

    final totals = FinancialAggregations.categoryTotals(
      provider.transactions,
      type: 'expense',
      accountId: 'acc_b',
      touchesAccount: provider.txTouchesAccount,
      accountShare: provider.txShareForAccount,
      getSplits: (id) => provider.getSplits(id),
    );
    expect(totals['cat_food'], 100);
    expect(totals['cat_other'], 50);
  });
}
