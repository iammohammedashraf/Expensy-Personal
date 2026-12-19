// test/upgrade_v40_test.dart
// A real schema-39 database file, opened by the schema-40 app: the
// balance_edits table appears, and nothing that was already there moves.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/database/db_helper.dart';
import 'package:expensy/models/models.dart';
import 'helpers/platform_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('v39 -> v40 upgrade', () {
    late File dbFile;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockBackupPlatformChannels();
      dbFile = File(
          '${Directory.systemTemp.path}/expensy_upgrade_v40_${DateTime.now().microsecondsSinceEpoch}.sqlite');
    });

    tearDown(() {
      if (dbFile.existsSync()) dbFile.deleteSync();
    });

    test('the table appears and every existing row is untouched', () async {
      // 1. A current database with real content: an account with a balance,
      //    an expense that moved it, and a category the expense points at.
      var db = AppDatabase(NativeDatabase(dbFile));
      AppDatabase.setInstanceForTesting(db);
      await db.insertAccount(Account(
        id: 'acc1',
        name: 'CIB',
        type: 'bank',
        balance: 1750.25,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      ));
      await db.insertTransaction(AppTransaction(
        id: 'tx1',
        type: 'expense',
        amount: 249.75,
        description: 'Groceries',
        accountId: 'acc1',
        categoryId: 'cw_food',
        date: DateTime(2026, 12, 19),
      ));
      await db.close();

      // 2. Strip the v40 table and step the file back to schema 39, which is
      //    what an install from build 74 actually holds.
      db = AppDatabase(NativeDatabase(dbFile));
      await db.customStatement('DROP TABLE balance_edits');
      await db.customStatement('PRAGMA user_version = 39');
      await db.close();

      // 3. Reopen: the real v40 migration block runs.
      db = AppDatabase(NativeDatabase(dbFile));
      AppDatabase.setInstanceForTesting(db);
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data['user_version'], AppDatabase.currentSchemaVersion);

      final table = await db.customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='balance_edits'")
          .get();
      expect(table, hasLength(1), reason: 'the upgrade creates the table');

      // Nothing that was already there moved.
      final accounts = await db.getAccounts();
      expect(accounts, hasLength(1));
      expect(accounts.single.name, 'CIB');
      expect(accounts.single.balance, 1750.25);
      final txs = await db.getTransactions();
      expect(txs, hasLength(1));
      expect(txs.single.amount, 249.75);
      expect(txs.single.categoryId, 'cw_food');

      // The upgrade invents no history: an old install has no recorded
      // balance changes until it makes one.
      expect(await db.getBalanceEdits(), isEmpty);

      // And the new table works on the upgraded file.
      await DBHelper.applyManualBalanceDelta('acc1', -250.25,
          source: 'reconcile');
      final edits = await db.getBalanceEdits(accountId: 'acc1');
      expect(edits, hasLength(1));
      expect(edits.single.oldBalance, 1750.25);
      expect(edits.single.newBalance, 1500);
      expect(edits.single.source, BalanceEditSource.reconcile);
      expect((await db.getAccounts()).single.balance, 1500);

      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });
  });
}
