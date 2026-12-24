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

    test('a foreign name that matches one of ours is mapped, and localizes', () {
      final draft = _draftFor(_csv([
        'CIB,120,EGP,,,2025-05-01 09:00:00.000,false,null,'
            'Food & Drinks,Grocery & Supermarkets,,,,,',
        'CIB,90,EGP,,,2025-05-01 10:00:00.000,false,null,'
            'Kvitteringer,,,,,,',
      ]));
      final mapped = draft.categories.firstWhere((c) => c.isMapped);
      expect(mapped.mappedId, 'cw_food_grocery');
      expect(mapped.label, 'Food & Drinks › Grocery & Supermarkets');

      // The unknown one keeps the file's own name, character for character.
      final kept = draft.categories.firstWhere((c) => !c.isMapped);
      expect(kept.foreignName, 'Kvitteringer');
      expect(kept.mappedId, isNull);
      expect(kept.pendingId, startsWith(kNewCategoryPrefix));
      // Its lines ride on the new category rather than on a guess.
      final line = draft.lines.firstWhere((l) => l.row.categoryName == 'Kvitteringer');
      expect(line.categoryId, kept.pendingId);
      expect(line.usesImportedCategory, isTrue);
      expect(draft.needsYou, isEmpty);
    });

    test('a title hint does not override the name rule', () {
      // The title says pharmacy; the category name says something else. The
      // name decides, because the category is the file's data.
      final draft = _draftFor(_csv([
        'CIB,60,EGP,Pharmacy run,,2025-05-03 10:00:00.000,false,null,'
            'Kvitteringer,,,,,,',
      ]));
      final line = draft.lines.single;
      expect(line.usesImportedCategory, isTrue);
      expect(line.categoryId, isNot('cw_health_pharmacy'));
    });

    test('a name it cannot place is kept as imported, never guessed at', () {
      final draft = _draftFor(_csv([
        'CIB,75,EGP,حاجة غريبة,,2025-05-02 08:00:00.000,false,null,'
            'Other,,#000000,,,,',
      ]));
      final line = draft.lines.single;
      // Kept under the file's own name, as a category the import will create.
      expect(line.usesImportedCategory, isTrue);
      expect(line.isConfident, isFalse);
      expect(draft.keptCategories, hasLength(1));
      expect(draft.keptCategories.single.foreignName, 'Other');
      expect(draft.keptCategories.single.isMapped, isFalse);
      // It does not block the import, and it is shown for review.
      expect(draft.needsYou, isEmpty);
      expect(draft.canImport, isTrue);
      expect(draft.needsAttention.map((l) => l.index), contains(line.index));

      // The user can still map it onto one of his own categories.
      final resolved = draft.copyWith(lines: [line.copyWith(categoryId: 'cw_food')]);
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

  test('the same name in both directions is two categories, not one', () {
    // His export has "Other" as spending and as income. One placeholder id for
    // both would have made the second category overwrite the first, and every
    // line of both directions would have been filed under whichever came last,
    // with one type between them.
    final draft = _draftFor(_csv([
      'CIB,40,EGP,Coffee,,2025-03-04 18:22:00.000,false,null,Other,,,,,,',
      'CIB,900,EGP,Refund,,2025-03-05 09:00:00.000,true,null,Other,,,,,,',
    ]));
    expect(draft.keptCategories, hasLength(2));
    final ids = draft.keptCategories.map((c) => c.pendingId).toSet();
    expect(ids, hasLength(2));
    expect(ids.any((id) => id.contains(':expense:')), isTrue);
    expect(ids.any((id) => id.contains(':income:')), isTrue);
    // Each line carries its own direction's id.
    final expense = draft.lines.firstWhere((l) => l.type == 'expense');
    final income = draft.lines.firstWhere((l) => l.type == 'income');
    expect(expense.categoryId, isNot(income.categoryId));
    expect(draft.keptCategories
        .firstWhere((c) => c.pendingId == income.categoryId)
        .type, 'income');
  });

  test('a name that matches by alias is filed, not questioned', () {
    // "Groceries" is Cashew's own word for a category of ours: the alias is a
    // name match, so the line is filed there and does not ask him to decide.
    final draft = _draftFor(_csv([
      'CIB,250,EGP,Weekly shop,,2025-03-04 18:22:00.000,false,null,Groceries,,,,,,',
    ]));
    final line = draft.lines.single;
    expect(line.categoryId, 'cw_food_grocery');
    expect(line.needsReview, isFalse);
    expect(draft.needsAttention, isEmpty);
    expect(draft.confident, hasLength(1));
    expect(draft.mappedCategories.single.mappedId, 'cw_food_grocery');
  });

  test('every line is in exactly one bucket, before and after a hand map', () {
    final draft = _draftFor(_csv([
      'CIB,250,EGP,Groceries,,2025-03-04 18:22:00.000,false,null,'
          'Food & Drinks,Grocery & Supermarkets,,,,,',
      'CIB,75,EGP,Uber,,2025-03-05 08:10:00.000,false,null,Transportation,,,,,,',
      'CIB,12000,EGP,March salary,,2025-03-01 09:00:00.000,true,null,Salary,,,,,,',
      'CIB,180,EGP,Pharmacy run,,2025-03-08 10:00:00.000,false,null,'
          'Kvitteringer,,,,,,',
      'CIB,95,EGP,Broadband,,2025-03-09 09:00:00.000,false,null,'
          'Hushåll & Räkningar,"El, Vatten & Värme",,,,,,',
      'CIB,0,EGP,Nothing,,2025-03-09 09:00:00.000,false,null,Other,,,,,,',
    ]));

    void check(ImportDraft d, String when) {
      final total = d.confident.length +
          d.needsYou.length +
          d.unsure.length +
          d.kept.length +
          d.skipped.length;
      // ignore: avoid_print
      print('BUCKETS $when: lines=${d.lines.length} '
          'confident=${d.confident.length} needsYou=${d.needsYou.length} '
          'unsure=${d.unsure.length} kept=${d.kept.length} '
          'skipped=${d.skipped.length} sum=$total');
      expect(total, d.lines.length, reason: 'a line is in no bucket or in two');
      expect(d.needsAttention.length,
          d.needsYou.length + d.unsure.length + d.kept.length);
    }

    check(draft, 'as drafted');

    // He places one kept name under one of ours: the buckets still add up.
    final kept = draft.keptCategories.first;
    final lines = draft.lines
        .map((l) => l.categoryId == kept.pendingId
            ? l.copyWith(categoryId: 'cw_food_grocery')
            : l)
        .toList();
    final categories = draft.categories
        .map((c) => c.pendingId == kept.pendingId
            ? DraftCategory(
                foreignName: c.foreignName,
                foreignSubName: c.foreignSubName,
                type: c.type,
                decision: CategoryDecision.mapped,
                mappedId: 'cw_food_grocery',
                lineCount: c.lineCount,
                pendingId: c.pendingId)
            : c)
        .toList();
    check(draft.copyWith(lines: lines, categories: categories), 'after the map');
  });

  test('two rows of the same kept name are one category', () {
    // The ordinary case: a category with more than one row. The id must be
    // reused, not suffixed, or the section shows the same name twice and two
    // categories are created with a line each.
    final draft = _draftFor(_csv([
      'CIB,180,EGP,Pharmacy run,,2025-03-08 10:00:00.000,false,null,'
          'Kvitteringer,,,,,,',
      'CIB,90,EGP,More pharmacy,,2025-03-09 10:00:00.000,false,null,'
          'Kvitteringer,,,,,,',
    ]));
    expect(draft.keptCategories, hasLength(1));
    expect(draft.keptCategories.single.lineCount, 2);
    expect(draft.lines.map((l) => l.categoryId).toSet(), hasLength(1));
  });

  test('two spellings that normalize alike are one category', () {
    final draft = _draftFor(_csv([
      'CIB,10,EGP,A,,2025-03-08 10:00:00.000,false,null,Kvitteringer,,,,,,',
      'CIB,20,EGP,B,,2025-03-09 10:00:00.000,false,null,Kvitteringer!,,,,,,',
    ]));
    // Same name once normalized ("kvitteringer"), so one category: the two
    // rows are the same name as far as he is concerned.
    expect(draft.keptCategories, hasLength(1));
    expect(draft.keptCategories.single.lineCount, 2);
  });
}
