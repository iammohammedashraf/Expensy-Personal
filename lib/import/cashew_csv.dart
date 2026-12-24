// lib/import/cashew_csv.dart
// Reads the CSV that Cashew exports from Settings -> Import and Export ->
// Export CSV. The columns are Cashew's own (lib/widgets/exportCSV.dart in the
// Cashew source): account, amount, currency, title, note, date, income, type,
// category name, subcategory name, color, icon, emoji, budget, objective.
//
// This file only reads. It never touches the database and never decides where
// a row belongs - that is the draft's job (import_draft.dart) and the user's
// call in the review screen.
import 'dart:convert';

/// One Cashew transaction row, as exported.
class CashewRow {
  /// The account (Cashew calls it a wallet) the row was paid from.
  final String accountName;

  /// Always positive; [isIncome] carries the direction.
  final double amount;

  /// The wallet's currency as Cashew wrote it (upper case, e.g. EGP).
  final String currency;

  /// Cashew's "title": the short description the user typed.
  final String title;

  /// Cashew's "note": the longer free text, often empty.
  final String note;

  final DateTime date;
  final bool isIncome;

  /// Cashew's special type: null for an ordinary entry, or one of
  /// upcoming / subscription / repetitive / credit / debt.
  final String specialType;

  /// The parent category name, as Cashew had it. Empty on some transfer legs.
  final String categoryName;

  /// The subcategory name, empty when the entry sits on a parent.
  final String subCategoryName;

  /// True when Cashew filed this row under its balance-correction category
  /// (category_fk '0'). Such a row is not spending and not income: it moves an
  /// account's balance. A pair of them is a transfer; a single one is a manual
  /// balance correction.
  final bool isBalanceCorrection;

  const CashewRow({
    required this.accountName,
    required this.amount,
    required this.currency,
    required this.title,
    required this.note,
    required this.date,
    required this.isIncome,
    required this.specialType,
    required this.categoryName,
    required this.subCategoryName,
    this.isBalanceCorrection = false,
  });

  CashewRow copyWith({bool? isBalanceCorrection}) => CashewRow(
        accountName: accountName,
        amount: amount,
        currency: currency,
        title: title,
        note: note,
        date: date,
        isIncome: isIncome,
        specialType: specialType,
        categoryName: categoryName,
        subCategoryName: subCategoryName,
        isBalanceCorrection: isBalanceCorrection ?? this.isBalanceCorrection,
      );

  /// The words a category matcher may read: the title first, then the note,
  /// then whatever category names Cashew had. Title before note because the
  /// title is what the user typed to name the entry.
  String get searchText => [title, note, categoryName, subCategoryName]
      .where((s) => s.trim().isNotEmpty)
      .join(' ');
}

/// A whole Cashew CSV export.
class CashewExport {
  final List<CashewRow> rows;

  /// Every account name the file mentions, in first-seen order.
  final List<String> accountNames;

  /// Every distinct currency the file mentions.
  final Set<String> currencies;

  /// Rows Cashew had already paired as one transfer (both legs), keyed by an
  /// id local to this export: (rowIndex -> pairId). A leg with no partner is
  /// not in this map.
  final Map<int, String> transferPairs;

  /// The fee each transfer pair carries, keyed by pair id: the difference
  /// between the two legs, when that difference is small enough to be a fee.
  final Map<String, double> transferFees;

  /// Pairs whose two legs differ by more than a fee can: the difference is
  /// shown, never filed.
  final Set<String> unconfirmedFeePairs;

  /// Rows Cashew had not marked paid. They are not history yet and are not
  /// part of the import.
  final int notPaidCount;

  const CashewExport({
    required this.rows,
    required this.accountNames,
    required this.currencies,
    required this.transferPairs,
    this.transferFees = const {},
    this.unconfirmedFeePairs = const {},
    this.notPaidCount = 0,
  });

  static const CashewExport empty = CashewExport(
    rows: [],
    accountNames: [],
    currencies: {},
    transferPairs: {},
  );
}

/// What is wrong with the file the user picked. The screen turns this into a
/// sentence in the app's language; the exception itself carries no copy.
enum CashewFileProblem {
  /// Nothing was in the file.
  empty,

  /// The file is not a Cashew export at all.
  notACashewExport,

  /// A Cashew database missing a table the importer needs.
  missingTable,

  /// The picked file could not be opened from where it sits.
  cannotOpen,

  /// The extension is none of the ones this flow reads.
  wrongFileType,
}

/// Thrown when the picked file cannot be read as a Cashew export.
class CashewFormatException implements Exception {
  final CashewFileProblem problem;

  /// For the log, never for the user: the screen localises [problem].
  final String detail;
  const CashewFormatException(this.problem, [this.detail = '']);
  @override
  String toString() => 'CashewFormatException(${problem.name}) $detail';
}

/// Parses Cashew's CSV export.
///
/// Tolerant on purpose: it finds the header row by its column names rather
/// than by position, ignores columns it does not know, and accepts the two
/// date shapes Cashew has written (Dart's `toString()` and an ISO string).
/// Strict on one point: a file with no header and no rows is refused, so a
/// wrong file can never be read as "an empty export".
CashewExport parseCashewCsv(String input) {
  var text = input;
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  final records = _splitCsv(text);
  if (records.isEmpty) {
    throw const CashewFormatException(CashewFileProblem.empty);
  }

  int headerIndex = -1;
  List<String> header = const [];
  for (var i = 0; i < records.length && i < 20; i++) {
    final cells = records[i].map(_normHeader).toList();
    if (cells.contains('account') && cells.contains('amount')) {
      headerIndex = i;
      header = cells;
      break;
    }
  }
  if (headerIndex == -1) {
    throw const CashewFormatException(
      CashewFileProblem.notACashewExport,
      'no account/amount columns in the first rows',
    );
  }

  int col(String name) => header.indexOf(name);
  final iAccount = col('account');
  final iAmount = col('amount');
  final iCurrency = col('currency');
  final iTitle = col('title');
  final iNote = col('note');
  final iDate = col('date');
  final iIncome = col('income');
  final iType = col('type');
  final iCategory = col('category name');
  final iSub = col('subcategory name');

  final rows = <CashewRow>[];
  final accountNames = <String>[];
  final currencies = <String>{};
  final rawTransfer = <int, bool>{};

  for (var r = headerIndex + 1; r < records.length; r++) {
    final cells = records[r];
    if (cells.length == 1 && cells.first.trim().isEmpty) continue;
    String at(int index) =>
        index >= 0 && index < cells.length ? cells[index].trim() : '';

    final amount = _parseAmount(at(iAmount));
    final date = _parseDate(at(iDate));
    if (amount == null || date == null) {
      // A row without a readable amount or date cannot be filed anywhere and
      // is dropped; the count of dropped rows is reported by the caller
      // through rows.length versus the file's record count.
      continue;
    }

    final currency = at(iCurrency).toUpperCase();
    final account = at(iAccount);
    final category = at(iCategory);
    final sub = at(iSub);
    final income = _parseBool(at(iIncome));

    if (account.isNotEmpty && !accountNames.contains(account)) {
      accountNames.add(account);
    }
    if (currency.isNotEmpty) currencies.add(currency);

    final isCorrection = _transferLabels.contains(category.toLowerCase());
    final row = CashewRow(
      accountName: account,
      amount: amount.abs(),
      currency: currency,
      title: at(iTitle),
      note: at(iNote),
      date: date,
      isIncome: income,
      specialType: _cleanSpecialType(at(iType)),
      categoryName: category,
      subCategoryName: sub,
      isBalanceCorrection: isCorrection,
    );
    if (_looksLikeTransferLeg(row)) rawTransfer[rows.length] = true;
    rows.add(row);
  }

  return CashewExport(
    rows: rows,
    accountNames: accountNames,
    currencies: currencies,
    transferPairs: _pairTransfers(rows, rawTransfer),
  );
}

// ── transfer detection ────────────────────────────────────────────────────

/// Cashew files a transfer as two ordinary rows that carry its balance
/// correction category: one expense out of the source wallet and one income
/// into the destination. The category name is localized, so the check reads
/// the names Cashew ships in English and Arabic, plus the titles it uses.
const _transferLabels = <String>{
  'balance correction',
  'default-category-account-amount-balancing',
  'transfer',
  'transfer in',
  'transfer out',
  'تحويل',
  'تحويل داخل',
  'تحويل خارج',
  'تصحيح الرصيد',
};

/// True when a name is Cashew's own balance-correction category, in any of the
/// languages it ships. Such a row is a transfer half or a correction, never a
/// real category of his.
bool isCashewCorrectionName(String name) =>
    _transferLabels.contains(name.trim().toLowerCase());

bool _looksLikeTransferLeg(CashewRow row) {
  final category = row.categoryName.trim().toLowerCase();
  final sub = row.subCategoryName.trim().toLowerCase();
  final title = row.title.trim().toLowerCase();
  if (category.isEmpty && sub.isEmpty) return true;
  if (_transferLabels.contains(category) || _transferLabels.contains(sub)) {
    return true;
  }
  return _transferLabels.contains(title);
}

/// Pairs the two legs of one transfer: same amount, same minute, opposite
/// direction, different accounts. A leg that finds no partner stays unpaired
/// and the draft flags it instead of guessing.
Map<int, String> _pairTransfers(List<CashewRow> rows, Map<int, bool> legs) {
  final pairs = <int, String>{};
  final taken = <int>{};
  var next = 0;
  for (final i in legs.keys.toList()..sort()) {
    if (taken.contains(i)) continue;
    final a = rows[i];
    for (final j in legs.keys) {
      if (j == i || taken.contains(j)) continue;
      final b = rows[j];
      if (b.isIncome == a.isIncome) continue;
      if ((b.amount - a.amount).abs() > 0.005) continue;
      if (b.accountName.toLowerCase() == a.accountName.toLowerCase()) continue;
      if (b.date.difference(a.date).inMinutes.abs() > 1) continue;
      final id = 'cashew_transfer_${next++}';
      pairs[i] = id;
      pairs[j] = id;
      taken.add(i);
      taken.add(j);
      break;
    }
  }
  return pairs;
}

// ── cell readers ──────────────────────────────────────────────────────────

String _normHeader(String raw) {
  var s = raw.trim().toLowerCase();
  if (s.startsWith('\uFEFF')) s = s.substring(1);
  return s;
}

double? _parseAmount(String raw) {
  if (raw.isEmpty) return null;
  var s = raw.replaceAll(RegExp(r'[^0-9.,\-+]'), '');
  // Cashew writes a plain decimal with a dot. A comma is a decimal separator
  // only when no dot is present.
  if (s.contains(',') && !s.contains('.')) s = s.replaceAll(',', '.');
  if (s.contains(',')) s = s.replaceAll(',', '');
  final value = double.tryParse(s);
  if (value == null || value.isNaN || value.isInfinite) return null;
  return value;
}

DateTime? _parseDate(String raw) {
  if (raw.isEmpty) return null;
  final direct = DateTime.tryParse(raw);
  if (direct != null) return direct;
  final spaced = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (spaced != null) return spaced;
  return null;
}

bool _parseBool(String raw) {
  final s = raw.trim().toLowerCase();
  return s == 'true' || s == '1' || s == 'yes';
}

String _cleanSpecialType(String raw) {
  final s = raw.trim().toLowerCase();
  if (s.isEmpty || s == 'null') return '';
  return s;
}

/// RFC-4180 reader over the whole text: quoted cells may hold commas,
/// doubled quotes and newlines, which a note in Cashew can.
List<List<String>> _splitCsv(String text) {
  final records = <List<String>>[];
  var cells = <String>[];
  final cell = StringBuffer();
  var inQuotes = false;

  void endCell() {
    cells.add(cell.toString());
    cell.clear();
  }

  void endRecord() {
    endCell();
    records.add(cells);
    cells = <String>[];
  }

  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        cell.write(ch);
      }
      continue;
    }
    if (ch == '"') {
      inQuotes = true;
    } else if (ch == ',') {
      endCell();
    } else if (ch == '\n') {
      endRecord();
    } else if (ch == '\r') {
      // handled by the \n that follows
    } else {
      cell.write(ch);
    }
  }
  if (cell.isNotEmpty || cells.isNotEmpty) endRecord();
  return records;
}

/// Decodes the bytes of a picked file. Cashew writes UTF-8; a file that is
/// not valid UTF-8 is still read rather than refused, because losing the
/// import over one odd byte is worse than reading it with a replacement.
String decodeCashewBytes(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return utf8.decode(bytes, allowMalformed: true);
  }
}
