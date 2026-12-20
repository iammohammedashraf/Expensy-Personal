// What a recurring plan actually costs across a window of time.
//
// A monthly figure that multiplies by twelve is wrong the moment a plan ends:
// an instalment with one payment left is not a year of payments. These walk
// each plan's own due dates instead, so the figure is what is scheduled rather
// than an average of what was.
import '../models/models.dart';

/// Every date [r] falls due between [from] and [to], walking its own frequency
/// from the next payment it owes and stopping at its end date. A plan that has
/// ended falls due on nothing.
List<DateTime> dueDatesIn(RecurringPayment r, DateTime from, DateTime to) {
  if (r.isInstallmentEnded) return const [];
  var date = r.nextDate;
  final step = r.freqVal < 1 ? 1 : r.freqVal;
  final out = <DateTime>[];
  // A guard, so a bad frequency cannot spin: twelve years of a weekly plan.
  for (var i = 0; i < 700; i++) {
    if (r.endDate != null && date.isAfter(r.endDate!)) break;
    if (date.isAfter(to)) break;
    if (!date.isBefore(from)) out.add(date);
    switch (r.freqUnit) {
      case 'days':
        date = date.add(Duration(days: step));
        break;
      case 'weeks':
        date = date.add(Duration(days: 7 * step));
        break;
      case 'years':
        date = DateTime(date.year + step, date.month, date.day);
        break;
      case 'months':
      default:
        final total = date.month - 1 + step;
        final y = date.year + total ~/ 12;
        final m = total % 12 + 1;
        var d = date.day;
        while (d > 28) {
          final probe = DateTime(y, m, d);
          if (probe.month == m) break;
          d--;
        }
        date = DateTime(y, m, d);
        break;
    }
  }
  return out;
}

/// What [plans] fall due for between [from] and [to], at the amount each
/// payment carries. An instalment contributes only the payments it has left;
/// a subscription contributes every payment inside the window.
double scheduledTotal(
  Iterable<RecurringPayment> plans,
  DateTime from,
  DateTime to, {
  required double Function(RecurringPayment plan) amountOf,
  bool Function(RecurringPayment plan)? skip,
}) {
  var total = 0.0;
  for (final r in plans) {
    if (skip != null && skip(r)) continue;
    final due = dueDatesIn(r, from, to);
    if (due.isEmpty) continue;
    total += amountOf(r) * due.length;
  }
  return total;
}

/// The first and last instant of the month [day] falls in.
({DateTime from, DateTime to}) monthBounds(DateTime day) => (
      from: DateTime(day.year, day.month, 1),
      to: DateTime(day.year, day.month + 1, 0, 23, 59, 59),
    );

/// The twelve months from [today], which is what a yearly figure means. The
/// window stops the second before the same date next year, so a monthly plan
/// contributes twelve payments and not a thirteenth on the anniversary.
({DateTime from, DateTime to}) yearBounds(DateTime today) => (
      from: DateTime(today.year, today.month, today.day),
      to: DateTime(today.year + 1, today.month, today.day)
          .subtract(const Duration(seconds: 1)),
    );
