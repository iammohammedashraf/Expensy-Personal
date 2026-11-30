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
  late Account bank;
  late Loan loan;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();

    bank = Account(
      id: 'bank-i',
      name: 'Loan Bank',
      type: 'bank',
      balance: 5000,
      colorValue: 0xFF1565C0,
      currency: 'EGP',
    );
    await provider.addAccount(bank);

    loan = Loan(
      id: 'loan-i',
      name: 'Backdated Loan',
      principal: 300,
      interestRate: 0,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 4, 1),
      accountId: bank.id,
      currency: 'EGP',
    );
    await provider.addLoan(loan);
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('payLoanInstallment honors a picked (backdated) date', () async {
    final picked = DateTime(2026, 2, 14, 9, 30);
    await provider.payLoanInstallment(provider.loans.first,
        amount: 100, date: picked);

    final p = provider.loanPaymentsFor(loan.id).single;
    expect(p.date, picked);
    expect(p.amount, 100);
    expect(provider.accountById(bank.id)!.balance, closeTo(4900.0, 0.01));
  });

  test('updateLoanPayment reverses old debit and applies the new one',
      () async {
    await provider.payLoanInstallment(provider.loans.first,
        amount: 100, accountId: bank.id);
    final p = provider.loanPaymentsFor(loan.id).single;
    expect(provider.accountById(bank.id)!.balance, closeTo(4900.0, 0.01));

    final edited = LoanPayment(
      id: p.id,
      loanId: p.loanId,
      date: DateTime(2026, 1, 20),
      amount: 150,
      currency: p.currency,
      accountId: p.accountId,
      notes: 'corrected',
    );
    await provider.updateLoanPayment(edited);

    final after = provider.loanPaymentsFor(loan.id).single;
    expect(after.amount, 150);
    expect(after.notes, 'corrected');
    expect(after.date, DateTime(2026, 1, 20));
    // 5000 - 100 (pay) + 100 (reversal) - 150 (new debit)
    expect(provider.accountById(bank.id)!.balance, closeTo(4850.0, 0.01));
  });

  test('editing a payment amount can settle and un-settle the loan', () async {
    // Pay 200 of 300: not settled.
    await provider.payLoanInstallment(provider.loans.first, amount: 200);
    expect(provider.loans.first.isSettled, isFalse);

    // Edit up to 300: settles.
    final p = provider.loanPaymentsFor(loan.id).single;
    await provider.updateLoanPayment(LoanPayment(
      id: p.id,
      loanId: p.loanId,
      date: p.date,
      amount: 300,
      currency: p.currency,
      accountId: p.accountId,
    ));
    expect(provider.loans.first.isSettled, isTrue);

    // Edit back down to 100: un-settles.
    await provider.updateLoanPayment(LoanPayment(
      id: p.id,
      loanId: p.loanId,
      date: p.date,
      amount: 100,
      currency: p.currency,
      accountId: p.accountId,
    ));
    expect(provider.loans.first.isSettled, isFalse);
    expect(provider.accountById(bank.id)!.balance, closeTo(4900.0, 0.01));
  });
}
