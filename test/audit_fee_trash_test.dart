import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
    await provider.addAccount(Account(
      id: 'a1',
      name: 'Main',
      type: 'bank',
      balance: 1000,
      colorValue: 0xFF1565C0,
      currency: 'EGP',
    ));
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('F-25: a trashed transaction restores its fee row and gam3ya link',
      () async {
    // Gam3ya circle whose contribution created the transaction.
    await provider.addGam3ya(Gam3ya(
      id: 'g1',
      name: 'Circle',
      monthlyAmount: 100,
      durationMonths: 5,
      startDate: DateTime(2026, 1, 1),
      turnMonth: 1,
      accountId: 'a1',
    ));
    await provider.markGam3yaMonthPaid(provider.gam3yas.first, 0,
        date: DateTime(2026, 3, 5));
    final tx = provider.transactions
        .firstWhere((t) => t.description.startsWith('Circle'));

    // Attach a fee to it by re-adding through the fee path: simulate a
    // regular expense with a fee instead (gam3ya path has no fee).
    await provider.addTransaction(AppTransaction(
      id: 't-fee',
      type: 'expense',
      amount: 200,
      description: 'With fee',
      accountId: 'a1',
      categoryId: 'cw_general_misc',
      date: DateTime(2026, 3, 6),
      currency: 'EGP',
    ), feeAmount: 10);
    final feeTx = provider.transactions
        .firstWhere((t) => t.feeGroupId == 'xfee:t-fee');

    // 1000 - 100 (gam3ya) - 200 - 10 (fee)
    expect(provider.accountById('a1')!.balance, closeTo(690, 0.01));

    // Delete both through the undo path (fills Trash), then restore via the
    // Trash screen path (restoreFromTrash), not the in-memory undo closure.
    await provider.deleteTransactionWithUndo(tx.id);
    await provider.deleteTransactionWithUndo('t-fee');
    expect(provider.accountById('a1')!.balance, closeTo(1000, 0.01));
    expect(provider.transactions.any((t) => t.id == 't-fee'), isFalse);
    expect(provider.gam3yaPayments, isEmpty);

    for (final e in List.of(provider.trash)) {
      final ok = await provider.restoreFromTrash(e.id);
      expect(ok, isTrue);
    }

    expect(provider.accountById('a1')!.balance, closeTo(690, 0.01));
    expect(provider.transactions.any((t) => t.id == 't-fee'), isTrue);
    // The fee row came back with its balance effect.
    expect(
        provider.transactions.any((t) => t.id == feeTx.id), isTrue);
    // The gam3ya link is back, so the circle contribution stays neutral.
    expect(provider.gam3yaLinkedTransactionIds, contains(tx.id));
    expect(provider.dayExpense(DateTime(2026, 3, 5)), closeTo(0.0, 0.01));
  });
}
