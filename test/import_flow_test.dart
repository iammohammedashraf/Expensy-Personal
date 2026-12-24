// test/import_flow_test.dart
// The path he actually takes: a file arrives, the app asks what to do with it,
// and rows land in the ledger. Each piece is proved on its own elsewhere; this
// is the joins between them.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/import/cashew_csv.dart';
import 'package:expensy/import/import_batches.dart';
import 'package:expensy/import/import_draft.dart';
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

  test('a foreign category is created with the file name, not translated',
      () async {
    const csv = '$_header\n'
        'CIB,180,EGP,Pharmacy run,,2025-03-08 10:00:00.000,false,null,'
        'Kvitteringer,,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    expect(draft.keptCategories.single.foreignName, 'Kvitteringer');

    await app.applyCashewDraft(draft);

    final created =
        app.categories.where((c) => c.name == 'Kvitteringer').toList();
    expect(created, hasLength(1));
    // No Arabic name is invented for it: it is not one of the seeded names, so
    // the app leaves it alone in every language.
    expect(created.single.nameAr, isEmpty);
    final row = app.transactions.single;
    expect(row.categoryId, created.single.id);
  });

  test('a category that matches one of ours is filed under it', () async {
    const csv = '$_header\n'
        'CIB,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
        'Food & Drinks,Grocery & Supermarkets,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    expect(draft.keptCategories, isEmpty);
    expect(draft.mappedCategories, hasLength(1));

    await app.applyCashewDraft(draft);
    final row = app.transactions.single;
    // The seeded id, so the row reads Arabic on an Arabic screen.
    expect(row.categoryId, startsWith('cw_'));
    final category = app.categories.firstWhere((c) => c.id == row.categoryId);
    expect(category.nameAr, isNotEmpty);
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

  test('a kept subcategory is nested under its kept parent', () async {
    const csv = '$_header\n'
        'CIB,60,EGP,Cleaning,,2025-03-09 08:00:00.000,false,null,'
        'Hushåll,,,,,,\n'
        'CIB,95,EGP,Broadband,,2025-03-09 09:00:00.000,false,null,'
        'Hushåll,"El & Värme",,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    expect(draft.keptCategories, hasLength(2));

    await app.applyCashewDraft(draft);

    final parent =
        app.categories.firstWhere((c) => c.name == 'Hushåll');
    final child =
        app.categories.firstWhere((c) => c.name == 'El & Värme');
    // The file's tree keeps its shape: the subcategory is not a loose root.
    expect(child.parentId, parent.id);
    expect(parent.parentId, anyOf(isNull, ''));
    expect(
        app.transactions.firstWhere((t) => t.description == 'Broadband').categoryId,
        child.id);
  });

  test('the same name in both directions writes two categories', () async {
    const csv = '$_header\n'
        'CIB,40,EGP,Coffee,,2025-03-04 18:22:00.000,false,null,Kvitteringer,,,,,,\n'
        'CIB,900,EGP,Refund,,2025-03-05 09:00:00.000,true,null,Kvitteringer,,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    await app.applyCashewDraft(draft);

    final others =
        app.categories.where((c) => c.name == 'Kvitteringer').toList();
    expect(others, hasLength(2));
    expect(others.map((c) => c.type).toSet(), {'expense', 'income'});
    // Each row is filed under the category of its own direction.
    for (final t in app.transactions) {
      final cat = others.firstWhere((c) => c.id == t.categoryId);
      expect(cat.type, t.type);
    }
  });

  test('fixing a mapping in review does not make the file new again', () async {
    const csv = '$_header\n'
        'CIB,180,EGP,Pharmacy run,,2025-03-08 10:00:00.000,false,null,'
        'Kvitteringer,,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    final before = draftFingerprint(draft);

    final kept = draft.keptCategories.single;
    final mapped = draft.copyWith(
      lines: draft.lines
          .map((l) => l.copyWith(categoryId: 'cw_general_misc'))
          .toList(),
      categories: draft.categories
          .map((c) => c.pendingId == kept.pendingId
              ? DraftCategory(
                  foreignName: c.foreignName,
                  foreignSubName: c.foreignSubName,
                  type: c.type,
                  decision: CategoryDecision.mapped,
                  mappedId: 'cw_general_misc',
                  lineCount: c.lineCount,
                  pendingId: c.pendingId)
              : c)
          .toList(),
    );
    // Same file, same rows: the second import is recognised as the same one.
    expect(draftFingerprint(mapped), before);

    await app.applyCashewDraft(draft);
    expect(await app.findImportBatchFor(mapped), isNotNull);
  });

  test('a line pointing at a category that does not exist stops the import',
      () async {
    const csv = '$_header\n'
        'CIB,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
        'Food & Drinks,,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    final broken = draft.copyWith(
        lines: draft.lines
            .map((l) => l.copyWith(categoryId: 'cw_does_not_exist'))
            .toList());
    // A row is never dropped in silence: the draft is refused, loudly.
    await expectLater(app.applyCashewDraft(broken), throwsStateError);
    expect(app.transactions, isEmpty);
  });

  test('one kept name with two rows writes one category', () async {
    const csv = '$_header\n'
        'CIB,180,EGP,Pharmacy run,,2025-03-08 10:00:00.000,false,null,'
        'Kvitteringer,,,,,,\n'
        'CIB,90,EGP,More pharmacy,,2025-03-09 10:00:00.000,false,null,'
        'Kvitteringer,,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    expect(draft.keptCategories, hasLength(1));
    await app.applyCashewDraft(draft);
    final made = app.categories.where((c) => c.name == 'Kvitteringer').toList();
    expect(made, hasLength(1));
    expect(app.transactions, hasLength(2));
    expect(app.transactions.every((t) => t.categoryId == made.single.id), isTrue);
  });

  test('a kept subcategory whose parent has no row still nests', () async {
    // Only the child appears in the file. The parent was named by it, so the
    // import creates it empty and hangs the child under it.
    const csv = '$_header\n'
        'CIB,95,EGP,Broadband,,2025-03-09 09:00:00.000,false,null,'
        'Hushåll,"El & Värme",,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    expect(draft.keptCategories.where((c) => c.foreignSubName.isEmpty),
        hasLength(1));
    await app.applyCashewDraft(draft);
    final parent = app.categories.firstWhere((c) => c.name == 'Hushåll');
    final child = app.categories.firstWhere((c) => c.name == 'El & Värme');
    expect(child.parentId, parent.id);
  });

  test('a kept child of a parent we know nests under it', () async {
    // "Food & Drinks" is one of ours, "Kvitteringer" is not: the child must
    // hang under the category the parent matched, not arrive as a root.
    const csv = '$_header\n'
        'CIB,180,EGP,Pharmacy run,,2025-03-08 10:00:00.000,false,null,'
        'Food & Drinks,Kvitteringer,,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    await app.applyCashewDraft(draft);
    final child = app.categories.firstWhere((c) => c.name == 'Kvitteringer');
    expect(child.parentId, 'cw_food');
  });

  test('an empty kept parent is not created once its children are mapped',
      () async {
    // The parent has no line of its own: it exists only because the child
    // named it.
    const csv = '$_header\n'
        'CIB,95,EGP,Broadband,,2025-03-09 09:00:00.000,false,null,'
        'Hushåll,"El & Värme",,,,,,\n';
    final draft = app.buildCashewDraft(parseCashewCsv(csv));
    final kept = draft.keptCategories.firstWhere((c) => c.foreignSubName.isNotEmpty);
    // He places the child under one of his own categories; the parent is left
    // with no lines and no children, and nothing is created for it.
    final mapped = draft.copyWith(
      lines: draft.lines
          .map((l) => l.categoryId == kept.pendingId
              ? l.copyWith(categoryId: 'cw_general_misc')
              : l)
          .toList(),
      categories: draft.categories
          .map((c) => c.pendingId == kept.pendingId
              ? DraftCategory(
                  foreignName: c.foreignName,
                  foreignSubName: c.foreignSubName,
                  type: c.type,
                  decision: CategoryDecision.mapped,
                  mappedId: 'cw_general_misc',
                  lineCount: c.lineCount,
                  pendingId: c.pendingId,
                  parentMappedId: c.parentMappedId)
              : c)
          .toList(),
    );
    await app.applyCashewDraft(mapped);
    expect(app.categories.where((c) => c.name == 'Hushåll'), isEmpty);
  });
}
