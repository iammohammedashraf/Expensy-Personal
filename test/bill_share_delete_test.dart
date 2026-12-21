// A bill that has other people's parts could not be deleted at all.
//
// A bill share names its bill in `bill_shares.transaction_id`, a column that
// takes no empty value, and the delete used to try to blank that link before
// removing the bill. SQLite refused the statement (NOT NULL constraint), the
// delete rolled back, and every bill with a share line stayed on the ledger
// forever. The shares now go with the bill, in the same transaction, and both
// ways of putting the bill back (the undo bar and the Trash screen) carry the
// share lines with it.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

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
    AppDatabase.setInstanceForTesting(null);
  });

  /// A 100 bill paid in full from the account, with 40 still owed by someone
  /// else: the account carries the full 100 and the 40 sits as a receivable.
  Future<AppProvider> billWithAShare() async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    await app.addTransaction(
      AppTransaction(
        id: 'bill',
        type: 'expense',
        amount: 100,
        description: 'Electricity',
        accountId: 'a1',
        categoryId: app.categories.first.id,
        date: DateTime.now(),
      ),
      shares: const [
        BillShare(
            id: 'bs1',
            transactionId: 'bill',
            name: 'Baba',
            amount: 40,
            kind: kBillShareOwed),
      ],
    );
    await app.load();
    return app;
  }

  test('a bill with a share line can be deleted, and the money comes back',
      () async {
    final app = await billWithAShare();

    expect(app.billSharesFor('bill'), hasLength(1),
        reason: 'the bill carries the part someone else owes');
    expect(app.accountById('a1')!.balance, 900);
    expect(app.lended, hasLength(1));

    // This is the call that used to throw.
    await app.deleteTransaction('bill');
    await app.load();

    expect(app.transactions.where((t) => t.id == 'bill'), isEmpty,
        reason: 'the bill is gone');
    expect(await db.getAllBillShares(), isEmpty,
        reason: 'the share goes with the bill it was filed under');
    expect(app.lended, isEmpty, reason: 'the receivable it wrote goes too');
    expect(app.accountById('a1')!.balance, 1000,
        reason: 'the full 100 comes back to the account');
    expect(
        (await db.orphanCensus())['bill_shares.transaction_id -> transactions.id'],
        isNull);
  });

  test('undoing the delete brings the share and the receivable back', () async {
    final app = await billWithAShare();

    final undo = await app.deleteTransactionWithUndo('bill');
    expect(await db.getAllBillShares(), isEmpty,
        reason: 'the delete itself went through');

    await undo();
    await app.load();

    expect(app.transactions.where((t) => t.id == 'bill'), hasLength(1));
    expect(app.billSharesFor('bill'), hasLength(1),
        reason: 'the share line comes back with the bill');
    expect(app.lended, hasLength(1),
        reason: 'so does the receivable the owed part wrote');
    expect(app.accountById('a1')!.balance, 900,
        reason: 'one bill, debited once');
  });

  test('the store itself deletes a share with its bill', () async {
    // The narrow guard: the statement that used to raise, on its own.
    await db.insertTransaction(AppTransaction(
      id: 'bill2',
      type: 'expense',
      amount: 10,
      description: 'Water',
      accountId: 'gone_account',
      categoryId: 'gone_category',
      date: DateTime.now(),
    ));
    await db.insertBillShare(const BillShare(
        id: 'bs2',
        transactionId: 'bill2',
        name: 'Mohand',
        amount: 5,
        kind: kBillShareOwed));

    await db.deleteTransaction('bill2');

    expect(await db.getAllBillShares(), isEmpty);
    final rows = await db.getTransactions();
    expect(rows.where((t) => t.id == 'bill2'), isEmpty);
  });
}
