// The instalment sheet's arithmetic, where a number can be wrong in one place
// and caught in one place.
//
// Three quantities live on that sheet and they are not the same thing:
// interest is financed and repaid across the instalments; the extra fee is a
// charge taken today from an account; the advance fees are paid today with the
// down payment and do not reduce what is financed.
library;

/// What is left to finance: the price less the down payment, floored at zero.
double instalmentPrincipal({required double total, required double down}) {
  final paid = down.clamp(0, total).toDouble();
  return total - paid;
}

/// What is repaid across the instalments.
///
/// A rate is applied to the principal; a fixed interest is added to it. The
/// two charges paid today never reach this figure - they are cash out now, not
/// something being repaid.
double instalmentFinanced({
  required double total,
  required double down,
  required double interest,
  required bool interestFixed,
}) {
  final principal = instalmentPrincipal(total: total, down: down);
  if (interest <= 0) return principal;
  return interestFixed ? principal + interest : principal * (1 + interest / 100);
}

/// The figure one instalment carries.
double instalmentMonthly({
  required double total,
  required double down,
  required double interest,
  required bool interestFixed,
  required int months,
}) {
  if (months <= 0) return 0;
  return instalmentFinanced(
        total: total,
        down: down,
        interest: interest,
        interestFixed: interestFixed,
      ) /
      months;
}

/// What leaves the account today: the down payment, the advance fees, and the
/// extra fee charged from the same account.
double instalmentCashToday({
  required double down,
  required double extraFee,
  required double advanceFee,
}) =>
    down + extraFee + advanceFee;
