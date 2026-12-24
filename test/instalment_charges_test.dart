// Two charges under one payment: the extra fee and the advance fees.
//
// They are different things - one is a charge taken today, the other is paid
// with the down payment - so each has its own link, and a rewrite of the
// parent has to carry both. A second link that works only until the first edit
// is the failure this round has produced twice already.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

import 'support/publish_ledger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('both charges post under one payment, each by its own link', () async {
    final app = await seedPublishLedger();
    final down = AppTransaction(
      id: 'tx_down',
      type: 'expense',
      amount: 2000,
      description: 'Down payment',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );
    await app.addTransaction(
      down,
      feeAmount: 40,
      feeAccountId: 'acc_cib',
      advanceFeeAmount: 60,
      advanceFeeAccountId: 'acc_cash',
    );

    final extra = app.transactions
        .firstWhere((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(down.id));
    final advance = app.transactions.firstWhere(
        (t) => t.feeGroupId == AppProvider.xadvanceGroupIdFor(down.id));
    expect(extra.amount, 40);
    expect(extra.accountId, 'acc_cib');
    expect(advance.amount, 60);
    expect(advance.accountId, 'acc_cash');
    expect(extra.id, isNot(advance.id));
  });

  test('editing the payment keeps both, with their amounts and accounts',
      () async {
    final app = await seedPublishLedger();
    final down = AppTransaction(
      id: 'tx_down_edit',
      type: 'expense',
      amount: 2000,
      description: 'Down payment',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );
    await app.addTransaction(
      down,
      feeAmount: 40,
      feeAccountId: 'acc_cib',
      advanceFeeAmount: 60,
      advanceFeeAccountId: 'acc_cash',
    );

    final original = app.transactions.firstWhere((t) => t.id == down.id);
    final updated = original.copyWith(amount: 2500);
    await app.updateTransaction(
      updated,
      original,
      feeAmount: 40,
      feeAccountId: 'acc_cib',
      advanceFeeAmount: 60,
      advanceFeeAccountId: 'acc_cash',
    );

    final extra = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(down.id))
        .toList();
    final advance = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xadvanceGroupIdFor(down.id))
        .toList();
    expect(extra, hasLength(1), reason: 'the extra fee survived the edit');
    expect(advance, hasLength(1), reason: 'the advance fees survived the edit');
    expect(extra.single.amount, 40);
    expect(extra.single.accountId, 'acc_cib');
    expect(advance.single.amount, 60);
    expect(advance.single.accountId, 'acc_cash');
  });

  test('deleting the payment takes both charges with it', () async {
    final app = await seedPublishLedger();
    final down = AppTransaction(
      id: 'tx_down_del',
      type: 'expense',
      amount: 2000,
      description: 'Down payment',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );
    await app.addTransaction(
      down,
      feeAmount: 40,
      feeAccountId: 'acc_cib',
      advanceFeeAmount: 60,
      advanceFeeAccountId: 'acc_cash',
    );
    await app.deleteTransaction(down.id);

    expect(
        app.transactions.where((t) =>
            t.feeGroupId == AppProvider.xfeeGroupIdFor(down.id)),
        isEmpty);
    expect(
        app.transactions.where((t) =>
            t.feeGroupId == AppProvider.xadvanceGroupIdFor(down.id)),
        isEmpty);
  });

  test('undoing the delete brings both charges back, still linked', () async {
    final app = await seedPublishLedger();
    final down = AppTransaction(
      id: 'tx_down_undo',
      type: 'expense',
      amount: 2000,
      description: 'Down payment',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );
    await app.addTransaction(
      down,
      feeAmount: 40,
      feeAccountId: 'acc_cib',
      advanceFeeAmount: 60,
      advanceFeeAccountId: 'acc_cash',
    );

    final undo = await app.deleteTransactionWithUndo(down.id);
    expect(
        app.transactions.where((t) =>
            t.feeGroupId == AppProvider.xadvanceGroupIdFor(down.id)),
        isEmpty,
        reason: 'the delete takes the advance fees with it');

    // The undo handle is a void callback that does its work asynchronously,
    // so the queue is drained before the rows are read back.
    undo();
    await pumpEventQueue();

    final extra = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(down.id))
        .toList();
    final advance = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xadvanceGroupIdFor(down.id))
        .toList();
    expect(extra, hasLength(1), reason: 'the extra fee came back');
    expect(advance, hasLength(1), reason: 'the advance fees came back');
    expect(extra.single.amount, 40);
    expect(extra.single.accountId, 'acc_cib');
    expect(advance.single.amount, 60);
    expect(advance.single.accountId, 'acc_cash');
  });
}
