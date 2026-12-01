import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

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
        id: 'a1', name: 'CIB', type: 'bank', balance: 1000, colorValue: 0xFF2A9D8F));
    await app.addAccount(Account(
        id: 'a2', name: 'Cash', type: 'cash', balance: 0, colorValue: 0xFF2A9D8F));
  });
  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Future<LendedMoney> lend() async {
    final l = LendedMoney(
        id: 'l1', personId: 'p1', amount: 1000, type: 'lent',
        accountId: 'a1', date: DateTime(2026, 3, 1));
    await app.addLended(l);
    return app.lended.firstWhere((x) => x.id == 'l1');
  }

  test('lended payment: default moves the entry account', () async {
    final l = await lend();
    expect(app.accountById('a1')!.balance, 0);
    await app.recordLendedPayment(l, 400);
    expect(app.accountById('a1')!.balance, 400);
  });

  test('lended payment: no transaction leaves every balance alone', () async {
    final l = await lend();
    await app.recordLendedPayment(l, 400, noTransaction: true);
    expect(app.accountById('a1')!.balance, 0);
    expect(app.accountById('a2')!.balance, 0);
    expect(app.lended.first.paidAmount, 400);
    expect(app.paymentsFor('l1').length, 1);
  });

  test('lended payment: another account receives the money', () async {
    final l = await lend();
    await app.recordLendedPayment(l, 400, accountId: 'a2');
    expect(app.accountById('a1')!.balance, 0);
    expect(app.accountById('a2')!.balance, 400);
    expect(app.lended.first.paidAmount, 400);
  });

  test('recurring pay: no transaction posts nothing but advances the plan', () async {
    final r = RecurringPayment(
        id: 'r1', name: 'Gym', accountId: 'a1', categoryId: 'cw_general_misc',
        amount: 50, freqVal: 1, freqUnit: 'months',
        startDate: DateTime(2026, 12, 1), nextDate: DateTime(2026, 12, 1));
    await app.addRecurring(r);
    await app.markRecurringPaid(r, noTransaction: true);
    expect(app.accountById('a1')!.balance, 1000);
    expect(app.transactions, isEmpty);
    expect(app.recurring.first.paidPayments, 1);
    await app.markRecurringPaid(app.recurring.first, accountId: 'a2');
    expect(app.accountById('a2')!.balance, -50);
    expect(app.recurring.first.paidPayments, 2);
  });
}
