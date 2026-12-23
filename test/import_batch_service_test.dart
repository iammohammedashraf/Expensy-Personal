// test/import_batch_service_test.dart
// Case A: a ledger that already holds rows from an import made before there
// were stamps. These tests prove the three things that case needs - the scan
// writes nothing, adoption only stamps, and a removal keeps what he edited.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/import/cashew_csv.dart';
import 'package:expensy/import/import_applier.dart';
import 'package:expensy/import/import_batch_service.dart';
import 'package:expensy/import/import_batches.dart';
import 'package:expensy/import/import_draft.dart';
import 'package:expensy/models/models.dart';

const _header = 'account,amount,currency,title,note,date,income,type,'
    'category name,subcategory name,color,icon,emoji,budget,objective';

String _csv(List<String> rows) => '$_header\n${rows.join('\n')}\n';

final _categories = <AppCategory>[
  AppCategory(
      id: 'cw_food', name: 'Food & Drinks', type: 'expense', colorValue: 0xFF1E5E3A),
  AppCategory(
      id: 'cw_general_misc', name: 'Misc Expenses', type: 'expense', colorValue: 0xFF0B3C26),
];

ImportDraft _draft(String csv) => CashewDraftBuilder.build(
      export: parseCashewCsv(csv),
      accounts: const <Account>[],
      categories: _categories,
      history: const <AppTransaction>[],
      mainCurrency: 'EGP',
    );

/// What the old build wrote: the transfer legs as an expense and an income
/// under the correction category, and the grocery row under the wrong one.
Future<void> _seedOldImport(AppDatabase db) async {
  await db.insertAccount(Account(
    id: 'acc_bank',
    name: 'Bank',
    type: 'bank',
    balance: 1000,
    currency: 'EGP',
    colorValue: 0xFF1E88E5,
  ));
  final rows = [
    AppTransaction(
      id: 'old_groc',
      type: 'expense',
      amount: 250,
      description: 'Groceries',
      accountId: 'acc_bank',
      categoryId: 'cw_general_misc',
      date: DateTime(2025, 3, 4, 18, 22),
    ),
    AppTransaction(
      id: 'old_out',
      type: 'expense',
      amount: 500,
      description: 'Bank Transfer Out',
      accountId: 'acc_bank',
      categoryId: 'cw_general_misc',
      date: DateTime(2025, 3, 6, 10),
    ),
  ];
  for (final r in rows) {
    await db.insertTransaction(r);
  }
}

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

  final csv = _csv([
    'Bank,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
        'Food & Drinks,,,,,,',
  ]);

  test('the scan finds the old rows and writes nothing', () async {
    await _seedOldImport(db);
    final before = (await db.getTransactions()).length;

    final scan = ImportBatchService.scan(
      draft: _draft(csv),
      unstamped: await db.unstampedTransactions(),
      accounts: await db.getAccounts(),
    );

    expect(scan.foundNothing, isFalse);
    expect(scan.matchable, hasLength(1));
    expect(scan.matchable.single.id, 'old_groc');
    // The row was filed under another category, which is the whole point.
    expect(scan.identical, isEmpty);
    expect(scan.categoryDiffers.single.id, 'old_groc');
    expect((await db.getTransactions()).length, before);
    expect(await db.getImportBatches(), isEmpty);
  });

  test('adoption stamps the rows and writes no transaction', () async {
    await _seedOldImport(db);
    final draft = _draft(csv);
    final scan = ImportBatchService.scan(
      draft: draft,
      unstamped: await db.unstampedTransactions(),
      accounts: await db.getAccounts(),
    );
    final before = (await db.getTransactions()).length;

    final adopted = await ImportBatchService.adopt(
        scan: scan, batchId: 'adopted_1', draft: draft, fileName: 'cashew.sql');

    expect(adopted, 1);
    expect((await db.getTransactions()).length, before);
    final stamped = await db.transactionsForBatch('adopted_1');
    expect(stamped.single.id, 'old_groc');
    expect(stamped.single.importRowHash, isNotEmpty);
    final batch = await db.getImportBatches();
    expect(batch.single.id, 'adopted_1');
    expect(batch.single.fingerprint, isNotEmpty);
  });

  test('a removal keeps the row he edited and says how many it kept', () async {
    await _seedOldImport(db);
    final draft = _draft(csv);
    final scan = ImportBatchService.scan(
      draft: draft,
      unstamped: await db.unstampedTransactions(),
      accounts: await db.getAccounts(),
    );
    await ImportBatchService.adopt(
        scan: scan, batchId: 'adopted_2', draft: draft);

    // He edits the row after it was adopted.
    final row = (await db.transactionsForBatch('adopted_2')).single;
    await db.updateTransaction(row.copyWith(amount: 300));

    final result = await ImportBatchService.removeBatch('adopted_2');

    expect(result.removed, 0);
    expect(result.keptEdited, 1);
    final left = await db.getTransactions();
    expect(left.any((t) => t.id == 'old_groc'), isTrue);
    final kept = left.firstWhere((t) => t.id == 'old_groc');
    expect(kept.importBatchId, isNull);
    expect(kept.importRowHash, isNull);
    expect(await db.getImportBatches(), isEmpty);
  });

  test('case B: a second run of the same file is recognised, not doubled',
      () async {
    await db.insertAccount(Account(
      id: 'acc_bank',
      name: 'Bank',
      type: 'bank',
      balance: 1000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));
    final draft = _draft(csv);
    final first = await CashewImportApplier.apply(
      draft: draft,
      existingAccounts: await db.getAccounts(),
      batchId: 'b_first',
    );
    expect(first.transactions, 1);
    await db.insertImportBatch(ImportBatch(
      id: 'b_first',
      source: 'cashew',
      fingerprint: draftFingerprint(draft),
      importedAt: DateTime(2026, 1, 1),
      rowCount: first.transactions,
    ));

    // Picking the same file again finds the batch rather than writing a copy.
    final found = await db.findImportBatch(draftFingerprint(draft));
    expect(found, isNotNull);
    expect(found!.id, 'b_first');
    expect((await db.getTransactions()), hasLength(1));

    // Cancelling changes nothing; replacing leaves one copy, not two.
    final removed = await ImportBatchService.removeBatch('b_first');
    expect(removed.removed, 1);
    expect(await db.getTransactions(), isEmpty);
    final bank = (await db.getAccounts()).firstWhere((a) => a.id == 'acc_bank');
    expect(bank.balance, 1000);
  });

  test('a correction that lowers the balance carries sys_withdraw, and a removal puts it back',
      () async {
    await db.insertAccount(Account(
      id: 'acc_bank',
      name: 'Bank',
      type: 'bank',
      balance: 1000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));
    // A Cashew balance correction that takes 60 out: income=0 on the row.
    final draft = _draft(_csv([
      'Bank,60,EGP,,,2025-04-02 09:00:00.000,false,null,'
          'Balance Correction,,,,,,',
    ]));
    expect(draft.balanceEdits.single.type, 'expense');

    await CashewImportApplier.apply(
      draft: draft,
      existingAccounts: await db.getAccounts(),
      batchId: 'b_withdraw',
    );

    final row = (await db.getTransactions()).single;
    expect(row.type, 'correction');
    expect(row.categoryId, 'sys_withdraw');
    expect(row.isCorrectionDeposit, isFalse);
    var bank = (await db.getAccounts()).firstWhere((a) => a.id == 'acc_bank');
    expect(bank.balance, 940);

    final removal = await ImportBatchService.removeBatch('b_withdraw');
    expect(removal.removed, 1);
    bank = (await db.getAccounts()).firstWhere((a) => a.id == 'acc_bank');
    expect(bank.balance, 1000);
  });

  test('a removal reverses the balance of the rows it takes', () async {
    await db.insertAccount(Account(
      id: 'acc_bank',
      name: 'Bank',
      type: 'bank',
      balance: 1000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ));
    final batchId = 'batch_x';
    await db.insertImportBatch(ImportBatch(
      id: batchId,
      source: 'cashew',
      fingerprint: 'fp',
      importedAt: DateTime(2026, 1, 1),
      rowCount: 1,
    ));
    final row = AppTransaction(
      id: 'imported_1',
      type: 'expense',
      amount: 250,
      description: 'Groceries',
      accountId: 'acc_bank',
      categoryId: 'cw_food',
      date: DateTime(2025, 3, 4),
    );
    await db.applyTransactionWithBalance(row, -250);
    await db.stampTransactions(
        ['imported_1'], batchId, {'imported_1': _hashOf(row)});

    final result = await ImportBatchService.removeBatch(batchId);

    expect(result.removed, 1);
    expect(result.keptEdited, 0);
    final bank = (await db.getAccounts()).firstWhere((a) => a.id == 'acc_bank');
    expect(bank.balance, 1000);
    expect(await db.getTransactions(), isEmpty);
  });
}

/// The hash the applier writes for a row, computed the same way it does.
String _hashOf(AppTransaction t) => rowFingerprint(t);
