// The account page's list is one list of everything that moved that account's
// money, not only the rows of the transactions table. A lend, a gam3ya turn and
// a loan instalment each live in their own table and each moves the balance
// without ever becoming a transaction, so no widening of a transaction
// predicate can find them.
//
// This file is the one place that says what a row of that list is and which
// chip shows it. The list itself is built elsewhere; the rule lives here so a
// test can hold it without building a screen.

import '../models/models.dart';

/// What kind of event a row is. The transactions table keeps its own meaning;
/// the other kinds are read from their own tables and drawn as their own rows.
enum LedgerKind { transaction, lend, borrow, gam3yaTurn, loanInstalment }

/// One row of the account page's list.
class LedgerRow {
  /// Stable across rebuilds: the kind and the record's own id.
  final String id;
  final LedgerKind kind;

  /// The day the row sits on, and the day its money counts towards.
  final DateTime date;

  /// Signed: positive is money into the account, negative is money out of it.
  final double amount;
  final String currency;

  /// The row's own words, from the record it was read from.
  final String label;

  /// The transaction behind the row, when the row is one.
  final AppTransaction? transaction;

  const LedgerRow({
    required this.id,
    required this.kind,
    required this.date,
    required this.amount,
    required this.currency,
    required this.label,
    this.transaction,
  });

  /// A transaction row moves money in or out by its own type; every other kind
  /// carries the sign it was built with.
  double get signedAmount => amount;
}

/// The rule for one transaction row under one chip. Kept as a free function so
/// both the account page and the merged list answer with the same words.
bool ledgerTxMatches(AppTransaction t, String filter) {
  switch (filter) {
    case 'income':
      return t.type == 'income' && !t.isTransfer;
    case 'expense':
      return t.type == 'expense' && !t.isTransfer;
    case 'dw':
      // The chip and the period's figure carry one name, so they carry one
      // set: a correction has its own section and its own figure, and is not
      // money in or out.
      return !t.isCorrection &&
          (t.isTransfer ||
              t.categoryId == 'sys_deposit' ||
              t.categoryId == 'sys_withdraw');
  }
  return true;
}

/// Which rows each chip shows, over the merged list.
///
/// Income and Expense are what the transactions table calls them. Money in /
/// out is everything else that moved the balance: a transfer, a deposit, a
/// withdrawal, and every row that is not a transaction at all - a lend, a
/// gam3ya turn, a loan instalment - because none of them is income and none of
/// them is spending. A correction stays out of all three, as it already does.
bool ledgerRowMatchesFilter(LedgerRow row, String filter) {
  final t = row.transaction;
  if (t != null) return ledgerTxMatches(t, filter);
  return filter == 'all' || filter == 'dw';
}

/// Every row of one account's list, newest first.
///
/// [transactions] are the account's transactions, already carrying whatever
/// the caller folds or hides (a fee, the second leg of a pair); the merge does
/// not second-guess them. The other three lists are read from their own
/// tables and kept only where they point at [accountId].
///
/// A lend is money out of the account when he lent it and money in when he
/// borrowed it. A gam3ya turn is the contribution he paid into the circle, so
/// it is money out. A loan instalment is the payment he made, so it is money
/// out. A skipped gam3ya period and a skipped instalment moved nothing and are
/// not rows.
List<LedgerRow> mergeLedgerRows({
  required String accountId,
  required Iterable<AppTransaction> transactions,
  required Iterable<LendedMoney> lends,
  required Iterable<Gam3yaPaymentRecord> gam3yaPayments,
  required Iterable<LoanPayment> loanPayments,
  String Function(String personId)? personName,
  String Function(String gam3yaId)? gam3yaName,
  String Function(String loanId)? loanName,
}) {
  final rows = <LedgerRow>[];

  for (final t in transactions) {
    rows.add(LedgerRow(
      id: 'tx:${t.id}',
      kind: LedgerKind.transaction,
      date: t.date,
      amount: t.amount,
      currency: t.currency,
      label: t.description,
      transaction: t,
    ));
  }

  for (final l in lends) {
    if (l.accountId != accountId) continue;
    final out = l.type == 'lent';
    rows.add(LedgerRow(
      id: 'lend:${l.id}',
      kind: out ? LedgerKind.lend : LedgerKind.borrow,
      date: l.date,
      amount: out ? -l.amount : l.amount,
      currency: l.currency,
      label: personName?.call(l.personId) ?? '',
    ));
  }

  for (final g in gam3yaPayments) {
    if (g.accountId != accountId) continue;
    if (g.isSkipped) continue;
    rows.add(LedgerRow(
      id: 'gam3ya:${g.id}',
      kind: LedgerKind.gam3yaTurn,
      date: g.date,
      amount: -g.amount,
      currency: g.currency,
      label: gam3yaName?.call(g.gam3yaId) ?? '',
    ));
  }

  for (final p in loanPayments) {
    if (p.accountId != accountId) continue;
    if (p.isSkipped) continue;
    rows.add(LedgerRow(
      id: 'loan:${p.id}',
      kind: LedgerKind.loanInstalment,
      date: p.date,
      amount: -p.amount,
      currency: p.currency,
      label: loanName?.call(p.loanId) ?? '',
    ));
  }

  rows.sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    if (byDate != 0) return byDate;
    // Two rows of one day keep a stable order whatever order they arrived in.
    return a.id.compareTo(b.id);
  });
  return rows;
}
