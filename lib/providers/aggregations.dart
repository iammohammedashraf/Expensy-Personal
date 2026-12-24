// lib/providers/aggregations.dart
// note: Pure functional financial aggregation engine for income, expense, and category totals.

import '../models/models.dart';

typedef CurrencyConverter = double Function(double amount, String currency);
typedef TransactionCurrencyResolver = String Function(AppTransaction tx);

/// What has to be set aside each month for money that falls due on [due]: the
/// months the pot is divided across, and the monthly amount rounded up to a
/// whole unit of the currency.
///
/// The month count returned is always the number the pot is divided by, so the
/// line can print it and the figures cannot disagree. What falls due in the
/// current month is taken out of the pot first and the rest is divided across
/// the months after it; when nothing falls due in the current month, that month
/// is one of the months counted, because its money is still there to be put
/// aside. When the due date is inside the current month there is nothing to
/// divide, and the whole amount is what falls due.
({int monthsLeft, double perMonth}) setAsidePerMonth(
  double remaining,
  DateTime due,
  DateTime now, {
  double dueThisMonth = 0,
}) {
  if (remaining <= 0) return (monthsLeft: 0, perMonth: 0);
  final monthsAfter = (due.year - now.year) * 12 + (due.month - now.month);
  if (monthsAfter <= 0) return (monthsLeft: 0, perMonth: remaining);
  final thisMonth = dueThisMonth > 0 ? dueThisMonth : 0.0;
  final pot = remaining - thisMonth;
  final months = thisMonth > 0 ? monthsAfter : monthsAfter + 1;
  if (pot <= 0) return (monthsLeft: months, perMonth: 0);
  return (monthsLeft: months, perMonth: (pot / months).ceilToDouble());
}

class PeriodTotals {
  final double income;
  final double expense;
  final double net;
  final int count;

  const PeriodTotals({
    required this.income,
    required this.expense,
    required this.net,
    required this.count,
  });

  static const zero = PeriodTotals(income: 0.0, expense: 0.0, net: 0.0, count: 0);
}

/// One loan payment's interest part, counted as an expense in reports.
class InterestItem {
  final DateTime date;
  final double amount;
  final String currency;
  final String? accountId;
  const InterestItem(this.date, this.amount, this.currency, this.accountId);
}

class FinancialAggregations {
  /// Set by the provider: interest parts of logged loan payments. Principal
  /// stays out of reports; only interest is an expense.
  static List<InterestItem> Function()? loanInterestSource;

  static List<InterestItem> _interestIn(
      DateTime? start, DateTime? end, String? accountId) {
    final src = loanInterestSource;
    if (src == null) return const [];
    return [
      for (final i in src())
        if ((accountId == null || i.accountId == accountId) &&
            (start == null || !i.date.isBefore(start)) &&
            (end == null || i.date.isBefore(end)))
          i
    ];
  }

  /// Ids of transactions auto-logged by a Gam3ya circle (linked through
  /// gam3ya_payments.transaction_id). Wired by AppProvider. Only those stay
  /// neutral: a manual transaction filed under the Gam3ya category is real
  /// expense/income and counts in totals and budgets. Note: isolates do not
  /// see this static, so isolate payloads carry the id set explicitly.
  static Set<String> Function()? gam3yaLinkedTxIdsSource;

  /// Set by the provider: true when a transaction's account is one the user
  /// left out of totals. An exclusion is a truth filter, not a display filter:
  /// money in an excluded account stays out of spending, the same way it stays
  /// out of the account totals.
  static bool Function(AppTransaction)? excludedAccountSource;

  /// Excludes transfers, debt settlements, and investments from standard income/expense cashflow.
  static bool isExcludedFromTotals(AppTransaction t) {
    return t.isTransfer ||
        t.isInvestment ||
        t.isNeutralFlow ||
        // A balance correction is the account's own figure moving. The neutral
        // category already keeps it out; the type keeps it out even if the
        // category is ever changed.
        t.isCorrection ||
        (gam3yaLinkedTxIdsSource?.call().contains(t.id) ?? false);
  }

  /// Calculates total income and expense within a date range [start, end),
  /// optionally filtered by [accountId] and converted to main currency via [convert].
  static PeriodTotals periodTotals(
    Iterable<AppTransaction> transactions, {
    DateTime? start,
    DateTime? end,
    String? accountId,
    CurrencyConverter? convert,
    TransactionCurrencyResolver? resolveCurrency,
    // Account-split transactions are paid from several accounts. With these
    // two callbacks an account filter counts each account's own share instead
    // of the whole amount (and skips accounts that only share the main id).
    bool Function(AppTransaction t, String accountId)? touchesAccount,
    double Function(AppTransaction t, String accountId)? accountShare,
  }) {
    double income = 0.0;
    double expense = 0.0;
    int count = 0;

    for (final t in transactions) {
      if (isExcludedFromTotals(t)) continue;
      if (excludedAccountSource?.call(t) ?? false) continue;
      if (accountId != null &&
          !(touchesAccount != null
              ? touchesAccount(t, accountId)
              : (t.accountId == accountId ||
                  t.paidViaAccountId == accountId))) {
        continue;
      }
      if (start != null && t.date.isBefore(start)) continue;
      if (end != null && !t.date.isBefore(end)) continue;

      count++;
      final cur = resolveCurrency != null ? resolveCurrency(t) : t.currency;
      final amt = (accountId != null && accountShare != null)
          ? accountShare(t, accountId)
          : t.amount;
      final val = convert != null ? convert(amt, cur) : amt;
      if (t.type == 'income') {
        income += val;
      } else if (t.type == 'expense') {
        expense += val;
      }
    }

    for (final i in _interestIn(start, end, accountId)) {
      expense += convert != null ? convert(i.amount, i.currency) : i.amount;
      count++;
    }

    return PeriodTotals(
      income: income,
      expense: expense,
      net: income - expense,
      count: count,
    );
  }

  /// Calculates category breakdown for expenses (or income) within [start, end).
  /// When [resolveCategoryBucket] is provided, rolls up child categories into the
  /// resolved bucket (e.g. parent category ID). When [getSplits] is provided,
  /// attributes split transactions to their individual split categories.
  static Map<String, double> categoryTotals(
    Iterable<AppTransaction> transactions, {
    DateTime? start,
    DateTime? end,
    String? accountId,
    String type = 'expense',
    CurrencyConverter? convert,
    TransactionCurrencyResolver? resolveCurrency,
    String Function(String categoryId)? resolveCategoryBucket,
    Iterable<TransactionSplit> Function(String txId)? getSplits,
    bool Function(AppTransaction t, String accountId)? touchesAccount,
    double Function(AppTransaction t, String accountId)? accountShare,
  }) {
    final Map<String, double> result = {};

    for (final t in transactions) {
      if (isExcludedFromTotals(t)) continue;
      if (excludedAccountSource?.call(t) ?? false) continue;
      if (t.type != type) continue;
      if (accountId != null &&
          !(touchesAccount != null
              ? touchesAccount(t, accountId)
              : (t.accountId == accountId ||
                  t.paidViaAccountId == accountId))) {
        continue;
      }
      if (start != null && t.date.isBefore(start)) continue;
      if (end != null && !t.date.isBefore(end)) continue;

      // This account's part of the transaction (1.0 when not account-split).
      final share = (accountId != null && accountShare != null && t.amount > 0)
          ? accountShare(t, accountId) / t.amount
          : 1.0;
      final cur = resolveCurrency != null ? resolveCurrency(t) : t.currency;
      final txSplits = getSplits != null ? getSplits(t.id) : const <TransactionSplit>[];
      if (txSplits.isNotEmpty) {
        for (final s in txSplits) {
          if (s.categoryId.isEmpty) continue;
          final bucket = resolveCategoryBucket != null
              ? resolveCategoryBucket(s.categoryId)
              : s.categoryId;
          if (bucket.isEmpty) continue;
          final part = s.amount * share;
          final val = convert != null ? convert(part, cur) : part;
          result[bucket] = (result[bucket] ?? 0.0) + val;
        }
      } else {
        if (t.categoryId.isEmpty) continue;
        final bucket = resolveCategoryBucket != null
            ? resolveCategoryBucket(t.categoryId)
            : t.categoryId;
        if (bucket.isEmpty) continue;
        final part = t.amount * share;
        final val = convert != null ? convert(part, cur) : part;
        result[bucket] = (result[bucket] ?? 0.0) + val;
      }
    }

    if (type == 'expense') {
      for (final i in _interestIn(start, end, accountId)) {
        const id = 'cw_fin_loans';
        final bucket =
            resolveCategoryBucket != null ? resolveCategoryBucket(id) : id;
        if (bucket.isEmpty) continue;
        final val = convert != null ? convert(i.amount, i.currency) : i.amount;
        result[bucket] = (result[bucket] ?? 0.0) + val;
      }
    }

    return result;
  }
}
