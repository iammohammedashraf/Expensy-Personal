import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('reconcile fixes a stale card balance and adds only its own row',
      () async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    final app = AppProvider();
    final card = Account(
        id: 'cardx',
        name: 'Card',
        type: 'credit',
        balance: -54,
        creditLimit: 5000,
        colorValue: 0xFF2E7D32,
        currency: 'EGP');
    await app.addAccount(card);
    var p = app.accountReconcilePreview(app.accountById('cardx')!);
    expect(p.computed, 0);
    expect(p.current, -54);
    final txBefore = app.transactions.length;
    await app.reconcileAccountBalance('cardx');
    expect(app.accountById('cardx')!.balance, closeTo(0, 0.001));
    // The reconcile writes one row of its own, a balance correction, and
    // moves nothing else: no income, no expense, no second balance move.
    expect(app.transactions.length, txBefore + 1);
    final row = app.transactions.singleWhere((t) => t.isCorrection);
    expect(row.amount, closeTo(54, 0.001));
    expect(row.accountId, 'cardx');
    expect(row.isCorrectionDeposit, isTrue);
    await db.close();
  });
}
