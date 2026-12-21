// A budget that ignores a bill already scheduled is telling him the money is
// his when it is spoken for. This pins the safe-to-spend figure against a
// recurring bill due inside the period.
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

  Future<AppProvider> seed({required bool withBill}) async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'acc_bank',
        name: 'CIB',
        type: 'bank',
        balance: 20000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    await app.addBudget(Budget(
      id: 'b1',
      categoryId: '',
      amount: 6000,
      period: 'monthly',
      createdAt: DateTime.now(),
    ));
    if (withBill) {
      final now = DateTime.now();
      await app.addRecurring(RecurringPayment(
        id: 'r_bill',
        name: 'Internet',
        accountId: 'acc_bank',
        categoryId: app.categories.first.id,
        amount: 1000,
        paymentType: 'expense',
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(now.year, now.month, 1),
        // Still inside this month.
        nextDate: DateTime(now.year, now.month + 1, 0),
      ));
    }
    await app.load();
    return app;
  }

  test('a bill due this month comes off the safe figure', () async {
    final free = await seed(withBill: false);
    final pacingFree = free.overallMonthlyBudgetPacing();
    expect(pacingFree, isNotNull);
    expect(pacingFree!.committed, 0);

    final charged = await seed(withBill: true);
    final pacingCharged = charged.overallMonthlyBudgetPacing();
    expect(pacingCharged, isNotNull);
    expect(pacingCharged!.committed, closeTo(1000, 0.01));

    // The same allowance and the same days, so the only difference is the
    // bill: the daily figure has to come down by the bill spread over the
    // days left.
    expect(pacingCharged.safeDailyAllowance,
        lessThan(pacingFree.safeDailyAllowance));
    final expectedDrop = 1000 / pacingFree.daysRemaining;
    expect(pacingFree.safeDailyAllowance - pacingCharged.safeDailyAllowance,
        closeTo(expectedDrop, 0.01));
  });

  test('a bill that lands next month does not touch this month', () async {
    final app = await seed(withBill: false);
    final now = DateTime.now();
    await app.addRecurring(RecurringPayment(
      id: 'r_next',
      name: 'Next month bill',
      accountId: 'acc_bank',
      categoryId: app.categories.first.id,
      amount: 1000,
      paymentType: 'expense',
      freqVal: 1,
      freqUnit: 'months',
      startDate: DateTime(now.year, now.month + 1, 1),
      nextDate: DateTime(now.year, now.month + 1, 1),
    ));
    await app.load();
    final pacing = app.overallMonthlyBudgetPacing();
    expect(pacing!.committed, 0);
  });
}
