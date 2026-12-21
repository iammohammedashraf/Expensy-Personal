// The money model's links are declared nowhere in the schema, so every delete
// has to clean up after itself in the right order, and the census has to know
// every link there is. These are the paths the audit found open.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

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

  Future<void> sql(String statement) => db.customStatement(statement);

  group('a category that still has rows is moved, never orphaned', () {
    test('deleting a subcategory with entries leaves it in place', () async {
      final app = AppProvider();
      await app.load();
      app.settings.currency = 'EGP';
      await app.addAccount(Account(
          id: 'a1',
          name: 'CIB',
          type: 'bank',
          balance: 1000,
          currency: 'EGP',
          colorValue: 0xFF1E88E5));
      await app.addCategory(AppCategory(
          id: 'par', name: 'Home', type: 'expense', colorValue: 0xFF112233));
      await app.addCategory(AppCategory(
          id: 'sub',
          name: 'Snacks',
          type: 'expense',
          colorValue: 0xFF112233,
          parentId: 'par'));
      await app.addTransaction(AppTransaction(
        id: 'tx1',
        type: 'expense',
        amount: 10,
        description: 'Chips',
        accountId: 'a1',
        categoryId: 'sub',
        date: DateTime.now(),
      ));
      await app.load();

      // The old path deleted the subcategory and left the entry naming a
      // category that no longer existed.
      await app.deleteCategoryWithUndo('sub');

      expect(app.categoryById('sub'), isNotNull,
          reason: 'a category with rows filed on it is not deleted');
      expect(await app.categoryUsage('sub'), 1);

      // The move is the delete.
      await app.deleteCategoryInto('sub', 'par');
      await app.load();

      expect(app.categoryById('sub'), isNull);
      expect(app.transactions.single.categoryId, 'par');
      expect((await db.orphanCensus())['transactions.category_id -> categories.id'],
          isNull);
    });
  });

  group('deleting a person leaves their bills standing', () {
    test('the share keeps its line and loses its links', () async {
      final app = AppProvider();
      await app.load();
      app.settings.currency = 'EGP';
      await sql("INSERT INTO lended_people (id, name, color_value, created_at) "
          "VALUES ('p1', 'Baba', 0, '2026-01-01')");
      await sql("INSERT INTO lended_money (id, person_id, amount, type, date) "
          "VALUES ('l1', 'p1', 40, 'lent', '2026-01-01')");
      await sql("INSERT INTO bill_shares "
          "(id, transaction_id, person_id, name, amount, kind, lended_id, created_at) "
          "VALUES ('s1', 'bill', 'p1', 'Baba', 40, 'owed', 'l1', '2026-01-01')");
      await app.load();

      await app.deleteLendedPerson('p1');
      await app.load();

      final shares = await db.getAllBillShares();
      expect(shares, hasLength(1), reason: 'the bill did happen');
      expect(shares.single.personId, isNull);
      expect(shares.single.lendedId, isNull);
      expect(shares.single.name, 'Baba', reason: 'the line still says who it was');
      final census = await db.orphanCensus();
      expect(census['bill_shares.person_id -> lended_people.id'], isNull);
      expect(census['bill_shares.lended_id -> lended_money.id'], isNull);
    });

    test('deleting one lend record clears the line that named it', () async {
      await sql("INSERT INTO lended_people (id, name, color_value, created_at) "
          "VALUES ('p1', 'Baba', 0, '2026-01-01')");
      await sql("INSERT INTO lended_money (id, person_id, amount, type, date) "
          "VALUES ('l1', 'p1', 40, 'lent', '2026-01-01')");
      await sql("INSERT INTO bill_shares "
          "(id, transaction_id, person_id, name, amount, kind, lended_id, created_at) "
          "VALUES ('s1', 'bill', 'p1', 'Baba', 40, 'owed', 'l1', '2026-01-01')");

      await db.deleteLended('l1');

      final shares = await db.getAllBillShares();
      expect(shares, hasLength(1));
      expect(shares.single.lendedId, isNull);
      expect(shares.single.personId, 'p1',
          reason: 'the person is still there, only the record is gone');
      expect((await db.orphanCensus())['bill_shares.lended_id -> lended_money.id'],
          isNull);
    });
  });

  group('parents are deleted after their children', () {
    // Each of these deletes used to remove the parent first, which is exactly
    // the statement a declared constraint would refuse. The triggers below
    // stand in for that constraint so the order is actually tested.
    test('a circle goes after its contributions', () async {
      await sql("INSERT INTO gam3yas (id, name, monthly_amount, duration_months, "
          "start_date, created_at) VALUES ('g1', 'Family', 500, 6, '2026-01-01', '2026-01-01')");
      await sql("INSERT INTO gam3ya_payments (id, gam3ya_id, month_index, date, amount, created_at) "
          "VALUES ('gp1', 'g1', 0, '2026-01-01', 500, '2026-01-01')");
      await sql('CREATE TRIGGER t_circle BEFORE DELETE ON gam3yas '
          "WHEN EXISTS (SELECT 1 FROM gam3ya_payments WHERE gam3ya_id = OLD.id) "
          "BEGIN SELECT RAISE(ABORT, 'circle deleted before its payments'); END");

      await db.deleteGam3ya('g1');

      expect(await db.getGam3yas(), isEmpty);
      expect(await db.getGam3yaPayments(), isEmpty);
    });

    test('a plan goes after its history', () async {
      await sql("INSERT INTO recurring_payments (id, name, account_id, category_id, "
          "amount, start_date, next_date) "
          "VALUES ('r1', 'Rent', 'a1', 'c1', 100, '2026-01-01', '2026-02-01')");
      await sql("INSERT INTO recurring_history (id, recurring_id, action, date, amount, currency) "
          "VALUES ('rh1', 'r1', 'paid', '2026-01-01', 100, 'EGP')");
      await sql('CREATE TRIGGER t_plan BEFORE DELETE ON recurring_payments '
          "WHEN EXISTS (SELECT 1 FROM recurring_history WHERE recurring_id = OLD.id) "
          "BEGIN SELECT RAISE(ABORT, 'plan deleted before its history'); END");

      await db.deleteRecurring('r1');

      expect(await db.getRecurring(), isEmpty);
      expect(await db.getRecurringHistoryCount(), 0);
    });

    test('a lend record goes after its payments', () async {
      await sql("INSERT INTO lended_people (id, name, color_value, created_at) "
          "VALUES ('p1', 'Baba', 0, '2026-01-01')");
      await sql("INSERT INTO lended_money (id, person_id, amount, type, date) "
          "VALUES ('l1', 'p1', 40, 'lent', '2026-01-01')");
      await sql("INSERT INTO lended_payments (id, lended_id, amount, date, created_at) "
          "VALUES ('lp1', 'l1', 10, '2026-01-01', '2026-01-01')");
      await sql('CREATE TRIGGER t_lend BEFORE DELETE ON lended_money '
          "WHEN EXISTS (SELECT 1 FROM lended_payments WHERE lended_id = OLD.id) "
          "BEGIN SELECT RAISE(ABORT, 'record deleted before its payments'); END");

      await db.deleteLended('l1');

      expect(await db.getLended(), isEmpty);
      expect(await db.getLendedPayments(), isEmpty);
    });

    test('an account takes its bills\' share lines with it', () async {
      await sql("INSERT INTO accounts (id, name, type, balance, color_value, created_at) "
          "VALUES ('a1', 'CIB', 'bank', 1000, 0, '2026-01-01')");
      await sql("INSERT INTO transactions (id, type, amount, description, account_id, "
          "category_id, date) VALUES ('t1', 'expense', 100, 'Bill', 'a1', 'c1', '2026-01-01')");
      await sql("INSERT INTO bill_shares (id, transaction_id, name, amount, kind, created_at) "
          "VALUES ('s1', 't1', 'Baba', 40, 'owed', '2026-01-01')");

      await db.deleteAccountCascade('a1');

      expect(await db.getAllBillShares(), isEmpty,
          reason: 'the share named an entry the account took with it');
      expect(
          (await db.orphanCensus())['bill_shares.transaction_id -> transactions.id'],
          isNull);
    });
  });

  group('the census walks every link', () {
    test('the four links it used to skip are counted', () async {
      await sql("INSERT INTO wishlist (id, name, target_price, priority, created_at, goal_id) "
          "VALUES ('w1', 'Chair', 100, 'low', '2026-01-01', 'gone_goal')");
      await sql("INSERT INTO savings_goals (id, name, target_amount, currency, color_value, "
          "created_at, wishlist_item_id) "
          "VALUES ('g1', 'Trip', 100, 'EGP', 0, '2026-01-01', 'gone_item')");
      await sql("INSERT INTO transaction_presets (id, title, type, amount, account_id, "
          "category_id, color_value, created_at, to_account_id) "
          "VALUES ('p1', 'Coffee', 'expense', 10, 'a1', 'c1', 0, '2026-01-01', 'gone_account')");
      await sql("INSERT INTO bill_shares (id, transaction_id, amount, created_at, "
          "settled_transaction_id) VALUES ('s1', 't1', 5, '2026-01-01', 'gone_entry')");

      final census = await db.orphanCensus();

      expect(census['wishlist.goal_id -> savings_goals.id'], 1);
      expect(census['savings_goals.wishlist_item_id -> wishlist.id'], 1);
      expect(census['transaction_presets.to_account_id -> accounts.id'], 1);
      expect(census['bill_shares.settled_transaction_id -> transactions.id'], 1);
    });
  });

  test('the census runs at startup and stays quiet when it is clean', () async {
    final clean = AppProvider();
    await clean.load();
    expect(clean.orphanLinkCount, 0);

    await sql("INSERT INTO transactions (id, type, amount, description, account_id, "
        "category_id, date) VALUES ('t9', 'expense', 5, 'Stray', 'gone', 'gone', '2026-01-01')");

    final app = AppProvider();
    await app.load();
    expect(app.orphanLinkCount, greaterThanOrEqualTo(2),
        reason: 'an entry naming a missing account and a missing category');
    expect(app.orphanLinksByKind['transactions.account_id -> accounts.id'], 1);
  });
}
