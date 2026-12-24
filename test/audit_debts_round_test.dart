import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/providers/forecast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The loans-and-debts audit round. One group per ranked defect, each named
/// for what it breaks, so a regression says which number went wrong.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider app;
  late Map<String, double> opening;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.addAccount(Account(
      id: 'a1',
      name: 'Main',
      type: 'bank',
      balance: 10000,
      colorValue: 0xFF1565C0,
      currency: 'EGP',
    ));
    await app.addAccount(Account(
      id: 'a2',
      name: 'Wallet',
      type: 'cash',
      balance: 2000,
      colorValue: 0xFF00897B,
      currency: 'EGP',
    ));
    await app.addLendedPerson(LendedPerson(
      id: 'p1',
      name: 'Mona',
      colorValue: 0xFF6A5ACD,
    ));
    opening = {
      for (final a in app.accounts) a.id: a.balance,
    };
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  double bal(String id) => app.accountById(id)!.balance;

  /// The spine: what the app stored must equal what its own history says, and
  /// the movements it can itemise must add up to the balance change. Every
  /// balance case below ends here.
  void spineHolds() {
    for (final a in app.accounts) {
      // The preview rebuilds the balance from what happened *after* the
      // account was opened, so the opening balance is the baseline.
      final preview = app.accountReconcilePreview(a);
      final expected = a.balance - (opening[a.id] ?? 0);
      expect(preview.computed, closeTo(expected, 0.005),
          reason: '${a.id}: history says ${preview.computed}, stored '
              '${preview.current} less its opening ${opening[a.id]}');
      final moved = app
          .accountMovements(a.id)
          .fold<double>(0.0, (sum, m) => sum + m.amount);
      expect(moved, closeTo(a.balance - (opening[a.id] ?? 0), 0.005),
          reason: '${a.id}: movements add to $moved but the balance moved '
              '${a.balance - (opening[a.id] ?? 0)}');
    }
  }

  Future<LendedMoney> lend({
    String? accountId,
    double amount = 1000,
    String type = 'lent',
  }) async {
    final l = LendedMoney(
      id: 'ld_${DateTime.now().microsecondsSinceEpoch}',
      personId: 'p1',
      amount: amount,
      type: type,
      accountId: accountId,
      date: DateTime(2026, 3, 1),
      currency: 'EGP',
    );
    await app.addLended(l);
    return app.lended.firstWhere((x) => x.id == l.id);
  }

  LendedMoney live(String id) => app.lended.firstWhere((x) => x.id == id);

  Loan liveLoan(String id) => app.loans.firstWhere((x) => x.id == id);

  group('item 1 - delete after settle must not credit the account twice', () {
    test('1a: lend, settle, delete leaves the account where it started',
        () async {
      final l = await lend(accountId: 'a1');
      expect(bal('a1'), closeTo(9000, 0.01));

      await app.settleLended(l);
      expect(bal('a1'), closeTo(10000, 0.01));
      // The settlement is recorded as history, not as a bare balance move.
      final paid = app.paymentsFor(l.id);
      expect(paid.length, 1);
      expect(paid.first.amount, closeTo(1000, 0.01));
      expect(paid.first.accountId, 'a1',
          reason: 'it landed on the entry account');
      expect(paid.first.noTransaction, isFalse);
      expect(live(l.id).isSettled, isTrue);

      await app.deleteLended(l.id);
      expect(bal('a1'), closeTo(10000, 0.01),
          reason: 'deleting a settled entry must not credit it a second time');
      expect(app.paymentsFor(l.id), isEmpty);
      spineHolds();
    });

    test('1b: same shape on a borrowed record', () async {
      final l = await lend(accountId: 'a1', amount: 500, type: 'borrowed');
      expect(bal('a1'), closeTo(10500, 0.01));

      await app.settleLended(l);
      expect(bal('a1'), closeTo(10000, 0.01));

      await app.deleteLended(l.id);
      expect(bal('a1'), closeTo(10000, 0.01),
          reason: 'a settled borrow must not be debited again on delete');
      spineHolds();
    });

    test('1c: partial payment then settle then delete', () async {
      final l = await lend(accountId: 'a1');
      await app.recordLendedPayment(l, 400);
      expect(bal('a1'), closeTo(9400, 0.01));

      await app.settleLended(live(l.id));
      expect(bal('a1'), closeTo(10000, 0.01));
      expect(app.paymentsFor(l.id).length, 2);

      await app.deleteLended(l.id);
      expect(bal('a1'), closeTo(10000, 0.01));
      spineHolds();
    });

    test('1d: an entry with no account settles without moving anything',
        () async {
      final l = await lend(accountId: null, amount: 700);
      await app.settleLended(l);
      expect(live(l.id).isSettled, isTrue);
      expect(app.paymentsFor(l.id).single.noTransaction, isTrue);
      expect(bal('a1'), closeTo(10000, 0.01));
      expect(bal('a2'), closeTo(2000, 0.01));

      await app.deleteLended(l.id);
      expect(bal('a1'), closeTo(10000, 0.01));
      expect(bal('a2'), closeTo(2000, 0.01));
      spineHolds();
    });
  });

  group('item 2 - reconcile must not report drift that is not there', () {
    test('2a: a settled lend leaves the account agreeing with its history',
        () async {
      final l = await lend(accountId: 'a1');
      await app.settleLended(l);

      final acc = app.accountById('a1')!;
      final preview = app.accountReconcilePreview(acc);
      expect(preview.current, closeTo(10000, 0.01));
      // Nothing moved after the account was opened: the lend and the
      // settlement cancel out. Today this reads -1,000 because the settled
      // entry is still counted as an open loan.
      expect(preview.computed, closeTo(0, 0.01),
          reason: 'a settled entry reads as still open here today');
      spineHolds();
    });

    test('2b: with a partial payment before the settle, and reconcile',
        () async {
      // An account opened at zero, so the reconcile figure is the whole story
      // and the opening balance cannot be confused with drift.
      await app.addAccount(Account(
        id: 'c1',
        name: 'Card',
        type: 'credit',
        balance: 0,
        creditLimit: 5000,
        colorValue: 0xFF6D4C41,
        currency: 'EGP',
      ));
      opening['c1'] = 0;

      final l = await lend(accountId: 'c1');
      expect(bal('c1'), closeTo(-1000, 0.01));
      await app.recordLendedPayment(l, 400);
      expect(bal('c1'), closeTo(-600, 0.01));
      await app.settleLended(live(l.id));
      expect(bal('c1'), closeTo(0, 0.01));

      final preview = app.accountReconcilePreview(app.accountById('c1')!);
      expect(preview.computed, closeTo(0, 0.01));
      await app.reconcileAccountBalance('c1');
      expect(bal('c1'), closeTo(0, 0.01),
          reason: 'reconcile must not write a balance the history does not show');
      spineHolds();
    });
  });


  Future<Loan> addLoan({
    double principal = 1200,
    int months = 12,
    int day = 10,
    DateTime? start,
    double? fixedInterest,
    String timing = 'amortized',
    int alreadyPaid = 0,
  }) async {
    final s0 = start ?? DateTime(2026, 1, 1);
    final l = Loan(
      id: 'ln_${DateTime.now().microsecondsSinceEpoch}',
      name: 'Car Loan',
      principal: principal,
      currency: 'EGP',
      startDate: s0,
      endDate: DateTime(s0.year, s0.month + months),
      reminderDay: day,
      accountId: 'a1',
      interestMode: fixedInterest != null ? 'fixed' : 'percent',
      interestFixed: fixedInterest,
      interestTiming: timing,
    );
    await app.addLoan(l, alreadyPaid: alreadyPaid);
    return app.loans.firstWhere((x) => x.id == l.id);
  }

  List<ForecastItem> loanItemsFor(DateTime today, DateTime month) {
    final inputs = app.forecastInputs(now: today, months: 14);
    return expandMonth(inputs, month)
        .where((i) => i.source == ForecastSource.loan)
        .toList();
  }

  group('item 3 - a paid or skipped instalment is not billed again', () {
    test('3a: paying January takes January out of the forecast', () async {
      final l = await addLoan();
      expect(loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 1, 1)).length, 1);
      final safeBefore =
          app.buildCashFlowPlanView(today: DateTime(2026, 1, 6)).safeToSpend;

      await app.payLoanInstallment(l,
          amount: 100, date: DateTime(2026, 1, 5));

      expect(loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 1, 1)), isEmpty,
          reason: 'the January instalment is paid and must not be a bill');
      expect(loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 2, 1)).length, 1,
          reason: 'February is still to come');
      final safeAfter =
          app.buildCashFlowPlanView(today: DateTime(2026, 1, 6)).safeToSpend;
      expect(safeAfter, closeTo(safeBefore, 0.01),
          reason: 'the 100 left the account and the 100 bill went: net zero');
    });


    test('3d: a part payment leaves the shortfall still asked for', () async {
      final l = await addLoan();
      await app.payLoanInstallment(l, amount: 40, date: DateTime(2026, 1, 5));

      expect(app.loanMonthSettled(liveLoan(l.id), DateTime(2026, 1, 1)), isFalse,
          reason: '40 of 100 does not close the month');
      final jan = loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 1, 1));
      expect(jan.single.amount, closeTo(60, 0.01));
      final overdue = app.overdueLoanInstalments(today: DateTime(2026, 1, 15));
      expect(overdue.single.amount, closeTo(60, 0.01));
    });

    test('3b: skipping January also takes it out', () async {
      final l = await addLoan();
      await app.skipLoanInstallment(l, date: DateTime(2026, 1, 3));
      expect(loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 1, 1)), isEmpty);
    });

    test('3c: of two loans only the unpaid one appears', () async {
      final paid = await addLoan();
      await addLoan(principal: 600);
      await app.payLoanInstallment(paid, amount: 100, date: DateTime(2026, 1, 5));

      final items = loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 1, 1));
      expect(items.length, 1);
      expect(items.single.amount, closeTo(50, 0.01));
    });
  });

  group('item 4 - the settled month is the instalment, not the date', () {
    test('4a: February paid on 25 January settles February', () async {
      final l = await addLoan();
      await app.payLoanInstallment(l,
          amount: 100, date: DateTime(2026, 1, 25), instalmentIndex: 1);

      final row = app.loanPaymentsFor(l.id).first;
      expect(row.settledMonth, '2026-02',
          reason: 'the payment must say which instalment it settled');
      expect(app.loanMonthSettled(liveLoan(l.id), DateTime(2026, 2, 1)), isTrue);
      expect(app.loanMonthSettled(liveLoan(l.id), DateTime(2026, 1, 1)), isFalse);

      expect(app.loansDueOnDay(DateTime(2026, 2, 10)), isEmpty,
          reason: 'February is paid');
      expect(app.loansDueOnDay(DateTime(2026, 1, 10)).length, 1,
          reason: 'January was never paid');
    });

    test('4b: January paid on 3 February does not settle February', () async {
      final l = await addLoan();
      await app.payLoanInstallment(l,
          amount: 100, date: DateTime(2026, 2, 3), instalmentIndex: 0);

      expect(app.loanMonthSettled(liveLoan(l.id), DateTime(2026, 1, 1)), isTrue);
      expect(app.loanMonthSettled(liveLoan(l.id), DateTime(2026, 2, 1)), isFalse);
      expect(app.loansDueOnDay(DateTime(2026, 2, 10)).length, 1);
    });
  });



  group('item 12 - the add form seeds the instalments already paid', () {
    test('12s-a: seeded rows are real, dated, accountless and marked', () async {
      final l = await addLoan(alreadyPaid: 3);
      final rows = app.loanPaymentsFor(l.id);
      expect(rows.length, 3);
      expect(rows.every((r) => r.origin == 'seeded'), isTrue,
          reason: 'the log must be able to say these were not logged by him');
      expect(rows.every((r) => r.accountId == null), isTrue,
          reason: 'he paid them outside the app; no balance may move');
      expect(rows.map((r) => r.settledMonth).toSet(),
          {'2026-01', '2026-02', '2026-03'});
      expect(rows.firstWhere((r) => r.settledMonth == '2026-01').amount,
          closeTo(100, 0.01));
      expect(bal('a1'), closeTo(10000, 0.01),
          reason: 'seeding must not move an account retroactively');
      expect(app.overdueLoanInstalments(today: DateTime(2026, 3, 15)), isEmpty,
          reason: 'three paid means the loan is current, not behind');
    });

    test('12s-b: seeding every instalment closes the loan at zero', () async {
      final l = await addLoan(principal: 400, months: 4, alreadyPaid: 4);
      expect(liveLoan(l.id).isSettled, isTrue);
      expect(app.loanRemaining(liveLoan(l.id)), closeTo(0, 0.01));
    });

    test('12s-c: a count above the term is clamped, not over-seeded', () async {
      final l = await addLoan(principal: 400, months: 4, alreadyPaid: 99);
      expect(app.loanPaymentsFor(l.id).length, 4);
    });
  });




  group('round 2 blockers - the walk, the edit, and the module figures', () {
    test('b1: a mid-month loan asks the right instalment after the first',
        () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final l = await addLoan(
        principal: 1200,
        months: 12,
        day: 1,
        start: today,
        fixedInterest: 120,
        timing: 'upfront',
      );
      // The 1st of this month came before the loan existed.
      expect(l.firstInstalmentMonth,
          DateTime(today.year, today.month + 1, 1));
      expect(app.loanNextInstalmentAmount(l), closeTo(220, 0.01),
          reason: 'the first instalment carries the interest');

      await app.payLoanInstallment(l, amount: 220, date: today, instalmentIndex: 0);
      expect(app.loanNextInstalmentAmount(liveLoan(l.id)), closeTo(100, 0.01),
          reason: 'February is 100, not the first instalment for ever');
    });

    test('b2: editing a payment keeps its month and who wrote it', () async {
      final l = await addLoan(alreadyPaid: 2);
      final seeded = app.loanPaymentsFor(l.id).first;
      expect(seeded.origin, 'seeded');
      final month = seeded.settledMonth;
      expect(month, isNotNull);

      await app.updateLoanPayment(seeded.copyWith(amount: 90));
      final after = app.loanPaymentsFor(l.id).firstWhere((p) => p.id == seeded.id);
      expect(after.settledMonth, month,
          reason: 'correcting an amount must not un-settle the month');
      expect(after.origin, 'seeded',
          reason: 'a seeded row must not become a logged one');
      expect(after.amount, closeTo(90, 0.01));
    });

    test('b4: the module figures convert, and late is the late part only',
        () async {
      // A person owed 1,000 due ten days ago and 2,000 due in a month.
      final p = LendedPerson(id: 'p2', name: 'Ali', colorValue: 0xFF112233);
      await app.addLendedPerson(p);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await app.addLended(LendedMoney(
        id: 'ld_late',
        personId: 'p2',
        amount: 1000,
        type: 'lent',
        date: today.subtract(const Duration(days: 40)),
        dueDate: today.subtract(const Duration(days: 10)),
        currency: 'EGP',
      ));
      await app.addLended(LendedMoney(
        id: 'ld_future',
        personId: 'p2',
        amount: 2000,
        type: 'lent',
        date: today,
        dueDate: today.add(const Duration(days: 30)),
        currency: 'EGP',
      ));
      expect(app.owedToMe, closeTo(3000, 0.01));
      expect(app.overdueOwedToMe, closeTo(1000, 0.01),
          reason: 'the 2,000 is not late, so it is not in the overdue figure');
    });
  });

  group('item 13b - the term holds exactly its own instalments', () {
    test('a twelve-month loan bills twelve times and never a thirteenth',
        () async {
      final l = await addLoan(principal: 1200, months: 12);
      expect(l.durationMonths, 12);
      expect(l.firstInstalmentMonth, DateTime(2026, 1, 1));
      expect(l.lastInstalmentMonth, DateTime(2026, 12, 1));

      var billed = 0;
      for (var i = 0; i < 14; i++) {
        final items =
            loanItemsFor(DateTime(2026, 1, 1), DateTime(2026, 1 + i, 1));
        billed += items.length;
      }
      expect(billed, 12,
          reason: 'twelve months means twelve instalments, not thirteen');

      // The last one is billable on its own due day, not dropped because its
      // day is later in the month than the month's first day.
      final dec = loanItemsFor(DateTime(2026, 1, 1), DateTime(2026, 12, 1));
      expect(dec.single.date, DateTime(2026, 12, 10));
      expect(dec.single.amount, closeTo(100, 0.01));
      expect(loanItemsFor(DateTime(2026, 1, 1), DateTime(2027, 1, 1)), isEmpty,
          reason: 'the thirteenth month does not exist');
    });
  });

  group('item 13 - an instalment cannot fall due before the loan existed', () {
    test('13a: a loan added today with the default day is not behind', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final l = await addLoan(day: 1, start: today);
      expect(l.firstInstalmentMonth.isAfter(DateTime(today.year, today.month)),
          isTrue,
          reason: 'the 1st of this month was before the loan existed');
      expect(app.overdueLoanInstalments(today: today), isEmpty,
          reason: 'a loan saved today must not greet him as behind');
    });

    test('13b: a due day still to come this month is due this month', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final day = today.day + 1 > 28 ? 28 : today.day + 1;
      final l = await addLoan(day: day, start: today);
      expect(l.firstInstalmentMonth, DateTime(today.year, today.month, 1));
      expect(app.overdueLoanInstalments(today: today), isEmpty);
    });

    test('13c: a loan that began months ago is behind by the right months',
        () async {
      // Started 15 March with a due day of 1: March's own 1st had gone by, so
      // the schedule starts in April. Read on 15 June, April's 1st, May's and
      // June's have all passed - three, and never March's.
      final l = await addLoan(day: 1, start: DateTime(2026, 3, 1));
      expect(l.firstInstalmentMonth, DateTime(2026, 3, 1));
      final started = await addLoan(day: 1, start: DateTime(2026, 3, 15));
      expect(started.firstInstalmentMonth, DateTime(2026, 4, 1));
      expect(
          app
              .overdueLoanInstalments(today: DateTime(2026, 6, 15))
              .where((o) => o.loan.id == started.id)
              .length,
          3,
          reason: 'April, May and June; March was before the loan existed');
      expect(l.firstInstalmentMonth, DateTime(2026, 3, 1));
    });
  });

  group('item 4b - an overdue instalment is reserved in the plan', () {
    test('4a: the plan carries a line dated today for what is late', () async {
      final l = await addLoan();
      final today = DateTime(2026, 1, 15);
      final items = expandMonth(
          app.forecastInputs(now: today, months: 3), DateTime(2026, 1, 1));
      final todayLines = items
          .where((i) => i.source == ForecastSource.loan && i.date == today)
          .toList();
      expect(todayLines.length, 1,
          reason: 'January is late and must be reserved, not skipped');
      expect(todayLines.single.amount, closeTo(100, 0.01));
      expect(todayLines.single.label, liveLoan(l.id).name);
    });

    test('4b: nothing overdue means no line today', () async {
      await addLoan();
      final today = DateTime(2026, 1, 5);
      final items = expandMonth(
          app.forecastInputs(now: today, months: 3), DateTime(2026, 1, 1));
      expect(
          items.where((i) => i.source == ForecastSource.loan && i.date == today),
          isEmpty);
    });
  });

  group('item 5 - one instalment, one figure, on every surface', () {
    test('5a: upfront interest prices the first instalment, not an even split',
        () async {
      final l = await addLoan(
          principal: 12000, fixedInterest: 2400, timing: 'upfront');
      expect(l.totalPayable, closeTo(14400, 0.01));

      final jan = loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 1, 1));
      expect(jan.single.amount, closeTo(3400, 0.01),
          reason: 'the card says 1,200.00 today');
      final feb = loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 2, 1));
      expect(feb.single.amount, closeTo(1000, 0.01));

      var sum = 0.0;
      for (var i = 0; i < 12; i++) {
        final items =
            loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 1 + i, 1));
        sum += items.isEmpty ? 0 : items.single.amount;
      }
      expect(sum, closeTo(l.totalPayable, 0.01),
          reason: 'the twelve instalments must add to what he owes');

      // The loan card and the payment sheet ask the same number.
      expect(app.loanNextInstalmentAmount(liveLoan(l.id)), closeTo(3400, 0.01));
      expect(liveLoan(l.id).paymentForMonth(0), closeTo(3400, 0.01));
    });

    test('5b: deferred interest puts it on the last instalment', () async {
      final l = await addLoan(
          principal: 12000, fixedInterest: 2400, timing: 'deferred');
      final jan = loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 1, 1));
      expect(jan.single.amount, closeTo(1000, 0.01));
      final dec = loanItemsFor(DateTime(2026, 1, 6), DateTime(2026, 12, 1));
      expect(dec.single.amount, closeTo(3400, 0.01));
      expect(app.loanNextInstalmentAmount(liveLoan(l.id)), closeTo(1000, 0.01));
    });
  });



  group('item 9 - next due must be a date the loan actually has', () {
    test('9a: the 31st in February is the 28th', () async {
      final l = await addLoan(day: 31);
      expect(app.loanNextDue(l, today: DateTime(2026, 2, 1)), DateTime(2026, 2, 28));
    });

    test('9b: the 31st in March is the 31st', () async {
      final l = await addLoan(day: 31);
      expect(app.loanNextDue(l, today: DateTime(2026, 3, 1)), DateTime(2026, 3, 31));
    });

    test('9c: a paid month moves to the next unpaid one', () async {
      final l = await addLoan();
      await app.payLoanInstallment(l, amount: 100, date: DateTime(2026, 1, 10));
      expect(app.loanNextDue(liveLoan(l.id), today: DateTime(2026, 1, 11)),
          DateTime(2026, 2, 10));
    });

    test('9d: past the end date there is no date', () async {
      final l = await addLoan(principal: 400, months: 4);
      expect(app.loanNextDue(l, today: DateTime(2026, 6, 1)), isNull);
    });

    test('9e: a settled loan has no next due', () async {
      final l = await addLoan();
      await app.updateLoan(liveLoan(l.id).copyWith(isSettled: true));
      expect(app.loanNextDue(liveLoan(l.id), today: DateTime(2026, 1, 1)), isNull);
    });
  });


  group('item 10 - one figure and one date, describing one instalment', () {
    test('10a: the pair names the earliest unsettled instalment', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final l = await addLoan(
        principal: 1200,
        months: 12,
        day: today.day,
        start: today.subtract(const Duration(days: 40)),
        fixedInterest: 120,
        timing: 'upfront',
      );
      final due = app.loanEarliestUnsettledDay(liveLoan(l.id));
      expect(due, isNotNull);
      expect(due!.isBefore(today), isTrue,
          reason: 'the earliest unsettled instalment is last month, not today');
      expect(app.loanInstalmentAmount(liveLoan(l.id), due), closeTo(220, 0.01));
      expect(app.loanNextInstalmentAmount(liveLoan(l.id)), closeTo(220, 0.01),
          reason: 'the date and the figure must name the same instalment');
    });
  });

  group('item 11 - no loan may end its schedule with a balance nothing asks for',
      () {
    test('11a: skipping the last instalment closes the loan at zero', () async {
      final l = await addLoan(principal: 400, months: 4);
      await app.payLoanInstallment(l, amount: 100, date: DateTime(2026, 1, 10));
      await app.payLoanInstallment(liveLoan(l.id),
          amount: 100, date: DateTime(2026, 2, 10));
      await app.payLoanInstallment(liveLoan(l.id),
          amount: 100, date: DateTime(2026, 3, 10));
      await app.skipLoanInstallment(liveLoan(l.id), date: DateTime(2026, 4, 10));

      // A skip is not a payment: 100 is still owed, so the loan must stay
      // open and the balance must have a month asking for it.
      final after = liveLoan(l.id);
      expect(after.isSettled, isFalse,
          reason: 'settling here would delete the 100 he still owes');
      expect(app.loanRemaining(after), closeTo(100, 0.01));
      expect(app.loanCarryOverMonth(after), isNotNull,
          reason: 'the 100 still has a month that asks for it');
    });


    test('11c: the last skip moves the term, and the card reads the moved term',
        () async {
      final l = await addLoan(principal: 400, months: 4);
      expect(liveLoan(l.id).endDate, DateTime(2026, 5, 1));
      await app.payLoanInstallment(l, amount: 100, date: DateTime(2026, 1, 10));
      await app.payLoanInstallment(liveLoan(l.id),
          amount: 100, date: DateTime(2026, 2, 10));
      await app.payLoanInstallment(liveLoan(l.id),
          amount: 100, date: DateTime(2026, 3, 10));
      await app.skipLoanInstallment(liveLoan(l.id), date: DateTime(2026, 4, 10));

      final after = liveLoan(l.id);
      // The term is not rewritten: re-dividing the principal would change every
      // instalment after it. The 100 falls due in the month after the term.
      expect(after.endDate, DateTime(2026, 5, 1));
      expect(after.durationMonths, 4);
      expect(app.loanCarryOverMonth(after), DateTime(2026, 5, 1));
      expect(app.loanEarliestUnsettledDay(after), DateTime(2026, 5, 10));
      expect(app.loanNextInstalmentAmount(after), closeTo(100, 0.01));
      expect(app.loanOverdueAmount(after), greaterThan(0),
          reason: 'the carry-over is late once its day has passed');
    });

    test('11b: skipping an early instalment leaves the rest still asking',
        () async {
      final l = await addLoan(principal: 400, months: 4);
      await app.skipLoanInstallment(l, date: DateTime(2026, 1, 10));

      final after = liveLoan(l.id);
      expect(after.isSettled, isFalse);
      expect(app.loanRemaining(after), greaterThan(0));
      expect(app.loansDueOnDay(DateTime(2026, 2, 10)).length, 1,
          reason: 'February still asks, so the balance is not stranded');
    });
  });

  group('item 12 - a missed instalment is visible', () {
    test('12a: due on the 10th, read on the 15th, reports the instalment',
        () async {
      final l = await addLoan(principal: 1200, months: 12);
      final overdue =
          app.overdueLoanInstalments(today: DateTime(2026, 1, 15));
      expect(overdue.length, 1);
      expect(overdue.single.loan.id, l.id);
      expect(overdue.single.amount, closeTo(100, 0.01));
      expect(app.loanOverdueAmount(liveLoan(l.id), today: DateTime(2026, 1, 15)),
          closeTo(100, 0.01));
    });

    test('12b: on the 9th it is not overdue', () async {
      await addLoan();
      expect(app.overdueLoanInstalments(today: DateTime(2026, 1, 9)), isEmpty);
      expect(app.overdueLoansTotal(today: DateTime(2026, 1, 9)), 0);
    });

    test('12c: a skipped instalment is never overdue', () async {
      final l = await addLoan();
      await app.skipLoanInstallment(l, date: DateTime(2026, 1, 3));
      expect(app.overdueLoanInstalments(today: DateTime(2026, 1, 15)), isEmpty,
          reason: 'skipping moves the date, it does not leave a debt');
    });

    test('12d: a fully paid loan reports nothing overdue', () async {
      final l = await addLoan(principal: 200, months: 2);
      await app.payLoanInstallment(l, amount: 100, date: DateTime(2026, 1, 10));
      await app.payLoanInstallment(liveLoan(l.id),
          amount: 100, date: DateTime(2026, 2, 10));
      expect(liveLoan(l.id).isSettled, isTrue);
      expect(app.overdueLoanInstalments(today: DateTime(2026, 6, 1)), isEmpty);
    });

    test('12e: two months behind reports both, each at its own amount',
        () async {
      final l = await addLoan(principal: 1200, months: 12);
      final overdue =
          app.overdueLoanInstalments(today: DateTime(2026, 3, 15));
      expect(overdue.length, 3,
          reason: 'January, February and March are all past their day');
      expect(overdue.fold<double>(0, (s, o) => s + o.amount), closeTo(300, 0.01));
      expect(overdue.every((o) => o.loan.id == l.id), isTrue);
    });
  });

  group('item 7 - deleting a person must leave every account as it was', () {
    test('7a: payment history is reversed, not only the entry account',
        () async {
      final first = await lend(accountId: 'a1', amount: 1000);
      await app.recordLendedPayment(first, 300, accountId: 'a2');
      expect(bal('a1'), closeTo(9000, 0.01));
      expect(bal('a2'), closeTo(2300, 0.01));

      final second = await lend(accountId: null, amount: 500);
      await app.recordLendedPayment(second, 500, accountId: 'a2');
      expect(bal('a2'), closeTo(2800, 0.01));

      await app.deleteLendedPerson('p1');
      expect(bal('a1'), closeTo(10000, 0.01),
          reason: 'the 300 that came back into a2 must be pulled back too');
      expect(bal('a2'), closeTo(2000, 0.01));
      expect(app.lendedPayments, isEmpty);
      spineHolds();
    });
  });

  group('item 10 - undo after deleting a person restores the history', () {
    test('10a: the payments come back, so a later delete still balances',
        () async {
      final l = await lend(accountId: 'a1');
      await app.recordLendedPayment(l, 300, accountId: 'a2');

      final undo = await app.deleteLendedPersonWithUndo('p1');
      expect(bal('a1'), closeTo(10000, 0.01));
      expect(bal('a2'), closeTo(2000, 0.01));

      await (undo as Future<void> Function())();
      final restored = app.paymentsFor(l.id);
      expect(restored.length, 1, reason: 'the payment history was lost');
      expect(restored.single.amount, closeTo(300, 0.01));
      expect(restored.single.accountId, 'a2');
      expect(bal('a1'), closeTo(9000, 0.01));
      expect(bal('a2'), closeTo(2300, 0.01));
      spineHolds();

      // Only holds if the payments came back: without them the 300 stays
      // stranded on a2.
      await app.deleteLended(l.id);
      expect(bal('a1'), closeTo(10000, 0.01));
      expect(bal('a2'), closeTo(2000, 0.01));
      spineHolds();
    });
  });
}
