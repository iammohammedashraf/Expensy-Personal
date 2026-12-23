// test/import_upgrade_test.dart
// His phone is on schema 46, holding his real ledger, and the next build opens
// it. These tests open a 46 file with the new code and a backup made before the
// batches table existed, because a migration that has only been reasoned about
// is the one defect that would take the app away from him at launch.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late String path;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('qirsh_upgrade');
    path = '${dir.path}/qirsh.db';
  });

  tearDown(() {
    AppDatabase.setInstanceForTesting(null);
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  /// A 47 database with one account and one transaction, then stripped back to
  /// the 46 shape: the two stamp columns and the batches table removed and the
  /// version set back. That is what the next build will find on his phone.
  Future<void> writeVersion46File() async {
    final db = AppDatabase(NativeDatabase(File(path)));
    AppDatabase.setInstanceForTesting(db);
    await db.insertAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 1500,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));
    await db.applyTransactionWithBalance(
      AppTransaction(
        id: 'tx_1',
        type: 'expense',
        amount: 250,
        description: 'Groceries',
        accountId: 'acc_cib',
        categoryId: 'cw_food',
        date: DateTime(2026, 3, 4, 18, 22),
      ),
      -250,
    );
    await db.close();
    AppDatabase.setInstanceForTesting(null);

    final raw = sqlite3.open(path);
    raw.execute('DROP INDEX IF EXISTS idx_tx_import_batch');
    raw.execute('ALTER TABLE transactions DROP COLUMN import_batch_id');
    raw.execute('ALTER TABLE transactions DROP COLUMN import_row_hash');
    raw.execute('DROP TABLE IF EXISTS import_batches');
    raw.execute('PRAGMA user_version = 46');
    final version = raw.select('PRAGMA user_version').first.values.first;
    raw.close();
    expect(version, 46);
  }

  test('opening a 46 file adds the stamps and keeps every row', () async {
    await writeVersion46File();

    final db = AppDatabase(NativeDatabase(File(path)));
    AppDatabase.setInstanceForTesting(db);
    await db.getAccounts(); // the first read is what opens and migrates

    // The columns are there.
    final columns = (await db
            .customSelect('PRAGMA table_info(transactions)')
            .get())
        .map((r) => r.data['name'] as String)
        .toSet();
    expect(columns, containsAll(['import_batch_id', 'import_row_hash']));

    // The rows he had are intact, and the balance did not move.
    final rows = await db.getTransactions();
    expect(rows, hasLength(1));
    expect(rows.single.id, 'tx_1');
    expect(rows.single.amount, 250);
    expect(rows.single.categoryId, 'cw_food');
    expect(rows.single.importBatchId, isNull);
    final bank = (await db.getAccounts()).firstWhere((a) => a.id == 'acc_cib');
    expect(bank.balance, 1250);

    // The batches table exists and is empty.
    expect(await db.getImportBatches(), isEmpty);
    await db.close();
  });

  test('a stamp can be written on a row that predates the columns', () async {
    await writeVersion46File();
    final db = AppDatabase(NativeDatabase(File(path)));
    AppDatabase.setInstanceForTesting(db);
    await db.getAccounts();

    await db.stampTransactions(['tx_1'], 'batch_after_upgrade', {'tx_1': 'h'});
    final stamped = await db.transactionsForBatch('batch_after_upgrade');
    expect(stamped.single.id, 'tx_1');
    expect(stamped.single.importRowHash, 'h');
    await db.close();
  });

  test('a backup made before the table existed restores, and leaves no batches',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    await db.insertAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 1000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));
    final backup = await db.exportAll();

    // An old backup: no key for a table that did not exist yet.
    final old = Map<String, dynamic>.from(jsonDecode(jsonEncode(backup)));
    old.remove('import_batches');
    expect(old.containsKey('import_batches'), isFalse);

    await db.importAll(old);
    expect((await db.getAccounts()), hasLength(1));
    expect(await db.getImportBatches(), isEmpty);
    await db.close();
  });
}
