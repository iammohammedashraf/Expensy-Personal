// What a plan actually costs across a window. The fixture is the one the
// arithmetic was checked by hand against, so a wrong figure here is a wrong
// figure on the screen.
import 'package:expensy/models/models.dart';
import 'package:expensy/utils/recurring_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

RecurringPayment plan({
  required String id,
  required double amount,
  required DateTime next,
  int freqVal = 1,
  String freqUnit = 'months',
  DateTime? end,
  String type = 'subscription',
  int paid = 0,
}) =>
    RecurringPayment(
      id: id,
      name: id,
      accountId: 'acc',
      categoryId: 'cat',
      amount: amount,
      paymentType: 'expense',
      freqVal: freqVal,
      freqUnit: freqUnit,
      startDate: DateTime(2026, 1, 1),
      nextDate: next,
      endDate: end,
      paidPayments: paid,
      reminderEnabled: false,
      reminderTime: '09:00',
      earlyReminderEnabled: false,
      notes: '',
      recurringType: type,
      autoPayEnabled: false,
      autoPayTime: '09:00',
    );

void main() {
  final today = DateTime(2026, 12, 1);
  final month = monthBounds(today);
  final year = yearBounds(today);

  double amountOf(RecurringPayment r) => r.amount;

  test('a subscription contributes twelve payments, and this month one', () {
    final sub = plan(id: 'sub', amount: 500, next: DateTime(2026, 12, 1));
    expect(dueDatesIn(sub, month.from, month.to).length, 1);
    expect(dueDatesIn(sub, year.from, year.to).length, 12);
  });

  test('an instalment contributes only the payments it has left', () {
    final tnt = plan(
      id: 'tnt',
      amount: 200.98,
      next: DateTime(2027, 1, 1),
      end: DateTime(2027, 1, 1),
      type: 'installment',
      paid: 2,
    );
    expect(dueDatesIn(tnt, month.from, month.to), isEmpty,
        reason: 'the payment it still owes falls in January');
    expect(dueDatesIn(tnt, year.from, year.to).length, 1,
        reason: 'one payment left, counted once');
  });

  test('a quarterly plan takes nothing in the months it is not due', () {
    final quarterly = plan(
        id: 'q', amount: 900, next: DateTime(2026, 12, 1), freqVal: 3);
    expect(dueDatesIn(quarterly, month.from, month.to).length, 1);
    expect(dueDatesIn(quarterly, year.from, year.to).length, 4);
    final jan = monthBounds(DateTime(2027, 1, 15));
    expect(dueDatesIn(quarterly, jan.from, jan.to), isEmpty,
        reason: 'a quiet month is empty, not an average');
  });

  test('the fixture totals match the hand-computed figures', () {
    final plans = [
      plan(id: 'sub', amount: 500, next: DateTime(2026, 12, 1)),
      plan(
          id: 'tnt',
          amount: 200.98,
          next: DateTime(2027, 1, 1),
          end: DateTime(2027, 1, 1),
          type: 'installment',
          paid: 2),
      plan(id: 'q', amount: 900, next: DateTime(2026, 12, 1), freqVal: 3),
      plan(
          id: 'w',
          amount: 100,
          next: DateTime(2026, 12, 7),
          freqVal: 1,
          freqUnit: 'weeks'),
      plan(
          id: 'done',
          amount: 75,
          next: DateTime(2026, 6, 1),
          end: DateTime(2026, 9, 1),
          type: 'installment',
          paid: 4),
    ];
    final yearTotal =
        scheduledTotal(plans, year.from, year.to, amountOf: amountOf);
    final monthTotal =
        scheduledTotal(plans, month.from, month.to, amountOf: amountOf);
    expect(yearTotal, closeTo(6000 + 200.98 + 3600 + 5200, 0.01));
    expect(monthTotal, closeTo(500 + 900 + 400, 0.01));
  });

  test('an ended plan contributes nothing at all', () {
    final done = plan(
        id: 'done',
        amount: 75,
        next: DateTime(2026, 6, 1),
        end: DateTime(2026, 9, 1),
        type: 'installment',
        paid: 4);
    expect(dueDatesIn(done, year.from, year.to), isEmpty);
  });
}
