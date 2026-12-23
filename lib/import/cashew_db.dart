// lib/import/cashew_db.dart
// Reads Cashew's own database file (Settings -> Import and Export -> Export
// data file, a plain SQLite file) instead of its CSV export.
//
// Why the database and not the CSV: Cashew keeps the two halves of a transfer
// tied together in `transactions.paired_transaction_fk`, and its CSV export
// does not write that column. Reading the CSV alone is what turned his own
// transfers into spending on one side and income on the other. The link is in
// the database, so the database is what we read.
//
// Read-only, and never written back. Nothing here decides where a row belongs;
// that is the draft's job and then the user's.
import 'package:sqlite3/sqlite3.dart';

import 'cashew_csv.dart';

/// A difference between the two legs of a transfer is a fee when it is small:
/// at most 5% of the larger leg, or at most 100 in the leg's own currency. A
/// flat bank fee on a small transfer is a large percentage by arithmetic, so
/// the absolute cap is what keeps those out of the "flag it" pile.
const double kTransferFeePercent = 0.05;
const double kTransferFeeAbsolute = 100;

/// Parses a Cashew `.sql` / `.sqlite` database.
///
/// Unpaid rows are left out (they are not history yet), the two halves of a
/// transfer are paired by Cashew's own link, and a fee is read off the pair
/// only when the two legs share a currency and the difference is small.
CashewExport parseCashewDb(String path) {
  final db = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    final tables = db
        .select("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((r) => (r['name'] as String?) ?? '')
        .toSet();
    for (final required in const ['transactions', 'wallets', 'categories']) {
      if (!tables.contains(required)) {
        throw const CashewFormatException(
          CashewFileProblem.missingTable,
          'transactions, wallets or categories missing',
        );
      }
    }

    final walletNames = <String, String>{};
    final walletCurrency = <String, String>{};
    for (final row in db.select('SELECT * FROM wallets')) {
      final pk = _text(row, 'wallet_pk');
      walletNames[pk] = _text(row, 'name');
      walletCurrency[pk] = _text(row, 'currency').toUpperCase();
    }

    final categoryNames = <String, String>{};
    for (final row in db.select('SELECT * FROM categories')) {
      categoryNames[_text(row, 'category_pk')] = _text(row, 'name');
    }

    final rows = <CashewRow>[];
    final sourcePk = <String>[];
    final pairPk = <String?>[];
    var unpaid = 0;

    for (final row in db.select('SELECT * FROM transactions')) {
      final paid = _int(row, 'paid');
      if (paid == 0) {
        unpaid++;
        continue;
      }
      final walletPk = _text(row, 'wallet_fk');
      final categoryPk = _text(row, 'category_fk');
      final subPk = _text(row, 'sub_category_fk');
      final seconds = _int(row, 'date_created');
      if (seconds <= 0) continue;

      rows.add(CashewRow(
        accountName: walletNames[walletPk] ?? walletPk,
        amount: _real(row, 'amount').abs(),
        currency: walletCurrency[walletPk] ?? '',
        title: _text(row, 'name'),
        note: _text(row, 'note'),
        date: DateTime.fromMillisecondsSinceEpoch(seconds * 1000),
        isIncome: _int(row, 'income') == 1,
        specialType: _specialType(_intOrNull(row, 'type')),
        categoryName: categoryNames[categoryPk] ?? '',
        subCategoryName: subPk.isEmpty ? '' : (categoryNames[subPk] ?? ''),
        isBalanceCorrection: categoryPk == '0',
      ));
      sourcePk.add(_text(row, 'transaction_pk'));
      pairPk.add(_text(row, 'paired_transaction_fk'));
    }

    // Pair by Cashew's own link. A link that points at a row we did not keep
    // (an unpaid partner, or a row that no longer exists) leaves its leg
    // unpaired, and the draft flags it rather than guessing.
    final indexByPk = <String, int>{};
    for (var i = 0; i < sourcePk.length; i++) {
      indexByPk[sourcePk[i]] = i;
    }
    final pairs = <int, String>{};
    final fees = <String, double>{};
    final unconfirmed = <String>{};
    final taken = <int>{};
    var nextPair = 0;

    for (var i = 0; i < rows.length; i++) {
      final partnerPk = pairPk[i];
      if (partnerPk == null || partnerPk.isEmpty) continue;
      if (taken.contains(i)) continue;
      final j = indexByPk[partnerPk];
      if (j == null || j == i || taken.contains(j)) continue;

      final pairId = 'db_transfer_${nextPair++}';
      pairs[i] = pairId;
      pairs[j] = pairId;
      taken.add(i);
      taken.add(j);

      final a = rows[i];
      final b = rows[j];
      final larger = a.amount >= b.amount ? a : b;
      final smaller = a.amount >= b.amount ? b : a;
      final difference = (larger.amount - smaller.amount).abs();
      if (difference <= 0.005) continue;
      final sameCurrency = a.currency == b.currency;
      final withinPercent = difference <= larger.amount * kTransferFeePercent;
      final withinAbsolute = difference <= kTransferFeeAbsolute;
      if (sameCurrency && (withinPercent || withinAbsolute)) {
        fees[pairId] = difference;
      } else {
        unconfirmed.add(pairId);
      }
    }

    // A row that carries a pair link which points nowhere is a broken half of
    // a transfer, not a manual correction: it keeps its place as a line he has
    // to decide about rather than becoming a silent balance change.
    for (var i = 0; i < rows.length; i++) {
      final partner = pairPk[i];
      if (partner == null || partner.isEmpty) continue;
      if (pairs.containsKey(i)) continue;
      rows[i] = rows[i].copyWith(isBalanceCorrection: false);
    }

    // Accounts, in the order Cashew keeps them.
    final accountNames = <String>[];
    for (final row in db.select('SELECT * FROM wallets ORDER BY "order"')) {
      final name = _text(row, 'name');
      if (name.isNotEmpty && !accountNames.contains(name)) accountNames.add(name);
    }
    for (final r in rows) {
      if (!accountNames.contains(r.accountName)) accountNames.add(r.accountName);
    }

    return CashewExport(
      rows: rows,
      accountNames: accountNames,
      currencies: {
        for (final c in walletCurrency.values)
          if (c.isNotEmpty) c,
      },
      transferPairs: pairs,
      transferFees: fees,
      unconfirmedFeePairs: unconfirmed,
      notPaidCount: unpaid,
    );
  } finally {
    db.close();
  }
}

String _text(Row row, String column) {
  if (!row.keys.contains(column)) return '';
  final v = row[column];
  if (v == null) return '';
  return v.toString();
}

int _int(Row row, String column) => _intOrNull(row, column) ?? 0;

int? _intOrNull(Row row, String column) {
  if (!row.keys.contains(column)) return null;
  final v = row[column];
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

double _real(Row row, String column) {
  if (!row.keys.contains(column)) return 0;
  final v = row[column];
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

/// Cashew's TransactionSpecialType, as the number it stores.
String _specialType(int? type) => switch (type) {
      0 => 'upcoming',
      1 => 'subscription',
      2 => 'repetitive',
      3 => 'credit',
      4 => 'debt',
      _ => '',
    };
