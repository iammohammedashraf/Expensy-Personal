import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/app_numeric_keypad.dart';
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
    provider.accounts = [
      Account(
          id: 'acc_a',
          name: 'A',
          type: 'bank',
          balance: 1000,
          currency: 'USD',
          colorValue: 0xFF1976D2,
          createdAt: DateTime(2026, 1, 1)),
    ];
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

  test('F-15: a double-tapped undo delete does not throw', () async {
    await provider.addTransaction(AppTransaction(
      id: 't1',
      type: 'expense',
      amount: 50,
      description: 'x',
      accountId: 'acc_a',
      categoryId: 'cat_food',
      date: DateTime(2026, 3, 10),
    ));
    final undo1 = await provider.deleteTransactionWithUndo('t1');
    // Second tap before the first settles: used to be a StateError.
    final undo2 = await provider.deleteTransactionWithUndo('t1');
    await (undo2 as Future<void> Function())(); // no-op
    await (undo1 as Future<void> Function())(); // restores the transaction
    expect(provider.transactions.map((t) => t.id), contains('t1'));
    // The undo re-adds the expense: 1000 - 50 again.
    expect(provider.accountById('acc_a')!.balance, 950);
  });

  test('F-15: double-tapped budget delete is a no-op the second time',
      () async {
    await provider.addBudget(Budget(
      id: 'b1',
      categoryId: 'cat_food',
      amount: 500,
      period: 'monthly',
      createdAt: DateTime(2026, 1, 1),
    ));
    await provider.deleteBudgetWithUndo('b1');
    await provider.deleteBudgetWithUndo('b1'); // must not throw
    expect(provider.budgets, isEmpty);
  });

  test('F-16: percentage treats commas as thousands separators', () {
    expect(ExpressionEvaluator.evaluate('1,000%'), 10.0);
    expect(ExpressionEvaluator.evaluate('1,200,000%'), 12000.0);
    expect(ExpressionEvaluator.evaluate('50%'), 0.5);
  });

  test('F-17: skipped gam3ya months are decided but never paid', () async {
    final g = Gam3ya(
        id: 'g1',
        name: 'Circle',
        monthlyAmount: 100,
        durationMonths: 6,
        startDate: DateTime(2026, 1, 1),
        monthsPaid: 2);
    await db.insertGam3ya(g);
    // Month 2 skipped, month 3 paid: indices are not contiguous.
    await db.insertGam3yaPayment(Gam3yaPaymentRecord(
        id: 'p2',
        gam3yaId: 'g1',
        monthIndex: 2,
        date: DateTime(2026, 3, 1),
        amount: 0));
    await db.insertGam3yaPayment(Gam3yaPaymentRecord(
        id: 'p3',
        gam3yaId: 'g1',
        monthIndex: 3,
        transactionId: 'tx3',
        date: DateTime(2026, 4, 1),
        amount: 100));
    provider.gam3yaPayments = await db.getGam3yaPayments();

    expect(provider.gam3yaTrackedPaid('g1'), 1,
        reason: 'the skipped month is not a payment');
    // Old behaviour returned dueDateForMonth(monthsPaid + tracked) = month 3,
    // an already-paid period. The next undecided period is month 4.
    expect(provider.gam3yaNextDueDate(g), g.dueDateForMonth(4));
  });

  test('F-17: next due is null when every period is decided', () async {
    final g = Gam3ya(
        id: 'g2',
        name: 'Circle',
        monthlyAmount: 100,
        durationMonths: 2,
        startDate: DateTime(2026, 1, 1));
    await db.insertGam3ya(g);
    for (var i = 0; i < 2; i++) {
      await db.insertGam3yaPayment(Gam3yaPaymentRecord(
          id: 'p$i',
          gam3yaId: 'g2',
          monthIndex: i,
          transactionId: 'tx$i',
          date: DateTime(2026, 1 + i, 1),
          amount: 100));
    }
    provider.gam3yaPayments = await db.getGam3yaPayments();
    expect(provider.gam3yaNextDueDate(g), isNull);
  });
}
