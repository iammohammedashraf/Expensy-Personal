import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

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
        id: 'a1', name: 'CIB', type: 'bank', balance: 0, colorValue: 0xFF2A9D8F));
  });
  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('only the interest part of loan payments is an expense', () async {
    final now = DateTime.now();
    final loan = Loan(
        id: 'ln1', name: 'Car loan', principal: 1200, currency: 'EGP',
        startDate: DateTime(now.year, now.month, 1),
        endDate: DateTime(now.year, now.month + 12, 1),
        interestRate: 12, transferAccountId: 'a1', accountId: 'a1');
    await app.addLoan(loan);
    expect(app.accountById('a1')!.balance, 1200);
    // 12% flat on 1200 over 1 year = 144 -> 112 a month, 12 of it interest.
    expect(loan.monthlyPayment, closeTo(112, 0.001));
    await app.payLoanInstallment(loan, date: now);
    await app.payLoanInstallment(loan, date: now);
    expect(app.accountById('a1')!.balance, closeTo(1200 - 224, 0.001));
    final month = app.monthTotalExpense(now);
    expect(month, closeTo(24, 0.01));
    expect(app.dayExpense(now), closeTo(24, 0.01));
  });

  test('a loan without interest adds no expense', () async {
    final now = DateTime.now();
    final loan = Loan(
        id: 'ln2', name: 'Friend loan', principal: 600,
        startDate: DateTime(now.year, now.month, 1),
        endDate: DateTime(now.year, now.month + 6, 1), accountId: 'a1');
    await app.addLoan(loan);
    await app.payLoanInstallment(loan, date: now);
    expect(app.monthTotalExpense(now), 0);
  });
}
