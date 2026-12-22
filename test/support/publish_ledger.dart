// One ledger for every frame in a publishable set.
//
// The frames of a round are read together, so they have to agree: an accounts
// list that shows CIB at 26,400 beside a Home frame that shows 45,560 is two
// pictures of two different apps, and the reader cannot tell which number is
// the bug. Every render test that contributes a frame to a set draws from this
// function, so a difference between two frames is a difference the app makes,
// not one the fixtures make.
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

/// The ledger behind the round's frames.
///
/// [homeExtras] adds the recurring payment, budget and savings goal that Home
/// draws. They are not part of the ledger - no account balance depends on them
/// - so a screen that does not draw Home may leave them out.
Future<AppProvider> seedPublishLedger({bool homeExtras = false}) async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF43A047));
  await app.addAccount(Account(
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    // The card opens empty and its purchases are the balance: a card whose
    // figure no row explains shows a reconcile line that says its own history
    // does not add up.
    balance: 0,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    creditLimit: 60000,
    statementDay: 25,
    dueDay: 10,
    cardNumberLast4: '4417',
    cardExpiry: '09/29',
  ));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // A real spending category: the first category in the list is the system
  // transfer category, and a row seeded with it would draw as a transfer.
  final catId = app.categories
      .firstWhere((c) => c.type == 'expense' && !c.isSystem,
          orElse: () => app.categories.first)
      .id;
  final salaryCat = app.categories
      .firstWhere((c) => c.type == 'income',
          orElse: () => app.categories.first)
      .id;

  await app.addTransaction(AppTransaction(
    id: 'tx_1',
    type: 'expense',
    amount: 1840,
    description: 'Groceries',
    accountId: 'acc_cib',
    categoryId: catId,
    date: today.subtract(const Duration(days: 2)),
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_2',
    type: 'income',
    amount: 21000,
    description: 'Salary',
    accountId: 'acc_cib',
    categoryId: salaryCat,
    date: today.subtract(const Duration(days: 6)),
  ));

  // The card's 7,420.50 is these two purchases: one inside the closed
  // statement, one after it, so the card page has a statement balance, an
  // unbilled figure and a recent list, and its reconcile line finds that the
  // rows do add up to the balance.
  await app.addTransaction(AppTransaction(
    id: 'ctx_1',
    type: 'expense',
    amount: 5000,
    description: 'Laptop',
    accountId: 'acc_card',
    categoryId: catId,
    date: today.subtract(const Duration(days: 40)),
  ));
  await app.addTransaction(AppTransaction(
    id: 'ctx_2',
    type: 'expense',
    amount: 2420.5,
    description: 'Fuel',
    accountId: 'acc_card',
    categoryId: catId,
    date: today.subtract(const Duration(days: 2)),
  ));

  if (homeExtras) {
    await app.addRecurring(RecurringPayment(
      id: 'rec_net',
      name: 'Internet',
      accountId: 'acc_cib',
      categoryId: catId,
      amount: 450,
      freqVal: 1,
      freqUnit: 'months',
      startDate: today.subtract(const Duration(days: 200)),
      nextDate: today,
      paidPayments: 6,
    ));
    await app.addBudget(Budget(
      id: 'b_food',
      categoryId: catId,
      amount: 4000,
      period: 'monthly',
      createdAt: today.subtract(const Duration(days: 60)),
    ));
    await app.addSavingsGoal(SavingsGoal(
      id: 'g_trip',
      name: 'Alexandria trip',
      targetAmount: 8000,
      currentAmount: 3200,
      currency: 'EGP',
      colorValue: 0xFF2E7D32,
      createdAt: today.subtract(const Duration(days: 90)),
    ));
  }

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';
  return app;
}
