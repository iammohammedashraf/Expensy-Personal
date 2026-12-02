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
      id: 'b1',
      name: 'Bank',
      type: 'bank',
      balance: 10000,
      colorValue: 0xFF1565C0,
      currency: 'EGP',
    ));
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test(
      'F-12: circle-logged Gam3ya transactions stay neutral; manual ones count',
      () async {
    final today = DateTime.now();
    await provider.addGam3ya(Gam3ya(
      id: 'g1',
      name: 'Family circle',
      monthlyAmount: 1000,
      durationMonths: 5,
      startDate: DateTime(today.year, today.month, 1),
      turnMonth: 2,
      accountId: 'b1',
    ));

    // App-logged contribution: creates a transaction linked via
    // gam3ya_payments.transaction_id.
    await provider.markGam3yaMonthPaid(provider.gam3yas.first, 0, date: today);
    final linked = provider.transactions
        .where((t) => t.description.startsWith('Family circle'))
        .single;
    expect(provider.gam3yaLinkedTransactionIds, contains(linked.id));

    // Manual expense filed under the same Gam3ya category (not linked).
    await provider.addTransaction(AppTransaction(
      id: 'manual-1',
      type: 'expense',
      amount: 250,
      description: 'Gam3ya side payment',
      accountId: 'b1',
      categoryId: 'cw_fin_gam3ya',
      date: today,
      currency: 'EGP',
    ));
    expect(provider.gam3yaLinkedTransactionIds, isNot(contains('manual-1')));

    final exp = provider.dayExpense(today);
    // The 1000 circle contribution is neutral; only the manual 250 counts.
    expect(exp, closeTo(250.0, 0.01));

    // Budgets track the manual Gam3ya expense but not the circle's.
    await provider.addBudget(Budget(
      id: 'bud-1',
      categoryId: 'cw_fin_gam3ya',
      amount: 5000,
      period: 'monthly',
      createdAt: today,
    ));
    final spent = provider.budgetSpentInPeriod(
      provider.budgets.first,
      DateTime(today.year, today.month, 1),
      DateTime(today.year, today.month + 1, 1),
    );
    expect(spent, closeTo(250.0, 0.01));

    // Both moved real balances though.
    expect(provider.accountById('b1')!.balance, closeTo(10000 - 1000 - 250, 0.01));
  });
}
