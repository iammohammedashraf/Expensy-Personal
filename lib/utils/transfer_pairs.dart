import '../models/models.dart';

/// A transfer is stored as two linked rows (money out, money in) that share a
/// transferGroupId, plus an optional fee row that carries the same id in
/// feeGroupId. This groups them for display only. Nothing here changes how
/// balances or totals are calculated.
class TransferPair {
  final AppTransaction out;
  final AppTransaction inn;
  final List<AppTransaction> fees;
  const TransferPair(this.out, this.inn, this.fees);

  String get groupId => out.transferGroupId!;

  /// The fee rows that belong to this transfer (usually one).
  AppTransaction? get fee => fees.isEmpty ? null : fees.first;

  /// What the fee came to, whatever account it was booked to.
  double get feeAmount => fees.fold(0.0, (sum, f) => sum + f.amount);

  /// Ids of every stored row this card stands for.
  Set<String> get ids => {out.id, inn.id, ...fees.map((f) => f.id)};
}

/// A fee row is a transaction that records a fee charged on another payment.
/// It is never a row of its own: it belongs inside the payment that carried it.
/// Two link shapes exist:
///  * a transfer fee carries the transfer's group id in feeGroupId;
///  * an extra fee on an ordinary payment carries 'xfee:<parent transaction id>'.
bool isFeeRow(AppTransaction t) =>
    t.categoryId == 'sys_transfer_fee' || (t.feeGroupId?.isNotEmpty ?? false);

/// Prefix the app puts in front of a parent transaction id when it records an
/// extra fee on that single payment.
const String kFeeParentPrefix = 'xfee:';

/// The same, for the advance fees paid with a payment. A second kind, not a
/// second entry in the first list.
const String kAdvanceParentPrefix = 'xadvance:';

/// The transaction id a fee row was charged on, or null for a transfer fee
/// (which belongs to a transfer group instead).
String? feeParentTxId(AppTransaction t) {
  final g = t.feeGroupId;
  if (g == null || g.isEmpty) return null;
  // Both kinds of charge under a payment are the payment's: a row that only
  // answered for the extra fee left the advance fees looking like a transfer's
  // own fee, ungrouped and shown on their own.
  if (g.startsWith(kFeeParentPrefix)) {
    return g.substring(kFeeParentPrefix.length);
  }
  if (g.startsWith(kAdvanceParentPrefix)) {
    return g.substring(kAdvanceParentPrefix.length);
  }
  return null;
}

/// Fee rows grouped by the transaction they were charged on.
Map<String, List<AppTransaction>> feesByParentTx(Iterable<AppTransaction> all) {
  final out = <String, List<AppTransaction>>{};
  for (final t in all) {
    if (!isFeeRow(t)) continue;
    final parent = feeParentTxId(t);
    if (parent != null) (out[parent] ??= []).add(t);
  }
  return out;
}

/// What a set of fee rows came to.
double feeTotal(Iterable<AppTransaction> fees) =>
    fees.fold(0.0, (sum, f) => sum + f.amount);

/// Finds complete transfer pairs: exactly one expense leg and one income leg
/// per group. Anything else (a lone leg from an old import, three legs) is not
/// paired and keeps showing as separate rows, so nothing is ever hidden.
Map<String, TransferPair> pairTransfers(Iterable<AppTransaction> all) {
  final legs = <String, List<AppTransaction>>{};
  final fees = <String, List<AppTransaction>>{};
  for (final t in all) {
    // A fee belongs to its transfer whatever account it was booked to, and it
    // never counts as a leg - even when the row also carries the group id.
    if (isFeeRow(t) && feeParentTxId(t) == null) {
      final g = t.feeGroupId;
      if (g != null && g.isNotEmpty) {
        (fees[g] ??= []).add(t);
        continue;
      }
    }
    final g = t.transferGroupId;
    if (g != null && g.isNotEmpty) {
      (legs[g] ??= []).add(t);
    }
  }
  final result = <String, TransferPair>{};
  legs.forEach((g, list) {
    if (list.length != 2) return;
    final outs = list.where((t) => t.type == 'expense').toList();
    final ins = list.where((t) => t.type == 'income').toList();
    if (outs.length != 1 || ins.length != 1) return;
    result[g] = TransferPair(outs.first, ins.first, fees[g] ?? const []);
  });
  return result;
}

/// True when a fee row can be folded into a parent that is present, so it must
/// not be drawn as a row of its own.
bool feeIsFolded(
  AppTransaction fee, {
  required Set<String> transactionIds,
  required Set<String> transferGroupIds,
}) {
  if (!isFeeRow(fee)) return false;
  final parent = feeParentTxId(fee);
  if (parent != null) return transactionIds.contains(parent);
  final g = fee.feeGroupId;
  return g != null && g.isNotEmpty && transferGroupIds.contains(g);
}

/// The user's own title for a transfer, without the "(Transfer out)" or
/// "(Transfer in)" suffix the legs are saved with. Empty when there is none.
String transferUserTitle(AppTransaction leg) {
  var d = leg.description.trim();
  for (final suffix in const [' (Transfer out)', ' (Transfer in)']) {
    if (d.endsWith(suffix)) return d.substring(0, d.length - suffix.length).trim();
  }
  if (d == 'Transfer out' || d == 'Transfer in') return '';
  return d;
}
