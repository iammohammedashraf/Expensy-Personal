// The instalment sheet's arithmetic, with no widget tree in the way.
//
// Three quantities, three destinations: interest is financed and repaid across
// the instalments, the extra fee is charged today, the advance fees are paid
// today and do not reduce what is financed.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/utils/instalment_math.dart';

void main() {
  test('a rate is applied to the principal and repaid across the instalments',
      () {
    final monthly = instalmentMonthly(
        total: 12000, down: 0, interest: 10, interestFixed: false, months: 12);
    expect(monthly, closeTo(1100, 0.001));
  });

  test('a fixed interest is financed and spread the same way', () {
    final financed = instalmentFinanced(
        total: 12000, down: 0, interest: 1200, interestFixed: true);
    expect(financed, closeTo(13200, 0.001));
    expect(
        instalmentMonthly(
            total: 12000,
            down: 0,
            interest: 1200,
            interestFixed: true,
            months: 12),
        closeTo(1100, 0.001));
  });

  test('the down payment comes off before interest, not after', () {
    expect(
        instalmentMonthly(
            total: 12000,
            down: 2000,
            interest: 10,
            interestFixed: false,
            months: 10),
        closeTo(1100, 0.001),
        reason: '(12000 - 2000) at 10% over 10 instalments');
  });

  test('an advance fee paid today never reaches what is financed', () {
    // The same plan with and without an advance fee repays the same amount;
    // the fee shows up only in the cash that leaves today.
    final withFee = instalmentMonthly(
        total: 12000, down: 2000, interest: 0, interestFixed: false, months: 12);
    expect(withFee, closeTo(833.333, 0.01));
    expect(
        instalmentCashToday(down: 2000, extraFee: 40, advanceFee: 100),
        closeTo(2140, 0.001),
        reason: 'the down payment, the extra fee and the advance fees all '
            'leave the account today');
  });

  test('no interest means the principal alone', () {
    expect(
        instalmentFinanced(
            total: 9000, down: 0, interest: 0, interestFixed: false),
        closeTo(9000, 0.001));
  });

  test('a down payment larger than the price finances nothing, not a negative',
      () {
    expect(instalmentPrincipal(total: 1000, down: 1500), 0);
  });

  test('no months means no monthly figure rather than a division by zero', () {
    expect(
        instalmentMonthly(
            total: 12000, down: 0, interest: 10, interestFixed: false,
            months: 0),
        0);
  });
}
