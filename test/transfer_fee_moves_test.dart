// A transfer's fee belongs to the transfer. Changing the transfer's date or
// time carries the fee with it, so the fee can never be left behind on the old
// day as a row of its own.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/utils/transfer_pairs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.addAccount(Account(
        id: 'cash',
        name: 'Cash',
        type: 'cash',
        balance: 500,
        colorValue: 0xFF1565C0));
    await app.addAccount(Account(
        id: 'cib',
        name: 'CIB',
        type: 'bank',
        balance: 20000,
        colorValue: 0xFF2A9D8F));
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('a fee moves to the transfer\'s new date, to the same instant', () async {
    await app.addTransfer(
        fromId: 'cib',
        toId: 'cash',
        fromAmount: 100,
        feeAmount: 5.5,
        feeAccountId: 'cash',
        date: DateTime(2026, 12, 19, 11, 50));
    var pair = pairTransfers(app.transactions).values.single;
    // ignore: avoid_print
    print('AFTER ADD: ' + app.transactions.map((t) => '${t.type}/${t.categoryId}/${t.feeGroupId}/${t.date}').join(' | '));
    expect(pair.fee!.date, DateTime(2026, 12, 19, 11, 50));

    // He changes the transfer's date and time.
    final out = pair.out;
    final updated = out.copyWith(date: DateTime(2026, 12, 20, 12, 30));
    await app.updateTransaction(updated, out);

    pair = pairTransfers(app.transactions).values.single;
    // ignore: avoid_print
    print('AFTER UPDATE: ' + app.transactions.map((t) => '${t.type}/${t.categoryId}/${t.feeGroupId}/${t.date}').join(' | '));
    expect(pair.out.date, DateTime(2026, 12, 20, 12, 30));
    expect(pair.fee!.date, DateTime(2026, 12, 20, 12, 30),
        reason: 'the fee moves with the transfer, to the same instant');
    expect(app.transactions.length, 3,
        reason: 'and it is still one fee row, not a new one');
  });

  test('the fee stays folded into the transfer after the move', () async {
    await app.addTransfer(
        fromId: 'cib',
        toId: 'cash',
        fromAmount: 100,
        feeAmount: 0.65,
        feeAccountId: 'cib',
        date: DateTime(2026, 12, 19, 11, 50));
    final pair = pairTransfers(app.transactions).values.single;
    await app.updateTransaction(
        pair.out.copyWith(date: DateTime(2026, 12, 19, 12, 0)), pair.out);

    final after = pairTransfers(app.transactions).values.single;
    final groupIds = {
      for (final t in app.transactions)
        if (t.transferGroupId != null && t.transferGroupId!.isNotEmpty)
          t.transferGroupId!
    };
    expect(
        feeIsFolded(after.fee!,
            transactionIds: {for (final t in app.transactions) t.id},
            transferGroupIds: groupIds),
        isTrue,
        reason: 'the fee row is never a row of its own');
  });
}
