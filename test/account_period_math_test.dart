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
          {String? group, String accountId = 'cib'}) =>
      AppTransaction(
        id: id,
        type: type,
        amount: amount,
        description: id,
        accountId: accountId,
        // A plain entry is not a transfer: only the rows that carry a group
        // are, which is what the filter test needs to tell apart.
        categoryId: type == 'income'
            ? 'sys_deposit'
            : (group != null ? 'sys_transfer' : 'cat_food'),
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

  test('a day with nothing on it has no figure', () {
    final totals = AccountPeriodMath.dayNet(
        app, bank, const <AppTransaction>[], (d) => '${d.year}-${d.month}');
    expect(totals, isEmpty);
  });
}
