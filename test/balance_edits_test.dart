// test/balance_edits_test.dart
// A balance moved by hand is written down, in the same transaction as the
// move, and it is never spending: no transaction, no category, no effect on
// income, expenses, Analysis or budgets. Backup and restore carry it.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/database/db_helper.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/aggregations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'helpers/platform_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  late AppDatabase db;
  late AppProvider provider;

  Account bank(String id, double balance) => Account(
        id: id,
        name: 'Main',
        type: 'bank',
        balance: balance,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    mockBackupPlatformChannels();
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
    await provider.addAccount(bank('a1', 1000));
  });

  /// Simulates drift between the stored balance and the transactions, the
  /// state the card's reconcile action exists to fix: the row moves and the
  /// provider reads it back, so nothing here is a hand edit.
  Future<void> driftStoredBalance(double delta) async {
    await DBHelper.applyBalanceDelta('a1', delta);
    provider.accounts = await DBHelper.getAccounts();
  }

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  group('a balance moved by hand is recorded', () {
    test('the edit writes old, new, the difference, the source and the date',
        () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 1600));

      final edits = provider.balanceEditsFor('a1');
      expect(edits.length, 1, reason: 'one hand edit, one row');
      final e = edits.single;
      expect(e.oldBalance, 1000);
      expect(e.newBalance, 1600);
      expect(e.delta, 600);
      expect(e.source, BalanceEditSource.edit);
      expect(e.accountId, 'a1');
      expect(provider.accountById('a1')!.balance, 1600);

      // The edit leaves a balance correction behind - his rule, since a
      // figure changed by hand is money moving - and nothing that counts as
      // income or spending.
      final corrections =
          provider.transactions.where((t) => t.isCorrection).toList();
      expect(corrections, hasLength(1));
      expect(corrections.single.amount, 600);
      expect(await db.getBalanceEdits(), hasLength(1));
    });

    test('saving the account without moving the balance records nothing',
        () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(name: 'Renamed'));
      expect(provider.accountById('a1')!.name, 'Renamed');
      expect(provider.balanceEdits, isEmpty);
    });

    test('the card reconcile records itself as a reconcile, not an edit',
        () async {
      // A real expense of 300 leaves the card at 700.
      await provider.addTransaction(AppTransaction(
        id: 't1',
        type: 'expense',
        amount: 300,
        description: 'Groceries',
        accountId: 'a1',
        categoryId: 'cw_food',
        date: DateTime.now(),
      ));
      expect(provider.accountById('a1')!.balance, 700);

      // Drift: the stored balance no longer matches the transactions.
      await driftStoredBalance(250);
      expect(provider.accountById('a1')!.balance, 950);

      await provider.reconcileAccountBalance('a1');

      final edits = provider.balanceEditsFor('a1');
      expect(edits, hasLength(1));
      expect(edits.single.source, BalanceEditSource.reconcile);
      expect(edits.single.oldBalance, 950);
      // Reconcile sets the stored balance to what the transactions add up
      // to, which here is the 300 expense alone.
      expect(edits.single.newBalance, -300);
      expect(edits.single.delta, -1250);
      expect(provider.accountById('a1')!.balance, -300);
      final rows = provider.transactions;
      expect(rows.where((t) => t.type == 'expense'), hasLength(1),
          reason: 'reconcile adds no income and no expense');
      expect(rows.where((t) => t.isCorrection), hasLength(1),
          reason: 'it writes the correction it is linked to, and nothing else');
      expect(rows, hasLength(2));
    });

    test('a gold repricing is recorded as gold and never as his edit',
        () async {
      await provider.addAccount(Account(
        id: 'g1',
        name: 'Gold',
        type: 'gold',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFFFFC107,
        goldKarat: 21,
        goldGrams: 10,
      ));
      // 1 XAU = 1/4500 USD (troy ounce per dollar), 1 USD = 48.5 EGP.
      provider.exchangeRates = {'XAU': 1 / 4500, 'EGP': 48.5};

      await provider.refreshGoldBalancesForTest();

      final repriced = provider.accountById('g1')!.balance;
      expect(repriced, isNot(1000), reason: 'the price moved the balance');
      final edits = provider.balanceEditsFor('g1');
      expect(edits, hasLength(1));
      expect(edits.single.source, BalanceEditSource.gold);
      expect(edits.single.oldBalance, 1000);
      expect(edits.single.newBalance, repriced);
      // A price move is not something he did: the recorded manual total
      // stays at zero.
      expect(provider.recordedManualEditsTotal('g1'), 0);
      expect(provider.recordedManualEditsCount('g1'), 0);
    });
  });

  group('recording a change never moves spending', () {
    test('month expense, category breakdown and budgets are identical',
        () async {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month);
      final monthEnd = DateTime(now.year, now.month + 1);

      await provider.addTransaction(AppTransaction(
        id: 't1',
        type: 'expense',
        amount: 300,
        description: 'Groceries',
        accountId: 'a1',
        categoryId: 'cw_food',
        date: now,
      ));
      await provider.addBudget(Budget(
        id: 'b1',
        categoryId: 'cw_food',
        amount: 2000,
        period: 'monthly',
        createdAt: now,
      ));

      PeriodTotals totals() => FinancialAggregations.periodTotals(
            provider.transactions,
            start: monthStart,
            end: monthEnd,
          );
      Map<String, double> byCategory() => FinancialAggregations.categoryTotals(
            provider.transactions,
            start: monthStart,
            end: monthEnd,
          );
      double budgetSpent() =>
          provider.budgetSpent(provider.budgets.single);

      final beforeTotals = totals();
      final beforeCategories = byCategory();
      final beforeBudget = budgetSpent();
      final beforeTxCount = provider.transactions.length;
      expect(beforeTotals.expense, 300);
      expect(beforeCategories['cw_food'], 300);

      // Two hand changes, up and down, on the account that holds the expense.
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 5000));
      await provider.updateAccount(
          provider.accountById('a1')!.copyWith(balance: 4200));

      expect(provider.balanceEdits, hasLength(2),
          reason: 'both changes are recorded');

      final afterTotals = totals();
      expect(afterTotals.expense, beforeTotals.expense,
          reason: 'spending is not moved by a balance edit');
      expect(afterTotals.income, beforeTotals.income);
      expect(afterTotals.count, beforeTotals.count);
      expect(byCategory(), beforeCategories,
          reason: 'no category moves, because no category is involved');
      expect(budgetSpent(), beforeBudget,
          reason: 'a budget cannot see a balance edit');
      expect(provider.transactions.where((t) => !t.isCorrection).length,
          beforeTxCount,
          reason: 'a balance edit writes its corrections and nothing else');
    });
  });

  group('backup and restore', () {
    test('a recorded change survives export and import into a fresh database',
        () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 1750));
      await provider.addTransaction(AppTransaction(
        id: 't1',
        type: 'expense',
        amount: 50,
        description: 'Tea',
        accountId: 'a1',
        categoryId: 'cw_food',
        date: DateTime.now(),
      ));
      await driftStoredBalance(25);
      await provider.reconcileAccountBalance('a1');

      final original = await db.getBalanceEdits();
      expect(original, hasLength(2));
      final data = await db.exportAll();
      expect(data['balance_edits'], hasLength(2),
          reason: 'the export carries the table');

      final fresh = AppDatabase(NativeDatabase.memory());
      addTearDown(fresh.close);
      await fresh.importAll(data);

      final restored = await fresh.getBalanceEdits();
      expect(restored.length, original.length);
      for (var i = 0; i < original.length; i++) {
        expect(restored[i].id, original[i].id);
        expect(restored[i].accountId, original[i].accountId);
        expect(restored[i].oldBalance, original[i].oldBalance);
        expect(restored[i].newBalance, original[i].newBalance);
        expect(restored[i].delta, original[i].delta);
        expect(restored[i].source, original[i].source);
        expect(restored[i].createdAt, original[i].createdAt);
      }
      final restoredAccount = (await fresh.getAccounts())
          .firstWhere((a) => a.id == 'a1');
      expect(restoredAccount.balance, provider.accountById('a1')!.balance,
          reason: 'the balance and its record land together');
    });

    test('a backup written before this table restores and leaves it empty',
        () async {
      final data = await db.exportAll();
      data.remove('balance_edits');
      data['version'] = 39;

      final fresh = AppDatabase(NativeDatabase.memory());
      addTearDown(fresh.close);
      await fresh.importAll(data);

      expect(await fresh.getBalanceEdits(), isEmpty);
      expect(await fresh.getAccounts(), hasLength(1),
          reason: 'the money itself still restores');
    });
  });
}
