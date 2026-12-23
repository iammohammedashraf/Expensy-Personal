// test/import_batches_test.dart
// Every row an import writes carries the batch that wrote it and a hash of its
// own content. These tests hold the three promises that make that worth doing:
// the same file always gives the same fingerprint (whichever format it came
// in), a Cashew balance correction is a row like the app's own, and nothing is
// written without a stamp.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/import/cashew_csv.dart';
import 'package:expensy/import/cashew_db.dart';
import 'package:expensy/import/import_applier.dart';
import 'package:expensy/import/import_batches.dart';
import 'package:expensy/import/import_draft.dart';
import 'package:expensy/models/models.dart';

const _header = 'account,amount,currency,title,note,date,income,type,'
    'category name,subcategory name,color,icon,emoji,budget,objective';

String _csv(List<String> rows) => '$_header\n${rows.join('\n')}\n';

final _categories = <AppCategory>[
  AppCategory(
      id: 'cw_food',
      name: 'Food & Drinks',
      type: 'expense',
      colorValue: 0xFF1E5E3A),
  AppCategory(
      id: 'cw_income_salary',
      name: 'Salary',
      type: 'income',
      colorValue: 0xFF2E7D32),
];

ImportDraft _draft(String csv) => CashewDraftBuilder.build(
      export: parseCashewCsv(csv),
      accounts: const <Account>[],
      categories: _categories,
      history: const <AppTransaction>[],
      mainCurrency: 'EGP',
    );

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

  test('the schema carries the stamps on a fresh database', () async {
    final batch = ImportBatch(
      id: 'b1',
      source: 'cashew',
      fingerprint: 'fp',
      importedAt: DateTime(2026, 1, 1),
      rowCount: 3,
      fileName: 'cashew.sql',
    );
    await db.insertImportBatch(batch);

    final found = await db.findImportBatch('fp');
    expect(found, isNotNull);
    expect(found!.rowCount, 3);
    expect(found.fileName, 'cashew.sql');
    expect(await db.getImportBatches(), hasLength(1));
  });

  test('a Cashew balance correction is a correction row, and the balance moves once',
      () async {
    await db.insertAccount(Account(
      id: 'acc_bank',
      name: 'Bank',
      type: 'bank',
      balance: 1000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));

    final draft = _draft(_csv([
      'Bank,60,EGP,,,2025-04-01 10:00:00.000,true,null,'
          'Balance Correction,,,,,,',
    ]));
    expect(draft.balanceEdits, hasLength(1));

    final result = await CashewImportApplier.apply(
      draft: draft,
      existingAccounts: await db.getAccounts(),
      batchId: 'batch_1',
    );
    expect(result.transactions, 1);

    final rows = await db.getTransactions();
    final correction = rows.singleWhere((t) => t.type == 'correction');
    expect(correction.categoryId, 'sys_deposit');
    expect(correction.amount, 60);
    expect(correction.importBatchId, 'batch_1');
    expect(correction.importRowHash, isNotEmpty);

    // The row records the movement; the balance moved once, not twice.
    final accounts = await db.getAccounts();
    final bank = accounts.firstWhere((a) => a.id == 'acc_bank');
    expect(bank.balance, 1060);
  });

  test('every row an import writes carries the batch and its own hash', () async {
    await db.insertAccount(Account(
      id: 'acc_bank',
      name: 'Bank',
      type: 'bank',
      balance: 0,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));

    final draft = _draft(_csv([
      'Bank,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
          'Food & Drinks,,,,,,',
      'Bank,500,EGP,Bank Transfer Out,,2025-03-06 10:00:00.000,false,null,'
          'Balance Correction,,,,,,',
      'Bank,490,EGP,Cash Transfer In,,2025-03-06 10:00:01.000,true,null,'
          'Balance Correction,,,,,,',
    ]));
    await CashewImportApplier.apply(
      draft: draft,
      existingAccounts: await db.getAccounts(),
      batchId: 'batch_2',
    );

    final rows = await db.getTransactions();
    expect(rows, isNotEmpty);
    expect(rows.every((t) => t.importBatchId == 'batch_2'), isTrue);
    expect(rows.every((t) => (t.importRowHash ?? '').isNotEmpty), isTrue);
    expect(await db.transactionsForBatch('batch_2'), hasLength(rows.length));
    expect(await db.unstampedTransactions(), isEmpty);
  });

  test('the same data gives the same fingerprint from CSV and from the database',
      () async {
    final csvDraft = _draft(_csv([
      'Bank,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
          'Food & Drinks,,,,,,',
      'Bank,9000,EGP,Salary,,2025-03-01 09:00:00.000,true,null,'
          'Salary,,,,,,',
    ]));

    // The same two rows, in Cashew's own database shape.
    final dir = Directory.systemTemp.createTempSync('cashew_fp');
    final path = '${dir.path}/cashew.sql';
    final sql = sqlite3.open(path);
    sql.execute('CREATE TABLE wallets (wallet_pk TEXT PRIMARY KEY, name TEXT, '
        'currency TEXT, "order" INTEGER);');
    sql.execute('CREATE TABLE categories (category_pk TEXT PRIMARY KEY, '
        'name TEXT, income INTEGER, main_category_pk TEXT);');
    sql.execute('CREATE TABLE transactions (transaction_pk TEXT PRIMARY KEY, '
        'paired_transaction_fk TEXT, name TEXT, amount REAL, note TEXT, '
        'category_fk TEXT, sub_category_fk TEXT, wallet_fk TEXT, '
        'date_created INTEGER, income INTEGER, paid INTEGER, type INTEGER);');
    sql.execute("INSERT INTO wallets VALUES ('w','Bank','egp',0);");
    sql.execute("INSERT INTO categories VALUES ('c_food','Food & Drinks',0,NULL);");
    sql.execute("INSERT INTO categories VALUES ('c_salary','Salary',1,NULL);");
    final groceries = DateTime(2025, 3, 4, 18, 22).millisecondsSinceEpoch ~/ 1000;
    final salary = DateTime(2025, 3, 1, 9).millisecondsSinceEpoch ~/ 1000;
    sql.execute(
        'INSERT INTO transactions VALUES (?,?,?,?,?,?,?,?,?,?,?,?)',
        ['t1', null, 'Groceries', 250, '', 'c_food', '', 'w', groceries, 0, 1, null]);
    sql.execute(
        'INSERT INTO transactions VALUES (?,?,?,?,?,?,?,?,?,?,?,?)',
        ['t2', null, 'Salary', 9000, '', 'c_salary', '', 'w', salary, 1, 1, null]);
    sql.close();

    final dbDraft = CashewDraftBuilder.build(
      export: parseCashewDb(path),
      accounts: const <Account>[],
      categories: _categories,
      history: const <AppTransaction>[],
      mainCurrency: 'EGP',
    );
    dir.deleteSync(recursive: true);

    expect(draftFingerprint(csvDraft), draftFingerprint(dbDraft));
  });

  test('a different amount is a different batch', () {
    final a = _draft(_csv([
      'Bank,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
          'Food & Drinks,,,,,,',
    ]));
    final b = _draft(_csv([
      'Bank,251,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
          'Food & Drinks,,,,,,',
    ]));
    expect(draftFingerprint(a), isNot(draftFingerprint(b)));
  });

  test('a row edited after the import no longer matches its own hash', () async {
    await db.insertAccount(Account(
      id: 'acc_bank',
      name: 'Bank',
      type: 'bank',
      balance: 0,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));
    await CashewImportApplier.apply(
      draft: _draft(_csv([
        'Bank,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
            'Food & Drinks,,,,,,',
      ])),
      existingAccounts: await db.getAccounts(),
      batchId: 'batch_3',
    );

    final row = (await db.transactionsForBatch('batch_3')).single;
    expect(rowFingerprint(row), row.importRowHash);

    final edited = row.copyWith(amount: 300);
    expect(rowFingerprint(edited), isNot(row.importRowHash));
  });
}
