// test/upgrade_v50_test.dart
// Two things the schema-50 step has to be true about: the settled lends he
// already has are given the payment rows the old Settle button never wrote,
// and the version constant can never be left behind a migration block.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

import 'helpers/platform_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('v49 -> v50 upgrade', () {
    late File dbFile;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockBackupPlatformChannels();
      dbFile = File(
          '${Directory.systemTemp.path}/qirsh_upgrade_v50_${DateTime.now().microsecondsSinceEpoch}.sqlite');
    });

    tearDown(() {
      if (dbFile.existsSync()) dbFile.deleteSync();
    });

    for (final from in [48, 49]) {
      test('a $from database upgrades: settled lend gains its payment, and the '
          'loan-payment column arrives', () async {
      var db = AppDatabase(NativeDatabase(dbFile));
      AppDatabase.setInstanceForTesting(db);
      await db.insertAccount(Account(
        id: 'a1',
        name: 'Main',
        type: 'bank',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      ));
      await db.insertLendedPerson(LendedPerson(
        id: 'p1',
        name: 'Mona',
        colorValue: 0xFF6A5ACD,
      ));
      // What build 149 leaves behind after Settle: settled, credited once,
      // and no payment row to say so.
      await db.insertLended(LendedMoney(
        id: 'ld_old',
        personId: 'p1',
        amount: 1000,
        type: 'lent',
        accountId: 'a1',
        isSettled: true,
        date: DateTime(2026, 3, 1),
        currency: 'EGP',
      ));
      await db.close();

      // Step the file back to 49: the column goes, the version goes with it.
      db = AppDatabase(NativeDatabase(dbFile));
      await db.customStatement(
          'ALTER TABLE loan_payments DROP COLUMN settled_month');
      await db.customStatement(
          'ALTER TABLE loan_payments DROP COLUMN origin');
      await db.customStatement('PRAGMA user_version = $from');
      await db.close();

      // Reopen: the real v50 migration block runs.
      db = AppDatabase(NativeDatabase(dbFile));
      AppDatabase.setInstanceForTesting(db);
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data['user_version'], AppDatabase.currentSchemaVersion);

      final cols = await db.customSelect('PRAGMA table_info(loan_payments)').get();
      expect(cols.any((c) => c.data['name'] == 'settled_month'), isTrue,
          reason: 'the settled-month column must exist after the upgrade');
      expect(cols.any((c) => c.data['name'] == 'origin'), isTrue,
          reason: 'the origin column must exist after the upgrade');

      final payments = await db.getLendedPayments();
      expect(payments.length, 1, reason: 'one row per settled lend');
      expect(payments.single.lendedId, 'ld_old');
      expect(payments.single.amount, closeTo(1000, 0.01));
      expect(payments.single.accountId, 'a1');
      expect(payments.single.noTransaction, isFalse);

      // And the ledger now explains itself: the preview shows no drift, and a
      // delete leaves the account where it is.
      final app = AppProvider();
      await app.load();
      final preview = app.accountReconcilePreview(app.accountById('a1')!);
      expect(preview.computed, closeTo(preview.current - 10000, 0.005),
          reason: 'history must agree with the stored balance, less the opening');
      await app.deleteLended('ld_old');
      expect(app.accountById('a1')!.balance, closeTo(10000, 0.01),
          reason: 'deleting a settled lend must not credit the account again');
      app.dispose();
      await db.close();
      AppDatabase.setInstanceForTesting(null);
      });
    }
  });

  test('the schema version is never behind a migration block', () {
    // A block written as `from < N` never runs for a database stamped N or
    // above, so a constant left behind one of them is a column that never
    // appears - and the PRAGMA guards inside the block cannot help, because
    // the block does not execute at all.
    final source = File('lib/database/app_database.dart').readAsStringSync();
    final blocks = RegExp(r'from < (\d+)').allMatches(source);
    expect(blocks, isNotEmpty, reason: 'no migration blocks found to check');
    final highest = blocks
        .map((m) => int.parse(m.group(1)!))
        .reduce((a, b) => a > b ? a : b);
    // A `from < N` block runs for every database below N, so N may equal the
    // current version - that is the block that carries it there - but it may
    // never be above it, which is a block no database ever reaches.
    expect(AppDatabase.currentSchemaVersion, greaterThanOrEqualTo(highest),
        reason: 'currentSchemaVersion (${AppDatabase.currentSchemaVersion}) '
            'must not be behind the highest `from < N` block ($highest)');
  });
}
