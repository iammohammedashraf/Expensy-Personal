// test/cashew_db_import_test.dart
// The importer reads Cashew's own database, not its CSV, because the database
// keeps the link between the two halves of a transfer and the CSV does not.
//
// The database this test builds is synthetic: the real column names and the
// real shapes (a one-sided pair link, a fee difference, a cross-currency pair,
// a dangling link, an unpaid future row), with invented amounts and names. No
// real data from anyone's file is in this repository.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:expensy/import/cashew_csv.dart';
import 'package:expensy/import/cashew_db.dart';
import 'package:expensy/import/import_draft.dart';
import 'package:expensy/models/models.dart';

late Directory _dir;

String _buildCashewDb() {
  final path = '${_dir.path}/cashew.sql';
  final db = sqlite3.open(path);
  db.execute('''
    CREATE TABLE wallets (
      wallet_pk TEXT PRIMARY KEY, name TEXT, currency TEXT, "order" INTEGER,
      date_created INTEGER, colour TEXT, icon_name TEXT, decimals INTEGER);
    CREATE TABLE categories (
      category_pk TEXT PRIMARY KEY, name TEXT, income INTEGER,
      main_category_pk TEXT, colour TEXT, "order" INTEGER);
    CREATE TABLE transactions (
      transaction_pk TEXT PRIMARY KEY, paired_transaction_fk TEXT, name TEXT,
      amount REAL, note TEXT, category_fk TEXT, sub_category_fk TEXT,
      wallet_fk TEXT, date_created INTEGER, income INTEGER, paid INTEGER,
      type INTEGER, period_length INTEGER, reoccurrence INTEGER);
  ''');

  db.execute('''
    INSERT INTO wallets VALUES ('w_bank','Bank','egp',0,0,'#000','',2);
    INSERT INTO wallets VALUES ('w_cash','Cash','egp',1,0,'#000','',2);
    INSERT INTO wallets VALUES ('w_usd','Dollars','usd',2,0,'#000','',2);
    INSERT INTO categories VALUES ('0','Balance Correction',0,NULL,'#000',0);
    INSERT INTO categories VALUES ('c_food','Food & Drinks',0,NULL,'#000',1);
    INSERT INTO categories VALUES ('c_salary','Salary',1,NULL,'#000',2);
  ''');

  const jan = 1735689600; // 2025-01-01
  void tx(String pk, String? pair, String name, double amount, String wallet,
      String cat, int date,
      {int income = 0, int paid = 1}) {
    db.execute(
      'INSERT INTO transactions (transaction_pk, paired_transaction_fk, name, '
      'amount, note, category_fk, sub_category_fk, wallet_fk, date_created, '
      'income, paid, type) VALUES (?,?,?,?,?,?,?,?,?,?,?,NULL)',
      [pk, pair, name, amount, '', cat, '', wallet, date, income, paid],
    );
  }

  // Ordinary entries.
  tx('t_groceries', null, 'Groceries', 250, 'w_bank', 'c_food', jan);
  tx('t_salary', null, 'Salary', 9000, 'w_bank', 'c_salary', jan, income: 1);

  // A transfer with a fee: 500 out of the bank, 490 into cash, linked one way.
  tx('t_out', 't_in', 'Bank Transfer Out', -500, 'w_bank', '0', jan + 100);
  tx('t_in', null, 'Cash Transfer In', 490, 'w_cash', '0', jan + 101, income: 1);

  // A transfer with no fee.
  tx('t_out2', 't_in2', 'Bank Transfer Out', -300, 'w_bank', '0', jan + 200);
  tx('t_in2', null, 'Cash Transfer In', 300, 'w_cash', '0', jan + 200, income: 1);

  // A cross-currency pair: the difference is a rate, never a fee.
  tx('t_out3', 't_in3', 'Bank Transfer Out', -1000, 'w_bank', '0', jan + 300);
  tx('t_in3', null, 'Dollars Transfer In', 20, 'w_usd', '0', jan + 301, income: 1);

  // A link that points at a row this file does not have.
  tx('t_dangling', 't_missing', 'Bank Transfer Out', -75, 'w_bank', '0', jan + 400);

  // A manual balance correction: no partner, no spending.
  tx('t_correction', null, 'Balance Correction', 60, 'w_cash', '0', jan + 500, income: 1);

  // Not paid yet: not history.
  tx('t_future', null, 'Rent', -4000, 'w_bank', 'c_food', jan + 900000,
      paid: 0);

  db.close();
  return path;
}

void main() {
  setUp(() => _dir = Directory.systemTemp.createTempSync('cashew_db'));
  tearDown(() => _dir.deleteSync(recursive: true));

  test('reads the database and leaves the unpaid rows behind', () {
    final export = parseCashewDb(_buildCashewDb());
    expect(export.rows, hasLength(10)); // eleven rows, one of them unpaid
    expect(export.notPaidCount, 1);
    expect(export.accountNames, ['Bank', 'Cash', 'Dollars']);
    expect(export.currencies, {'EGP', 'USD'});
  });

  test('pairs the two halves of a transfer by the link Cashew keeps', () {
    final export = parseCashewDb(_buildCashewDb());
    // Three pairs resolve; the dangling link does not become a pair.
    expect(export.transferPairs.values.toSet(), hasLength(3));
    expect(export.transferPairs, hasLength(6));

    final draft = CashewDraftBuilder.build(
      export: export,
      accounts: const <Account>[],
      categories: const <AppCategory>[],
      history: const <AppTransaction>[],
      mainCurrency: 'EGP',
    );
    final transfers = draft.lines.where((l) => l.isTransfer).toList();
    expect(transfers, hasLength(6));
    // Every transfer leg is filed under the app's own transfer category, not
    // under "Balance Correction" as spending or income.
    expect(transfers.every((l) => l.categoryId == 'sys_transfer'), isTrue);
  });

  test('a small difference is the fee, a currency difference never is', () {
    final export = parseCashewDb(_buildCashewDb());
    final fees = export.transferFees.values.toList();
    expect(fees, hasLength(1));
    expect(fees.single, closeTo(10, 0.001));
    expect(export.unconfirmedFeePairs, hasLength(1));

    final draft = CashewDraftBuilder.build(
      export: export,
      accounts: const <Account>[],
      categories: const <AppCategory>[],
      history: const <AppTransaction>[],
      mainCurrency: 'EGP',
    );
    // The fee rides on the outgoing leg only.
    final withFee = draft.lines.where((l) => l.transferFee > 0).toList();
    expect(withFee, hasLength(1));
    expect(withFee.single.type, 'expense');
    // The cross-currency pair is flagged rather than given a number.
    expect(draft.lines.where((l) => l.isTransfer && l.needsReview), hasLength(2));
  });

  test('a correction with no partner moves the balance and is not spending', () {
    final export = parseCashewDb(_buildCashewDb());
    final draft = CashewDraftBuilder.build(
      export: export,
      accounts: const <Account>[],
      categories: const <AppCategory>[],
      history: const <AppTransaction>[],
      mainCurrency: 'EGP',
    );
    expect(draft.balanceEdits, hasLength(1));
    expect(draft.balanceEdits.single.amount, 60);
    expect(draft.needsYou.where((l) => l.isBalanceEdit), isEmpty);
    // The unpaired leg of the dangling link is not a transfer and not a
    // correction: it is a line he has to decide about.
    final dangling =
        draft.lines.firstWhere((l) => l.row.title == 'Bank Transfer Out' &&
            l.row.amount == 75);
    expect(dangling.isBalanceEdit, isFalse);
    expect(dangling.isTransfer, isFalse);
    expect(draft.needsYou.contains(dangling), isTrue);
  });

  test('a file that is not a Cashew database is refused', () {
    final path = '${_dir.path}/other.db';
    final db = sqlite3.open(path);
    db.execute('CREATE TABLE notes (id INTEGER)');
    db.close();
    expect(() => parseCashewDb(path), throwsA(isA<CashewFormatException>()));
  });
}
