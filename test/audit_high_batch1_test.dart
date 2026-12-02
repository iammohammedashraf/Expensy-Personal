// Audit HIGH findings, batch 1: F-04 selective restore, F-13 stray escapes,
// F-14 category icon index bound.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('F-04: selective restore of budgets leaves live accounts alone',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.insertAccount(Account(
        id: 'bank', name: 'Bank', type: 'bank', balance: 1000,
        colorValue: 0xFF1565C0));
    await db.insertAccount(Account(
        id: 'deb', name: 'Debit', type: 'debit', balance: 250,
        linkedAccountId: 'bank', colorValue: 0xFF1565C0));
    // An old (pre-v28) backup that holds nothing but a budget.
    final backup = <String, dynamic>{'version': 20, 'budgets': <dynamic>[]};
    await db.importSelective(backup, {'budgets'});
    final accs = {for (final a in await db.getAccounts()) a.id: a.balance};
    expect(accs['deb'], 250, reason: 'unrelated live account must not change');
    expect(accs['bank'], 1000);
  });

  test('F-13: no escaped interpolation left in the add-transaction screen', () {
    final src = File('lib/screens/add_transaction_screen.dart').readAsStringSync();
    expect(src.contains(r'\${'), isFalse);
  });

  test('F-14: category editor bounds-checks the icon label lookup', () {
    final src = File('lib/screens/categories_screen.dart').readAsStringSync();
    final i = src.indexOf('kCategoryIconOptions[_iconIndex - 1].label');
    expect(i, greaterThan(0));
    expect(src.substring(i - 200, i).contains('kCategoryIconOptions.length'),
        isTrue);
  });

  test('F-10: a file database opens in WAL mode with a busy timeout', () async {
    final dir = Directory.systemTemp.createTempSync('wal_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final db = AppDatabase(
        NativeDatabase(File('${dir.path}/t.db'), setup: configureExpensyRawDb));
    addTearDown(db.close);
    await db.getAccounts(); // forces open + beforeOpen
    final mode = await db.customSelect('PRAGMA journal_mode;').get();
    expect(mode.first.data.values.first.toString().toLowerCase(), 'wal');
    final bt = await db.customSelect('PRAGMA busy_timeout;').get();
    expect(bt.first.data.values.first, 5000);
  });
}
