// test/import_flow_test.dart
// The path he actually takes: a file arrives, the app asks what to do with it,
// and rows land in the ledger. Each piece is proved on its own elsewhere; this
// is the joins between them.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/import/cashew_csv.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

const _header = 'account,amount,currency,title,note,date,income,type,'
    'category name,subcategory name,color,icon,emoji,budget,objective';

const _csv = '$_header\n'
    'CIB,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
    'Food & Drinks,,,,,,\n'
    'CIB,500,EGP,CIB Transfer Out,,2025-03-06 10:00:00.000,false,null,'
    'Balance Correction,,,,,,\n'
    'Cash,490,EGP,Cash Transfer In,,2025-03-06 10:00:01.000,true,null,'
    'Balance Correction,,,,,,\n';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late AppProvider app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.load();
    await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 5000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('a first import writes rows, a second is recognised as the same file',
      () async {
    final export = parseCashewCsv(_csv);
    final draft = app.buildCashewDraft(export);

    // Nothing matches yet, and nothing is in the ledger.
    expect(await app.findImportBatchFor(draft), isNull);
    expect((await app.scanForAdoption(draft)).foundNothing, isTrue);
    expect(app.transactions, isEmpty);

    final result = await app.applyCashewDraft(draft);
    expect(result.transactions, greaterThan(0));
    expect(app.transactions, isNotEmpty);
    expect(app.transactions.every((t) => t.importBatchId != null), isTrue);

    // The same file, picked again, is the batch that was just written.
    final batch = await app.findImportBatchFor(draft);
    expect(batch, isNotNull);
    expect(batch!.rowCount, result.transactions);
    expect(await app.editedRowsInBatch(batch.id), 0);
  });

  test('an edit he makes after the import is counted, and removal keeps it',
      () async {
    final draft = app.buildCashewDraft(parseCashewCsv(_csv));
    await app.applyCashewDraft(draft);
    final batch = (await app.findImportBatchFor(draft))!;

    final row = app.transactions.first;
    await db.updateTransaction(row.copyWith(amount: 999));
    await app.load();
    expect(await app.editedRowsInBatch(batch.id), 1);

    final removal = await app.removeImportBatch(batch.id);
    expect(removal.keptEdited, 1);
    expect(removal.removed, greaterThan(0));
    final kept = app.transactions.where((t) => t.id == row.id).toList();
    expect(kept, hasLength(1));
    expect(kept.single.importBatchId, isNull);
  });

  test('a ledger with the old unstamped rows is found by the scan', () async {
    // What the build before the stamps left behind: the transfer legs filed as
    // an expense and an income under the correction category.
    await db.insertTransaction(AppTransaction(
      id: 'old_out',
      type: 'expense',
      amount: 500,
      description: 'CIB Transfer Out',
      accountId: 'acc_cib',
      categoryId: 'cw_general_misc',
      date: DateTime(2025, 3, 6, 10),
    ));
    await db.insertTransaction(AppTransaction(
      id: 'old_in',
      type: 'income',
      amount: 490,
      description: 'Cash Transfer In',
      accountId: 'acc_cib',
      categoryId: 'cw_general_misc',
      date: DateTime(2025, 3, 6, 10, 0, 1),
    ));

    final draft = app.buildCashewDraft(parseCashewCsv(_csv));
    expect(await app.findImportBatchFor(draft), isNull);

    final scan = await app.scanForAdoption(draft);
    expect(scan.foundNothing, isFalse);
    expect(scan.matchable, isNotEmpty);

    // Adopting writes no transaction: the ledger keeps what it had.
    final before = (await db.getTransactions()).length;
    final adopted = await app.adoptImportBatch(draft, scan);
    expect(adopted, scan.matchable.length);
    expect((await db.getTransactions()).length, before);

    // And now the file is recognised as that batch.
    expect(await app.findImportBatchFor(draft), isNotNull);
  });
}
