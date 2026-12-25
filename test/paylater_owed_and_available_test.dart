// He installed 1.22.11.5.159 with a Fawry card: a 5,000 limit, purchases on the
// card, and 5,000 shown as available. The card's purchases live in instalment
// plans, which never touch the account balance, so the available figure was
// reading a balance of zero and subtracting nothing.
//
// The rule he gave: available = limit - owed, owed being what the card really
// owes - its posted debt plus what the running plans will still bill - and a
// card with no limit has no credit figure at all.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

Future<AppProvider> _app() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  return app;
}

Future<AppProvider> _withPaylaterPlan({
  required double limit,
  required double planAmount,
  required int months,
  int paid = 0,
}) async {
  final app = await _app();
  await app.addAccount(Account(
    id: 'acc_fawry',
    name: 'Fawry',
    type: 'paylater',
    balance: 0,
    currency: 'EGP',
    colorValue: 0xFF3949AB,
    creditLimit: limit,
  ));
  await app.load();
  final plan = RecurringPayment(
    id: 'plan_1',
    name: 'TNT H7 Mirror',
    accountId: 'acc_fawry',
    categoryId: 'cat_vehicle',
    amount: planAmount,
    paymentType: 'expense',
    freqVal: 1,
    freqUnit: 'month',
    startDate: DateTime(2027, 1, 1),
    nextDate: DateTime(2027, 1, 1),
    endDate: DateTime(2027, 3, 1),
    recurringType: 'installment',
    paidPayments: paid,
  );
  await app.addRecurring(plan);
  await app.load();
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  late AppDatabase db;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });
  tearDown(() async {
    AppDatabase.setInstanceForTesting(null);
    await db.close();
  });

  group('a paylater card owes what its plans will bill', () {
    test('available is the limit less the plan, not the limit itself', () async {
      // His card: 5,000 limit, a plan that will still bill 3,000. Available
      // must be 2,000, not 5,000.
      final app = await _withPaylaterPlan(
          limit: 5000, planAmount: 1000, months: 3, paid: 0);
      final acc = app.accounts.firstWhere((a) => a.id == 'acc_fawry');
      expect(app.cardOwed(acc), closeTo(3000, 0.01));
      expect(app.cardAvailable(acc), closeTo(2000, 0.01));
    });

    test('a card owing more than its limit answers zero, never a negative',
        () async {
      final app = await _withPaylaterPlan(
          limit: 5000, planAmount: 2000, months: 3, paid: 0); // owes 6,000
      final acc = app.accounts.firstWhere((a) => a.id == 'acc_fawry');
      expect(app.cardOwed(acc), closeTo(6000, 0.01));
      expect(app.cardAvailable(acc), 0);
    });

    test('a card with no limit has no figure, which is the rule 159 shipped',
        () async {
      final app = await _app();
      await app.addAccount(Account(
        id: 'acc_fawry_nolimit',
        name: 'Fawry',
        type: 'paylater',
        balance: -1200,
        currency: 'EGP',
        colorValue: 0xFF3949AB,
      ));
      await app.load();
      final acc = app.accounts.firstWhere((a) => a.id == 'acc_fawry_nolimit');
      expect(app.cardAvailable(acc), isNull);
      expect(app.cardOwed(acc), closeTo(1200, 0.01));
    });

    test('a credit card is unchanged: its purchases are its balance', () async {
      final app = await _app();
      await app.addAccount(Account(
        id: 'acc_credit',
        name: 'CIB Credit',
        type: 'credit',
        balance: -2000,
        currency: 'EGP',
        colorValue: 0xFF8E24AA,
        creditLimit: 10000,
      ));
      await app.load();
      final acc = app.accounts.firstWhere((a) => a.id == 'acc_credit');
      expect(app.cardOwed(acc), closeTo(2000, 0.01));
      expect(app.cardAvailable(acc), closeTo(8000, 0.01));
    });
  });
}
