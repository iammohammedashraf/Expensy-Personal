import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';

void main() {
  Loan makeLoan({
    double principal = 12000,
    double? interestRate,
    String interestMode = 'percent',
    double? interestFixed,
    String interestTiming = 'amortized',
    int months = 12,
  }) {
    final start = DateTime(2026, 1, 1);
    final end = DateTime(2026, 1 + months, 1);
    return Loan(
      id: 'loan_t',
      name: 'Test Loan',
      principal: principal,
      startDate: start,
      endDate: end,
      interestRate: interestRate,
      interestMode: interestMode,
      interestFixed: interestFixed,
      interestTiming: interestTiming,
    );
  }

  group('Loan interest math', () {
    test('percent mode: flat interest on principal over duration', () {
      final l = makeLoan(interestRate: 10); // 10% annual, 12 months
      expect(l.totalInterest, closeTo(1200, 0.001));
      expect(l.totalPayable, closeTo(13200, 0.001));
      expect(l.monthlyPrincipal, closeTo(1000, 0.001));
    });

    test('fixed mode: interest is the fixed amount', () {
      final l = makeLoan(interestMode: 'fixed', interestFixed: 600);
      expect(l.totalInterest, closeTo(600, 0.001));
      expect(l.totalPayable, closeTo(12600, 0.001));
    });

    test('no interest: every payment is principal share', () {
      final l = makeLoan();
      expect(l.totalInterest, 0);
      for (var i = 0; i < 12; i++) {
        expect(l.paymentForMonth(i), closeTo(1000, 0.001));
      }
    });

    test('amortized timing: interest split across all payments', () {
      final l = makeLoan(interestRate: 10, interestTiming: 'amortized');
      for (var i = 0; i < 12; i++) {
        expect(l.paymentForMonth(i), closeTo(1100, 0.001));
      }
    });

    test('upfront timing: all interest on the first payment', () {
      final l = makeLoan(interestRate: 10, interestTiming: 'upfront');
      expect(l.paymentForMonth(0), closeTo(2200, 0.001));
      for (var i = 1; i < 12; i++) {
        expect(l.paymentForMonth(i), closeTo(1000, 0.001));
      }
    });

    test('deferred timing: all interest on the last payment', () {
      final l = makeLoan(interestRate: 10, interestTiming: 'deferred');
      for (var i = 0; i < 11; i++) {
        expect(l.paymentForMonth(i), closeTo(1000, 0.001));
      }
      expect(l.paymentForMonth(11), closeTo(2200, 0.001));
    });

    test('payments across timings always sum to totalPayable', () {
      for (final timing in ['amortized', 'upfront', 'deferred']) {
        for (final mode in ['percent', 'fixed']) {
          final l = makeLoan(
            interestRate: mode == 'percent' ? 15 : null,
            interestMode: mode,
            interestFixed: mode == 'fixed' ? 900 : null,
            interestTiming: timing,
            months: 6,
          );
          final sum = List.generate(l.durationMonths, l.paymentForMonth)
              .fold<double>(0, (a, b) => a + b);
          expect(sum, closeTo(l.totalPayable, 0.001),
              reason: '$mode/$timing');
        }
      }
    });

    test('fixed mode with null amount behaves as zero interest', () {
      final l = makeLoan(interestMode: 'fixed');
      expect(l.totalInterest, 0);
      expect(l.paymentForMonth(0), closeTo(1000, 0.001));
    });
  });

  group('Loan interest persistence', () {
    late AppDatabase db;

    setUpAll(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    });

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('interest mode/fixed/timing survive a DB round trip', () async {
      final l = makeLoan(
        interestMode: 'fixed',
        interestFixed: 750,
        interestTiming: 'deferred',
      );
      await db.insertLoan(l);
      final rows = await db.getLoans();
      final r = rows.firstWhere((x) => x.id == 'loan_t');
      expect(r.interestMode, 'fixed');
      expect(r.interestFixed, closeTo(750, 0.001));
      expect(r.interestTiming, 'deferred');
      expect(r.paymentForMonth(r.durationMonths - 1),
          closeTo(1000 + 750, 0.001));
    });

    test('legacy row without new columns defaults to percent/amortized',
        () async {
      // Insert a map missing the new columns, as a pre-v34 backup would.
      await db.customInsert(
        "INSERT INTO loans (id, name, principal, currency, start_date,"
        " end_date, is_settled, notes, created_at) VALUES"
        " ('loan_old', 'Old', 1000, 'EGP', '2025-01-01T00:00:00.000',"
        " '2025-07-01T00:00:00.000', 0, '', '2025-01-01T00:00:00.000')",
      );
      final rows = await db.getLoans();
      final r = rows.firstWhere((x) => x.id == 'loan_old');
      expect(r.interestMode, 'percent');
      expect(r.interestTiming, 'amortized');
      expect(r.interestFixed, isNull);
    });
  });
}
