// Pass 4: neutral flows, Gam3ya payout/skip/edit, Fawry+ grouping, auto categories.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/aggregations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/shared_widgets.dart';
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
        id: 'acc-1', name: 'CIB', type: 'bank', balance: 10000, colorValue: 0xFF2A9D8F));
  });
  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Gam3ya circle() => Gam3ya(
        id: 'g1',
        name: '50K',
        monthlyAmount: 5000,
        durationMonths: 10,
        startDate: DateTime(2026, 10, 1),
        monthsPaid: 0,
        turnMonth: 3,
        accountId: 'acc-1',
        currency: 'EGP',
      );

  double bal() => provider.accountById('acc-1')!.balance;

  test('payment is neutral: moves balance, categorised by source, no totals', () async {
    await provider.addGam3ya(circle());
    final g = provider.gam3yas.first;
    await provider.markGam3yaMonthPaid(g, 0,
        accountId: 'acc-1', date: DateTime(2026, 10, 1, 15, 30), amount: 4500, notes: 'x');
    expect(bal(), 5500);
    final tx = provider.transactions.single;
    expect(tx.categoryId, 'cw_fin_gam3ya');
    expect(tx.date.hour, 15);
    expect(FinancialAggregations.isExcludedFromTotals(tx), isTrue);
  });

  test('payout creates neutral income and raises the balance; skip has no tx', () async {
    await provider.addGam3ya(circle());
    final g = provider.gam3yas.first;
    await provider.skipGam3yaMonth(g, 1, date: DateTime(2026, 11, 1));
    expect(provider.transactions, isEmpty);
    expect(provider.gam3yaTrackedPaid('g1'), 0);
    await provider.receiveGam3yaPayout(g,
        accountId: 'acc-1', date: DateTime(2026, 12, 1, 9), amount: 48000, notes: '');
    expect(bal(), 58000);
    final tx = provider.transactions.single;
    expect(tx.type, 'income');
    expect(tx.categoryId, 'sys_gam3ya_payout');
    expect(FinancialAggregations.isExcludedFromTotals(tx), isTrue);
    expect(provider.gam3yas.first.payoutReceived, isTrue);
  });

  test('editing a skipped period to paid creates the transaction', () async {
    await provider.addGam3ya(circle());
    final g = provider.gam3yas.first;
    await provider.skipGam3yaMonth(g, 0, date: DateTime(2026, 10, 1));
    final rec = provider.gam3yaPayments.firstWhere((p) => p.monthIndex == 0);
    expect(rec.isSkipped, isTrue);
    await provider.editGam3yaPeriod(rec,
        paid: true, date: DateTime(2026, 10, 2), amount: 5000, accountId: 'acc-1');
    expect(bal(), 5000);
    expect(provider.transactions.length, 1);
  });

  test('legacy categories merge into the Cashew tree without orphaning data', () async {
    await db.customStatement("DELETE FROM categories WHERE id LIKE 'cw_%'");
    await db.customStatement(
        "INSERT OR IGNORE INTO categories (id,name,type,color_value) VALUES ('food_exp','Food & Dining','expense',1)");
    await provider.addTransaction(AppTransaction(
        id: 't1', type: 'expense', amount: 10, description: 'x',
        accountId: 'acc-1', categoryId: 'food_exp', date: DateTime(2026, 11, 1)));
    await db.ensureSystemCategories();
    await provider.load();
    expect(provider.transactions.firstWhere((t) => t.id == 't1').categoryId, 'cw_food');
    expect(provider.categories.any((c) => c.id == 'food_exp'), isFalse);
    expect(provider.categories.where((c) => c.id.startsWith('cw_')).length, 54);
    expect(provider.categoryById('cw_food_fastfood')!.parentId, 'cw_food');
  });

  test('deleting the payout transaction resets the circle to pending', () async {
    await provider.addGam3ya(circle());
    var g = provider.gam3yas.first;
    await provider.receiveGam3yaPayout(g,
        accountId: 'acc-1', date: DateTime(2026, 12, 1, 9), amount: 48000);
    expect(bal(), 58000);
    expect(provider.gam3yaPaymentsFor('g1'), isEmpty);
    await provider.deleteTransaction(provider.transactions.single.id);
    expect(bal(), 10000);
    expect(provider.gam3yas.first.payoutReceived, isFalse);
    expect(provider.gam3yaPayoutRecord('g1'), isNull);
  });

  test('undo and edit payout reverse and re-apply the balance', () async {
    await provider.addGam3ya(circle());
    var g = provider.gam3yas.first;
    await provider.receiveGam3yaPayout(g,
        accountId: 'acc-1', date: DateTime(2026, 12, 1, 9), amount: 48000);
    g = provider.gam3yas.first;
    await provider.editGam3yaPayout(g,
        accountId: 'acc-1', date: DateTime(2026, 12, 2, 21, 5), amount: 40000);
    expect(bal(), 50000);
    expect(provider.transactions.length, 1);
    expect(provider.transactions.single.date.hour, 21);
    await provider.undoGam3yaPayout(provider.gam3yas.first);
    expect(bal(), 10000);
    expect(provider.transactions, isEmpty);
    expect(provider.gam3yas.first.payoutReceived, isFalse);
  });

  firstPaymentTests();
  test('Fawry+ groups under Fawry', () {
    final a = [
      Account(id: 'f', name: 'Fawry', type: 'bank', balance: 1, colorValue: 1),
      Account(id: 'fp', name: 'Fawry+', type: 'paylater', balance: 0, colorValue: 2),
      Account(id: 'c', name: 'Cash', type: 'cash', balance: 0, colorValue: 3),
    ];
    final m = accountChildrenByParent(a);
    expect(m['f']!.single.id, 'fp');
    expect(m.containsKey('c'), isFalse);
  });

  test('auto category: source first, then keywords, never sticky', () {
    expect(provider.autoCategoryFor(source: 'gam3ya_payout'), 'sys_gam3ya_payout');
    expect(provider.autoCategoryFor(source: 'loan_instalment'), 'cw_fin_loans');
    expect(provider.autoCategoryFor(source: 'gam3ya_contribution'), 'cw_fin_gam3ya');
  });
}

void firstPaymentTests() {
  test('first payment on a different day than start keeps its day', () {
    final r = RecurringPayment(
      id: 'p', name: 'Plan', accountId: 'a', categoryId: 'c', amount: 100,
      freqVal: 1, freqUnit: 'months',
      startDate: DateTime(2026, 9, 1), nextDate: DateTime(2026, 11, 29),
      endDate: DateTime(2027, 3, 1), recurringType: 'installment');
    expect(r.advanceDateFrom(DateTime(2026, 11, 29)), DateTime(2026, 12, 29));
    final t = RecurringPayment(
      id: 'q', name: 'Plan', accountId: 'a', categoryId: 'c', amount: 100,
      freqVal: 1, freqUnit: 'months',
      startDate: DateTime(2026, 1, 31), nextDate: DateTime(2026, 1, 31),
      recurringType: 'installment');
    expect(t.advanceDateFrom(DateTime(2026, 1, 31)), DateTime(2026, 2, 28));
    expect(t.advanceDateFrom(DateTime(2026, 2, 28)), DateTime(2026, 3, 31));
  });
}
