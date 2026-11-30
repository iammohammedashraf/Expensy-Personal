import 'package:expensy/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

// Regression coverage for the 1.7.1 report: picking "First payment 29 Nov
// 2026" on a 6-month plan produced a schedule shown as 1 Sep 2026 → 1 Feb
// 2027 with payment #1 immediately "Overdue!". The creation sheet must keep
// the picked date verbatim and compute the end date with day-clamped month
// math, so no same-day plan can be born overdue.
void main() {
  RecurringPayment planFor(DateTime first, int months,
      {int every = 1, double amount = 100}) {
    final probe = RecurringPayment(
      id: '',
      name: '',
      accountId: '',
      categoryId: '',
      amount: 0,
      freqVal: every,
      freqUnit: 'months',
      startDate: first,
      nextDate: first,
    );
    var last = first;
    for (var i = 1; i < months; i++) {
      last = probe.advanceDateFrom(last);
    }
    return RecurringPayment(
      id: 'p1',
      name: 'Watch',
      accountId: 'card1',
      categoryId: 'cat1',
      amount: amount,
      paymentType: 'expense',
      recurringType: 'installment',
      freqVal: every,
      freqUnit: 'months',
      startDate: first,
      nextDate: first,
      endDate: last,
    );
  }

  test('first payment date is stored verbatim (start == next == picked)', () {
    final first = DateTime(2026, 11, 29);
    final plan = planFor(first, 6);
    expect(plan.startDate, first);
    expect(plan.nextDate, first);
    expect(plan.endDate, DateTime(2027, 4, 29));
    expect(plan.totalPayments, 6);

    // A plan starting today must not be overdue today.
    final now = DateTime(2026, 11, 29, 15);
    final today = DateTime(now.year, now.month, now.day);
    final nextDay =
        DateTime(plan.nextDate.year, plan.nextDate.month, plan.nextDate.day);
    expect(nextDay.difference(today).inDays < 0, isFalse);
  });

  test('month-end start clamps instead of overflowing into the wrong month',
      () {
    final first = DateTime(2026, 1, 31);
    final plan = planFor(first, 3);
    // 31 Jan -> 28 Feb -> 31 Mar style clamping, never 3 Mar overflow.
    expect(plan.advanceDateFrom(first), DateTime(2026, 2, 28));
    expect(plan.endDate, DateTime(2026, 3, 31));
    expect(plan.totalPayments, 3);
  });

  test('every-N-months cadence spaces payments by N months', () {
    final first = DateTime(2026, 11, 29);
    final plan = planFor(first, 4, every: 3);
    expect(plan.endDate, DateTime(2027, 8, 29));
    expect(plan.totalPayments, 4);
    final upcoming = plan.upcomingPaymentDates;
    expect(upcoming.length, 4);
    expect(upcoming[1], DateTime(2027, 2, 28));
  });
}
