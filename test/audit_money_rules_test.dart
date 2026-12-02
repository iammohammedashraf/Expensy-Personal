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
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Future<Account> addBank({String id = 'b1', String currency = 'EGP', double balance = 10000}) {
    return provider.addAccount(Account(
      id: id,
      name: 'Bank $id',
      type: 'bank',
      balance: balance,
      colorValue: 0xFF1565C0,
      currency: currency,
    )).then((_) => provider.accountById(id)!);
  }

  group('F-05: savings goal balances count in net worth', () {
    test('contributing to a goal does not change net worth', () async {
      final bank = await addBank();
      await provider.addSavingsGoal(SavingsGoal(
        id: 'g1',
        name: 'Car',
        targetAmount: 5000,
        currency: 'EGP',
        colorValue: 0xFF00897B,
      ));
      final before = provider.liveNetWorth;
      expect(before, closeTo(10000, 0.01));

      await provider.contributeToGoal(
          goalId: 'g1', fromAccountId: bank.id, amount: 2000);

      expect(provider.accountById(bank.id)!.balance, closeTo(8000, 0.01));
      expect(provider.totalSaved, closeTo(2000, 0.01));
      // Money moved account -> goal, not out of the user's wealth.
      expect(provider.liveNetWorth, closeTo(before, 0.01));
    });
  });

  group('F-06: goal contribution never guesses 1:1 across currencies', () {
    test('throws RatesUnavailableException when rates are missing', () async {
      final bank = await addBank();
      await provider.addSavingsGoal(SavingsGoal(
        id: 'g1',
        name: 'USD goal',
        targetAmount: 1000,
        currency: 'USD',
        colorValue: 0xFF00897B,
      ));
      provider.exchangeRates = {}; // offline, no rates

      await expectLater(
        provider.contributeToGoal(
            goalId: 'g1', fromAccountId: bank.id, amount: 100),
        throwsA(isA<RatesUnavailableException>()),
      );
      // Nothing was applied.
      expect(provider.accountById(bank.id)!.balance, closeTo(10000, 0.01));
      expect(provider.totalSaved, closeTo(0, 0.01));
    });

    test('converts with rates and withdrawFromGoal converts back', () async {
      final bank = await addBank();
      await provider.addSavingsGoal(SavingsGoal(
        id: 'g1',
        name: 'USD goal',
        targetAmount: 1000,
        currency: 'USD',
        colorValue: 0xFF00897B,
      ));
      provider.exchangeRates = {'EGP': 1.0, 'USD': 0.02}; // 1 USD = 50 EGP

      // 500 EGP = 10 USD
      await provider.contributeToGoal(
          goalId: 'g1', fromAccountId: bank.id, amount: 500);
      // Goal holds 10 USD; totalSaved is in main currency: 10 USD = 500 EGP.
      expect(provider.totalSaved, closeTo(500.0, 0.01));
      expect(provider.savingsGoals.first.currentAmount, closeTo(10.0, 0.01));
      expect(provider.accountById(bank.id)!.balance, closeTo(9500, 0.01));

      // Withdraw 10 USD -> 500 EGP back to the EGP bank.
      await provider.withdrawFromGoal(
          goalId: 'g1', toAccountId: bank.id, amount: 10);
      expect(provider.totalSaved, closeTo(0.0, 0.01));
      expect(provider.accountById(bank.id)!.balance, closeTo(10000, 0.01));
    });
  });

  group('F-07: loan amounts convert to the account currency', () {
    test('addLoan principal converts; empty rates throws and writes nothing', () async {
      final bank = await addBank();
      Loan usdLoan() => Loan(
            id: 'loan-usd',
            name: 'USD Loan',
            principal: 100, // USD
            interestRate: 0,
            startDate: DateTime(2026, 1, 1),
            endDate: DateTime(2026, 12, 1),
            transferAccountId: bank.id,
            currency: 'USD',
          );

      provider.exchangeRates = {};
      await expectLater(provider.addLoan(usdLoan()),
          throwsA(isA<RatesUnavailableException>()));
      expect(provider.accountById(bank.id)!.balance, closeTo(10000, 0.01));
      expect(provider.loans, isEmpty);

      provider.exchangeRates = {'EGP': 1.0, 'USD': 0.02}; // 1 USD = 50 EGP
      await provider.addLoan(usdLoan());
      // 100 USD = 5,000 EGP credited to the EGP bank.
      expect(provider.accountById(bank.id)!.balance, closeTo(15000, 0.01));
    });

    test('installment debit and delete-loan reversal convert too', () async {
      final bank = await addBank();
      provider.exchangeRates = {'EGP': 1.0, 'USD': 0.02}; // 1 USD = 50 EGP
      await provider.addLoan(Loan(
        id: 'loan-usd',
        name: 'USD Loan',
        principal: 100,
        interestRate: 0,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 1),
        transferAccountId: bank.id,
        currency: 'USD',
      ));
      expect(provider.accountById(bank.id)!.balance, closeTo(15000, 0.01));

      // Pay 10 USD -> debit 500 EGP.
      await provider.payLoanInstallment(provider.loans.first,
          amount: 10, accountId: bank.id);
      expect(provider.accountById(bank.id)!.balance, closeTo(14500, 0.01));

      // Deleting the loan reverses the principal credit (-5,000 EGP) and
      // the payment debit (+500 EGP): back to the original 10,000.
      await provider.deleteLoan('loan-usd');
      expect(provider.accountById(bank.id)!.balance, closeTo(10000, 0.01));
    });
  });
}
