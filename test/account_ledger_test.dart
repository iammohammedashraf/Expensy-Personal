// The account page's list is one list: the transactions plus the lends, the
// gam3ya turns and the loan instalments that moved the same account. These
// tests hold the merge and the chips without building the screen.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/models/models.dart';
import 'package:expensy/utils/account_ledger.dart';

AppTransaction _tx(
  String id, {
  String type = 'expense',
  double amount = 100,
  String categoryId = 'food',
  String? transferGroupId,
  DateTime? date,
}) =>
    AppTransaction(
      id: id,
      type: type,
      amount: amount,
      description: id,
      accountId: 'acc',
      categoryId: categoryId,
      date: date ?? DateTime(2026, 12, 20),
      transferGroupId: transferGroupId,
    );

LendedMoney _lend(
  String id, {
  String type = 'lent',
  double amount = 5000,
  String? accountId = 'acc',
  DateTime? date,
}) =>
    LendedMoney(
      id: id,
      personId: 'p1',
      amount: amount,
      type: type,
      accountId: accountId,
      date: date ?? DateTime(2026, 12, 18),
    );

Gam3yaPaymentRecord _gam(
  String id, {
  double amount = 500,
  String? accountId = 'acc',
  DateTime? date,
}) =>
    Gam3yaPaymentRecord(
      id: id,
      gam3yaId: 'g1',
      monthIndex: 0,
      date: date ?? DateTime(2026, 12, 10),
      amount: amount,
      accountId: accountId,
    );

LoanPayment _instalment(
  String id, {
  double amount = 1200,
  String? accountId = 'acc',
  DateTime? date,
}) =>
    LoanPayment(
      id: id,
      loanId: 'l1',
      date: date ?? DateTime(2026, 12, 5),
      amount: amount,
      currency: 'EGP',
      accountId: accountId,
    );

List<LedgerRow> _merge({
  Iterable<AppTransaction> transactions = const [],
  Iterable<LendedMoney> lends = const [],
  Iterable<Gam3yaPaymentRecord> gam3ya = const [],
  Iterable<LoanPayment> loans = const [],
}) =>
    mergeLedgerRows(
      accountId: 'acc',
      transactions: transactions,
      lends: lends,
      gam3yaPayments: gam3ya,
      loanPayments: loans,
      personName: (id) => 'Mom',
      gam3yaName: (id) => 'Circle',
      loanName: (id) => 'Car loan',
    );

void main() {
  group('the merge carries every kind that moved the account', () {
    test('a lend is money out and a borrow is money in', () {
      final rows = _merge(lends: [
        _lend('a'),
        _lend('b', type: 'borrowed', amount: 3000),
      ]);
      final byId = {for (final r in rows) r.id: r};
      expect(byId['lend:a']!.amount, -5000);
      expect(byId['lend:a']!.kind, LedgerKind.lend);
      expect(byId['lend:b']!.amount, 3000);
      expect(byId['lend:b']!.kind, LedgerKind.borrow);
    });

    test('a gam3ya turn and a loan instalment are money out', () {
      final rows = _merge(gam3ya: [_gam('g')], loans: [_instalment('i')]);
      final byId = {for (final r in rows) r.id: r};
      expect(byId['gam3ya:g']!.amount, -500);
      expect(byId['gam3ya:g']!.label, 'Circle');
      expect(byId['loan:i']!.amount, -1200);
      expect(byId['loan:i']!.label, 'Car loan');
    });

    test('a row that belongs to another account is not on this list', () {
      final rows = _merge(
        lends: [_lend('a', accountId: 'other')],
        gam3ya: [_gam('g', accountId: 'other')],
        loans: [_instalment('i', accountId: 'other')],
      );
      expect(rows, isEmpty);
    });

    test('a skipped period moved nothing and is not a row', () {
      final rows = _merge(
        gam3ya: [_gam('g', amount: 0)],
        loans: [_instalment('i', amount: 0)],
      );
      expect(rows, isEmpty);
    });

    test('newest first, and one day keeps a stable order', () {
      final rows = _merge(
        transactions: [_tx('t', date: DateTime(2026, 12, 20))],
        lends: [_lend('a', date: DateTime(2026, 12, 18))],
        gam3ya: [_gam('g', date: DateTime(2026, 12, 20))],
      );
      expect(rows.map((r) => r.id).toList(),
          ['gam3ya:g', 'tx:t', 'lend:a']);
    });
  });

  group('the four chips over the merged list', () {
    List<LedgerRow> rows() => _merge(
          transactions: [
            _tx('income', type: 'income', categoryId: 'salary'),
            _tx('expense'),
            _tx('transfer',
                categoryId: 'sys_transfer', transferGroupId: 'grp'),
            _tx('deposit', categoryId: 'sys_deposit'),
            _tx('correction', type: 'correction', categoryId: 'sys_withdraw'),
          ],
          lends: [_lend('a')],
          gam3ya: [_gam('g')],
          loans: [_instalment('i')],
        );

    List<String> ids(String filter) => rows()
        .where((r) => ledgerRowMatchesFilter(r, filter))
        .map((r) => r.id)
        .toList();

    test('income is what the transactions table calls income', () {
      final income = ids('income');
      expect(income, contains('tx:income'));
      // A lend, a turn and an instalment are not income.
      expect(income, isNot(contains('lend:a')));
      expect(income, isNot(contains('gam3ya:g')));
      expect(income, isNot(contains('loan:i')));
    });

    test('expense is what the transactions table calls spending', () {
      final expense = ids('expense');
      expect(expense, contains('tx:expense'));
      // A lend is money out but it is not spending, and neither is a turn or
      // an instalment: each is money in / out.
      expect(expense, isNot(contains('lend:a')));
      expect(expense, isNot(contains('gam3ya:g')));
      expect(expense, isNot(contains('loan:i')));
    });

    test('money in / out is everything else that moved the balance', () {
      final dw = ids('dw');
      // The transfer, the deposit, the lend, the turn and the instalment.
      expect(dw, containsAll(<String>[
        'tx:transfer',
        'tx:deposit',
        'lend:a',
        'gam3ya:g',
        'loan:i',
      ]));
      // A correction has its own section and is not money in or out.
      expect(dw, isNot(contains('tx:correction')));
      // Nothing that is income or spending is in it either.
      expect(dw, isNot(contains('tx:income')));
      expect(dw, isNot(contains('tx:expense')));
    });

    test('all shows every row', () {
      expect(ids('all').length, rows().length);
    });
  });

  group('a row the schedule still owes him', () {
    LedgerRow due(String id, DateTime date, {double amount = -500}) =>
        LedgerRow(
          id: id,
          kind: LedgerKind.gam3yaTurn,
          date: date,
          amount: amount,
          currency: 'EGP',
          label: 'Circle',
          pending: true,
        );

    test('sits on the day it is due, under what already moved', () {
      final rows = mergeLedgerRows(
        accountId: 'acc',
        transactions: [_tx('t', date: DateTime(2026, 12, 20))],
        lends: const [],
        gam3yaPayments: const [],
        loanPayments: const [],
        pendingRows: [
          due('due:same-day', DateTime(2026, 12, 20)),
          due('due:later', DateTime(2026, 12, 25)),
        ],
      );
      expect(rows.map((r) => r.id).toList(),
          ['due:later', 'tx:t', 'due:same-day']);
      expect(rows.last.pending, isTrue);
      expect(rows.first.pending, isTrue);
      expect(rows[1].pending, isFalse);
    });

    test('is money in / out, never income and never spending', () {
      final row = due('due:g0', DateTime(2026, 12, 20));
      expect(ledgerRowMatchesFilter(row, 'dw'), isTrue);
      expect(ledgerRowMatchesFilter(row, 'income'), isFalse);
      expect(ledgerRowMatchesFilter(row, 'expense'), isFalse);
      expect(ledgerRowMatchesFilter(row, 'all'), isTrue);
    });
  });
}
