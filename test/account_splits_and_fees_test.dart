import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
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

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();

    final accs = [mkAcc('acc_a', 1000), mkAcc('acc_b', 500), mkAcc('acc_c', 100)];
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

  test('account-split expense debits each account by its part', () async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx, accountSplits: [
      AccountSplit(
          id: 's1', transactionId: 't1', accountId: 'acc_a', amount: 200),
      AccountSplit(
          id: 's2', transactionId: 't1', accountId: 'acc_b', amount: 100),
    ]);

    expect(provider.accountById('acc_a')!.balance, 800);
    expect(provider.accountById('acc_b')!.balance, 400);
    expect(provider.accountById('acc_c')!.balance, 100);
    expect(provider.isAccountSplit('t1'), isTrue);
    expect(provider.getAccountSplits('t1').length, 2);

    // Persisted rows survive a fresh read.
    final rows = await db.getAccountSplitsForTransaction('t1');
    expect(rows.length, 2);
  });

  test('deleting an account-split transaction restores every part', () async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx, accountSplits: [
      AccountSplit(
          id: 's1', transactionId: 't1', accountId: 'acc_a', amount: 200),
      AccountSplit(
          id: 's2', transactionId: 't1', accountId: 'acc_b', amount: 100),
    ]);
    await provider.deleteTransaction('t1');

    expect(provider.accountById('acc_a')!.balance, 1000);
    expect(provider.accountById('acc_b')!.balance, 500);
    expect(provider.isAccountSplit('t1'), isFalse);
    expect(await db.getAccountSplitsForTransaction('t1'), isEmpty);
  });

  test('updating an account-split transaction reverses old parts and applies new',
      () async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx, accountSplits: [
      AccountSplit(
          id: 's1', transactionId: 't1', accountId: 'acc_a', amount: 200),
      AccountSplit(
          id: 's2', transactionId: 't1', accountId: 'acc_b', amount: 100),
    ]);

    final updated = tx.copyWith(amount: 400);
    await provider.updateTransaction(updated, tx, accountSplits: [
      AccountSplit(
          id: 's3', transactionId: 't1', accountId: 'acc_b', amount: 250),
      AccountSplit(
          id: 's4', transactionId: 't1', accountId: 'acc_c', amount: 150),
    ]);

    expect(provider.accountById('acc_a')!.balance, 1000);
    expect(provider.accountById('acc_b')!.balance, 250);
    expect(provider.accountById('acc_c')!.balance, -50);
    final rows = await db.getAccountSplitsForTransaction('t1');
    expect(rows.map((r) => r.id).toSet(), {'s3', 's4'});
  });

  test('undo-delete restores account-split balances and rows', () async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx, accountSplits: [
      AccountSplit(
          id: 's1', transactionId: 't1', accountId: 'acc_a', amount: 200),
      AccountSplit(
          id: 's2', transactionId: 't1', accountId: 'acc_b', amount: 100),
    ]);
    final undo = await provider.deleteTransactionWithUndo('t1');
    expect(provider.accountById('acc_a')!.balance, 1000);
    undo();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(provider.accountById('acc_a')!.balance, 800);
    expect(provider.accountById('acc_b')!.balance, 400);
    expect(provider.isAccountSplit('t1'), isTrue);
  });

  test('extra fee creates a linked expense and debits the chosen account',
      () async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx,
        feeAmount: 25, feeAccountId: 'acc_c');

    expect(provider.accountById('acc_a')!.balance, 700);
    expect(provider.accountById('acc_c')!.balance, 75);
    final fee = provider.transactions
        .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor('t1'))
        .single;
    expect(fee.amount, 25);
    expect(fee.accountId, 'acc_c');
    expect(fee.categoryId, 'sys_transfer_fee');
  });

  test('deleting the parent cascades to the extra fee; undo restores both',
      () async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx, feeAmount: 25, feeAccountId: 'acc_c');

    final undo = await provider.deleteTransactionWithUndo('t1');
    expect(provider.accountById('acc_a')!.balance, 1000);
    expect(provider.accountById('acc_c')!.balance, 100);
    expect(
        provider.transactions
            .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor('t1')),
        isEmpty);

    undo();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(provider.accountById('acc_a')!.balance, 700);
    expect(provider.accountById('acc_c')!.balance, 75);
  });

  test('editing the parent replaces the fee', () async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx, feeAmount: 25, feeAccountId: 'acc_c');

    final updated = tx.copyWith(amount: 350);
    await provider.updateTransaction(updated, tx,
        feeAmount: 10, feeAccountId: 'acc_b');

    expect(provider.accountById('acc_a')!.balance, 650);
    expect(provider.accountById('acc_c')!.balance, 100);
    expect(provider.accountById('acc_b')!.balance, 490);
    final fees = provider.transactions
        .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor('t1'))
        .toList();
    expect(fees.length, 1);
    expect(fees.single.amount, 10);
    expect(fees.single.accountId, 'acc_b');
  });

  test('bulk edit category applies to all selected and skips fee rows',
      () async {
    provider.categories = [
      ...provider.categories,
      AppCategory(
          id: 'cat_fun', name: 'Fun', type: 'expense', colorValue: 0xFF111111),
    ];
    await provider.addTransaction(mkTx('t1', 'acc_a', 100));
    await provider.addTransaction(mkTx('t2', 'acc_a', 200));
    await provider.addTransaction(mkTx('t3', 'acc_a', 50),
        feeAmount: 5, feeAccountId: 'acc_a');

    final changed = await provider.bulkEditTransactions(
      ['t1', 't2', 't3'],
      categoryId: 'cat_fun',
    );
    expect(changed, 3);
    for (final id in ['t1', 't2', 't3']) {
      expect(provider.transactions.singleWhere((t) => t.id == id).categoryId,
          'cat_fun');
    }
    // The fee row keeps its sys_transfer_fee category and link.
    final fee = provider.transactions
        .singleWhere((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor('t3'));
    expect(fee.categoryId, 'sys_transfer_fee');
  });

  test('bulk edit amount updates balances, and a transfer moves as one',
      () async {
    await provider.addTransaction(mkTx('t1', 'acc_a', 100));
    await provider.addTransfer(
        fromId: 'acc_a', toId: 'acc_b', fromAmount: 40,
        date: DateTime(2026, 3, 10));

    final changed =
        await provider.bulkEditTransactions(['t1'], amount: 150);
    expect(changed, 1);
    // 1000 - 100 (t1) - 40 (transfer) - 50 more (t1 raised to 150)
    expect(provider.accountById('acc_a')!.balance, 810);

    // A transfer's amount is the amount it moved: both legs take it, so the
    // pair stays one movement of one figure.
    final transferLegs = provider.transactions
        .where((t) => t.transferGroupId != null)
        .toList();
    final before = {
      for (final a in provider.accounts) a.id: a.balance,
    };
    final changedTransfer = await provider.bulkEditTransactions(
        transferLegs.map((t) => t.id).toList(),
        amount: 999);
    // The two legs are one selection's worth of change: the first selected
    // leg brings the pair with it, and the second finds nothing left to do.
    expect(changedTransfer, 1);
    expect(
        provider.transactions
            .where((t) => t.transferGroupId != null)
            .map((t) => t.amount)
            .toSet(),
        {999.0});
    // What left the one account arrived in the other, to the coin.
    expect(provider.accountById('acc_a')!.balance - before['acc_a']!, -959);
    expect(provider.accountById('acc_b')!.balance - before['acc_b']!, 959);
  });

  test('bulk edit account moves balances between accounts', () async {
    await provider.addTransaction(mkTx('t1', 'acc_a', 100));
    final changed = await provider
        .bulkEditTransactions(['t1'], accountId: 'acc_b');
    expect(changed, 1);
    expect(provider.accountById('acc_a')!.balance, 1000);
    expect(provider.accountById('acc_b')!.balance, 400);
    expect(provider.transactions.singleWhere((t) => t.id == 't1').accountId,
        'acc_b');
  });

  test('period: pastDays, range and cycle resolve correctly', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    await provider.setPeriod(type: 'pastDays', pastDays: 7);
    var r = provider.periodRange;
    expect(r.from, today.subtract(const Duration(days: 6)));
    expect(r.to, today);

    await provider.setPeriod(
        type: 'range',
        rangeFrom: '2026-01-10',
        rangeTo: '2026-01-20');
    r = provider.periodRange;
    expect(r.from, DateTime(2026, 1, 10));
    expect(r.to, DateTime(2026, 1, 20));

    // Cycle anchored on the 1st of each month: current period starts on the
    // most recent 1st, ends today.
    await provider.setPeriod(
        type: 'cycle',
        cycleVal: 1,
        cycleUnit: 'months',
        cycleStart: '2025-06-01');
    r = provider.periodRange;
    expect(r.from, DateTime(today.year, today.month, 1));
    expect(r.to, today);

    // Cycle anchored mid-month on the 15th.
    await provider.setPeriod(cycleStart: '2025-06-15');
    r = provider.periodRange;
    final expectedStart = today.day >= 15
        ? DateTime(today.year, today.month, 15)
        : DateTime(today.year, today.month - 1, 15);
    expect(r.from, expectedStart);

    await provider.setPeriod(type: 'all');
    r = provider.periodRange;
    expect(r.from, isNull);
    expect(r.to, isNull);
  });

  // Audit F-08.
  test('editing a split transaction back to one account keeps memory in sync',
      () async {
    final tx = mkTx('t1', 'acc_a', 300);
    await provider.addTransaction(tx, accountSplits: [
      AccountSplit(
          id: 's1', transactionId: 't1', accountId: 'acc_a', amount: 200),
      AccountSplit(
          id: 's2', transactionId: 't1', accountId: 'acc_b', amount: 100),
    ]);
    await provider.updateTransaction(tx.copyWith(accountId: 'acc_c'), tx);
    // Memory must equal the database, not just "look plausible".
    final dbBal = {for (final a in await db.getAccounts()) a.id: a.balance};
    for (final id in ['acc_a', 'acc_b', 'acc_c']) {
      expect(provider.accountById(id)!.balance, dbBal[id], reason: id);
    }
    expect(dbBal['acc_a'], 1000);
    expect(dbBal['acc_b'], 500);
    expect(dbBal['acc_c'], 100 - 300);
  });

  test('a split that cannot be converted writes nothing at all', () async {
    final tx = mkTx('t2', 'acc_a', 300);
    final eur = Account(
        id: 'acc_eur', name: 'eur', type: 'bank', balance: 50, currency: 'EUR',
        colorValue: 0xFF1976D2, createdAt: DateTime(2026, 1, 1));
    await db.insertAccount(eur);
    provider.accounts = [...provider.accounts, eur];
    provider.exchangeRates = {};
    await expectLater(
      provider.addTransaction(tx, accountSplits: [
        AccountSplit(
            id: 's1', transactionId: 't2', accountId: 'acc_a', amount: 200),
        AccountSplit(
            id: 's2', transactionId: 't2', accountId: 'acc_eur', amount: 100),
      ]),
      throwsA(isA<RatesUnavailableException>()),
    );
    final dbBal = {for (final a in await db.getAccounts()) a.id: a.balance};
    expect(dbBal['acc_a'], 1000);
    expect(dbBal['acc_eur'], 50);
    expect((await db.getTransactions()).where((t) => t.id == 't2'), isEmpty);
  });
}
