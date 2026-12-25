// The weld: a loan payment edit is one write.
//
// It used to be three. The old debit came back, the new one went out, and the
// row was written after both with nothing between them - so a throw in the
// second or the third left the account holding the reversal and not the new
// debit. Money out of nowhere, on a row that still read what it read before.
//
// The failure here is a real one a database can produce: an amount SQLite
// cannot store in a NOT NULL column. No hook, nothing only a test can reach.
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

  Future<AppProvider> seed() async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'acc_cib',
        name: 'CIB',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0));
    await app.addAccount(Account(
        id: 'acc_cash',
        name: 'Cash',
        type: 'cash',
        balance: 200,
        currency: 'EGP',
        colorValue: 0));
    await app.addLoan(Loan(
      id: 'ln_1',
      name: 'Car Loan',
      principal: 1200,
      currency: 'EGP',
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 1),
      reminderDay: 10,
      accountId: 'acc_cib',
    ));
    // Paid through the same path he pays with, so the debit is real.
    await app.payLoanInstallment(app.loans.firstWhere((l) => l.id == 'ln_1'),
        amount: 200, accountId: 'acc_cib', date: DateTime(2026, 1, 10));
    return app;
  }

  /// The balance as the database holds it, not as the provider remembers it.
  Future<double> storedBalance(String id) async =>
      (await db.getAccounts()).firstWhere((a) => a.id == id).balance;

  test('a write the database refuses leaves both balances where they were',
      () async {
    final app = await seed();
    // The payment took 200 out of CIB when it was added.
    expect(app.accountById('acc_cib')!.balance, 800);
    expect(await storedBalance('acc_cib'), 800);

    final payment = app.loanPayments.firstWhere((p) => p.loanId == 'ln_1');
    // A NaN amount passes the overpayment check - it is not greater than
    // anything - and SQLite will not store it in a NOT NULL column, so the row
    // write fails after the reversal has already been applied inside the
    // transaction. That is the window, opened on purpose.
    await expectLater(
        app.updateLoanPayment(payment.copyWith(amount: double.nan)),
        throwsA(anything));

    expect(await storedBalance('acc_cib'), 800,
        reason: 'the reversal rolled back with the row that failed');
    expect(app.accountById('acc_cib')!.balance, 800,
        reason: 'and the provider follows the database, not the attempt');
    expect(app.loanPayments.firstWhere((p) => p.loanId == 'ln_1').amount, 200,
        reason: 'the row is what it was');
  });

  test('an edit moves the balance by the difference, once', () async {
    final app = await seed();
    final payment = app.loanPayments.firstWhere((p) => p.loanId == 'ln_1');
    await app.updateLoanPayment(payment.copyWith(amount: 300));

    expect(await storedBalance('acc_cib'), 700);
    expect(app.accountById('acc_cib')!.balance, 700);
    expect(app.loanPayments.firstWhere((p) => p.loanId == 'ln_1').amount, 300);
  });

  test('moving the payment to another account credits the old and debits the '
      'new in one write', () async {
    final app = await seed();
    final payment = app.loanPayments.firstWhere((p) => p.loanId == 'ln_1');
    await app.updateLoanPayment(payment.copyWith(accountId: 'acc_cash'));

    expect(await storedBalance('acc_cib'), 1000,
        reason: 'the old debit came back');
    expect(await storedBalance('acc_cash'), 0,
        reason: 'and left the new account');
    expect(app.accountById('acc_cib')!.balance, 1000);
    expect(app.accountById('acc_cash')!.balance, 0);
  });
}
