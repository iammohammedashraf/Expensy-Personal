// test/negative_balance_survey_test.dart
// The survey behind the overdraft ruling, pinned.
//
// Available now takes an overdraft off the figure (see overdraft_test.dart).
// Every other total that reaches the accounts set was read one by one, and
// each one is asserted here so a later change has to argue with a test rather
// than quietly move the arithmetic. These pin the behaviour the ruling keeps,
// so they are green on the branch before and after: this file is a guard, not
// a red-then-green case.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/home/accounts_overview.dart';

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

  Account acc(String id, String type, double balance,
          {String? linked, bool setAside = false}) =>
      Account(
          id: id,
          name: id,
          type: type,
          balance: balance,
          currency: 'EGP',
          colorValue: 0xFF1E88E5,
          linkedAccountId: linked,
          setAside: setAside);

  test('a card in credit is not taken off what the cards owe', () async {
    final app = await base();
    // He overpaid the Visa: the card holds +200, it does not owe 200 less.
    await app.addAccount(acc('visa', 'credit', 200));
    await app.load();

    expect(app.totalCardsOwed, closeTo(0, 0.01),
        reason: 'a card above zero owes nothing; it does not subtract');
    expect(app.totalDebtAccounts, closeTo(0, 0.01));
    expect(app.totalBalance, closeTo(200, 0.01),
        reason: 'the signed total still carries the credit balance');
  });

  test('the cards header sums what a prepaid card holds, sign and all',
      () async {
    final app = await base();
    await app.addAccount(acc('prepaid', 'prepaid', -150));
    await app.load();

    expect(app.totalCardsBalance, closeTo(-150, 0.01),
        reason: 'the header adds the stored balance, it does not clamp at zero');
  });

  test('a debit card is off the page total, and the debt side still counts it',
      () async {
    final app = await base();
    await app.addAccount(acc('bank', 'bank', -500));
    // The card mirrors the bank account, so its own row must not add to the
    // page total. Whether it adds to the debt side is the open question.
    await app.addAccount(acc('debit', 'debit', -500, linked: 'bank'));
    await app.load();

    expect(app.totalBalance, closeTo(-500, 0.01),
        reason: 'the bank account is the debt, the card is a view of it');

    // Known gap, reported for a ruling and pinned here so a change has to
    // argue with a test. totalDebtAccounts has no debit skip, so a stored
    // balance on a debit card is counted beside the bank account behind it.
    // Nothing in the app writes one - the account form stores 0 for a debit
    // card and only keeps a stored figure on edit - so this needs a backup or
    // an import carrying one to be reachable.
    expect(app.totalDebtAccounts, closeTo(1000, 0.01),
        reason: 'today the liability side counts both; the page total does not');
  });

  test('the Home accounts card counts an overdrawn account, sign and all',
      () async {
    final app = await base();
    await app.addAccount(acc('main', 'bank', 2000));
    await app.load();
    final before = AccountsOverview.ownedTotal(app);

    await app.addAccount(acc('overdrawn', 'bank', -500));
    await app.load();

    expect(AccountsOverview.tierTotal(app, setAside: false), closeTo(1500, 0.01),
        reason: 'the tier sums the accounts in it; the debt is one of them');
    expect(AccountsOverview.ownedTotal(app), closeTo(before - 500, 0.01));
  });

  test('what is safe to spend floors at zero while Available shows the debt',
      () async {
    final app = await base();
    await app.addAccount(acc('main', 'bank', 2000));
    await app.addAccount(acc('overdrawn', 'bank', -2500));
    await app.load();

    final plan = app.buildCashFlowPlanView();
    expect(plan.availableNow, closeTo(-500, 0.01),
        reason: 'Available is where the debt shows');
    expect(plan.safeToSpend, closeTo(0, 0.01),
        reason: 'safe to spend never reads as money he may spend when he is '
            'already short; the sheet shows Available beside it');
  });

  test('an overdrawn account he set aside is off Available and in net worth',
      () async {
    final app = await base();
    await app.addAccount(acc('main', 'bank', 2000));
    await app.load();
    final before = (app.availableCashNow, app.liveNetWorth);

    await app.addAccount(acc('aside', 'bank', -500, setAside: true));
    await app.load();

    expect(app.availableCashNow, closeTo(before.$1, 0.01),
        reason: 'set aside is out of the spending figure, sign and all');
    expect(app.liveNetWorth, closeTo(before.$2 - 500, 0.01),
        reason: 'it is still money owed, so net worth still carries it');
  });
}
