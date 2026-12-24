// Both kinds of charge under a payment answer to the same parser.
//
// The extra fee and the advance fees are two links on one payment. A parser
// that knew only 'xfee:' left the advance fees looking like a transfer's own
// fee, so they were grouped with nothing and drawn as a row of their own.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/models/models.dart';
import 'package:expensy/utils/transfer_pairs.dart';

AppTransaction _row(String id, {String? feeGroupId, double amount = 10}) =>
    AppTransaction(
      id: id,
      type: 'expense',
      amount: amount,
      description: 'fee',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
      feeGroupId: feeGroupId,
    );

void main() {
  test('the parser reads both link kinds and nothing else', () {
    expect(feeParentTxId(_row('a', feeGroupId: 'xfee:tx_1')), 'tx_1');
    expect(feeParentTxId(_row('b', feeGroupId: 'xadvance:tx_1')), 'tx_1');
    expect(feeParentTxId(_row('c', feeGroupId: 'tg_1')), isNull,
        reason: 'a transfer fee carries the group id, not a parent');
    expect(feeParentTxId(_row('d')), isNull);
  });

  test('both charges group under their payment', () {
    final all = [
      _row('extra', feeGroupId: 'xfee:tx_1', amount: 40),
      _row('advance', feeGroupId: 'xadvance:tx_1', amount: 60),
    ];
    final grouped = feesByParentTx(all);
    expect(grouped.keys, ['tx_1']);
    expect(grouped['tx_1']!.map((t) => t.id), ['extra', 'advance']);
    expect(feeTotal(grouped['tx_1']!), 100);
  });
}
