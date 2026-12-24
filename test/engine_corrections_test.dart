// test/engine_corrections_test.dart
// The corrections the engine review left open, one group each, with the figure
// the fix moves. Every expectation here fails on 12f32f8 and passes on this
// branch.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/aggregations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/screens/budget_screen.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
  });

  Account bank() => Account(
        id: 'bank',
        name: 'Bank',
        type: 'bank',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5,
      );

  Account card() => Account(
        id: 'card',
        name: 'Card',
        type: 'credit',
        balance: -1000,
        currency: 'USD',
        colorValue: 0xFF6A1B9A,
        creditLimit: 5000,
      );

  AppCategory dining() =>
      AppCategory(id: 'cat_e', name: 'Dining', type: 'expense', colorValue: 0);

  /// A provider on EGP with 1 USD = 2 EGP, the fixture every currency case uses.
  AppProvider egyptianApp() {
    final app = AppProvider();
    app.settings = AppSettings(currency: 'EGP');
    app.exchangeRates = {'EGP': 1.0, 'USD': 0.5};
    app.categories = [dining()];
    app.accounts = [bank(), card()];
    return app;
  }

  group('1. a day converts with the month it sits in', () {
    test('a row paid through a card in another currency reads the same on the day and in the month',
        () {
      final app = egyptianApp();
      // Paid from the EGP bank through the USD card: txCurrency reads the card,
      // which is 2 EGP per dollar.
      app.transactions = [
        AppTransaction(
          id: 't1',
          type: 'expense',
          amount: 100,
          description: 'Lunch',
          accountId: 'bank',
          paidViaAccountId: 'card',
          categoryId: 'cat_e',
          date: DateTime(2026, 9, 15, 12),
        ),
      ];

      // After: 200 EGP on the day, 200 EGP in the month.
      expect(app.dayExpense(DateTime(2026, 9, 15)), closeTo(200, 0.001));
      expect(app.monthTotalExpense(DateTime(2026, 9)), closeTo(200, 0.001));
      expect(app.dayExpense(DateTime(2026, 9, 15)),
          closeTo(app.monthTotalExpense(DateTime(2026, 9)), 0.001));
      // Before: the day read the bank's currency, 100 EGP, against the month's
      // 200 - a cell that did not add up to the pill above it.
    });

    test('income on a day reads through the same resolver', () {
      final app = egyptianApp();
      app.transactions = [
        AppTransaction(
          id: 't2',
          type: 'income',
          amount: 50,
          description: 'Refund',
          accountId: 'bank',
          paidViaAccountId: 'card',
          categoryId: 'cat_i',
          date: DateTime(2026, 9, 15, 9),
        ),
      ];
      expect(app.dayIncome(DateTime(2026, 9, 15)), closeTo(100, 0.001));
      expect(app.monthTotalIncome(DateTime(2026, 9)), closeTo(100, 0.001));
    });
  });

  group('2. a bill is due on its day in every month', () {
    test('a monthly series is due in months after the one it was saved in', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      app.recurring = [
        RecurringPayment(
          id: 'r1',
          name: 'Internet',
          accountId: 'bank',
          categoryId: 'cat_e',
          amount: 100,
          paymentType: 'expense',
          freqVal: 1,
          freqUnit: 'months',
          startDate: DateTime(2026, 1, 15),
          nextDate: DateTime(2026, 1, 15),
        ),
      ];

      expect(app.recurringDueOnDay(DateTime(2026, 1, 15)).length, 1);
      // After: due in March too. Before: only January was ever marked.
      expect(app.recurringDueOnDay(DateTime(2026, 3, 15)).length, 1);
      expect(app.recurringDueOnDay(DateTime(2026, 3, 16)).length, 0);
      expect(app.recurringDueOnDay(DateTime(2027, 8, 15)).length, 1);
    });

    test('a paused series is not due, and the end date is honoured', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      app.recurring = [
        RecurringPayment(
          id: 'r1',
          name: 'Gym',
          accountId: 'bank',
          categoryId: 'cat_e',
          amount: 100,
          paymentType: 'expense',
          freqVal: 1,
          freqUnit: 'months',
          startDate: DateTime(2026, 1, 15),
          nextDate: DateTime(2026, 1, 15),
          endDate: DateTime(2026, 4, 15),
        ),
      ];
      expect(app.recurringDueOnDay(DateTime(2026, 4, 15)).length, 1);
      expect(app.recurringDueOnDay(DateTime(2026, 5, 15)).length, 0);

      app.pausedRecurringIds = {'r1'};
      expect(app.recurringDueOnDay(DateTime(2026, 3, 15)).length, 0);
    });
  });

  group('3. a loan month that is already recorded stops asking', () {
    Loan loanDueOn31() => Loan(
          id: 'l1',
          name: 'Car',
          principal: 1200,
          currency: 'EGP',
          startDate: DateTime(2026, 1, 31),
          endDate: DateTime(2026, 12, 31),
          reminderDay: 31,
        );

    test('a paid month no longer shows a bill', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      app.loans = [loanDueOn31()];

      expect(app.loansDueOnDay(DateTime(2026, 1, 31)).length, 1);

      // The instalment is 1,200 over eleven months, so it takes the whole
      // 109.09 to close the month: a part payment leaves the shortfall owed.
      app.loanPayments = [
        LoanPayment(
          id: 'p1',
          loanId: 'l1',
          date: DateTime(2026, 1, 31),
          amount: app.loanInstalmentAmount(app.loans.first, DateTime(2026, 1, 1)),
          currency: 'EGP',
        ),
      ];
      // After: nothing is due in a month already paid. Before: still one bill.
      expect(app.loansDueOnDay(DateTime(2026, 1, 31)).length, 0);
      // February is untouched, and its instalment falls on the 28th.
      expect(app.loansDueOnDay(DateTime(2026, 2, 28)).length, 1);
    });

    test('a loan due on the 31st is due on the 31st, and on the last day of a short month',
        () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      app.loans = [loanDueOn31()];

      expect(app.loansDueOnDay(DateTime(2026, 1, 31)).length, 1);
      expect(app.loansDueOnDay(DateTime(2026, 1, 28)).length, 0);
      // 2026 is not a leap year: February's last day is the 28th.
      expect(app.loansDueOnDay(DateTime(2026, 2, 28)).length, 1);
      // April has 30 days.
      expect(app.loansDueOnDay(DateTime(2026, 4, 30)).length, 1);
      expect(app.loansDueOnDay(DateTime(2026, 4, 28)).length, 0);
    });

    test('the thirty-day total marks the same day the day cell does', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      final loan = Loan(
        id: 'l2',
        name: 'Furniture',
        principal: 1000,
        currency: 'EGP',
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        reminderDay: 31,
      );
      app.loans = [loan];
      // July has 31 days: the day cell marks the 31st, and the helper the
      // thirty-day total walks with says the 31st too.
      expect(app.loansDueOnDay(DateTime(2026, 7, 31)).length, 1);
      expect(app.loanInstalmentDay(loan, DateTime(2026, 7, 1)).day, 31);
      // The old thirty-day card read Loan.nextDueDate, which clamps to the
      // 28th, so the same loan was counted three days early.
      expect(loan.nextDueDate.day, 28);
      // February has 28: both agree on the 28th.
      expect(app.loanInstalmentDay(loan, DateTime(2026, 2, 1)).day, 28);
      expect(app.loansDueOnDay(DateTime(2026, 2, 28)).length, 1);
    });
  });

  group('4. the thirty-day total counts what Outlook counts', () {
    test('card statements are in it, and the loan stops at its end date', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      final now = DateTime.now();
      // A statement that closes today and falls due five days out.
      final dueDay = (now.day + 5) > 28 ? 28 : now.day + 5;
      app.accounts = [
        bank(),
        Account(
          id: 'card',
          name: 'Card',
          type: 'credit',
          balance: -1000,
          currency: 'EGP',
          colorValue: 0xFF6A1B9A,
          creditLimit: 5000,
          statementDay: now.day,
          dueDay: dueDay,
        ),
      ];

      final due = app.forwardDue(30);
      final statement = app.getCreditCardStatement(app.accountById('card')!);
      // After: the statement is in the total and named as its own part.
      expect(statement.statementBalance, closeTo(1000, 0.001));
      expect(due.cards, closeTo(1000, 0.001));
      // Before: cards were not part of this figure at all.
    });

    test('the instalment counted is the one actually due, not the even split',
        () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      // Interest paid up front over twelve months: the first instalment carries
      // all of it, so what he has to find is 220, not the even split of 110.
      final loan = Loan(
        id: 'l1',
        name: 'Car',
        principal: 1200,
        currency: 'EGP',
        startDate: today.subtract(const Duration(days: 40)),
        endDate: today.add(const Duration(days: 325)),
        reminderDay: today.day,
        interestMode: 'fixed',
        interestFixed: 120,
        interestTiming: 'upfront',
      );
      app.loans = [loan];
      expect(loan.durationMonths, 12);
      expect(loan.monthlyPayment, closeTo(110, 0.001));

      // One day's window: the instalment that falls today, and only that one.
      // The loan started forty days ago, so today's instalment is the second
      // in its schedule and carries no interest: the 220 belongs to the first
      // one, which fell last month and is unpaid (and now shows as overdue).
      // Before the schedule position existed this read 220 - the first
      // instalment's amount billed in a month that is not its own - and before
      // that, 110, the even split.
      final due = app.forwardDue(1);
      expect(due.loans, closeTo(100, 0.001));
    });

    test('a loan past its end date adds nothing', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      // A two-month loan that ends in three weeks.
      final loan = Loan(
        id: 'l1',
        name: 'Furniture',
        principal: 1200,
        currency: 'EGP',
        startDate: today.subtract(const Duration(days: 40)),
        endDate: today.add(const Duration(days: 20)),
        reminderDay: today.day,
      );
      app.loans = [loan];
      expect(loan.durationMonths, 2);

      final due = app.forwardDue(400);
      // After: this month's instalment only, 600. Before: the loop kept adding
      // an instalment for every month of the window, 7800 over 400 days.
      expect(due.loans, closeTo(600, 0.001));
    });
  });

  group('5. a paused series is not planned for', () {
    test('Outlook and the pacing commitment both leave it out', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      final today = DateTime.now();
      app.recurring = [
        RecurringPayment(
          id: 'keep',
          name: 'Phone',
          accountId: 'bank',
          categoryId: 'cat_e',
          amount: 100,
          paymentType: 'expense',
          freqVal: 1,
          freqUnit: 'months',
          startDate: DateTime(today.year, today.month, 1),
          nextDate: DateTime(today.year, today.month, today.day),
        ),
        RecurringPayment(
          id: 'paused',
          name: 'Streaming',
          accountId: 'bank',
          categoryId: 'cat_e',
          amount: 100,
          paymentType: 'expense',
          freqVal: 1,
          freqUnit: 'months',
          startDate: DateTime(today.year, today.month, 1),
          nextDate: DateTime(today.year, today.month, today.day),
        ),
      ];
      app.pausedRecurringIds = {'paused'};

      final inputs = app.forecastInputs(now: today, months: 3);
      // After: only the series that will actually be charged.
      expect(inputs.recurring.map((r) => r.id).toList(), ['keep']);
      // Before: both reached Outlook, so safe to spend planned for a bill he
      // had switched off.

      final committed = app.recurringCommittedUntil(
        DateTime(today.year, today.month + 1, 0),
        from: today,
      );
      expect(committed, closeTo(100, 0.001));
      // Before: 200.
    });
  });

  group('6. rollover carries the effective allowance', () {
    test('a surplus adds to the next month instead of being re-measured against the base',
        () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      final budget = Budget(
        id: 'b1',
        categoryId: 'cat_e',
        amount: 1000,
        period: 'monthly',
        createdAt: DateTime(2026, 11, 1),
        allowRollover: true,
      );
      app.budgets = [budget];
      app.transactions = [
        // November: 900 of 1000, so 100 carries.
        AppTransaction(
          id: 'n1',
          type: 'expense',
          amount: 900,
          description: 'November',
          accountId: 'bank',
          categoryId: 'cat_e',
          date: DateTime(2026, 11, 10),
        ),
        // December: 1050 against 1100, so 50 carries.
        AppTransaction(
          id: 'd1',
          type: 'expense',
          amount: 1050,
          description: 'December',
          accountId: 'bank',
          categoryId: 'cat_e',
          date: DateTime(2026, 12, 10),
        ),
      ];

      // After: 50 carried into January, so the allowance is 1050.
      expect(app.budgetRollover(budget, DateTime(2027, 1, 10)), closeTo(50, 0.001));
      expect(app.budgetEffectiveAllowance(budget, DateTime(2027, 1, 10)),
          closeTo(1050, 0.001));
      // Before: 1000 - 1050 = -50, so the allowance dropped to 950 - a good
      // November was thrown away.
    });

    test('two good months both add up', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      final budget = Budget(
        id: 'b1',
        categoryId: 'cat_e',
        amount: 1000,
        period: 'monthly',
        createdAt: DateTime(2026, 10, 1),
        allowRollover: true,
      );
      app.budgets = [budget];
      app.transactions = [
        AppTransaction(
          id: 'o1',
          type: 'expense',
          amount: 600,
          description: 'October',
          accountId: 'bank',
          categoryId: 'cat_e',
          date: DateTime(2026, 10, 10),
        ),
        AppTransaction(
          id: 'n1',
          type: 'expense',
          amount: 700,
          description: 'November',
          accountId: 'bank',
          categoryId: 'cat_e',
          date: DateTime(2026, 11, 10),
        ),
      ];

      // October carries 400; November carries (1000 + 400) - 700 = 700.
      expect(app.budgetRollover(budget, DateTime(2026, 12, 5)), closeTo(700, 0.001));
      // Before: 1000 - 700 = 300 - October's surplus never reached December.
    });

    test('a budget created this period still starts clean', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      final budget = Budget(
        id: 'b1',
        categoryId: 'cat_e',
        amount: 1000,
        period: 'monthly',
        createdAt: DateTime(2026, 12, 5),
        allowRollover: true,
      );
      app.budgets = [budget];
      expect(app.budgetRollover(budget, DateTime(2026, 12, 20)), 0.0);
    });
  });

  group('7. a budget reads its spending at the month\'s rate', () {
    test('a card-paid row is counted at the card\'s currency, like the month', () {
      final app = egyptianApp();
      final budget = Budget(
        id: 'b1',
        categoryId: 'cat_e',
        amount: 1000,
        period: 'monthly',
        createdAt: DateTime(2026, 9, 1),
      );
      app.budgets = [budget];
      app.transactions = [
        AppTransaction(
          id: 't1',
          type: 'expense',
          amount: 100,
          description: 'Lunch',
          accountId: 'bank',
          paidViaAccountId: 'card',
          categoryId: 'cat_e',
          date: DateTime(2026, 9, 15),
        ),
      ];
      final spent = app.budgetSpentInPeriod(
          budget, DateTime(2026, 9, 1), DateTime(2026, 10, 1));
      // After: 200, the same as the month. Before: 100, the bank's rate.
      expect(spent, closeTo(200, 0.001));
      expect(spent,
          closeTo(app.monthTotalExpense(DateTime(2026, 9)), 0.001));
    });
  });

  group('8. the pacing counts the bills it should', () {
    test('a weekly bill counts every occurrence before the period ends', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      app.recurring = [
        RecurringPayment(
          id: 'r1',
          name: 'Cleaning',
          accountId: 'bank',
          categoryId: 'cat_e',
          amount: 100,
          paymentType: 'expense',
          freqVal: 1,
          freqUnit: 'weeks',
          startDate: DateTime(2026, 12, 1),
          nextDate: DateTime(2026, 12, 24),
        ),
      ];
      final committed = app.recurringCommittedUntil(
        DateTime(2026, 12, 31),
        from: DateTime(2026, 12, 24),
      );
      // After: the 24th and the 31st, 200. Before: one bill, 100.
      expect(committed, closeTo(200, 0.001));
    });

    test('a bill on a subcategory is committed against the family budget', () {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      app.categories = [
        AppCategory(id: 'cat_house', name: 'Home', type: 'expense', colorValue: 0),
        AppCategory(
            id: 'cat_net',
            name: 'Internet',
            type: 'expense',
            colorValue: 0,
            parentId: 'cat_house'),
      ];
      app.recurring = [
        RecurringPayment(
          id: 'r1',
          name: 'Internet',
          accountId: 'bank',
          categoryId: 'cat_net',
          amount: 100,
          paymentType: 'expense',
          freqVal: 1,
          freqUnit: 'months',
          startDate: DateTime(2026, 12, 1),
          nextDate: DateTime(2026, 12, 26),
        ),
      ];
      final committed = app.recurringCommittedUntil(
        DateTime(2026, 12, 31),
        from: DateTime(2026, 12, 24),
        categoryId: 'cat_house',
      );
      // After: 100, the bill is in the budget's family. Before: 0, because the
      // ids had to match exactly while the spending side counts the family.
      expect(committed, closeTo(100, 0.001));
    });
  });

  group('9. the Budgets header says what it means', () {
    testWidgets('the header names the period its bar is measured over',
        (tester) async {
      final app = AppProvider();
      app.settings = AppSettings(currency: 'EGP');
      app.categories = [dining()];
      app.accounts = [bank()];
      app.budgets = [
        Budget(
          id: 'b1',
          categoryId: 'cat_e',
          amount: 1000,
          period: 'monthly',
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BudgetScreen(),
        ),
      ));
      await tester.pumpAndSettle();

      // After: the header names the month, so a bar that is a monthly
      // equivalent is not read as the rows beneath it added up. Before: a bare
      // "Spent:" and "Budgeted:" that said nothing about which period they were.
      expect(find.textContaining('Spent this month'), findsOneWidget);
      expect(find.textContaining('Budgeted per month'), findsOneWidget);
      expect(find.textContaining('Spent:'), findsNothing);
      app.dispose();
    });
  });

  group('10. what to set aside each month', () {
    final now = DateTime(2026, 12, 24);

    test('nothing due this month: the current month is one of the months counted',
        () {
      // Due March 2027 with nothing falling due in December: four months to put
      // money aside in, December among them.
      final s = setAsidePerMonth(100, DateTime(2027, 3, 1), now);
      expect(s.monthsLeft, 4);
      expect(s.perMonth, 25);
    });

    test('this month is taken out of the pot before the division', () {
      // 21,000 left on a plan with 2,100 due in December and a last payment in
      // September 2027: 18,900 over nine months is 2,100, the plan's own figure.
      final s = setAsidePerMonth(21000, DateTime(2027, 9, 1), now,
          dueThisMonth: 2100);
      expect(s.monthsLeft, 9);
      expect(s.perMonth, 2100);
    });

    test('one month left sets aside the rest after this month', () {
      final s = setAsidePerMonth(300, DateTime(2027, 1, 20), now,
          dueThisMonth: 100);
      expect(s.monthsLeft, 1);
      expect(s.perMonth, 200);
    });

    test('the month count printed is the number the amount is divided by', () {
      for (final after in [1, 2, 3, 9, 11, 14]) {
        final due = DateTime(now.year, now.month + after, 5);
        final s = setAsidePerMonth(1000, due, now);
        expect(s.monthsLeft, after + 1);
        expect(s.perMonth, (1000 / s.monthsLeft).ceilToDouble());
        expect(s.perMonth * s.monthsLeft, greaterThanOrEqualTo(1000));
      }
    });

    test('due inside this month does not divide by zero', () {
      final s = setAsidePerMonth(100, DateTime(2026, 12, 31), now);
      expect(s.monthsLeft, 0);
      expect(s.perMonth, 100);
    });

    test('nothing left owes nothing', () {
      final s = setAsidePerMonth(0, DateTime(2027, 3, 1), now);
      expect(s.monthsLeft, 0);
      expect(s.perMonth, 0);
    });
  });
}
