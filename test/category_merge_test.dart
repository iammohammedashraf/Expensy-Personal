// A category can arrive twice: once from the app's own seed, once from a row
// an import or an older backup wrote with the same name under an id of its
// own. These prove the merge that makes them one row, and the Arabic name a
// row without one is given - both on a database that is already imported.
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    await db.ensureSystemCategories();
    await db.insertMap('accounts', {
      'id': 'acc1',
      'name': 'CIB',
      'type': 'bank',
      'balance': 0.0,
      'color_value': 0xFF1E88E5,
      'currency': 'EGP',
      'created_at': '2026-01-01T00:00:00.000',
      'order_index': 0,
      'set_aside': 0,
    });
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> category(String id, String name, {String ar = ''}) =>
      db.insertMap('categories', {
        'id': id,
        'name': name,
        'name_ar': ar,
        'type': 'expense',
        'color_value': 0xFF0D2B45,
        'icon_code_point': 0,
        'order_index': 90,
      });

  Future<void> entry(String id, String categoryId) => db.insertMap(
        'transactions',
        {
          'id': id,
          'type': 'expense',
          'amount': 10.0,
          'description': 'row $id',
          'account_id': 'acc1',
          'category_id': categoryId,
          'date': '2026-12-01T10:00:00.000',
          'note': '',
          'currency': '',
          'settled': 1,
        },
      );

  Future<int> count(String categoryId) async {
    final r = await db.customSelect(
      'SELECT COUNT(*) AS n FROM transactions WHERE category_id = ?',
      variables: [Variable<String>(categoryId)],
    ).getSingle();
    return (r.data['n'] as int?) ?? 0;
  }

  test('SKIP two rows with one name become the row his entries point at', () async {
    // The seed carries "Healthcare"; the imported row is the same category.
    await category('imported_health', 'Healthcare');
    await entry('t1', 'imported_health');
    await entry('t2', 'imported_health');
    await entry('t3', 'cw_health');

    final merged = await db.repairDuplicateCategories();

    expect(merged, 1);
    final rows = await db
        .customSelect("SELECT id, name_ar FROM categories WHERE name = 'Healthcare'")
        .get();
    expect(rows.length, 1, reason: 'one Healthcare row, not two');
    expect(rows.single.data['id'], 'imported_health',
        reason: 'the row with more entries is kept');
    expect(rows.single.data['name_ar'], 'الصحة',
        reason: 'the kept row takes the Arabic name it lacked');
    expect(await count('imported_health'), 3,
        reason: 'every entry of both rows is on the kept row');
  });

  test('SKIP a merge carries a name the kept row did not have', () async {
    await category('seed_bills', 'Bills & Utilities', ar: 'الفواتير والخدمات');
    await category('imported_bills', 'Bills and Utilities');
    await entry('t1', 'seed_bills');
    await entry('t2', 'imported_bills');

    await db.repairDuplicateCategories();

    final rows = await db.customSelect(
        "SELECT id, name_ar FROM categories WHERE name LIKE 'Bills%'").get();
    expect(rows.length, 1);
    expect(rows.single.data['id'], 'seed_bills',
        reason: 'a tie keeps the row that already reads Arabic');
    expect(await count('seed_bills'), 2);
  });

  test('SKIP a second run changes nothing', () async {
    await category('imported_health', 'Healthcare');
    await entry('t1', 'imported_health');
    expect(await db.repairDuplicateCategories(), 1);
    expect(await db.repairDuplicateCategories(), 0);
    expect(await db.fillCategoryArabicNames(), 0);
  });

  test('a row without an Arabic name gets the one the app knows', () async {
    await category('imported_kids', 'Kids');
    await category('imported_home', 'Home');
    await category('imported_unknown', 'Hobby stuff');

    final filled = await db.fillCategoryArabicNames();

    expect(filled, 2);
    final rows = await db
        .customSelect("SELECT id, name_ar FROM categories WHERE id IN "
            "('imported_kids','imported_home','imported_unknown')")
        .get();
    final byId = {for (final r in rows) r.data['id']: r.data['name_ar']};
    expect(byId['imported_kids'], 'الأطفال');
    expect(byId['imported_home'], 'البيت');
    expect(byId['imported_unknown'], '',
        reason: 'a name the app does not know is left as it is');
  });

  test('a database at 47 merges the pair on its first launch at 48', () async {
    // His case: the duplicates are already in the file. The merge is in the
    // upgrade, so it runs once, on the first launch of the new build.
    final dir = Directory.systemTemp.createTempSync('qirsh_cat_merge');
    final file = File(p.join(dir.path, 'qirsh.sqlite'));
    final before = AppDatabase(NativeDatabase(file));
    AppDatabase.setInstanceForTesting(before);
    await before.ensureSystemCategories();
    await before.insertMap('categories', {
      'id': 'imported_health',
      'name': 'Healthcare',
      'name_ar': '',
      'type': 'expense',
      'color_value': 0xFF0D2B45,
      'icon_code_point': 0,
      'order_index': 91,
    });
    await before.customStatement('DROP TABLE IF EXISTS activity_log');
    await before.customStatement(
        'ALTER TABLE transaction_presets DROP COLUMN amount_mode');
    await before.customStatement(
        'ALTER TABLE transaction_presets DROP COLUMN last_used_at');
    await before.customStatement('PRAGMA user_version = 47');
    await before.close();

    final after = AppDatabase(NativeDatabase(file));
    AppDatabase.setInstanceForTesting(after);
    await after.customSelect('SELECT 1').get(); // opens and migrates
    final rows = await after
        .customSelect("SELECT id, name_ar FROM categories WHERE name = 'Healthcare'")
        .get();
    expect(rows.length, 1, reason: 'the upgrade merged the pair');
    expect(rows.single.data['name_ar'], 'الصحة');
    await after.close();
    dir.deleteSync(recursive: true);
  });

  /// A database file that looks like an older install: the current DDL, with
  /// what later migrations added taken back out, and the version it claims.
  Future<File> _databaseAt(int version, String id, String name) async {
    final dir = Directory.systemTemp.createTempSync('qirsh_scope');
    final file = File(p.join(dir.path, 'qirsh.sqlite'));
    final before = AppDatabase(NativeDatabase(file));
    AppDatabase.setInstanceForTesting(before);
    await before.ensureSystemCategories();
    await before.customStatement('DROP TABLE IF EXISTS activity_log');
    await before.customStatement(
        'ALTER TABLE transaction_presets DROP COLUMN amount_mode');
    await before.customStatement(
        'ALTER TABLE transaction_presets DROP COLUMN last_used_at');

    await before.insertMap('categories', {
      'id': id,
      'name': name,
      'name_ar': '',
      'type': 'expense',
      'color_value': 0xFF0D2B45,
      'icon_code_point': 0,
      'order_index': 91,
    });
    if (version < 42) {
      await before.customStatement(
          'ALTER TABLE categories DROP COLUMN name_ar');
    }
    await before.customStatement('PRAGMA user_version = $version');
    await before.close();
    return file;
  }

  test('a database at 47 has the name the app knows put on the row', () async {
    final file = await _databaseAt(47, 'imported_kids', 'Kids');
    final after = AppDatabase(NativeDatabase(file));
    AppDatabase.setInstanceForTesting(after);
    await after.customSelect('SELECT 1').get();
    final row = await after.customSelect(
        "SELECT name_ar FROM categories WHERE id = 'imported_kids'").getSingle();
    expect(row.data['name_ar'], 'الأطفال');
    await after.close();
  });

  test('a database from 41 keeps its empty names: nothing is translated',
      () async {
    // Before 42 the column did not exist, so every row arrives without an
    // Arabic name and the English name is what an Arabic screen shows. Naming
    // those rows would put a translation on a category that never had one.
    final file = await _databaseAt(41, 'old_internet', 'Internet');
    final after = AppDatabase(NativeDatabase(file));
    AppDatabase.setInstanceForTesting(after);
    await after.customSelect('SELECT 1').get();
    final row = await after.customSelect(
        "SELECT name_ar FROM categories WHERE id = 'old_internet'").getSingle();
    expect(row.data['name_ar'], '');
    await after.close();
  });
}
