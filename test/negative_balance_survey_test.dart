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
// skip would lose it, and the page total skipped it too, so the accounts page
// and the Worth sheet disagreed about the same two rows).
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
    expect(app.totalBalance, closeTo(1500, 0.01),
        reason: 'the page total has to agree with the Worth sheet: it skips a '
            'mirror, not a debt of its own');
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

  test('the two debt rows partition the group total', () async {
    final app = await base();
    await app.addAccount(acc('main', 'bank', 2000));
    await app.addAccount(acc('visa', 'credit', -1000));
    await app.addAccount(acc('bnpl', 'paylater', -200));
    await app.addAccount(acc('overdrawn', 'bank', -500));
    // A linked debit card is a mirror of the bank, not a fourth debt.
    await app.addAccount(acc('debit', 'debit', -500, linked: 'main'));
    await app.load();

    expect(app.totalCardDebtAccounts, closeTo(1200, 0.01),
        reason: 'the credit card and the paylater account');
    expect(app.totalOverdrawnAccounts, closeTo(500, 0.01),
        reason: 'the bank account below zero, and only it');
    expect(app.totalCardDebtAccounts + app.totalOverdrawnAccounts,
        closeTo(app.totalDebtAccounts, 0.01),
        reason: 'two rows on the sheet, one group total above them');
    expect(app.totalDebtAccounts, closeTo(1700, 0.01),
        reason: 'the linked debit card adds nothing to either row');
  });

  test('every part of what he owes is in the liabilities total', () async {
    final app = await base();
    await app.addAccount(acc('main', 'bank', 5000));
    await app.addAccount(acc('overdrawn', 'bank', -500));
    await app.addLoan(Loan(
        id: 'ln1',
        name: 'Car',
        principal: 1200,
        currency: 'EGP',
        startDate: DateTime(2025, 1, 1),
        endDate: DateTime(2026, 1, 1),
        reminderDay: 10));
    await app.addLended(LendedMoney(
        id: 'borrowed1',
        personId: 'p1',
        amount: 300,
        type: 'borrowed',
        date: DateTime(2025, 6, 1),
        currency: 'EGP'));
    await app.addRecurring(RecurringPayment(
        id: 'r1',
        name: 'TV',
        accountId: 'main',
        categoryId: 'cw_general_misc',
        amount: 100,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2025, 6, 1),
        nextDate: DateTime(2025, 6, 1),
        endDate: DateTime(2025, 9, 1),
        recurringType: 'installment'));
    await app.load();

    // Each part non-zero, so dropping one from the total changes the figure
    // instead of passing silently.
    expect(app.totalDebtAccounts, closeTo(500, 0.01));
    expect(app.totalOutstandingLoanDebt, closeTo(1200, 0.01));
    expect(app.totalBorrowedMoneyValue, closeTo(300, 0.01));
    expect(app.totalInstalmentCommitments, closeTo(400, 0.01));

    expect(
        app.totalWealthLiabilities,
        closeTo(
            app.totalDebtAccounts +
                app.totalOutstandingLoanDebt +
                app.totalBorrowedMoneyValue +
                app.totalInstalmentCommitments,
            0.01),
        reason: 'debt accounts, loan debt, borrowed money, instalments: four '
            'parts and nothing else');
  });

  test('card room and card commitments leave out the same accounts', () async {
    final app = await base();
    await app.addAccount(Account(
        id: 'visa',
        name: 'Visa',
        type: 'credit',
        balance: -200,
        creditLimit: 5000,
        currency: 'EGP',
        colorValue: 0xFFE53935));
    // An account he left out of totals must not lend its room to the header.
    await app.addAccount(Account(
        id: 'hidden',
        name: 'Hidden',
        type: 'credit',
        balance: -100,
        creditLimit: 1000,
        currency: 'EGP',
        colorValue: 0xFF8E24AA,
        excludeFromTotal: true));
    // The pair carries its own debit skip: a debit card adds no room.
    await app.addAccount(acc('debit', 'debit', 0, linked: 'visa'));
    await app.addRecurring(RecurringPayment(
        id: 'plan1',
        name: 'Phone',
        accountId: 'visa',
        categoryId: 'cw_general_misc',
        amount: 100,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2025, 6, 1),
        nextDate: DateTime(2025, 6, 1),
        endDate: DateTime(2025, 9, 1),
        recurringType: 'installment'));
    await app.load();

    // 4,400 rather than 4,800: the room a card has left now subtracts what its
    // running plans will still bill, so the commitment line below is a figure
    // to read rather than a second subtraction to make. 1.22.11.6.160.
    expect(app.totalCardsAvailable, closeTo(4400, 0.01),
        reason: 'the Visa limit less what it owes, plans included; the excluded '
            'card and the debit card add nothing');
    expect(app.totalCardsCommitted, closeTo(400, 0.01),
        reason: 'the plan still to be billed on the Visa');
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

  test('a card balance and a paylater balance are both out of Available',
      () async {
    final app = await base();
    await app.addAccount(acc('main', 'bank', 2000));
    await app.load();
    expect(app.availableCashNow, closeTo(2000, 0.01));

    // Card debt is not a negative cash balance, and neither is a paylater
    // balance: both are money owed on a card, both sit on the liability side of
    // net worth, and neither takes anything off the cash he can spend today.
    // The two are asserted in one case so they cannot drift apart again.
    await app.addAccount(acc('bnpl', 'paylater', -300));
    await app.load();
    expect(app.availableCashNow, closeTo(2000, 0.01),
        reason: 'a paylater balance is a card debt, not less cash');

    await app.addAccount(acc('visa', 'credit', -300));
    await app.load();
    expect(app.availableCashNow, closeTo(2000, 0.01),
        reason: 'and a credit-card balance is the same kind of thing');
    expect(app.liveNetWorth, closeTo(1400, 0.01),
        reason: 'both are owed, so net worth carries 600 of debt once');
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
