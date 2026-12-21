// Three engine answers that used to leave scheduled money out: a circle he is
// still paying into, cash he has flagged as set aside, and a goal with no plan.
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

  Future<AppProvider> base() async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    return app;
  }

  test('a circle he still pays into is a commitment, not debt', () async {
    final app = await base();
    await app.addAccount(Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 20000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));

    final before = app.liveNetWorth;
    final now = DateTime.now();
    await app.addGam3ya(Gam3ya(
      id: 'g1',
      name: 'Family circle',
      monthlyAmount: 1000,
      durationMonths: 8,
      startDate: DateTime(now.year, now.month, 1),
      memberCount: 8,
      turnMonth: 3,
    ));
    await app.load();

    expect(app.totalGam3yaCommitments, closeTo(8000, 0.01));
    // Net worth does not move: the cash is still in the account, so folding
    // the commitment in would count the same money twice.
    expect(app.liveNetWorth, closeTo(before, 0.01));
  });

  test('cash he set aside is not cash he can spend', () async {
    final app = await base();
    await app.addAccount(Account(
        id: 'spend',
        name: 'CIB',
        type: 'bank',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    await app.addAccount(Account(
        id: 'aside',
        name: 'Rent money',
        type: 'savings',
        balance: 5000,
        currency: 'EGP',
        colorValue: 0xFF43A047,
        setAside: true));
    await app.load();

    expect(app.totalLiquidAccountsValue, closeTo(15000, 0.01));
    expect(app.availableCashNow, closeTo(10000, 0.01),
        reason: 'the forecast must not open with reserved money');
  });

  test('a goal with no date and no monthly target is named', () async {
    final app = await base();
    final now = DateTime.now();
    await app.addSavingsGoal(SavingsGoal(
      id: 'g_open',
      name: 'New laptop',
      targetAmount: 30000,
      currentAmount: 2000,
      currency: 'EGP',
      targetDate: null,
      monthlyTarget: null,
      createdAt: now,
      colorValue: 0xFF1E88E5,
    ));
    await app.addSavingsGoal(SavingsGoal(
      id: 'g_planned',
      name: 'Trip',
      targetAmount: 10000,
      currentAmount: 0,
      currency: 'EGP',
      targetDate: DateTime(now.year + 1, now.month, 1),
      createdAt: now,
      colorValue: 0xFF43A047,
    ));
    await app.load();

    final without = app.goalsWithoutPlan.map((g) => g.id).toList();
    expect(without, contains('g_open'));
    expect(without, isNot(contains('g_planned')));
  });
}
