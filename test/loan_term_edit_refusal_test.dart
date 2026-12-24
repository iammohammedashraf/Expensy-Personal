// test/loan_term_edit_refusal_test.dart
// A term edit that would leave months he has already settled outside the new
// schedule is refused, and the refusal names them. The months are what makes
// the refusal usable: a message that says only "no" leaves him to work out
// which payments it is protecting.
//
// The last case is the one a refusal could break by accident: a shorter term
// that strands nothing must still save, and the settled months must keep
// answering for the instalments they paid.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/database/db_helper.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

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

  Future<AppProvider> base() async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    return app;
  }

  Loan carLoan({DateTime? start, int months = 12}) {
    final s = start ?? DateTime(2025, 1, 1);
    return Loan(
      id: 'ln1',
      name: 'Car',
      principal: 1200,
      currency: 'EGP',
      startDate: s,
      endDate: DateTime(s.year, s.month + months),
      reminderDay: 10,
      interestMode: 'percent',
      interestTiming: 'amortized',
    );
  }

  List<String> keys(List<DateTime> months) => [
        for (final m in months)
          '${m.year.toString().padLeft(4, '0')}-'
              '${m.month.toString().padLeft(2, '0')}'
      ];

  Loan stored(AppProvider app) => app.loans.firstWhere((l) => l.id == 'ln1');
  int rows(AppProvider app) =>
      app.loanPayments.where((p) => p.loanId == 'ln1').length;

  test('a shorter term that would strand a settled month is refused', () async {
    final app = await base();
    // Twelve instalments from January 2025, five of them already settled:
    // January to May.
    await app.addLoan(carLoan(), alreadyPaid: 5);
    await app.load();

    // Four instalments: January to April. May, already paid, would fall
    // outside the schedule and stop answering for anything.
    final result =
        await app.updateLoan(stored(app).copyWith(endDate: DateTime(2025, 5)));

    expect(result.applied, isFalse, reason: 'the edit strands May');
    expect(keys(result.strandedMonths), ['2025-05'],
        reason: 'the refusal names the month it would strand');

    expect(stored(app).durationMonths, 12, reason: 'the loan was not changed');
    expect(rows(app), 5, reason: 'and neither were the payments he made');
  });

  test('a start moved past settled months names every one of them', () async {
    final app = await base();
    await app.addLoan(carLoan(), alreadyPaid: 2); // 2025-01, 2025-02
    await app.load();

    // Same twelve months, moved to start in March: the two settled months sit
    // before the new schedule, not after it, and both have to be named.
    final result = await app.updateLoan(stored(app).copyWith(
      startDate: DateTime(2025, 3, 1),
      endDate: DateTime(2026, 3),
    ));

    expect(result.applied, isFalse);
    expect(keys(result.strandedMonths), ['2025-01', '2025-02'],
        reason: 'oldest first, and both of them');
  });

  test('a loan that already carries an orphan renames cleanly', () async {
    final app = await base();
    await app.addLoan(carLoan(), alreadyPaid: 5); // 2025-01 to 2025-05
    await app.load();

    // An orphan made before this guard existed - exactly what 151 can leave
    // behind. Written straight to the store, because the guard would refuse
    // the edit that creates it.
    final stored = app.loans.firstWhere((l) => l.id == 'ln1');
    await DBHelper.updateLoan(stored.copyWith(endDate: DateTime(2025, 5)));
    await app.load();
    expect(rows(app), 5);

    // A rename strands nothing: May was already outside the schedule before
    // this edit, so the edit is not what put it there.
    final result = await app.updateLoan(
        app.loans.firstWhere((l) => l.id == 'ln1').copyWith(name: 'Renamed'));

    expect(result.applied, isTrue,
        reason: 'the guard refuses what this edit strands, not what was '
            'already stranded');
    expect(result.strandedMonths, isEmpty);
    expect(app.loans.firstWhere((l) => l.id == 'ln1').name, 'Renamed');
  });

  test('a row with no settled month is named by its own date', () async {
    final app = await base();
    await app.addLoan(carLoan(), alreadyPaid: 0);
    await app.load();

    // What a restore of a pre-v50 backup leaves behind: fromMap reads the
    // missing column as null, and the migration does not run again on a
    // current database. The row still answers by its own date, so the guard
    // has to read the month from the date it answers by.
    await DBHelper.insertLoanPayment(LoanPayment(
      id: 'legacy_may',
      loanId: 'ln1',
      date: DateTime(2025, 5, 10),
      amount: 100,
      currency: 'EGP',
      accountId: null,
    ));
    await app.load();
    expect(app.loanPayments.where((p) => p.id == 'legacy_may').single.settledMonth,
        isNull);

    // January to April now: May, which the row answers for by its date, would
    // fall outside the schedule.
    final result =
        await app.updateLoan(stored(app).copyWith(endDate: DateTime(2025, 5)));

    expect(result.applied, isFalse,
        reason: 'a row with no settled month is still a month he answered');
    expect(keys(result.strandedMonths), ['2025-05'],
        reason: 'named from the date the row answers by');
  });

  test('a shorter term that strands nothing still saves', () async {
    final app = await base();
    await app.addLoan(carLoan(), alreadyPaid: 3); // 2025-01 to 2025-03
    await app.load();

    // Six instalments: January to June. Every settled month still sits inside
    // the schedule, so the edit goes through and the rows keep answering.
    final result =
        await app.updateLoan(stored(app).copyWith(endDate: DateTime(2025, 7)));

    expect(result.applied, isTrue, reason: 'nothing is stranded');
    expect(stored(app).durationMonths, 6, reason: 'the term did shrink');
    expect(rows(app), 3, reason: 'the settled payments are still there');
    // The money he paid in March is still March's: it is inside the schedule
    // and it still answers for that month. What moves is the amount: six
    // instalments of 1,200 cost 200 each, so a payment made at the twelve-month
    // figure of 100 now covers half of it. That is arithmetic following the
    // term he chose, not a month left orphaned, so the refusal stays out of it.
    expect(app.loanPaidTowards(stored(app), DateTime(2025, 3)), closeTo(100, 0.01),
        reason: 'the row still sits in the month it settled');
  });
}
