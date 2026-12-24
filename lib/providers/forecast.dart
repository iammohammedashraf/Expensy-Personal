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

/// Where a forecast line came from. Nothing is computed from it: it exists so
/// the screen can group the same lines the way a person reads them (a bill, an
/// instalment, a loan, money owed to a person, savings) without inventing a
/// seventh money kind and without moving a figure.
enum ForecastSource { recurring, installment, loan, card, savings, gam3ya, person }

/// One dated line of a forecast month.
class ForecastItem {
  final String label;
  final DateTime date;
  final double amount; // always positive; [kind] decides the direction
  final ForecastItemKind kind;

  /// Which part of his money this line belongs to. Required on purpose: a
  /// default would let a creation site keep a wrong grouping by omission.
  final ForecastSource source;

  const ForecastItem({
    required this.label,
    required this.date,
    required this.amount,
    required this.kind,
    required this.source,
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

  /// The instalment that falls on a given due date, read from the loan's own
  /// schedule. Null falls back to [loanAmount] for callers that do not model
  /// interest timing.
  final double Function(Loan, DateTime)? loanAmountFor;

  /// True when the instalment due on that date is already recorded - paid, or
  /// skipped, which is his own answer that the month carries nothing. A month
  /// already settled is not a bill and must not appear in anything
  /// forward-looking.
  final bool Function(Loan, DateTime)? loanSettledOn;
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

  /// Circles whose payout is not in the plan, so the projection assumes the
  /// pot never arrives. The screen has to say that out loud: the same figure
  /// means two different things with and without it.
  final List<String> assumedNoPayout;

  /// Circles left out of the forecast because their turn month is not set:
  /// counting their instalments without their pot would invent a deficit.
  final List<String> leftOutNoTurn;

  const ForecastInputs({
    required this.today,
    this.months = 3,
    required this.openingBalance,
    this.recurring = const [],
    this.loans = const [],
    this.cards = const [],
    this.savingsGoals = const [],
    required this.recurringAmount,
    this.loanAmountFor,
    this.loanSettledOn,
    required this.loanAmount,
    required this.savingsAmount,
    this.monthlyExpenseHistory = const {},
    this.minCashReserve = 0,
    this.extraItems = const [],
    this.salaryLabels = const [],
    this.assumedNoPayout = const [],
    this.leftOutNoTurn = const [],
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
  // A stored date can carry a time of day. Compared against the day-precision
  // cursor, a start of 22 Dec 12:19 reads as "after 22 Dec", which silently
  // pushed the first occurrence a whole period later. The schedule is a
  // calendar, so every date is compared as a day.
  final startDay =
      DateTime(r.startDate.year, r.startDate.month, r.startDate.day);
  final end = r.endDate;
  final endDay = end == null ? null : DateTime(end.year, end.month, end.day);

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
      if (endDay == null || !cursor.isAfter(endDay)) {
        if (!startDay.isAfter(cursor)) out.add(cursor);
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
        // Compared as months, not as dates: the last instalment's day is
        // later in its month than the month's first day, and comparing the
        // two dropped the last instalment of every term.
        !monthStartOf(due).isBefore(l.firstInstalmentMonth) &&
        !monthStartOf(due).isAfter(l.lastInstalmentMonth)) {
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
        source: r.isInstallment
            ? ForecastSource.installment
            : ForecastSource.recurring,
      ));
    }
  }

  for (final l in inputs.loans) {
    if (l.isSettled) continue;
    for (final d in loanOccurrences(l, from, to)) {
      if (!keep(d)) continue;
      // An instalment already paid or skipped is not a bill: it used to be
      // billed again every month, which is what made safe to spend, the
      // Outlook list and the thirty-day band all understate his money.
      if (inputs.loanSettledOn?.call(l, d) ?? false) continue;
      final amount = inputs.loanAmountFor?.call(l, d) ?? inputs.loanAmount(l);
      if (amount <= 0) continue;
      items.add(ForecastItem(
        label: l.name,
        date: d,
        amount: amount,
        kind: ForecastItemKind.loan,
        source: ForecastSource.loan,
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
      source: ForecastSource.card,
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
      source: ForecastSource.savings,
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

// ── Horizon plan ────────────────────────────────────────────────────────────
// Spending X today lowers every later point of the plan, so the binding
// constraint on free money is the lowest balance the horizon reaches, not
// today's cash. Everything below walks the plan day by day to find it.

/// One day of the projected running balance.
class BalancePoint {
  final DateTime date;
  final double balance;
  const BalancePoint(this.date, this.balance);
}

/// The whole forecast, walked day by day: the lowest point it reaches, the
/// first day it falls under the reserve, and the lines that take it there.
class HorizonPlan {
  final DateTime today;
  final DateTime end;
  final double openingBalance;
  final double reserve;
  final List<ForecastMonth> months;
  final List<BalancePoint> curve;

  /// The lowest balance over the horizon and the day it happens.
  final double lowest;
  final DateTime lowestDate;

  /// The first day the balance is projected to fall under [reserve].
  final DateTime? firstBreachDate;
  final double firstBreachBalance;

  /// The scheduled lines due on [firstBreachDate]. When the dip comes from
  /// ordinary spending rather than a bill, the largest lines of the run that
  /// took the balance down.
  final List<ForecastItem> breachItems;

  /// Circles whose pot is not in the plan, so the low point assumes it never
  /// arrives.
  final List<String> assumedNoPayout;

  /// Circles left out of the forecast because their turn month is not set:
  /// counting their instalments without their pot would invent a deficit.
  final List<String> leftOutNoTurn;

  const HorizonPlan({
    required this.today,
    required this.end,
    required this.openingBalance,
    required this.reserve,
    required this.months,
    required this.curve,
    required this.lowest,
    required this.lowestDate,
    required this.firstBreachDate,
    required this.firstBreachBalance,
    required this.breachItems,
    this.assumedNoPayout = const [],
    this.leftOutNoTurn = const [],
  });

  /// What is genuinely free to spend today: the lowest point of the plan minus
  /// the reserve, never below zero, so a positive figure can never survive a
  /// dip under the reserve.
  double get safeToSpend {
    final v = lowest - reserve;
    return v < 0 ? 0 : v;
  }

  /// How far the lowest point falls short of keeping the reserve intact.
  double get shortfall {
    final v = reserve - lowest;
    return v < 0 ? 0 : v;
  }

  bool get isShort => shortfall > 0;

  /// How far under zero the plan goes, when it does.
  double get belowZero => lowest < 0 ? -lowest : 0;
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Walks [inputs] day by day from today to the end of the forecast and returns
/// the lowest balance, the first day the reserve breaks, and the lines that
/// cause it. Scheduled bills land on their date; variable spending is spread
/// evenly over the days it covers, so no single day is invented as the dip.
HorizonPlan buildHorizonPlan(ForecastInputs inputs) {
  final months = buildForecast(inputs);
  final today =
      DateTime(inputs.today.year, inputs.today.month, inputs.today.day);

  final curve = <BalancePoint>[];
  var balance = inputs.openingBalance;

  for (final m in months) {
    final lastDay = daysInMonth(m.month);
    final firstDay =
        (m.month.year == today.year && m.month.month == today.month)
            ? today.day
            : 1;
    final days = lastDay - firstDay + 1;
    final dailyVariable = days <= 0 ? 0.0 : m.variableEstimate / days;
    var next = 0;
    for (var d = firstDay; d <= lastDay; d++) {
      final date = DateTime(m.month.year, m.month.month, d);
      while (next < m.items.length && !m.items[next].date.isAfter(date)) {
        final item = m.items[next++];
        balance += item.isIncome ? item.amount : -item.amount;
      }
      balance -= dailyVariable;
      curve.add(BalancePoint(date, balance));
    }
  }

  if (curve.isEmpty) {
    curve.add(BalancePoint(today, inputs.openingBalance));
  }

  var lowest = curve.first.balance;
  var lowestDate = curve.first.date;
  for (final p in curve) {
    if (p.balance < lowest - 1e-9) {
      lowest = p.balance;
      lowestDate = p.date;
    }
  }

  DateTime? breachDate;
  var breachBalance = 0.0;
  for (final p in curve) {
    if (p.balance < inputs.minCashReserve - 1e-9) {
      breachDate = p.date;
      breachBalance = p.balance;
      break;
    }
  }

  var breachItems = <ForecastItem>[];
  if (breachDate != null) {
    final dueThatDay = <ForecastItem>[
      for (final m in months)
        for (final it in m.items)
          if (!it.isIncome && _sameDay(it.date, breachDate)) it,
    ];
    if (dueThatDay.isNotEmpty) {
      breachItems = dueThatDay..sort((a, b) => b.amount.compareTo(a.amount));
    } else {
      // Nothing scheduled that day: the run of spending since the last inflow
      // is what broke it, so name the biggest lines in that run.
      var since = today;
      for (final m in months) {
        for (final it in m.items) {
          if (it.isIncome &&
              !it.date.isAfter(breachDate) &&
              it.date.isAfter(since)) {
            since = it.date;
          }
        }
      }
      final run = <ForecastItem>[
        for (final m in months)
          for (final it in m.items)
            if (!it.isIncome &&
                it.date.isAfter(since) &&
                !it.date.isAfter(breachDate))
              it,
      ]..sort((a, b) => b.amount.compareTo(a.amount));
      breachItems = run.take(4).toList();
    }
  }

  return HorizonPlan(
    today: today,
    end: curve.last.date,
    openingBalance: inputs.openingBalance,
    reserve: inputs.minCashReserve,
    months: months,
    curve: curve,
    lowest: lowest,
    lowestDate: lowestDate,
    firstBreachDate: breachDate,
    firstBreachBalance: breachBalance,
    breachItems: breachItems,
    assumedNoPayout: inputs.assumedNoPayout,
    leftOutNoTurn: inputs.leftOutNoTurn,
  );
}

// ── Payday-to-payday view ───────────────────────────────────────────────────
// The practical view on top of the horizon: what is already spoken for between
// now and the next time money comes in, and what the whole forecast says is
// genuinely free after the reserve is set aside.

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

  /// The end of the whole forecast the safe-to-spend figure is measured over.
  final DateTime horizonEnd;

  /// The end of the payday window, used for the "committed until payday" list.
  final DateTime paydayWindowEnd;
  final int horizonMonths;

  final PaydayInfo? nextPayday;
  final double availableNow;

  /// Everything already committed between now and [paydayWindowEnd].
  final double committed;

  /// Everything committed across the whole forecast.
  final double horizonCommitted;

  final double minReserve;

  /// The lowest projected balance minus the reserve, never below zero.
  final double safeToSpend;

  /// The same figure before clamping, so a shortfall stays visible.
  final double rawSafe;

  /// The lowest point of the plan and the day it happens.
  final double lowest;
  final DateTime lowestDate;

  /// The first day the plan falls under the reserve, and the balance that day.
  final DateTime? firstBreachDate;
  final double firstBreachBalance;

  /// The lines responsible for [firstBreachDate].
  final List<ForecastItem> breachItems;

  /// Circles whose pot is not in the plan. The headline rests on the
  /// assumption that they never pay out, so the card has to name them.
  final List<String> assumedNoPayout;

  /// Circles left out of the forecast because their turn month is not set:
  /// counting their instalments without their pot would invent a deficit.
  final List<String> leftOutNoTurn;

  final List<ForecastItem> obligations;
  final List<ForecastItem> upcoming;
  final List<ForecastItem> inflows;

  const CashFlowPlan({
    required this.today,
    required this.horizonEnd,
    required this.paydayWindowEnd,
    required this.horizonMonths,
    required this.nextPayday,
    required this.availableNow,
    required this.committed,
    required this.horizonCommitted,
    required this.minReserve,
    required this.safeToSpend,
    required this.rawSafe,
    required this.lowest,
    required this.lowestDate,
    required this.firstBreachDate,
    required this.firstBreachBalance,
    required this.breachItems,
    this.assumedNoPayout = const [],
    this.leftOutNoTurn = const [],
    required this.obligations,
    required this.upcoming,
    required this.inflows,
  });

  bool get hasShortfall => rawSafe < 0;
  double get shortfall => rawSafe < 0 ? -rawSafe : 0;
  bool get usesPayday => nextPayday != null;

  /// How far under zero the lowest point goes, when it does.
  double get belowZero => lowest < 0 ? -lowest : 0;

  int get daysLeft {
    final end =
        DateTime(paydayWindowEnd.year, paydayWindowEnd.month, paydayWindowEnd.day);
    final start = DateTime(today.year, today.month, today.day);
    final d = end.difference(start).inDays;
    return d < 0 ? 0 : d;
  }

  /// Share of the cash in hand that the bills before payday already claim.
  /// The bar means this, not the whole forecast: a full bar is a warning about
  /// the money he has now, and an empty one is not.
  double get paydayShare {
    if (availableNow <= 0) return committed > 0 ? 1 : 0;
    return (committed / availableNow).clamp(0.0, 1.0);
  }

  /// Share of available cash already committed over the forecast, for the bar.
  double get committedShare {
    if (availableNow <= 0) return horizonCommitted > 0 ? 1 : 0;
    final s = horizonCommitted / availableNow;
    return s.clamp(0.0, 1.0);
  }
}

ForecastInputs _withExtras(
  ForecastInputs inputs,
  List<ForecastItem> extra,
) {
  if (extra.isEmpty) return inputs;
  return ForecastInputs(
    today: inputs.today,
    months: inputs.months,
    openingBalance: inputs.openingBalance,
    recurring: inputs.recurring,
    loans: inputs.loans,
    cards: inputs.cards,
    savingsGoals: inputs.savingsGoals,
    recurringAmount: inputs.recurringAmount,
    loanAmount: inputs.loanAmount,
    loanAmountFor: inputs.loanAmountFor,
    loanSettledOn: inputs.loanSettledOn,
    savingsAmount: inputs.savingsAmount,
    monthlyExpenseHistory: inputs.monthlyExpenseHistory,
    minCashReserve: inputs.minCashReserve,
    extraItems: [...inputs.extraItems, ...extra],
    salaryLabels: inputs.salaryLabels,
    assumedNoPayout: inputs.assumedNoPayout,
    leftOutNoTurn: inputs.leftOutNoTurn,
  );
}

/// Builds the cash-flow plan. Safe to spend is the lowest point of the whole
/// forecast minus the reserve, so a bill next month can never leave a green
/// figure on the card today. [extraObligations] and [extraInflows] let callers
/// add dated lines the forecast engine does not model itself.
CashFlowPlan buildCashFlowPlan(
  ForecastInputs inputs, {
  List<ForecastItem> extraObligations = const [],
  List<ForecastItem> extraInflows = const [],
  int upcomingDays = 45,
}) {
  final full = _withExtras(inputs, [...extraObligations, ...extraInflows]);
  final horizon = buildHorizonPlan(full);

  final today = horizon.today;
  final window = today.add(Duration(days: upcomingDays));
  final cur = monthStartOf(today);

  final all = <ForecastItem>[
    ...expandMonth(full, cur, onlyUpcoming: true),
    ...expandMonth(full, addMonths(cur, 1), onlyUpcoming: false),
  ].where((i) => !i.date.isBefore(today) && !i.date.isAfter(window)).toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  final incomes = all.where((i) => i.isIncome).toList();
  PaydayInfo? payday;
  if (incomes.isNotEmpty) {
    // A salary-like recurring income wins over a bigger one-off inflow.
    final salary =
        incomes.where((i) => full.salaryLabels.contains(i.label)).toList();
    final pool = salary.isNotEmpty ? salary : incomes;
    final biggest = pool.reduce((a, b) => b.amount > a.amount ? b : a);
    payday = PaydayInfo(
      date: biggest.date,
      amount: biggest.amount,
      label: biggest.label,
    );
  }

  final paydayWindowEnd =
      payday?.date ?? DateTime(today.year, today.month, daysInMonth(today));

  final obligations = all
      .where((i) => !i.isIncome && !i.date.isAfter(paydayWindowEnd))
      .toList();
  final committed = obligations.fold<double>(0, (s, i) => s + i.amount);
  final horizonCommitted =
      horizon.months.fold<double>(0, (s, m) => s + m.commitments);

  final rawSafe = horizon.lowest - full.minCashReserve;

  return CashFlowPlan(
    today: today,
    horizonEnd: horizon.end,
    paydayWindowEnd: paydayWindowEnd,
    horizonMonths: full.months,
    nextPayday: payday,
    availableNow: full.openingBalance,
    committed: committed,
    horizonCommitted: horizonCommitted,
    minReserve: full.minCashReserve,
    safeToSpend: rawSafe < 0 ? 0 : rawSafe,
    rawSafe: rawSafe,
    lowest: horizon.lowest,
    lowestDate: horizon.lowestDate,
    firstBreachDate: horizon.firstBreachDate,
    firstBreachBalance: horizon.firstBreachBalance,
    breachItems: horizon.breachItems,
    assumedNoPayout: horizon.assumedNoPayout,
    leftOutNoTurn: horizon.leftOutNoTurn,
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
  final double lowest;

  const WhatIfResult({
    required this.safeToSpend,
    required this.shortfall,
    required this.balanceAfter,
    required this.reserve,
    required this.lowest,
  });

  bool get breaksReserve => shortfall > 0;
}

/// "What if I spend this now / get this extra?" - moves the whole plan by the
/// amount, because money spent today is missing at every later point too, and
/// reads the answer off the lowest point.
WhatIfResult simulateWhatIf(
  CashFlowPlan plan, {
  double extraSpend = 0,
  double extraIncome = 0,
  double? reserveOverride,
}) {
  final reserve = reserveOverride ?? plan.minReserve;
  final balanceAfter = plan.availableNow + extraIncome - extraSpend;
  final lowest = plan.lowest + extraIncome - extraSpend;
  final raw = lowest - reserve;
  return WhatIfResult(
    safeToSpend: raw < 0 ? 0 : raw,
    shortfall: raw < 0 ? -raw : 0,
    balanceAfter: balanceAfter,
    reserve: reserve,
    lowest: lowest,
  );
}
