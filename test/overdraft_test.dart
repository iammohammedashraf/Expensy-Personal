// test/overdraft_test.dart
// An account below zero is a debt. It comes off what he can spend instead of
// being left out of the figure, and net worth counts it once - not twice, and
// never as an asset.
//
// This is the arithmetic the round's note has to lay out, so each figure is
// asserted twice: the figure on its own, and the difference an overdraft makes
// to it.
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
    app.settings.minCashReserve = 0;
    return app;
  }

  Account bank(String id, double balance) => Account(
      id: id,
      name: id,
      type: 'bank',
      balance: balance,
      currency: 'EGP',
      colorValue: 0xFF1E88E5);

  test('an overdraft comes off Available', () async {
    final app = await base();
    await app.addAccount(bank('main', 2000));
    await app.load();
    final before = app.availableCashNow;
    expect(before, closeTo(2000, 0.01));

    // 500 owed on a second account.
    await app.addAccount(bank('overdrawn', -500));
    await app.load();

    expect(app.availableCashNow, closeTo(1500, 0.01),
        reason: 'the 500 owed takes the figure down, it does not leave it be');
    expect(app.buildCashFlowPlanView().availableNow, closeTo(1500, 0.01),
        reason: 'the Position screen reads Available from the plan');
  });

  test('the forecast opens on the money he actually has', () async {
    final app = await base();
    await app.addAccount(bank('main', 2000));
    await app.load();
    final planBefore = app.buildCashFlowPlanView();
    final outlookBefore = app.buildOutlook(months: 1).first.opening;

    await app.addAccount(bank('overdrawn', -500));
    await app.load();

    expect(app.buildCashFlowPlanView().safeToSpend,
        closeTo(planBefore.safeToSpend - 500, 0.01),
        reason: 'what is safe to spend is read off the same opening balance');
    expect(app.buildOutlook(months: 1).first.opening,
        closeTo(outlookBefore - 500, 0.01));
  });

  test('net worth counts an overdraft once, as a debt', () async {
    final app = await base();
    await app.addAccount(bank('main', 2000));
    await app.load();
    final before = app.liveNetWorth;

    await app.addAccount(bank('overdrawn', -500));
    await app.load();

    expect(app.liveNetWorth, closeTo(before - 500, 0.01),
        reason: '2000 - 500, not 2000 - 1000 and not 2000');
    expect(app.totalDebtAccounts, closeTo(500, 0.01),
        reason: 'it is a liability, and the only place it is counted');
    expect(app.totalLiquidAccountsValue, closeTo(2000, 0.01),
        reason: 'cash on the asset side is the cash he holds');
    expect(app.totalBalance, closeTo(1500, 0.01),
        reason: 'the accounts page total has always summed the signed balances');
  });

  test('the sheet splits the debt into cards and overdrawn accounts',
      () async {
    // A card, a paylater plan and an overdrawn bank. The two rows have to sum
    // to the group total the sheet draws above them, and the split must not
    // move the total or the headline.
    final app = await base();
    await app.addAccount(bank('main', 2000));
    await app.addAccount(Account(
        id: 'visa',
        name: 'Visa',
        type: 'credit',
        balance: -1000,
        creditLimit: 5000,
        currency: 'EGP',
        colorValue: 0xFFE53935));
    await app.addAccount(Account(
        id: 'bnpl',
        name: 'BNPL',
        type: 'paylater',
        balance: -200,
        currency: 'EGP',
        colorValue: 0xFF8E24AA));
    await app.addAccount(bank('overdrawn', -500));
    await app.load();

    expect(app.totalCardDebtAccounts, closeTo(1200, 0.01));
    expect(app.totalOverdrawnAccounts, closeTo(500, 0.01),
        reason: 'the bank account, under its own name');
    expect(app.totalCardDebtAccounts + app.totalOverdrawnAccounts,
        closeTo(app.totalDebtAccounts, 0.01),
        reason: 'two rows, one total');
    expect(app.totalDebtAccounts, closeTo(1700, 0.01));
    expect(app.liveNetWorth, closeTo(300, 0.01),
        reason: '2000 in cash against 1700 owed: the split moves nothing');
  });

  test('an overdraft on an account left out of totals moves nothing', () async {
    final app = await base();
    await app.addAccount(bank('main', 2000));
    await app.load();
    final before = (app.liveNetWorth, app.availableCashNow);

    await app.addAccount(Account(
        id: 'leftout',
        name: 'leftout',
        type: 'bank',
        balance: -500,
        currency: 'EGP',
        colorValue: 0xFF1E88E5,
        excludeFromTotal: true));
    await app.load();

    expect(app.liveNetWorth, closeTo(before.$1, 0.01));
    expect(app.availableCashNow, closeTo(before.$2, 0.01),
        reason: 'an exclusion is a truth filter on every figure, not one');
  });
}
