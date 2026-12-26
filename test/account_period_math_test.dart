// The account page's own two figures: what the period moved by transfer, and
// what each day came to. Both were wrong in the same way - they added up rows
// without asking whether a row was already part of another one.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppProvider app;
  late Account bank;
  late Account card;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    app = AppProvider();
    bank = Account(
        id: 'cib',
        name: 'CIB',
        type: 'bank',
        balance: 7.81,
        currency: 'EGP',
        colorValue: 0xFF1E88E5);
    card = Account(
        id: 'cib_card',
        name: 'CIB Card',
        type: 'debit',
        balance: 0,
        currency: 'EGP',
        colorValue: 0xFF1E88E5,
        linkedAccountId: 'cib');
    app.accounts = [bank, card];
  });

  AppTransaction tx(String id, String type, double amount, DateTime date,
          {String? group, String accountId = 'cib', String? categoryId}) =>
      AppTransaction(
        id: id,
        type: type,
        amount: amount,
        description: id,
        accountId: accountId,
        // A plain entry is not a transfer: only the rows that carry a group
        // are, which is what the filter test needs to tell apart.
        categoryId: categoryId ??
            (type == 'income'
                ? 'sys_deposit'
                : (group != null ? 'sys_transfer' : 'cat_food')),
        date: date,
        transferGroupId: group,
      );

  test('a transfer is counted once, and both legs on one account are one '
      'movement', () {
    final day = DateTime(2026, 12, 22);
    final rows = [
      // A transfer out of CIB into the CIB debit card: both legs land on CIB,
      // because the card's balance lives in the bank account.
      tx('out', 'expense', 480.00, day, group: 'g1'),
      tx('in', 'income', 482.50, day, group: 'g1'),
      // A plain transfer out to another account: one leg only.
      tx('out2', 'expense', 100.00, day, group: 'g2', accountId: 'cib'),
    ];

    final moved = AccountPeriodMath.transfersMoved(app, bank, rows);

    // 482.50 - 480.00 - 100.00, not 480 + 482.50 + 100.
    expect(moved, closeTo(-97.50, 0.001));
  });

  test('a day total is the account movement, fees included', () {
    final day = DateTime(2026, 12, 22);
    final rows = [
      tx('out', 'expense', 480.00, day, group: 'g1'),
      tx('in', 'income', 482.50, day, group: 'g1'),
      // The two fees the transfer carried: their own rows, folded into the
      // transfer's row on screen, still money that left the account.
      tx('fee1', 'expense', 0.50, day),
      tx('fee2', 'expense', 0.50, day),
      tx('amazon', 'expense', 29.00, day),
    ];

    final totals = AccountPeriodMath.dayNet(
        app, bank, rows, (d) => '${d.year}-${d.month}-${d.day}');

    expect(totals['2026-12-22'], closeTo(-27.50, 0.001),
        reason: '-480 + 482.50 - 0.50 - 0.50 - 29.00');
  });

  test('Money in / out shows transfers, and the other two do not', () {
    final transfer = tx('t', 'expense', 480.00, DateTime(2026, 12, 22),
        group: 'g1');
    final income = tx('i', 'income', 10.00, DateTime(2026, 12, 22));
    final spend = tx('e', 'expense', 29.00, DateTime(2026, 12, 22));
    final deposit = AppTransaction(
        id: 'd',
        type: 'income',
        amount: 5,
        description: 'd',
        accountId: 'cib',
        categoryId: 'sys_deposit',
        date: DateTime(2026, 12, 22));

    expect(accountRowMatchesFilter(transfer, 'dw'), isTrue,
        reason: 'a transfer is money in or out');
    expect(accountRowMatchesFilter(deposit, 'dw'), isTrue);
    // The chip and the period's moved figure carry one name, so they carry one
    // set: a correction is in the period's Balance changes, not here.
    final correction = AppTransaction(
        id: 'c',
        type: 'correction',
        amount: 5,
        description: 'c',
        accountId: 'cib',
        categoryId: 'sys_deposit',
        date: DateTime(2026, 12, 22));
    expect(accountRowMatchesFilter(correction, 'dw'), isFalse);
    expect(accountRowMatchesFilter(transfer, 'income'), isFalse);
    expect(accountRowMatchesFilter(transfer, 'expense'), isFalse);
    expect(accountRowMatchesFilter(income, 'income'), isTrue);
    expect(accountRowMatchesFilter(spend, 'expense'), isTrue);
    expect(accountRowMatchesFilter(transfer, 'all'), isTrue);
  });

  test('a balance correction moves the day the way it moved the balance', () {
    // The row a hand edit posts is type 'correction'; its direction is its
    // category. Reading the type alone made money added read as money taken.
    AppTransaction correction(String id, String category, double amount) =>
        AppTransaction(
            id: id,
            type: 'correction',
            amount: amount,
            description: id,
            accountId: 'cib',
            categoryId: category,
            date: DateTime(2026, 12, 22));
    final totals = AccountPeriodMath.dayNet(
        app,
        bank,
        [
          correction('added', 'sys_deposit', 500),
          correction('taken', 'sys_withdraw', 120),
        ],
        (d) => '${d.year}-${d.month}-${d.day}');
    expect(totals['2026-12-22'], closeTo(380, 0.001),
        reason: '+500 added to the account, -120 taken out of it');
  });

  test('a neutral row logged on its own is in the moved figure', () {
    // A deposit or a withdrawal he logged without a second account: no
    // transfer group, so it is not a transfer, and neutral, so it is not
    // income or spending. It used to be in no figure at all while the day
    // header above counted it.
    final day = DateTime(2026, 12, 22);
    final rows = [
      AppTransaction(
          id: 'dep',
          type: 'income',
          amount: 500,
          description: 'dep',
          accountId: 'cib',
          categoryId: 'sys_deposit',
          date: day),
      AppTransaction(
          id: 'wd',
          type: 'expense',
          amount: 120,
          description: 'wd',
          accountId: 'cib',
          categoryId: 'sys_withdraw',
          date: day),
    ];

    expect(AccountPeriodMath.movedMoney(app, bank, rows),
        closeTo(380, 0.001),
        reason: '+500 in and -120 out, both money that moved');
  });

  test('a correction stays out of the moved figure', () {
    // It is the balance's own change and the period line carries it in its
    // own figure, so counting it here would count it twice.
    final row = AppTransaction(
        id: 'c',
        type: 'correction',
        amount: 200,
        description: 'c',
        accountId: 'cib',
        categoryId: 'sys_deposit',
        date: DateTime(2026, 12, 22));

    expect(AccountPeriodMath.movedMoney(app, bank, [row]), 0);
  });

  test('the four figures and the day headers account for every row', () {
    // The rule: no row that changes the balance can be absent from every
    // figure on the period line. The day headers sum every row, so the four
    // figures must sum to the same thing.
    final day = DateTime(2026, 12, 22);
    final rows = [
      // A real income category, not the helper's default sys_deposit: a
      // deposit is neutral money moved, so it is in the moved figure and not
      // in income, and this row is meant to be income.
      tx('inc', 'income', 100, day, categoryId: 'cat_salary'),
      tx('exp', 'expense', 30, day),
      tx('tr', 'expense', 50, day, group: 'g1'),
      AppTransaction(
          id: 'dep',
          type: 'income',
          amount: 500,
          description: 'dep',
          accountId: 'cib',
          categoryId: 'sys_deposit',
          date: day),
      AppTransaction(
          id: 'cor',
          type: 'correction',
          amount: 200,
          description: 'cor',
          accountId: 'cib',
          categoryId: 'sys_deposit',
          date: day),
    ];

    final sums = AccountPeriodMath.periodSums(app, bank, rows, const []);
    expect(sums.income, closeTo(100, 0.001));
    expect(sums.expense, closeTo(30, 0.001));
    expect(sums.moved, closeTo(450, 0.001),
        reason: '-50 out by transfer, +500 by deposit');
    expect(sums.balanceChanges, closeTo(200, 0.001));

    final headers = AccountPeriodMath.dayNet(
        app, bank, rows, (d) => '${d.year}-${d.month}-${d.day}');
    final headerSum = headers.values.fold(0.0, (a, b) => a + b);
    expect(sums.income - sums.expense + sums.moved + sums.balanceChanges,
        closeTo(headerSum, 0.001),
        reason: 'every row is in exactly one of the four figures');
  });

  test('a row recorded through a card counts on the account that paid', () {
    // A payment entered on the debit card is stored against the bank that
    // holds the card's balance, with the card kept as the account it was made
    // through. The card's page lists it; its money never moved there.
    final row = AppTransaction(
        id: 'r',
        type: 'expense',
        amount: 40,
        description: 'r',
        accountId: 'cib',
        paidViaAccountId: 'cib_card',
        categoryId: 'cat_food',
        date: DateTime(2026, 12, 22));

    expect(AccountPeriodMath.movesBalance(app, bank, row), isTrue);
    expect(AccountPeriodMath.movesBalance(app, card, row), isFalse,
        reason: 'the card holds no balance of its own');

    final label = (DateTime d) => '${d.year}-${d.month}-${d.day}';
    expect(AccountPeriodMath.dayNet(app, card, [row], label), isEmpty,
        reason: 'a row the balance never saw is not a day figure');
    expect(AccountPeriodMath.dayNet(app, bank, [row], label)['2026-12-22'],
        closeTo(-40, 0.001));
  });

  test('a day with nothing on it has no figure', () {
    final totals = AccountPeriodMath.dayNet(
        app, bank, const <AppTransaction>[], (d) => '${d.year}-${d.month}');
    expect(totals, isEmpty);
  });

  // The seam the gate found: a tapped figure opened a list that did not add up
  // to it. The moved figure counts every row that moved the balance without
  // being income or spending, so the chip has to show those same rows.
  test('the moved figure and its list carry the same rows', () {
    final day = DateTime(2026, 12, 22);
    final transfer = tx('t', 'expense', 480.00, day, group: 'g1');
    final deposit = tx('d', 'income', 5.00, day, categoryId: 'sys_deposit');
    // A neutral flow the chip used to leave out, and a certificate purchase.
    final gam3ya = tx('gm', 'expense', 200.00, day,
        categoryId: 'sys_gam3ya_contribution');
    final cert = AppTransaction(
        id: 'cert',
        type: 'expense',
        amount: 1000,
        description: 'cert',
        accountId: 'cib',
        categoryId: 'sys_investment',
        date: day);
    final spend = tx('e', 'expense', 29.00, day);
    final rows = [transfer, deposit, gam3ya, cert, spend];

    final sums = AccountPeriodMath.periodSums(app, bank, rows, const []);
    expect(sums.moved, closeTo(-480 + 5 - 200 - 1000, 0.001),
        reason: 'the figure counts the neutral flow and the certificate');

    final listed = rows.where((t) => accountRowMatchesFilter(t, 'dw')).toList();
    final listedTotal = listed.fold<double>(
        0, (s, t) => s + (t.type == 'income' ? t.amount : -t.amount));
    expect(listedTotal, closeTo(sums.moved, 0.001),
        reason: 'what the chip lists is what the figure says');
    expect(listed.map((t) => t.id), containsAll(['gm', 'cert']));
    expect(listed.map((t) => t.id), isNot(contains('e')),
        reason: 'spending is not money in or out');
  });

  test('income lists only the rows its figure counted', () {
    // The page lists a row recorded through this account even when its money
    // moved in the account that holds the balance; no figure counts it, so its
    // tap must not list it either. The caller passes movesBalance, which needs
    // the database, so the contract is what is held here.
    final day = DateTime(2026, 12, 22);
    final here = tx('i', 'income', 10.00, day);
    expect(accountRowMatchesFilter(here, 'income', movedHere: false), isFalse,
        reason: 'a row whose money moved elsewhere is not this figure');
    expect(accountRowMatchesFilter(here, 'income', movedHere: true), isTrue);
    expect(accountRowMatchesFilter(here, 'expense', movedHere: false), isFalse);
    expect(accountRowMatchesFilter(here, 'all', movedHere: false), isTrue,
        reason: 'the full list still shows it, as context');
  });
}
