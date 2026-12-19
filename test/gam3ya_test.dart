// test/gam3ya_test.dart
// note: Unit tests for the جمعية (rotating savings circle) schedule maths.
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/models/models.dart';

Gam3ya _circle({
  DateTime? start,
  double monthly = 1000,
  int months = 10,
  int paid = 0,
  int turn = 1,
}) =>
    Gam3ya(
      id: 'g1',
      name: 'Family circle',
      monthlyAmount: monthly,
      durationMonths: months,
      startDate: start ?? DateTime(2026, 1, 31),
      monthsPaid: paid,
      turnMonth: turn,
      turnMonthSet: true,
    );

void main() {
  group('gam3ya schedule', () {
    test('clamps the due day to the length of the month', () {
      final g = _circle(start: DateTime(2026, 1, 31));
      expect(g.dueDateForMonth(0), DateTime(2026, 1, 31));
      expect(g.dueDateForMonth(1), DateTime(2026, 2, 28));
      expect(g.dueDateForMonth(2), DateTime(2026, 3, 31));
    });

    test('a month counts only once its due date arrives', () {
      final g = _circle(start: DateTime(2026, 1, 31));
      expect(g.elapsedMonths(DateTime(2026, 1, 15)), 0);
      expect(g.elapsedMonths(DateTime(2026, 1, 31)), 1);
      expect(g.elapsedMonths(DateTime(2026, 2, 1)), 1);
      expect(g.elapsedMonths(DateTime(2026, 2, 28)), 2);
      expect(g.elapsedMonths(DateTime(2027, 6, 1)), 10);
    });

    test('paid count is baseline plus tracked payments, never the elapsed schedule', () {
      final g = _circle(start: DateTime(2026, 1, 5), paid: 3);
      // Time passing never marks a contribution paid.
      expect(g.paidMonths(DateTime(2026, 1, 4)), 3);
      expect(g.paidMonths(DateTime(2026, 2, 10)), 3);
      expect(g.paidMonths(DateTime(2026, 6, 10)), 3);
      // Tracked payments add to the baseline.
      expect(g.paidMonths(DateTime(2026, 6, 10), tracked: 2), 5);
      expect(g.remainingMonths(DateTime(2026, 6, 10), tracked: 2), 5);
      expect(g.paidMonths(DateTime(2027, 1, 1), tracked: 20), 10);
    });

    test('next due date skips what is already paid', () {
      final g = _circle(start: DateTime(2026, 1, 5), paid: 2);
      expect(g.nextDueDate(DateTime(2026, 1, 6)), DateTime(2026, 3, 5));
      expect(g.nextDueDate(DateTime(2027, 1, 1), tracked: 20), isNull);
    });

    test('payout is the whole pot and comes due on the turn month', () {
      final g = _circle(monthly: 1500, months: 8, turn: 3);
      expect(g.payoutAmount, 12000);
      expect(g.totalToPay, 12000);
      expect(g.payoutDate, DateTime(2026, 3, 31));
      expect(g.payoutDue(DateTime(2026, 3, 30)), isFalse);
      expect(g.payoutDue(DateTime(2026, 3, 31)), isTrue);
      expect(g.copyWith(payoutReceived: true).payoutDue(DateTime(2026, 4, 1)),
          isFalse);
    });

    test('maps round-trip through a backup row', () {
      final g = _circle(
        start: DateTime(2026, 2, 10),
        monthly: 750,
        months: 12,
        paid: 4,
        turn: 7,
      ).copyWith(payoutReceived: true, notes: 'from work');
      final back = Gam3ya.fromMap(g.toMap());
      expect(back.name, 'Family circle');
      expect(back.monthlyAmount, 750);
      expect(back.durationMonths, 12);
      expect(back.startDate, DateTime(2026, 2, 10));
      expect(back.monthsPaid, 4);
      expect(back.turnMonth, 7);
      expect(back.payoutReceived, isTrue);
      expect(back.notes, 'from work');
    });
  });
}
