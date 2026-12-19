// test/upgrade_v34_test.dart
// Simulates a v33 install upgrading to v34: drops the v34 additions from a
// file-backed database, sets user_version=33, reopens so onUpgrade runs the
// real v34 migration block, and verifies pre-existing rows survive with safe
// defaults. Also covers the v34 additions in a backup export/restore cycle.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'helpers/platform_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('v33 -> v34 upgrade', () {
    late File dbFile;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockBackupPlatformChannels();
      dbFile = File(
          '${Directory.systemTemp.path}/expensy_upgrade_test_${DateTime.now().microsecondsSinceEpoch}.sqlite');
    });

    tearDown(() {
      if (dbFile.existsSync()) dbFile.deleteSync();
    });

    test('pre-existing loans and gam3yas survive with v34 defaults', () async {
      // 1. Fresh v34 database with legacy-content rows.
      var db = AppDatabase(NativeDatabase(dbFile));
      await db.customInsert(
        "INSERT INTO loans (id, name, principal, currency, start_date,"
        " end_date, is_settled, notes, created_at) VALUES"
        " ('ln1', 'Car', 100000, 'EGP', '2025-06-01T00:00:00.000',"
        " '2027-06-01T00:00:00.000', 0, '', '2025-06-01T00:00:00.000')",
      );
      await db.customInsert(
        "INSERT INTO gam3yas (id, name, monthly_amount, duration_months,"
        " start_date, months_paid, turn_month, payout_received, notes,"
        " created_at) VALUES"
        " ('g1', 'Family', 3000, 20, '2025-01-05T00:00:00.000', 9, 12, 0,"
        " '', '2025-01-05T00:00:00.000')",
      );
      await db.close();

      // 2. Simulate the v33 schema: drop every v34 addition.
      db = AppDatabase(NativeDatabase(dbFile));
      const drops = [
        'ALTER TABLE loans DROP COLUMN interest_mode',
        'ALTER TABLE loans DROP COLUMN interest_fixed',
        'ALTER TABLE loans DROP COLUMN interest_timing',
        'ALTER TABLE gam3yas DROP COLUMN member_count',
        'ALTER TABLE gam3yas DROP COLUMN admin_fee',
        'ALTER TABLE gam3yas DROP COLUMN frequency',
        'ALTER TABLE gam3yas DROP COLUMN reminder_enabled',
        'ALTER TABLE gam3yas DROP COLUMN reminder_day',
        'ALTER TABLE gam3yas DROP COLUMN reminder_time',
        'ALTER TABLE gam3yas DROP COLUMN auto_pay',
        // Added in schema 39, so a real v33 install has not got it either.
        'ALTER TABLE gam3yas DROP COLUMN turn_month_set',
        'ALTER TABLE transactions DROP COLUMN fee_group_id',
        'ALTER TABLE accounts DROP COLUMN wallet_phone',
        'ALTER TABLE accounts DROP COLUMN savings_target',
        'ALTER TABLE accounts DROP COLUMN savings_yield',
        'ALTER TABLE accounts DROP COLUMN savings_lock_until',
        // Added in schema 41, so a real v33 install has not got it either.
        'ALTER TABLE accounts DROP COLUMN set_aside',
        'DROP TABLE gam3ya_payments',
        'ALTER TABLE lended_payments DROP COLUMN account_id',
        'ALTER TABLE lended_payments DROP COLUMN no_transaction',
      ];
      for (final sql in drops) {
        await db.customStatement(sql);
      }
      await db.customStatement('PRAGMA user_version = 33');
      await db.close();

      // 3. Reopen: onUpgrade(33 -> 34) runs the real migration block.
      db = AppDatabase(NativeDatabase(dbFile));
      AppDatabase.setInstanceForTesting(db);

      final loans = await db.getLoans();
      expect(loans.length, 1);
      expect(loans.first.name, 'Car');
      expect(loans.first.principal, 100000);
      expect(loans.first.interestMode, 'percent');
      expect(loans.first.interestTiming, 'amortized');
      expect(loans.first.interestFixed, isNull);

      final circles = await db.getGam3yas();
      expect(circles.length, 1);
      expect(circles.first.monthsPaid, 9);
      expect(circles.first.memberCount, 0);
      expect(circles.first.frequency, 'monthly');
      expect(circles.first.autoPay, isFalse);
      // The old default turn is not a position he chose, so the upgrade
      // leaves the circle without one.
      expect(circles.first.turnMonth, 12);
      expect(circles.first.hasTurn, isFalse);
      // Payout falls back to contribution x months with no fee.
      expect(circles.first.payoutAmount, 60000);

      // The new payments table exists and is usable.
      await db.insertGam3yaPayment(Gam3yaPaymentRecord(
        id: 'gp1',
        gam3yaId: 'g1',
        monthIndex: 9,
        date: DateTime(2025, 11, 5),
        amount: 3000,
      ));
      expect((await db.getGam3yaPayments()).length, 1);

      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });
  });

  group('v34 backup round trip', () {
    late AppDatabase db;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db);
      AppProvider();
    });

    tearDown(() async {
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });

    test('gam3ya payments and new columns export and restore', () async {
      final g = Gam3ya(
        id: 'g_bk',
        name: 'Work circle',
        monthlyAmount: 1500,
        durationMonths: 10,
        startDate: DateTime(2026, 2, 1),
        memberCount: 10,
        adminFee: 100,
        frequency: 'monthly',
        autoPay: true,
        accountId: null,
      );
      await db.insertGam3ya(g);
      await db.insertGam3yaPayment(Gam3yaPaymentRecord(
        id: 'gp_bk',
        gam3yaId: 'g_bk',
        monthIndex: 0,
        transactionId: null,
        date: DateTime(2026, 2, 1),
        amount: 1500,
      ));
      final l = Loan(
        id: 'l_bk',
        name: 'Appliance',
        principal: 8000,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 9, 1),
        interestMode: 'fixed',
        interestFixed: 400,
        interestTiming: 'upfront',
      );
      await db.insertLoan(l);

      final json = await db.exportAll();

      expect(json.containsKey('gam3ya_payments'), isTrue);
      expect((json['gam3ya_payments'] as List).length, 1);

      // Restore into a fresh database.
      final db2 = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db2);
      final provider2 = AppProvider();
      await provider2.restoreBackupData(json);

      final circles = await db2.getGam3yas();
      final rg = circles.firstWhere((x) => x.id == 'g_bk');
      expect(rg.memberCount, 10);
      expect(rg.adminFee, closeTo(100, 0.001));
      expect(rg.autoPay, isTrue);
      expect(rg.payoutAmount, closeTo(15000 - 100, 0.001));

      final pays = await db2.getGam3yaPayments();
      expect(pays.length, 1);
      expect(pays.first.monthIndex, 0);

      final loans = await db2.getLoans();
      final rl = loans.firstWhere((x) => x.id == 'l_bk');
      expect(rl.interestMode, 'fixed');
      expect(rl.interestFixed, closeTo(400, 0.001));
      expect(rl.interestTiming, 'upfront');

      await db2.close();
      AppDatabase.setInstanceForTesting(null);
    });

    test('nav tab and home section settings round trip through JSON', () {
      final s = AppSettings(
        navTabs: const ['home', 'gam3ya', 'debts', 'more'],
        homeSections: const ['cashFlow', 'recentTx'],
      );
      final back = AppSettings.fromJson(s.toJson());
      expect(back.navTabs, ['home', 'gam3ya', 'debts', 'more']);
      expect(back.homeSections, ['cashFlow', 'recentTx']);
    });

    test('sanitizeNavTabs keeps more, drops junk, dedupes', () {
      expect(AppProvider.sanitizeNavTabs(['home', 'home', 'junk', 'gam3ya']),
          ['home', 'gam3ya', 'more']);
      expect(AppProvider.sanitizeNavTabs(null),
          ['home', 'transactions', 'recurring', 'accounts', 'budgets', 'more']);
      expect(AppProvider.sanitizeHomeSections(['cashFlow', 'junk']),
          ['cashFlow']);
      expect(AppProvider.sanitizeHomeSections(null),
          AppProvider.kAllHomeSectionIds);
    });
  });
}
