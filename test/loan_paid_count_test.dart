// A skipped instalment moves the schedule on and pays nothing. The card used to
// count it as paid, so "3 of 24 paid" sat beside a bar that had moved for two:
// the count and the bar are computed from the same schedule and have to agree.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late AppProvider app;
  late Loan loan;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.addAccount(Account(
        id: 'acc_bank',
        name: 'CIB',
        type: 'bank',
        balance: 40000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    loan = Loan(
      id: 'loan_1',
      name: 'Car loan',
      principal: 2400,
      currency: 'EGP',
      startDate: DateTime(2026, 1, 5),
      endDate: DateTime(2028, 1, 5),
      accountId: 'acc_bank',
      reminderDay: 5,
    );
    await app.addLoan(loan);
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('a skipped instalment is not a paid instalment', () async {
    expect(app.loanPaidCount(loan), 0);
    expect(app.loanScheduleIndex(loan), 0);

    // One instalment actually paid.
    await app.payLoanInstallment(loan,
        date: DateTime(2026, 2, 5), accountId: 'acc_bank');
    final afterPay = app.loanPaidCount(loan);
    final progressAfterPay = app.loanProgress(loan);
    expect(afterPay, 1);

    // One skipped: the schedule moves, the count does not.
    await app.skipLoanInstallment(loan, date: DateTime(2026, 3, 5));
    expect(app.loanScheduleIndex(loan), 2,
        reason: 'the skip advances the schedule');
    expect(app.loanPaidCount(loan), afterPay,
        reason: 'a skip pays nothing, so it is not a paid instalment');

    // The sentence and the bar come from the same schedule, so they agree:
    // the paid count is what the bar has moved through.
    final months = loan.durationMonths;
    expect(app.loanPaidCount(loan) / months,
        closeTo(app.loanProgress(loan), 0.001));
    expect(app.loanProgress(loan), closeTo(progressAfterPay, 0.001));
  });
}
