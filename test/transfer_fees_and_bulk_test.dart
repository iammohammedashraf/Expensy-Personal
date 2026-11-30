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

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();

    final bank = Account(
      id: 'acc_bank',
      name: 'Main Bank',
      type: 'bank',
      balance: 1000.0,
      currency: 'USD',
      colorValue: 0xFF1976D2,
      createdAt: DateTime(2026, 1, 1),
    );
    final cash = Account(
      id: 'acc_cash',
      name: 'Cash Wallet',
      type: 'cash',
      balance: 200.0,
      currency: 'USD',
      colorValue: 0xFF388E3C,
      createdAt: DateTime(2026, 1, 1),
    );
    final wallet = Account(
      id: 'acc_wallet',
      name: 'Side Wallet',
      type: 'wallet',
      balance: 50.0,
      currency: 'USD',
      colorValue: 0xFF8E24AA,
      createdAt: DateTime(2026, 1, 1),
    );

    await db.insertAccount(bank);
    await db.insertAccount(cash);
    await db.insertAccount(wallet);
    provider.accounts = [bank, cash, wallet];
    provider.categories = [];
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('addTransfer with fee creates a third fee expense and debits the fee account',
      () async {
    final debit = await provider.addTransfer(
      fromId: 'acc_bank',
      toId: 'acc_cash',
      fromAmount: 300,
      feeAmount: 10,
      feeAccountId: 'acc_wallet',
      date: DateTime(2026, 3, 5),
    );
    expect(debit, isNotNull);
    expect(provider.transactions.length, 3);

    final fee = provider.transactions
        .where((t) => t.categoryId == 'sys_transfer_fee')
        .single;
    expect(fee.type, 'expense');
    expect(fee.amount, 10);
    expect(fee.accountId, 'acc_wallet');
    expect(fee.feeGroupId, debit!.transferGroupId);
    expect(fee.transferGroupId, isNull);
    // Fee must count as a real expense, not a transfer.
    expect(fee.isTransfer, isFalse);

    expect(provider.accountById('acc_bank')!.balance, 700);
    expect(provider.accountById('acc_cash')!.balance, 500);
    expect(provider.accountById('acc_wallet')!.balance, 40);
  });

  test('deleting a transfer leg cascades to its fee and restores balances',
      () async {
    final debit = await provider.addTransfer(
      fromId: 'acc_bank',
      toId: 'acc_cash',
      fromAmount: 300,
      feeAmount: 10,
      feeAccountId: 'acc_bank',
    );
    expect(provider.transactions.length, 3);
    expect(provider.accountById('acc_bank')!.balance, 690);

    await provider.deleteTransaction(debit!.id);
    expect(provider.transactions, isEmpty);
    expect(provider.accountById('acc_bank')!.balance, 1000);
    expect(provider.accountById('acc_cash')!.balance, 200);
  });

  test('deleteTransactionWithUndo restores the transfer pair and its fee',
      () async {
    final debit = await provider.addTransfer(
      fromId: 'acc_bank',
      toId: 'acc_cash',
      fromAmount: 300,
      feeAmount: 10,
      feeAccountId: 'acc_wallet',
    );
    final undo = await provider.deleteTransactionWithUndo(debit!.id);
    expect(provider.transactions, isEmpty);

    undo();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(provider.transactions.length, 3);
    expect(provider.accountById('acc_bank')!.balance, 700);
    expect(provider.accountById('acc_cash')!.balance, 500);
    expect(provider.accountById('acc_wallet')!.balance, 40);
  });

  test('deleting the fee alone leaves the transfer intact', () async {
    await provider.addTransfer(
      fromId: 'acc_bank',
      toId: 'acc_cash',
      fromAmount: 300,
      feeAmount: 10,
      feeAccountId: 'acc_wallet',
    );
    final fee = provider.transactions
        .where((t) => t.categoryId == 'sys_transfer_fee')
        .single;
    await provider.deleteTransaction(fee.id);
    expect(provider.transactions.length, 2);
    expect(provider.accountById('acc_wallet')!.balance, 50);
    expect(provider.accountById('acc_bank')!.balance, 700);
  });

  test('bulkChangeTransactionDate moves both transfer legs together', () async {
    final debit = await provider.addTransfer(
      fromId: 'acc_bank',
      toId: 'acc_cash',
      fromAmount: 300,
      date: DateTime(2026, 3, 5),
    );
    final newDate = DateTime(2026, 4, 10, 12);
    await provider.bulkChangeTransactionDate([debit!.id], newDate);

    final dates = provider.transactions.map((t) => t.date).toList();
    expect(dates.length, 2);
    expect(dates.every((d) => d == newDate), isTrue);
    // Balances unaffected by a date move.
    expect(provider.accountById('acc_bank')!.balance, 700);
    expect(provider.accountById('acc_cash')!.balance, 500);
  });

  test('deleteSavingsContribution reverses account and goal; undo restores',
      () async {
    final goal = SavingsGoal(
      id: 'goal_1',
      name: 'Trip',
      targetAmount: 1000,
      currentAmount: 100,
      currency: 'USD',
      colorValue: 0xFF1976D2,
      createdAt: DateTime(2026, 1, 1),
    );
    final contribution = SavingsContribution(
      id: 'contrib_1',
      goalId: 'goal_1',
      amount: 100,
      accountId: 'acc_bank',
      type: 'contribution',
      date: DateTime(2026, 2, 1),
    );
    // Bank balance already reflects the contribution: 1000 - 100 = 900.
    final bank = provider.accountById('acc_bank')!;
    bank.balance = 900;
    await db.updateAccount(bank);

    await db.insertSavingsGoal(goal);
    await db.insertSavingsContribution(contribution);
    provider.savingsGoals = [goal];
    provider.savingsContributions = [contribution];

    final undo =
        await provider.deleteSavingsContributionWithUndo('contrib_1');
    expect(provider.savingsContributions, isEmpty);
    expect(provider.savingsGoals.single.currentAmount, 0);
    expect(provider.accountById('acc_bank')!.balance, 1000);

    undo();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(provider.savingsContributions.length, 1);
    expect(provider.savingsGoals.single.currentAmount, 100);
    expect(provider.accountById('acc_bank')!.balance, 900);
  });
}

