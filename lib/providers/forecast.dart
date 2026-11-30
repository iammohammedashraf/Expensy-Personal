// lib/providers/forecast.dart
// note: Pure rolling cash-flow forecast engine (no Flutter imports) so the
// money maths stays testable in isolation from the widgets that draw it.
//
// Model (per month, all amounts already converted to the main currency):
//   closing = opening + confirmed income - commitments - estimated variable spend
// The closing balance of one month is the opening balance of the next, so the
// three months read as one connected plan rather than three separate guesses.

import '../models/models.dart';

/// What a single scheduled line in a forecast month represents.
enum ForecastItemKind { income, recurring, installment, loan, card, savings }

/// One dated line of a forecast month.
class ForecastItem {
  final String label;
  final DateTime date;
  final double amount; // always positive; [kind] decides the direction
  final ForecastItemKind kind;

  const ForecastItem({
    required this.label,
    required this.date,
    required this.amount,
    required this.kind,
  });

  bool get isIncome => kind == ForecastItemKind.income;
}

/// One month of the rolling plan.
class ForecastMonth {
  final DateTime month; // first day of the month
  final double opening;
  final double income;
  final double commitments;
  final double variableEstimate;
  final double variableLow;
  final double variableHigh;
  final double closing;
  final double closingLow;
  final double closingHigh;

  /// Opening cash plus confirmed income minus commitments minus the minimum
  /// reserve. This is what is genuinely free to spend in the month; the
  /// variable estimate is exactly what it is meant to cover.
  final double safeToSpend;

  final List<ForecastItem> items;

  const ForecastMonth({
    required this.month,
    required this.opening,
    required this.income,
    required this.commitments,
    required this.variableEstimate,
    required this.variableLow,
    required this.variableHigh,
    required this.closing,
    required this.closingLow,
    required this.closingHigh,
    required this.safeToSpend,
    required this.items,
  });

  double get net => income - commitments - variableEstimate;
  double get totalOutflows => commitments + variableEstimate;
}

/// Everything the engine needs. All callbacks convert into the main currency.
class ForecastInputs {
  final DateTime today;
  final int months;
  final double openingBalance;
  final List<RecurringPayment> recurring;
  final List<Loan> loans;
  final List<CreditCardStatement> cards;
  final List<SavingsGoal> savingsGoals;
  final double Function(RecurringPayment) recurringAmount;
  final double Function(Loan) loanAmount;
  final double Function(SavingsGoal) savingsAmount;
  final Map<String, double> monthlyExpenseHistory; // 'yyyy-MM' -> expenses
  final double minCashReserve;

  /// Dated lines the caller knows about but the engine does not model itself,
  /// such as a جمعية instalment or money borrowed from a person.
  final List<ForecastItem> extraItems;

  /// Names of the recurring incomes that behave like a salary (monthly). The
  /// plan prefers one of these as the next payday so a one-off larger inflow
  /// cannot hijack the date.
  final List<String> salaryLabels;

  const ForecastInputs({
    required this.today,
    this.months = 3,
    required this.openingBalance,
    this.recurring = const [],
    this.loans = const [],
    this.cards = const [],
    this.savingsGoals = const [],
    required this.recurringAmount,
    required this.loanAmount,
    required this.savingsAmount,
    this.monthlyExpenseHistory = const {},
    this.minCashReserve = 0,
    this.extraItems = const [],
    this.salaryLabels = const [],
  });
}

// ── Date helpers ────────────────────────────────────────────────────────────

DateTime monthStartOf(DateTime d) => DateTime(d.year, d.month);

DateTime addMonths(DateTime d, int n) => DateTime(d.year, d.month + n);

String monthKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';

int daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

DateTime _clampDay(DateTime month, int day) {
  final last = daysInMonth(month);
  return DateTime(month.year, month.month, day < 1 ? 1 : (day > last ? last : day));
}

DateTime _advance(DateTime d, RecurringPayment r) {
  switch (r.freqUnit) {
    case 'days':
      return d.add(Duration(days: r.freqVal <= 0 ? 1 : r.freqVal));
    case 'weeks':
      return d.add(Duration(days: 7 * (r.freqVal <= 0 ? 1 : r.freqVal)));
    case 'years':
      return _clampDay(addMonths(d, 12 * (r.freqVal <= 0 ? 1 : r.freqVal)), d.day);
    case 'months':
    default:
      return _clampDay(addMonths(d, r.freqVal <= 0 ? 1 : r.freqVal), d.day);
  }
}

DateTime _retreat(DateTime d, RecurringPayment r) {
  switch (r.freqUnit) {
    case 'days':
      return d.subtract(Duration(days: r.freqVal <= 0 ? 1 : r.freqVal));
    case 'weeks':
      return d.subtract(Duration(days: 7 * (r.freqVal <= 0 ? 1 : r.freqVal)));
    case 'years':
      return _clampDay(addMonths(d, -12 * (r.freqVal <= 0 ? 1 : r.freqVal)), d.day);
    case 'months':
    default:
      return _clampDay(addMonths(d, -(r.freqVal <= 0 ? 1 : r.freqVal)), d.day);
  }
}

/// Dates a recurring payment falls on inside [from, to), reconstructed from its
/// current [RecurringPayment.nextDate] in either direction so the same schedule
/// can be read for past months (for the spending estimate) and future ones.
List<DateTime> recurringOccurrences(
  RecurringPayment r,
  DateTime from,
  DateTime to,
) {
  final out = <DateTime>[];
  var cursor = DateTime(r.nextDate.year, r.nextDate.month, r.nextDate.day);

  var guard = 0;
  while (cursor.isBefore(from) && guard++ < 600) {
    cursor = _advance(cursor, r);
  }
  guard = 0;
  while (!cursor.isBefore(to) && guard++ < 600) {
    cursor = _retreat(cursor, r);
  }

  guard = 0;
  while (cursor.isBefore(to) && guard++ < 600) {
    if (!cursor.isBefore(from)) {
      if (r.endDate == null || !cursor.isAfter(r.endDate!)) {
        if (!r.startDate.isAfter(cursor)) out.add(cursor);
      }
    }
    cursor = _advance(cursor, r);
  }
  return out;
}

/// Monthly payment dates of a loan inside [from, to).
List<DateTime> loanOccurrences(Loan l, DateTime from, DateTime to) {
  final out = <DateTime>[];
  final day = l.reminderDay < 1 ? 1 : l.reminderDay;
  var cursor = monthStartOf(from);
  var guard = 0;
  while (cursor.isBefore(to) && guard++ < 240) {
    final due = _clampDay(cursor, day);
    if (!due.isBefore(from) &&
        due.isBefore(to) &&
        !due.isBefore(monthStartOf(l.startDate)) &&
        !due.isAfter(monthStartOf(l.endDate))) {
      out.add(due);
    }
    cursor = addMonths(cursor, 1);
  }
  return out;
}

// ── Month expansion ─────────────────────────────────────────────────────────

/// Builds the dated scheduled lines of [month]. With [onlyUpcoming] true (used
/// for the current month) lines already in the past are skipped, because the
/// opening balance already reflects cash that left before today.
List<ForecastItem> expandMonth(
  ForecastInputs inputs,
  DateTime month, {
  bool onlyUpcoming = false,
}) {
  final from = monthStartOf(month);
  final to = addMonths(from, 1);
  final today = DateTime(inputs.today.year, inputs.today.month, inputs.today.day);
  final items = <ForecastItem>[];

  bool keep(DateTime d) => !onlyUpcoming || !d.isBefore(today);

  for (final r in inputs.recurring) {
    final amount = inputs.recurringAmount(r);
    if (amount <= 0) continue;
    for (final d in recurringOccurrences(r, from, to)) {
      if (!keep(d)) continue;
      items.add(ForecastItem(
        label: r.name,
        date: d,
        amount: amount,
        kind: r.paymentType == 'income'
            ? ForecastItemKind.income
            : (r.isInstallment
                ? ForecastItemKind.installment
                : ForecastItemKind.recurring),
      ));
    }
  }

  for (final l in inputs.loans) {
    if (l.isSettled) continue;
    final amount = inputs.loanAmount(l);
    if (amount <= 0) continue;
    for (final d in loanOccurrences(l, from, to)) {
      if (!keep(d)) continue;
      items.add(ForecastItem(
        label: l.name,
        date: d,
        amount: amount,
        kind: ForecastItemKind.loan,
      ));
    }
  }

  for (final c in inputs.cards) {
    final due = c.dueDate;
    if (due == null) continue;
    if (due.isBefore(from) || !due.isBefore(to)) continue;
    if (!keep(due)) continue;
    final amount = c.statementBalance > 0 ? c.statementBalance : c.minPaymentAmount;
    if (amount <= 0) continue;
    items.add(ForecastItem(
      label: c.account.name,
      date: due,
      amount: amount,
      kind: ForecastItemKind.card,
    ));
  }

  for (final g in inputs.savingsGoals) {
    if (g.isCompleted || g.currentAmount >= g.targetAmount) continue;
    final amount = inputs.savingsAmount(g);
    if (amount <= 0) continue;
    final due = DateTime(from.year, from.month, 1);
    if (!keep(due)) continue;
    items.add(ForecastItem(
      label: g.name,
      date: due,
      amount: amount,
      kind: ForecastItemKind.savings,
    ));
  }

  for (final e in inputs.extraItems) {
    if (e.date.isBefore(from) || !e.date.isBefore(to)) continue;
    if (!keep(e.date)) continue;
    items.add(e);
  }

  items.sort((a, b) => a.date.compareTo(b.date));
  return items;
}

double _sumIncome(List<ForecastItem> items) => items
    .where((i) => i.isIncome)
    .fold(0.0, (sum, i) => sum + i.amount);

double _sumCommitments(List<ForecastItem> items) => items
    .where((i) => !i.isIncome)
    .fold(0.0, (sum, i) => sum + i.amount);

// ── Variable spending estimate ──────────────────────────────────────────────

class VariableSpendEstimate {
  final double monthly;
  final double low;
  final double high;
  final int monthsUsed;

  const VariableSpendEstimate({
    required this.monthly,
    required this.low,
    required this.high,
    required this.monthsUsed,
  });

  static const none = VariableSpendEstimate(monthly: 0, low: 0, high: 0, monthsUsed: 0);
}

/// Estimates discretionary spending from real history: the average of the last
/// [lookback] complete months of expenses, minus the scheduled commitments those
/// months carried (so bills are not counted twice). The low/high band is the
/// spread of the same figure across those months.
VariableSpendEstimate estimateVariableSpend(
  ForecastInputs inputs, {
  int lookback = 3,
}) {
  final samples = <double>[];
  var month = addMonths(monthStartOf(inputs.today), -lookback);
  for (var i = 0; i < lookback; i++) {
    final key = monthKey(month);
    final spent = inputs.monthlyExpenseHistory[key];
    if (spent != null && spent > 0) {
      final committed = _sumCommitments(expandMonth(inputs, month));
      final variable = spent - committed;
      samples.add(variable < 0 ? 0 : variable);
    }
    month = addMonths(month, 1);
  }
  if (samples.isEmpty) return VariableSpendEstimate.none;

  final avg = samples.reduce((a, b) => a + b) / samples.length;
  var low = samples.reduce((a, b) => a < b ? a : b);
  var high = samples.reduce((a, b) => a > b ? a : b);
  if (samples.length == 1) {
    low = avg * 0.85;
    high = avg * 1.15;
  }
  return VariableSpendEstimate(
    monthly: avg,
    low: low,
    high: high,
    monthsUsed: samples.length,
  );
}

// ── The plan ────────────────────────────────────────────────────────────────

/// Builds the connected multi-month plan. Month 0 is the current month and only
/// counts what is still ahead; later months count their full schedule.
List<ForecastMonth> buildForecast(ForecastInputs inputs) {
  final estimate = estimateVariableSpend(inputs);
  final months = inputs.months < 1 ? 1 : inputs.months;
  final today = DateTime(inputs.today.year, inputs.today.month, inputs.today.day);

  final out = <ForecastMonth>[];
  var opening = inputs.openingBalance;

  for (var i = 0; i < months; i++) {
    final month = addMonths(monthStartOf(today), i);
    final items = expandMonth(inputs, month, onlyUpcoming: i == 0);
    final income = _sumIncome(items);
    final commitments = _sumCommitments(items);

    // The current month only has part of it left, so its variable estimate is
    // prorated by the days that remain.
    double variable = estimate.monthly;
    double low = estimate.low;
    double high = estimate.high;
    if (i == 0) {
      final total = daysInMonth(month);
      final remaining = total - today.day + 1;
      final share = total <= 0 ? 1.0 : (remaining / total).clamp(0.0, 1.0);
      variable *= share;
      low *= share;
      high *= share;
    }

    final closing = opening + income - commitments - variable;
    final safe = opening + income - commitments - inputs.minCashReserve;

    out.add(ForecastMonth(
      month: month,
      opening: opening,
      income: income,
      commitments: commitments,
      variableEstimate: variable,
      variableLow: low,
      variableHigh: high,
      closing: closing,
      closingLow: opening + income - commitments - high,
      closingHigh: opening + income - commitments - low,
      safeToSpend: safe < 0 ? 0 : safe,
      items: items,
    ));

    opening = closing;
  }
  return out;
}

// ── Payday-to-payday plan ───────────────────────────────────────────────────
// The practical view: what is already spoken for between now and the next time
// money comes in, and what is genuinely free after the reserve is set aside.

class PaydayInfo {
  final DateTime date;
  final double amount;
  final String label;

  const PaydayInfo({
    required this.date,
    required this.amount,
    required this.label,
  });

  int daysFrom(DateTime today) {
    final t = DateTime(today.year, today.month, today.day);
    final d = DateTime(date.year, date.month, date.day);
    return d.difference(t).inDays;
  }
}

class CashFlowPlan {
  final DateTime today;
  final DateTime horizonEnd;
  final PaydayInfo? nextPayday;
  final double availableNow;

  /// Everything already committed between now and [horizonEnd].
  final double committed;
  final double minReserve;

  /// Available cash minus commitments minus the reserve, never below zero.
  final double safeToSpend;

  /// The same figure before clamping, so a shortfall stays visible.
  final double rawSafe;

  final List<ForecastItem> obligations;
  final List<ForecastItem> upcoming;
  final List<ForecastItem> inflows;

  const CashFlowPlan({
    required this.today,
    required this.horizonEnd,
    required this.nextPayday,
    required this.availableNow,
    required this.committed,
    required this.minReserve,
    required this.safeToSpend,
    required this.rawSafe,
    required this.obligations,
    required this.upcoming,
    required this.inflows,
  });

  bool get hasShortfall => rawSafe < 0;
  double get shortfall => rawSafe < 0 ? -rawSafe : 0;
  bool get usesPayday => nextPayday != null;

  int get daysLeft {
    final end = DateTime(horizonEnd.year, horizonEnd.month, horizonEnd.day);
    final start = DateTime(today.year, today.month, today.day);
    final d = end.difference(start).inDays;
    return d < 0 ? 0 : d;
  }

  /// Share of available cash already committed, for the progress bar.
  double get committedShare {
    if (availableNow <= 0) return committed > 0 ? 1 : 0;
    final s = committed / availableNow;
    return s.clamp(0.0, 1.0);
  }
}

/// Builds the payday-to-payday plan. [extraObligations] lets callers add dated
/// commitments the forecast engine does not model itself (money borrowed from
/// a person, for example).
CashFlowPlan buildCashFlowPlan(
  ForecastInputs inputs, {
  List<ForecastItem> extraObligations = const [],
  List<ForecastItem> extraInflows = const [],
  int upcomingDays = 45,
}) {
  final today = DateTime(inputs.today.year, inputs.today.month, inputs.today.day);
  final horizon = today.add(Duration(days: upcomingDays));
  final cur = monthStartOf(today);

  final all = <ForecastItem>[
    ...expandMonth(inputs, cur, onlyUpcoming: true),
    ...expandMonth(inputs, addMonths(cur, 1), onlyUpcoming: false),
    ...extraObligations,
    ...extraInflows,
  ].where((i) => !i.date.isBefore(today) && !i.date.isAfter(horizon)).toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  final incomes = all.where((i) => i.isIncome).toList();
  PaydayInfo? payday;
  if (incomes.isNotEmpty) {
    // A salary-like recurring income wins over a bigger one-off inflow.
    final salary = incomes
        .where((i) => inputs.salaryLabels.contains(i.label))
        .toList();
    final pool = salary.isNotEmpty ? salary : incomes;
    final biggest = pool.reduce((a, b) => b.amount > a.amount ? b : a);
    payday = PaydayInfo(
      date: biggest.date,
      amount: biggest.amount,
      label: biggest.label,
    );
  }

  final horizonEnd = payday?.date ??
      DateTime(today.year, today.month, daysInMonth(today));

  final obligations = all
      .where((i) => !i.isIncome && !i.date.isAfter(horizonEnd))
      .toList();
  final committed = obligations.fold<double>(0, (s, i) => s + i.amount);
  final rawSafe = inputs.openingBalance - committed - inputs.minCashReserve;

  return CashFlowPlan(
    today: today,
    horizonEnd: horizonEnd,
    nextPayday: payday,
    availableNow: inputs.openingBalance,
    committed: committed,
    minReserve: inputs.minCashReserve,
    safeToSpend: rawSafe < 0 ? 0 : rawSafe,
    rawSafe: rawSafe,
    obligations: obligations,
    upcoming: all.where((i) => !i.isIncome).toList(),
    inflows: incomes,
  );
}

/// Result of a "what if" question asked against the plan.
class WhatIfResult {
  final double safeToSpend;
  final double shortfall;
  final double balanceAfter;
  final double reserve;

  const WhatIfResult({
    required this.safeToSpend,
    required this.shortfall,
    required this.balanceAfter,
    required this.reserve,
  });

  bool get breaksReserve => shortfall > 0;
}

/// "What if I spend this now / get this extra?" - recomputes the same plan
/// without touching stored data.
WhatIfResult simulateWhatIf(
  CashFlowPlan plan, {
  double extraSpend = 0,
  double extraIncome = 0,
  double? reserveOverride,
}) {
  final reserve = reserveOverride ?? plan.minReserve;
  final balanceAfter = plan.availableNow + extraIncome - extraSpend;
  final raw = balanceAfter - plan.committed - reserve;
  return WhatIfResult(
    safeToSpend: raw < 0 ? 0 : raw,
    shortfall: raw < 0 ? -raw : 0,
    balanceAfter: balanceAfter,
    reserve: reserve,
  );
}
