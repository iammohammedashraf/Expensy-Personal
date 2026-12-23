// test/forecast_test.dart
// note: Unit tests for the rolling cash-flow forecast engine (lib/providers/forecast.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/providers/forecast.dart';

RecurringPayment _rec({
  required String id,
  required String name,
  required double amount,
  String type = 'expense',
  String freqUnit = 'months',
  int freqVal = 1,
  required DateTime nextDate,
  DateTime? endDate,
  DateTime? startDate,
  String recurringType = 'subscription',
}) =>
    RecurringPayment(
      id: id,
      name: name,
      accountId: 'acc',
      categoryId: 'cat',
      amount: amount,
      paymentType: type,
      freqVal: freqVal,
      freqUnit: freqUnit,
      startDate: startDate ?? DateTime(2026, 1, 1),
      nextDate: nextDate,
      endDate: endDate,
      recurringType: recurringType,
    );

ForecastInputs _inputs({
  required DateTime today,
  double opening = 1000,
  List<RecurringPayment> recurring = const [],
  List<Loan> loans = const [],
  List<CreditCardStatement> cards = const [],
  Map<String, double> history = const {},
  double reserve = 0,
  int months = 3,
}) =>
    ForecastInputs(
      today: today,
      months: months,
      openingBalance: opening,
      recurring: recurring,
      loans: loans,
      cards: cards,
      monthlyExpenseHistory: history,
      minCashReserve: reserve,
      recurringAmount: (r) => r.amount,
      loanAmount: (l) => l.monthlyPayment,
      savingsAmount: (g) => 0,
    );

void main() {

  test('the bar is the share of cash in hand claimed before payday', () {
    CashFlowPlan plan({
      required double available,
      required double committed,
    }) =>
        CashFlowPlan(
          today: DateTime(2026, 12, 20),
          horizonEnd: DateTime(2027, 12, 20),
          paydayWindowEnd: DateTime(2026, 12, 25),
          horizonMonths: 12,
          nextPayday: PaydayInfo(
              date: DateTime(2026, 12, 25), amount: 6295, label: 'Salary'),
          availableNow: available,
          committed: committed,
          horizonCommitted: committed,
          minReserve: 0,
          safeToSpend: 0,
          rawSafe: 0,
          lowest: 0,
          lowestDate: DateTime(2026, 12, 20),
          firstBreachDate: null,
          firstBreachBalance: 0,
          breachItems: const [],
          obligations: const [],
          upcoming: const [],
          inflows: const [],
        );

    expect(plan(available: 1000, committed: 0).paydayShare, 0);
    expect(plan(available: 1000, committed: 500).paydayShare, 0.5);
    expect(plan(available: 1000, committed: 900).paydayShare, 0.9);
    // A bar cannot run past full, and no cash with bills due is full.
    expect(plan(available: 1000, committed: 4000).paydayShare, 1);
    expect(plan(available: 0, committed: 200).paydayShare, 1);
    expect(plan(available: 0, committed: 0).paydayShare, 0);
  });
  group('recurringOccurrences', () {
    test('walks forward from a next date inside the month', () {
      final r = _rec(id: 'a', name: 'Rent', amount: 100, nextDate: DateTime(2026, 3, 5));
      final dates = recurringOccurrences(r, DateTime(2026, 3), DateTime(2026, 4));
      expect(dates, [DateTime(2026, 3, 5)]);
    });

    test('reconstructs past months by walking backwards', () {
      final r = _rec(id: 'a', name: 'Rent', amount: 100, nextDate: DateTime(2026, 6, 5));
      final dates = recurringOccurrences(r, DateTime(2026, 3), DateTime(2026, 4));
      expect(dates, [DateTime(2026, 3, 5)]);
    });

    test('stops at the end date of an installment plan', () {
      final r = _rec(
        id: 'a',
        name: 'Phone',
        amount: 100,
        nextDate: DateTime(2026, 3, 10),
        startDate: DateTime(2026, 1, 10),
        endDate: DateTime(2026, 4, 10),
        recurringType: 'installment',
      );
      final dates = recurringOccurrences(r, DateTime(2026, 5), DateTime(2026, 6));
      expect(dates, isEmpty);
      final march = recurringOccurrences(r, DateTime(2026, 3), DateTime(2026, 4));
      expect(march, [DateTime(2026, 3, 10)]);
    });
  });

  group('buildForecast', () {
    test('carries the closing balance into the next month', () {
      final plan = buildForecast(_inputs(
        today: DateTime(2026, 3, 1),
        opening: 5000,
        recurring: [
          _rec(id: 'sal', name: 'Salary', amount: 10000, type: 'income', nextDate: DateTime(2026, 3, 25)),
          _rec(id: 'rent', name: 'Rent', amount: 3000, nextDate: DateTime(2026, 3, 5)),
        ],
      ));

      expect(plan.length, 3);
      expect(plan[0].opening, 5000);
      expect(plan[0].income, 10000);
      expect(plan[0].commitments, 3000);
      expect(plan[0].closing, 12000);
      expect(plan[1].opening, 12000);
      expect(plan[1].closing, 19000);
      expect(plan[2].opening, 19000);
      expect(plan[2].closing, 26000);
    });

    test('skips payments already in the past for the current month only', () {
      final plan = buildForecast(_inputs(
        today: DateTime(2026, 3, 20),
        opening: 1000,
        recurring: [
          _rec(id: 'rent', name: 'Rent', amount: 3000, nextDate: DateTime(2026, 3, 5)),
        ],
      ));
      // March 5 is behind us: the opening balance already reflects it.
      expect(plan[0].commitments, 0);
      // April still carries the full rent.
      expect(plan[1].commitments, 3000);
    });

    test('counts installments and loan payments as commitments', () {
      final loan = Loan(
        id: 'l1',
        name: 'Car loan',
        principal: 12000,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
        reminderDay: 15,
      );
      final plan = buildForecast(_inputs(
        today: DateTime(2026, 3, 1),
        opening: 0,
        loans: [loan],
        recurring: [
          _rec(
            id: 'phone',
            name: 'Phone',
            amount: 500,
            nextDate: DateTime(2026, 3, 10),
            startDate: DateTime(2026, 1, 10),
            endDate: DateTime(2026, 11, 10),
            recurringType: 'installment',
          ),
        ],
      ));
      expect(plan[0].commitments, closeTo(1590.91, 0.01)); // 500 installment + 12-month loan
      expect(plan[0].items.map((i) => i.kind),
          containsAll([ForecastItemKind.installment, ForecastItemKind.loan]));
    });

    test('safe to spend respects the minimum reserve', () {
      final plan = buildForecast(_inputs(
        today: DateTime(2026, 3, 1),
        opening: 4000,
        reserve: 2500,
        recurring: [
          _rec(id: 'rent', name: 'Rent', amount: 1000, nextDate: DateTime(2026, 3, 5)),
        ],
      ));
      expect(plan[0].safeToSpend, 500);
    });

    test('safe to spend never goes negative', () {
      final plan = buildForecast(_inputs(
        today: DateTime(2026, 3, 1),
        opening: 100,
        reserve: 5000,
      ));
      expect(plan[0].safeToSpend, 0);
    });

    test('variable spending comes from history minus scheduled bills', () {
      final plan = buildForecast(_inputs(
        today: DateTime(2026, 6, 1),
        opening: 0,
        recurring: [
          _rec(id: 'rent', name: 'Rent', amount: 3000, nextDate: DateTime(2026, 6, 5)),
        ],
        history: {
          '2026-03': 5000, // 3000 rent + 2000 discretionary
          '2026-04': 5600, // 3000 rent + 2600 discretionary
          '2026-05': 4200, // 3000 rent + 1200 discretionary
        },
      ));
      final variable = plan[0].variableEstimate;
      expect(variable, closeTo(1933.33, 1));
      expect(plan[0].variableLow, lessThanOrEqualTo(variable));
      expect(plan[0].variableHigh, greaterThanOrEqualTo(variable));
    });

    test('no history means no invented variable spending', () {
      final plan = buildForecast(_inputs(today: DateTime(2026, 6, 1), opening: 100));
      expect(plan[0].variableEstimate, 0);
      expect(plan[0].closing, 100);
    });

    test('a credit card statement due date becomes a commitment', () {
      final card = Account(
        id: 'c1',
        name: 'Visa',
        type: 'credit',
        balance: -2000,
        colorValue: 0,
        creditLimit: 10000,
        statementDay: 20,
        dueDay: 5,
      );
      final statement = CreditCardStatement(
        account: card,
        dueDate: DateTime(2026, 3, 5),
        statementBalance: 2000,
        unbilledBalance: 0,
        totalOutstandingDebt: 2000,
        creditLimit: 10000,
        availableCredit: 8000,
        utilizationPercent: 20,
        minPaymentAmount: 100,
        isDueSoon: false,
        isOverdue: false,
        isFullyPaid: false,
      );
      final plan = buildForecast(_inputs(
        today: DateTime(2026, 3, 1),
        opening: 5000,
        cards: [statement],
      ));
      expect(plan[0].commitments, 2000);
      expect(plan[0].items.single.kind, ForecastItemKind.card);
    });
  });

  group('cash-flow plan', () {
    test('takes the biggest income as payday and stops commitments there', () {
      final today = DateTime(2026, 3, 5);
      final plan = buildCashFlowPlan(_inputs(
        today: today,
        opening: 5000,
        recurring: [
          _rec(
            id: 'salary',
            name: 'Salary',
            amount: 9000,
            type: 'income',
            nextDate: DateTime(2026, 3, 25),
          ),
          _rec(
            id: 'rent',
            name: 'Rent',
            amount: 3000,
            nextDate: DateTime(2026, 3, 10),
          ),
          _rec(
            id: 'after',
            name: 'After payday bill',
            amount: 700,
            nextDate: DateTime(2026, 3, 28),
          ),
        ],
      ));

      expect(plan.nextPayday, isNotNull);
      expect(plan.nextPayday!.date, DateTime(2026, 3, 25));
      expect(plan.nextPayday!.amount, 9000);
      expect(plan.paydayWindowEnd, DateTime(2026, 3, 25));
      // Only the rent falls before payday.
      expect(plan.committed, 3000);
      // Free money is read off the lowest point of the whole forecast, which
      // here is right after that rent and before the salary lands.
      expect(plan.lowest, 2000);
      expect(plan.lowestDate, DateTime(2026, 3, 10));
      expect(plan.safeToSpend, 2000);
      // The list still shows what comes after payday, including next month's
      // rent inside the 45-day window.
      expect(plan.upcoming.length, 3);
      expect(plan.upcoming.last.date, DateTime(2026, 4, 10));
    });

    test('subtracts the reserve and reports a shortfall instead of hiding it',
        () {
      final plan = buildCashFlowPlan(_inputs(
        today: DateTime(2026, 3, 5),
        opening: 2000,
        reserve: 1500,
        months: 1,
        recurring: [
          _rec(
            id: 'rent',
            name: 'Rent',
            amount: 1000,
            nextDate: DateTime(2026, 3, 10),
          ),
        ],
      ));

      expect(plan.nextPayday, isNull);
      expect(plan.paydayWindowEnd, DateTime(2026, 3, 31));
      expect(plan.committed, 1000);
      expect(plan.safeToSpend, 0);
      expect(plan.hasShortfall, isTrue);
      expect(plan.shortfall, 500);
    });

    test('extra obligations from a person join the plan', () {
      final plan = buildCashFlowPlan(
        _inputs(today: DateTime(2026, 3, 5), opening: 1000),
        extraObligations: [
          ForecastItem(
            label: 'Ahmed',
            date: DateTime(2026, 3, 12),
            amount: 400,
            kind: ForecastItemKind.loan,
            source: ForecastSource.person,
          ),
        ],
      );
      expect(plan.committed, 400);
      expect(plan.safeToSpend, 600);
    });

    test('what-if spending can break the reserve', () {
      final plan = buildCashFlowPlan(_inputs(
        today: DateTime(2026, 3, 5),
        opening: 1000,
        reserve: 300,
        recurring: [
          _rec(
            id: 'rent',
            name: 'Rent',
            amount: 200,
            nextDate: DateTime(2026, 3, 10),
          ),
        ],
      ));
      // Lowest point of the plan is 400 (after three rents), reserve 300.
      expect(plan.safeToSpend, 100);
      final ok = simulateWhatIf(plan, extraSpend: 100);
      expect(ok.safeToSpend, 0);
      expect(ok.breaksReserve, isFalse);

      final tooMuch = simulateWhatIf(plan, extraSpend: 400);
      expect(tooMuch.safeToSpend, 0);
      expect(tooMuch.breaksReserve, isTrue);
      expect(tooMuch.shortfall, 300);
    });

    test('what-if income adds to free money', () {
      final plan = buildCashFlowPlan(
        _inputs(today: DateTime(2026, 3, 5), opening: 500, reserve: 100),
      );
      final r = simulateWhatIf(plan, extraIncome: 250);
      expect(r.safeToSpend, 650);
      expect(r.breaksReserve, isFalse);
    });
  });

  group('extra items', () {
    test('a جمعية instalment counts in both the plan and the month', () {
      final today = DateTime(2026, 3, 5);
      final inputs = ForecastInputs(
        today: today,
        months: 2,
        openingBalance: 5000,
        recurringAmount: (r) => r.amount,
        loanAmount: (l) => l.monthlyPayment,
        savingsAmount: (g) => 0,
        extraItems: [
          ForecastItem(
            label: 'Family circle',
            date: DateTime(2026, 3, 10),
            amount: 1000,
            kind: ForecastItemKind.recurring,
            source: ForecastSource.gam3ya,
          ),
        ],
      );

      final plan = buildCashFlowPlan(inputs);
      expect(plan.committed, 1000);
      expect(plan.safeToSpend, 4000);

      final month = buildForecast(inputs).first;
      expect(month.commitments, 1000);
      expect(month.items.first.label, 'Family circle');
    });
  });

  group('payday choice', () {
    test('a monthly recurring income beats a bigger one-off inflow', () {
      final today = DateTime(2026, 3, 5);
      final inputs = ForecastInputs(
        today: today,
        months: 2,
        openingBalance: 1000,
        recurring: [
          _rec(
            id: 'salary',
            name: 'Salary',
            amount: 9000,
            type: 'income',
            nextDate: DateTime(2026, 3, 28),
          ),
        ],
        extraItems: [
          ForecastItem(
            label: 'Selling a phone',
            date: DateTime(2026, 3, 12),
            amount: 20000,
            kind: ForecastItemKind.income,
            source: ForecastSource.recurring,
          ),
        ],
        salaryLabels: const ['Salary'],
        recurringAmount: (r) => r.amount,
        loanAmount: (l) => l.monthlyPayment,
        savingsAmount: (g) => 0,
      );
      final plan = buildCashFlowPlan(inputs);
      expect(plan.nextPayday!.label, 'Salary');
      expect(plan.nextPayday!.date, DateTime(2026, 3, 28));
      expect(plan.nextPayday!.amount, 9000);
    });
  });
  group('his shape: a payday that clears nothing still leaves him short', () {
    // 19 December 2026: 1,709.91 in hand, 6,295.00 salary on the 25th, and on
    // 1 January two circles of 5,000 and 3,000, the internet bill and the last
    // of the car instalments. Nothing is due before the 25th, so the old
    // payday-only arithmetic printed 1,709.91 - 0 - 500 = 1,209.91 as safe
    // while the plan underneath went under water the week after.
    ForecastInputs inputs({int months = 3}) => ForecastInputs(
          today: DateTime(2026, 12, 19),
          months: months,
          openingBalance: 1709.91,
          recurring: [
            _rec(
              id: 'salary',
              name: 'Sutherland Salary',
              amount: 6295,
              type: 'income',
              nextDate: DateTime(2026, 12, 25),
            ),
            _rec(
              id: 'net',
              name: 'Home Internet Bill (Aug)',
              amount: 148.15,
              nextDate: DateTime(2027, 1, 1),
              startDate: DateTime(2026, 8, 1),
            ),
            _rec(
              id: 'g50',
              name: '50K Gam3ya',
              amount: 5000,
              nextDate: DateTime(2027, 1, 1),
              startDate: DateTime(2026, 4, 1),
            ),
            _rec(
              id: 'g60',
              name: '60K Gam3ya',
              amount: 3000,
              nextDate: DateTime(2027, 1, 1),
              startDate: DateTime(2026, 4, 1),
            ),
          ],
          extraItems: [
            ForecastItem(
                label: 'TNT H7 Mirror',
                date: DateTime(2027, 1, 1),
                amount: 200.98,
                kind: ForecastItemKind.installment,
                source: ForecastSource.installment),
            ForecastItem(
                label: 'Mannol Engine Oil',
                date: DateTime(2027, 1, 1),
                amount: 200.98,
                kind: ForecastItemKind.installment,
                source: ForecastSource.installment),
            ForecastItem(
                label: 'Fuel Bill',
                date: DateTime(2027, 1, 1),
                amount: 154.99,
                kind: ForecastItemKind.recurring,
                source: ForecastSource.recurring),
          ],
          minCashReserve: 500,
          recurringAmount: (r) => r.amount,
          loanAmount: (l) => l.monthlyPayment,
          savingsAmount: (g) => 0,
          salaryLabels: const ['Sutherland Salary'],
        );

    test('nothing is committed before payday, and the figure is still zero',
        () {
      final plan = buildCashFlowPlan(inputs());
      expect(plan.committed, 0); // the premise the old figure rested on
      expect(plan.safeToSpend, 0);
      expect(plan.hasShortfall, isTrue);
    });

    test('the first day under the reserve is 1 January, at -700.19', () {
      final plan = buildCashFlowPlan(inputs());
      expect(plan.firstBreachDate, DateTime(2027, 1, 1));
      expect(plan.firstBreachBalance, closeTo(-700.19, 0.001));
      // At that date he is 1,200.19 short of keeping the 500 reserve.
      expect(plan.minReserve - plan.firstBreachBalance, closeTo(1200.19, 0.001));
      // The shortfall on the card is the worst point, not the first one.
      expect(plan.shortfall, closeTo(3053.34, 0.001));
    });

    test('the lines responsible are named and they add up', () {
      final plan = buildCashFlowPlan(inputs());
      expect(plan.breachItems.map((i) => i.label),
          containsAll(['50K Gam3ya', '60K Gam3ya']));
      final total = plan.breachItems.fold<double>(0, (s, i) => s + i.amount);
      expect(total, closeTo(8705.10, 0.001));
    });

    test('the lowest point is later and lower than the first breach', () {
      final plan = buildCashFlowPlan(inputs());
      expect(plan.lowest, lessThan(plan.firstBreachBalance));
      expect(plan.lowestDate, DateTime(2027, 2, 1));
      expect(plan.lowest, closeTo(-2553.34, 0.001));
    });

    test('the monthly cards reproduce the screen he was looking at', () {
      final months = buildForecast(inputs());
      expect(months[0].closing, closeTo(8004.91, 0.001));
      expect(months[1].commitments, closeTo(8705.10, 0.001));
      expect(months[1].closing, closeTo(5594.81, 0.001));
      expect(months[2].commitments, closeTo(8148.15, 0.001));
      expect(months[2].closing, closeTo(3741.66, 0.001));
    });

    test('February is the two circles plus the internet bill, each once', () {
      final feb = buildForecast(inputs())[2];
      final circles =
          feb.items.where((i) => i.label.endsWith('Gam3ya')).toList();
      expect(circles.length, 2);
      expect(circles.fold<double>(0, (s, i) => s + i.amount), 8000);
      final other = feb.items
          .where((i) => !i.isIncome && !i.label.endsWith('Gam3ya'))
          .toList();
      expect(other.single.label, 'Home Internet Bill (Aug)');
      expect(other.single.amount, 148.15);
      expect(feb.items.where((i) => !i.isIncome).length, 3);
    });
  });

  group('circle payout', () {
    Gam3ya circle({int turn = 3, bool received = false}) => Gam3ya(
          id: 'g1',
          name: '50K Gam3ya',
          monthlyAmount: 5000,
          durationMonths: 10,
          startDate: DateTime(2026, 11, 1),
          turnMonth: turn,
          turnMonthSet: true,
          payoutReceived: received,
        );

    test('the pot lands as income on the turn month', () {
      final app = AppProvider();
      app.gam3yas = [circle()];
      final extras = app.plannedExtras(today: DateTime(2026, 12, 19));
      final payouts = extras.where((e) => e.isIncome).toList();
      final contributions = extras.where((e) => !e.isIncome).toList();
      expect(contributions.length, 10);
      expect(contributions.first.amount, 5000);
      expect(payouts.single.amount, 50000);
      expect(payouts.single.date, DateTime(2027, 1, 1));
    });

    test('a circle with no pot in the plan is named as an assumption', () {
      final app = AppProvider();
      // Turn on 1 January 2027, still ahead: the pot is in the plan.
      app.gam3yas = [circle(turn: 3)];
      expect(app.payoutGaps(today: DateTime(2026, 12, 19)), isEmpty);

      // Turn already passed and the pot not marked received: the plan assumes
      // it never arrives, and the card has to say which circle that is.
      app.gam3yas = [
        Gam3ya(
          id: 'g2',
          name: '60K Gam3ya',
          monthlyAmount: 3000,
          durationMonths: 20,
          startDate: DateTime(2026, 6, 1),
          turnMonth: 2,
          turnMonthSet: true,
        ),
      ];
      expect(app.payoutGaps(today: DateTime(2026, 12, 19)), ['60K Gam3ya']);
      final plan = app.buildCashFlowPlanView(today: DateTime(2026, 12, 19));
      expect(plan.assumedNoPayout, ['60K Gam3ya']);
    });

    test('a pot already received is not counted again', () {
      final app = AppProvider();
      app.gam3yas = [circle(received: true)];
      final extras = app.plannedExtras(today: DateTime(2026, 12, 19));
      expect(extras.where((e) => e.isIncome), isEmpty);
    });
  });
}
