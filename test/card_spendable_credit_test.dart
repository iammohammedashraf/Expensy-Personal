// The card page's "available" is the money he can still spend: the limit less
// the statement balance, the spending not yet billed, and what the running
// plans will still take. Two cases, because they fail differently: a card with
// all four terms live, and the card with nothing but instalments on it.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

Account _card(String id, double limit, {double balance = 0}) => Account(
      id: id,
      name: id,
      type: 'credit',
      balance: balance,
      currency: 'EGP',
      colorValue: 0xFF8E24AA,
      creditLimit: limit,
      dueDay: 10,
    );

CreditCardStatement _statement(
  Account account, {
  required double limit,
  required double statementBalance,
  required double unbilled,
}) =>
    CreditCardStatement(
      account: account,
      statementBalance: statementBalance,
      unbilledBalance: unbilled,
      totalOutstandingDebt: statementBalance + unbilled,
      creditLimit: limit,
      availableCredit: limit - statementBalance - unbilled,
      utilizationPercent: 0,
      minPaymentAmount: 0,
      isDueSoon: false,
      isOverdue: false,
      isFullyPaid: false,
    );

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  await app.addAccount(_card('fawry', 5000));
  await app.addAccount(_card('cib', 6000));
  await app.addRecurring(RecurringPayment(
    id: 'plan_fawry',
    name: 'Sofa',
    accountId: 'fawry',
    categoryId: 'cat_home',
    amount: 574.775,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(2026, 9, 5),
    nextDate: DateTime(2027, 1, 5),
    endDate: DateTime(2026, 11, 5),
    paidPayments: 1,
    recurringType: 'installment',
  ));
  await app.addRecurring(RecurringPayment(
    id: 'plan_cib',
    name: 'Phone',
    accountId: 'cib',
    categoryId: 'cat_tech',
    amount: 250,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(2026, 10, 5),
    nextDate: DateTime(2027, 1, 5),
    endDate: DateTime(2026, 12, 5),
    paidPayments: 0,
    recurringType: 'installment',
  ));
  await app.load();
  app.settings.currency = 'EGP';
  return app;
}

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

  test('all four terms live: limit less statement, unbilled and plans',
      () async {
    final app = await _seed();
    final cib = app.accounts.firstWhere((a) => a.id == 'cib');
    final st = _statement(cib, limit: 6000, statementBalance: 1200, unbilled: 300);

    // The statement's own available ignores what the plans will still take:
    // 6000 - 1200 - 300 = 4500. The plans take 3 x 250 = 750.
    expect(st.availableCredit, 4500);
    expect(app.cardCommitment('cib').stillToBeBilled, 750);
    expect(app.cardSpendableCredit(cib, st), 3750);
  });

  test('nothing but instalments: the frame he sent', () async {
    final app = await _seed();
    final fawry = app.accounts.firstWhere((a) => a.id == 'fawry');
    final st = _statement(fawry, limit: 5000, statementBalance: 0, unbilled: 0);

    // 5000 - 0 - 0 = 5000 on the statement, and the plans still take 2 x
    // 574.775 = 1149.55, which is the still-to-be-billed figure he saw.
    expect(st.availableCredit, 5000);
    final committed = app.cardCommitment('fawry').stillToBeBilled;
    expect(committed, closeTo(1149.55, 0.01));
    expect(app.cardSpendableCredit(fawry, st), closeTo(3850.45, 0.01));
  });

  test('a card over its limit reads zero rather than negative', () async {
    final app = await _seed();
    final fawry = app.accounts.firstWhere((a) => a.id == 'fawry');
    final st = _statement(fawry, limit: 1000, statementBalance: 900, unbilled: 200);
    expect(app.cardSpendableCredit(fawry, st), 0);
  });
}
