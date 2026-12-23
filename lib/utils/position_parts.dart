// note: The 30-day total on the Position screen, split the way a person reads
// it. Every line lands in exactly one part, so the parts re-partition the total
// instead of changing it. Nothing here computes money: it only adds up lines
// the forecast already made.
// lib/utils/position_parts.dart
import '../providers/forecast.dart';

/// Five sums over one list. [total] is the sum of the parts by construction,
/// so a part can never disagree with the headline above it.
class DueParts {
  const DueParts({
    required this.bills,
    required this.instalments,
    required this.loans,
    required this.owedToPeople,
    required this.savings,
    required this.billsCount,
    required this.instalmentsCount,
    required this.loansCount,
    required this.owedCount,
    required this.savingsCount,
  });

  final double bills;
  final double instalments;
  final double loans;
  final double owedToPeople;
  final double savings;

  final int billsCount;
  final int instalmentsCount;
  final int loansCount;
  final int owedCount;
  final int savingsCount;

  /// What the 30-day headline counts: the four commitments he has to meet.
  /// Savings goals sit in the same window and are shown beside it, but they are
  /// not a commitment, and the total counted them out before this change too,
  /// so the headline figure does not move.
  double get total => bills + instalments + loans + owedToPeople;

  int get count =>
      billsCount + instalmentsCount + loansCount + owedCount + savingsCount;
}

/// Groups by where each line came from, not by its money kind: a bank loan and
/// money borrowed from a person share a kind but not a part.
DueParts partitionDue(Iterable<ForecastItem> items) {
  var bills = 0.0;
  var instalments = 0.0;
  var loans = 0.0;
  var owed = 0.0;
  var savings = 0.0;
  var billsN = 0;
  var instN = 0;
  var loansN = 0;
  var owedN = 0;
  var savingsN = 0;

  for (final i in items) {
    // Money coming in is not a part of what is due: a salary is a recurring
    // line, but it belongs on the other side of the ledger.
    if (i.isIncome) continue;
    switch (i.source) {
      case ForecastSource.recurring:
      case ForecastSource.card:
        bills += i.amount;
        billsN++;
      case ForecastSource.installment:
        instalments += i.amount;
        instN++;
      case ForecastSource.loan:
        loans += i.amount;
        loansN++;
      case ForecastSource.person:
        owed += i.amount;
        owedN++;
      case ForecastSource.savings:
      case ForecastSource.gam3ya:
        savings += i.amount;
        savingsN++;
    }
  }

  return DueParts(
    bills: bills,
    instalments: instalments,
    loans: loans,
    owedToPeople: owed,
    savings: savings,
    billsCount: billsN,
    instalmentsCount: instN,
    loansCount: loansN,
    owedCount: owedN,
    savingsCount: savingsN,
  );
}
