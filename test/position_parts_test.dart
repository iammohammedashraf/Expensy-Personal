import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/providers/forecast.dart';
import 'package:expensy/utils/position_parts.dart';

ForecastItem _line(String label, double amount, ForecastSource source) =>
    ForecastItem(
      label: label,
      date: DateTime(2026, 3, 10),
      amount: amount,
      kind: ForecastItemKind.recurring,
      source: source,
    );

void main() {
  // The amounts are powers of two, so a line counted twice or dropped changes
  // the sum and the test fails rather than quietly drifting.
  final window = <ForecastItem>[
    _line('rent', 1, ForecastSource.recurring),
    _line('card statement', 2, ForecastSource.card),
    _line('instalment plan', 4, ForecastSource.installment),
    _line('bank loan', 8, ForecastSource.loan),
    _line('Ahmed', 16, ForecastSource.person),
    _line('circle', 32, ForecastSource.gam3ya),
    _line('new laptop', 64, ForecastSource.savings),
  ];

  test('the four parts re-partition the total instead of changing it', () {
    final parts = partitionDue(window);

    // The total the band showed before this grouping: every line that was a
    // bill, an instalment or a loan. Money borrowed from a person was already
    // inside it, under the loan kind.
    final before = window
        .where((i) =>
            i.source == ForecastSource.recurring ||
            i.source == ForecastSource.card ||
            i.source == ForecastSource.installment ||
            i.source == ForecastSource.loan ||
            i.source == ForecastSource.person)
        .fold<double>(0, (a, i) => a + i.amount);

    expect(parts.total, before);
    expect(parts.total, 31);

    // The parts add up to that total, and nothing is counted twice.
    expect(parts.bills + parts.instalments + parts.loans + parts.owedToPeople,
        parts.total);
    expect(parts.bills, 3); // rent + card
    expect(parts.instalments, 4);
    expect(parts.loans, 8);
    expect(parts.owedToPeople, 16); // the person, not the bank

    // Every line lands in exactly one part.
    expect(parts.count + parts.savingsCount, window.length);
    expect(parts.savings, 96); // circle + goal, shown beside the total
  });

  test('a person is not a bank', () {
    final parts = partitionDue([
      _line('bank loan', 100, ForecastSource.loan),
      _line('Ahmed', 100, ForecastSource.person),
    ]);
    expect(parts.loans, 100);
    expect(parts.owedToPeople, 100);
    expect(parts.total, 200);
  });

  test('income is never a part of what is due', () {
    final parts = partitionDue([
      _line('rent', 10, ForecastSource.recurring),
      ForecastItem(
        label: 'salary',
        date: DateTime(2026, 3, 28),
        amount: 900,
        kind: ForecastItemKind.income,
        source: ForecastSource.recurring,
      ),
    ]);
    expect(parts.bills, 10);
    expect(parts.total, 10);
    expect(parts.count, 1);
  });

  test('an empty window is all zeros', () {
    final parts = partitionDue(const <ForecastItem>[]);
    expect(parts.total, 0);
    expect(parts.count, 0);
    expect(parts.savingsCount, 0);
  });
}
