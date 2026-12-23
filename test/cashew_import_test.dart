// test/cashew_import_test.dart
// The import reads a Cashew export and proposes a draft. These tests hold the
// two promises that matter: the file is read as Cashew wrote it, and nothing
// reaches the ledger until every line has a category the user has seen.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/import/cashew_csv.dart';
import 'package:expensy/import/import_draft.dart';
import 'package:expensy/models/models.dart';

const _header = 'account,amount,currency,title,note,date,income,type,'
    'category name,subcategory name,color,icon,emoji,budget,objective';

String _csv(List<String> rows) => '$_header\n${rows.join('\n')}\n';

final _categories = <AppCategory>[
  AppCategory(
      id: 'cw_food',
      name: 'Food & Drinks',
      nameAr: 'الطعام والمطاعم',
      type: 'expense',
      colorValue: 0xFF1E5E3A),
  AppCategory(
      id: 'cw_food_grocery',
      name: 'Grocery & Supermarkets',
      nameAr: 'البقالة والسوبرماركت',
      type: 'expense',
      colorValue: 0xFF1E5E3A,
      parentId: 'cw_food'),
  AppCategory(
      id: 'cw_transport',
      name: 'Transportation',
      nameAr: 'المواصلات',
      type: 'expense',
      colorValue: 0xFF008B8B),
  AppCategory(
      id: 'cw_income_salary',
      name: 'Salary',
      nameAr: 'الراتب',
      type: 'income',
      colorValue: 0xFF2E7D32),
];

final _accounts = <Account>[
  Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 1000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5),
];

ImportDraft _draftFor(String csv, {List<AppTransaction> history = const []}) =>
    CashewDraftBuilder.build(
      export: parseCashewCsv(csv),
      accounts: _accounts,
      categories: _categories,
      history: history,
      mainCurrency: 'EGP',
    );

void main() {
  group('reading a Cashew export', () {
    test('reads the columns Cashew writes, with a quoted note', () {
      final export = parseCashewCsv(_csv([
        'CIB,250.5,EGP,Groceries,"milk, bread\nand tea",'
            '2025-03-04 18:22:00.000,false,null,Food & Drink,'
            'Groceries,#123456,grocery.png,,,',
      ]));

      expect(export.rows, hasLength(1));
      final row = export.rows.single;
      expect(row.accountName, 'CIB');
      expect(row.amount, 250.5);
      expect(row.currency, 'EGP');
      expect(row.title, 'Groceries');
      expect(row.note, 'milk, bread\nand tea');
      expect(row.isIncome, isFalse);
      expect(row.date, DateTime(2025, 3, 4, 18, 22));
      expect(export.accountNames, ['CIB']);
      expect(export.currencies, {'EGP'});
    });

    test('a file that is not a Cashew export is refused, not read as empty', () {
      expect(
        () => parseCashewCsv('date,transaction,account\n2025-01-01,x,y'),
        throwsA(isA<CashewFormatException>()),
      );
    });

    test('both halves of a transfer are recognised as one pair', () {
      final export = parseCashewCsv(_csv([
        'CIB,500,EGP,,,2025-04-01 10:00:00.000,false,null,'
            'Balance Correction,,#000000,,,,',
        'Cash,500,EGP,,,2025-04-01 10:00:00.000,true,null,'
            'Balance Correction,,#000000,,,,',
      ]));
      expect(export.transferPairs, hasLength(2));
      expect(export.transferPairs[0], export.transferPairs[1]);
    });
  });

  group('choosing a category', () {
    test('the same name is a confident match', () {
      final draft = _draftFor(_csv([
        'CIB,120,EGP,,,2025-05-01 09:00:00.000,false,null,'
            'Food & Drinks,Grocery & Supermarkets,,,,,',
      ]));
      final line = draft.lines.single;
      expect(line.categoryId, 'cw_food_grocery');
      expect(line.source, MatchSource.exactName);
      expect(line.needsReview, isFalse);
      expect(draft.canImport, isTrue);
    });

    test('the Arabic name matches too', () {
      final draft = _draftFor(_csv([
        'CIB,120,EGP,,,2025-05-01 09:00:00.000,false,null,'
            'المواصلات,,,,,,',
      ]));
      expect(draft.lines.single.categoryId, 'cw_transport');
    });

    test('what he filed before teaches the matcher', () {
      final history = <AppTransaction>[
        AppTransaction(
          id: 't1',
          type: 'expense',
          amount: 60,
          description: 'Uber to work',
          accountId: 'acc_cib',
          categoryId: 'cw_transport',
          date: DateTime(2025, 1, 4),
        ),
      ];
      final draft = _draftFor(
        _csv([
          'CIB,75,EGP,Uber to work,,2025-05-02 08:00:00.000,false,null,'
              'Other,,#000000,,,,',
        ]),
        history: history,
      );
      final line = draft.lines.single;
      expect(line.categoryId, 'cw_transport');
      expect(line.source, MatchSource.learnedText);
      expect(line.needsReview, isFalse);
    });

    test('an unknown row is left without a category and blocks the import', () {
      final draft = _draftFor(_csv([
        'CIB,75,EGP,حاجة غريبة,,2025-05-02 08:00:00.000,false,null,'
            'Other,,#000000,,,,',
      ]));
      final line = draft.lines.single;
      expect(line.categoryId, isNull);
      expect(line.needsReview, isTrue);
      expect(draft.needsYou, hasLength(1));
      expect(draft.canImport, isFalse);

      // The user's own pick unblocks it.
      final resolved = draft.copyWith(lines: [line.copyWith(categoryId: 'cw_food')]);
      expect(resolved.canImport, isTrue);
      expect(resolved.included.single.categoryId, 'cw_food');
    });
  });

  group('the draft', () {
    test('knows which accounts it creates and which already exist', () {
      final draft = _draftFor(_csv([
        'CIB,10,EGP,a,,2025-06-01 10:00:00.000,false,null,'
            'Transportation,,,,,,',
        'Cash,20,EGP,b,,2025-06-01 11:00:00.000,false,null,'
            'Transportation,,,,,,',
      ]));
      final byName = {for (final a in draft.accounts) a.name: a};
      expect(byName['CIB']!.exists, isTrue);
      expect(byName['Cash']!.exists, isFalse);
      expect(byName['Cash']!.currency, 'EGP');
    });

    test('counts the rows in another currency instead of converting them', () {
      final draft = _draftFor(_csv([
        'CIB,10,USD,Netflix,,2025-06-02 10:00:00.000,false,null,'
            'Transportation,,,,,,',
      ]));
      expect(draft.foreignCurrencies, {'USD': 1});
      expect(draft.mainCurrency, 'EGP');
    });

    test('a line left out is not included and does not block', () {
      final draft = _draftFor(_csv([
        'CIB,10,EGP,?, ,2025-06-03 10:00:00.000,false,null,Other,,,,,,',
      ]));
      final line = draft.lines.single;
      final skipped =
          draft.copyWith(lines: [line.copyWith(skipReason: 'left-out')]);
      expect(skipped.needsYou, isEmpty);
      expect(skipped.included, isEmpty);
      expect(skipped.canImport, isFalse); // nothing left to write
    });
  });

  group('bulk editing a selection', () {
    DraftLine oneLine() => _draftFor(_csv([
          'CIB,75,EGP,حاجة,,2025-05-02 08:00:00.000,false,null,Other,,,,,,',
        ])).lines.single;

    test('only the fields that were switched on change', () {
      final line = oneLine();
      final edited = applyBulkEdit(
        line,
        const BulkEdit(amount: 99.5, note: 'from the bank'),
        categories: _categories,
      );
      expect(edited.amount, 99.5);
      expect(edited.note, 'from the bank');
      expect(edited.accountName, line.accountName);
      expect(edited.date, line.date);
      expect(edited.type, 'expense');
      expect(edited.title, line.title);
    });

    test('a category that fits the direction is taken and confirmed', () {
      final edited = applyBulkEdit(
        oneLine(),
        const BulkEdit(categoryId: 'cw_food'),
        categories: _categories,
      );
      expect(edited.categoryId, 'cw_food');
      expect(edited.needsReview, isFalse);
      expect(edited.skipReason, isNull);
    });

    test('flipping the direction drops a category that no longer fits', () {
      final matched = applyBulkEdit(
        oneLine(),
        const BulkEdit(categoryId: 'cw_food'),
        categories: _categories,
      );
      final flipped = applyBulkEdit(
        matched,
        const BulkEdit(type: 'income'),
        categories: _categories,
      );
      expect(flipped.type, 'income');
      expect(flipped.categoryId, isNull);
      expect(flipped.needsReview, isTrue);
    });

    test('an income category cannot be put on an expense line', () {
      final edited = applyBulkEdit(
        oneLine(),
        const BulkEdit(categoryId: 'cw_income_salary'),
        categories: _categories,
      );
      expect(edited.categoryId, isNull);
      expect(edited.needsReview, isTrue);
    });

    test('the draft total follows the edited amount', () {
      final draft = _draftFor(_csv([
        'CIB,75,EGP,حاجة,,2025-05-02 08:00:00.000,false,null,Other,,,,,,',
      ]));
      final line = draft.lines.single;
      final fixed = draft.copyWith(lines: [
        applyBulkEdit(line, const BulkEdit(amount: 10, categoryId: 'cw_food'),
            categories: _categories),
      ]);
      expect(fixed.includedTotal, -10);
    });
  });
}
