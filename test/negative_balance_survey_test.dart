// test/negative_balance_survey_test.dart
// The survey behind the overdraft ruling, pinned.
//
// Available now takes an overdraft off the figure (see overdraft_test.dart).
// Every other total that reaches the accounts set was read one by one, and
// each one is asserted here so a later change has to argue with a test rather
// than quietly move the arithmetic.
//
// Most of these pin behaviour the ruling keeps, so they are green on the branch
// before and after. Two are red proofs: a debit card that mirrors a bank
// account is not a second debt (the liability side used to count it), and a
// debit card with no bank behind it is a debt of its own (an unconditional
// skip would lose it).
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

  test('a debit card\'s own balance is not a second debt', () async {
    final app = await base();
    await app.addAccount(acc('bank', 'bank', -500));
    // The card mirrors the bank account. Its stored balance is a view of the
    // same 500, so neither the page total nor the liability side may add it
    // again: the accounts page already reads 500 for these two accounts, and
    // the Worth sheet has to agree with it.
    await app.addAccount(acc('debit', 'debit', -500, linked: 'bank'));
    await app.load();

    expect(app.totalBalance, closeTo(-500, 0.01),
        reason: 'the bank account is the debt, the card is a view of it');
    expect(app.totalDebtAccounts, closeTo(500, 0.01),
        reason: 'the overdraft is counted once, on the account that holds it');
    expect(app.liveNetWorth, closeTo(-500, 0.01),
        reason: 'and net worth carries it once, not twice');
  });

  test('a debit card with no bank behind it is a debt of its own', () async {
    final app = await base();
    await app.addAccount(acc('main', 'bank', 2000));
    // No linkedAccountId: nothing behind the card is counted anywhere else, so
    // the -500 it holds is the only record of that debt. A restore or an import
    // is how a row like this arrives; the form always asks for the bank.
    await app.addAccount(acc('orphanDebit', 'debit', -500));
    await app.load();

    expect(app.totalDebtAccounts, closeTo(500, 0.01),
        reason: 'the skip is for a mirror, and this card mirrors nothing');
    expect(app.liveNetWorth, closeTo(1500, 0.01),
        reason: '2000 in the bank against 500 owed on the card');
    expect(app.totalBalance, closeTo(2000, 0.01),
        reason: 'the page total still skips every debit card, linked or not');
  });

  test('a debit card with an empty link is not a mirror either', () async {
    final app = await base();
    // balanceAccountIdFor treats an empty link as no link, so the debt side
    // has to read it the same way: an empty string is not a bank account.
    await app.addAccount(acc('emptyLink', 'debit', -300, linked: ''));
    await app.load();

    expect(app.totalDebtAccounts, closeTo(300, 0.01),
        reason: 'nothing is behind it, so the debt is counted here');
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
