import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/widgets/card_instalments_section.dart';

RecurringPayment plan(DateTime next, DateTime end) => RecurringPayment(
    id: 'p',
    name: 'Phone',
    accountId: 'a',
    categoryId: 'c',
    amount: 54,
    recurringType: 'installment',
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(2026, 8, 1),
    nextDate: next,
    endDate: end);

void main() {
  test('default month: current while pending, next when this month is paid', () {
    final now = DateTime(2026, 12, 1);
    // Next payment still due this month: pending.
    expect(defaultInstalmentMonth([plan(DateTime(2026, 12, 3), DateTime(2027, 3, 3))], now),
        DateTime(2026, 12));
    // This month's payment was made, next one is January: show January.
    expect(defaultInstalmentMonth([plan(DateTime(2027, 1, 3), DateTime(2027, 3, 3))], now),
        DateTime(2027, 1));
    final p = plan(DateTime(2026, 12, 3), DateTime(2027, 3, 3));
    expect(planDatesInMonth(p, DateTime(2027, 2)).length, 1);
    expect(planDatesInMonth(p, DateTime(2027, 5)), isEmpty);
  });
}
