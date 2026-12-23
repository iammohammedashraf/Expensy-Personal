// test/upgrade_v43_test.dart
// A real schema-42 database file, opened by the schema-43 app: the payments
// the app wrote for a recurring plan lose the "(recurring)" suffix from their
// stored description and gain the plan on the record instead.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'helpers/platform_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('v42 -> v43 upgrade', () {
    late File dbFile;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockBackupPlatformChannels();
      dbFile = File(
          '${Directory.systemTemp.path}/expensy_upgrade_v43_${DateTime.now().microsecondsSinceEpoch}.sqlite');
    });

    tearDown(() {
      if (dbFile.existsSync()) dbFile.deleteSync();
    });

    test('the suffix leaves the description and the plan lands on the row',
        () async {
      // 1. A database holding what build 96 leaves behind: two payments the
      //    app wrote for a plan, one of them for a plan that has since been
      //    deleted, and one payment he typed himself.
      var db = AppDatabase(NativeDatabase(dbFile));
      AppDatabase.setInstanceForTesting(db);
      await db.insertAccount(Account(
        id: 'acc1',
        name: 'CIB',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      ));
      await db.insertRecurring(RecurringPayment(
        id: 'rec1',
        name: 'Netflix',
        accountId: 'acc1',
        categoryId: 'cw_food',
        amount: 165,
        paymentType: 'expense',
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 10, 1),
        nextDate: DateTime(2027, 1, 1),
      ));
      await db.insertTransaction(AppTransaction(
        id: 'tx1',
        type: 'expense',
        amount: 165,
        description: 'Netflix (recurring)',
        accountId: 'acc1',
        categoryId: 'cw_food',
        date: DateTime(2026, 11, 1),
      ));
      await db.insertTransaction(AppTransaction(
        id: 'tx2',
        type: 'expense',
        amount: 90,
        description: 'Gym (recurring)',
        accountId: 'acc1',
        categoryId: 'cw_food',
        date: DateTime(2026, 11, 2),
      ));
      await db.insertTransaction(AppTransaction(
        id: 'tx3',
        type: 'expense',
        amount: 40,
        description: 'Coffee (recurring) with a friend',
        accountId: 'acc1',
        categoryId: 'cw_food',
        date: DateTime(2026, 11, 3),
      ));
      await db.close();

      // 2. Step the file back to schema 42, which is what build 96 holds.
      db = AppDatabase(NativeDatabase(dbFile));
      await db.customStatement('ALTER TABLE transactions DROP COLUMN recurring_id');
      await db.customStatement('PRAGMA user_version = 42');
      await db.close();

      // 3. Reopen: the real v43 migration block runs.
      db = AppDatabase(NativeDatabase(dbFile));
      AppDatabase.setInstanceForTesting(db);
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      // The upgrade lands on whatever the current schema is, so this follows
      // the constant rather than a number that goes stale with the next one.
      expect(version.data['user_version'], AppDatabase.currentSchemaVersion);

      final txs = {
        for (final t in await db.getTransactions()) t.id: t,
      };
      expect(txs, hasLength(3));

      // The plan's payment: the plan's own name, the plan on the record.
      expect(txs['tx1']!.description, 'Netflix');
      expect(txs['tx1']!.recurringId, 'rec1');

      // A plan that no longer exists: the suffix still goes, nothing invented.
      expect(txs['tx2']!.description, 'Gym');
      expect(txs['tx2']!.recurringId, isNull);

      // A description that merely mentions the words is not touched.
      expect(txs['tx3']!.description, 'Coffee (recurring) with a friend');
      expect(txs['tx3']!.recurringId, isNull);

      // Amounts, accounts and dates are untouched.
      expect(txs['tx1']!.amount, 165);
      expect(txs['tx1']!.accountId, 'acc1');
      expect(txs['tx1']!.date, DateTime(2026, 11, 1));

      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });
  });
}
