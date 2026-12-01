import '../models/models.dart';

/// A transfer is stored as two linked rows (money out, money in) that share a
/// transferGroupId, plus an optional fee row that carries the same id in
/// feeGroupId. This groups them for display only. Nothing here changes how
/// balances or totals are calculated.
class TransferPair {
  final AppTransaction out;
  final AppTransaction inn;
  final AppTransaction? fee;
  const TransferPair(this.out, this.inn, this.fee);

  String get groupId => out.transferGroupId!;

  /// Ids of every stored row this card stands for.
  Set<String> get ids => {out.id, inn.id, if (fee != null) fee!.id};
}

/// Finds complete transfer pairs: exactly one expense leg and one income leg
/// per group. Anything else (a lone leg from an old import, three legs) is not
/// paired and keeps showing as separate rows, so nothing is ever hidden.
Map<String, TransferPair> pairTransfers(Iterable<AppTransaction> all) {
  final legs = <String, List<AppTransaction>>{};
  final fees = <String, AppTransaction>{};
  for (final t in all) {
    final g = t.transferGroupId;
    if (g != null && g.isNotEmpty) {
      (legs[g] ??= []).add(t);
    } else if (t.feeGroupId != null && t.feeGroupId!.isNotEmpty) {
      fees[t.feeGroupId!] = t;
    }
  }
  final result = <String, TransferPair>{};
  legs.forEach((g, list) {
    if (list.length != 2) return;
    final outs = list.where((t) => t.type == 'expense').toList();
    final ins = list.where((t) => t.type == 'income').toList();
    if (outs.length != 1 || ins.length != 1) return;
    result[g] = TransferPair(outs.first, ins.first, fees[g]);
  });
  return result;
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
