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
    await provider.addAccount(Account(
      id: 'a1',
      name: 'Main',
      type: 'bank',
      balance: 0,
      colorValue: 0xFF1565C0,
      currency: 'EGP',
    ));
    await provider.addLendedPerson(LendedPerson(
      id: 'p1',
      name: 'Mona',
      colorValue: 0xFF6A5ACD,
    ));
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test(
      'F-22: reconcile preview counts loan, goal and lending movements, '
      'and reconcile fixes drift', () async {
    // +10,000 opening income (reconcile derives balances from movements,
    // so the opening balance must itself be a movement).
    await provider.addTransaction(AppTransaction(
      id: 't0',
      type: 'income',
      amount: 10000,
      description: 'Opening',
      accountId: 'a1',
      categoryId: 'cw_inc_salary',
      date: DateTime(2026, 3, 1),
      currency: 'EGP',
    ));
    // -1,000 ordinary expense
    await provider.addTransaction(AppTransaction(
      id: 't1',
      type: 'expense',
      amount: 1000,
      description: 'Groceries',
      accountId: 'a1',
      categoryId: 'cw_food',
      date: DateTime(2026, 3, 2),
      currency: 'EGP',
    ));
    // +2,000 loan principal, then -500 installment
    await provider.addLoan(Loan(
      id: 'ln1',
      name: 'Loan',
      principal: 2000,
      interestRate: 0,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 1),
      transferAccountId: 'a1',
      currency: 'EGP',
    ));
    await provider.payLoanInstallment(provider.loans.first,
        amount: 500, accountId: 'a1');
    // -700 goal contribution
    await provider.addSavingsGoal(SavingsGoal(
      id: 'g1',
      name: 'Car',
      targetAmount: 5000,
      currency: 'EGP',
      colorValue: 0xFF00897B,
    ));
    await provider.contributeToGoal(
        goalId: 'g1', fromAccountId: 'a1', amount: 700);
    // -400 lent, +100 partial repayment
    await provider.addLended(LendedMoney(
      id: 'ld1',
      personId: 'p1',
      amount: 400,
      type: 'lent',
      accountId: 'a1',
      date: DateTime(2026, 3, 1),
      currency: 'EGP',
    ));
    await provider.recordLendedPayment(
        provider.lended.firstWhere((x) => x.id == 'ld1'), 100);

    const expected = 10000 - 1000 + 2000 - 500 - 700 - 400 + 100; // 9500
    var acc = provider.accountById('a1')!;
    expect(acc.balance, closeTo(expected, 0.01));

    // Preview agrees with the untampered balance.
    var preview = provider.accountReconcilePreview(acc);
    expect(preview.computed, closeTo(expected, 0.01));
    expect(preview.current, closeTo(expected, 0.01));

    // Simulate drift (a movement lost without reversal).
    await db.applyBalanceDelta('a1', 77);
    await provider.load();
    acc = provider.accountById('a1')!;
    expect(acc.balance, closeTo(expected + 77, 0.01));
    preview = provider.accountReconcilePreview(acc);
    expect(preview.computed, closeTo(expected, 0.01));
    expect(preview.current, closeTo(expected + 77, 0.01));

    await provider.reconcileAccountBalance('a1');
    expect(provider.accountById('a1')!.balance, closeTo(expected, 0.01));
  });
}
