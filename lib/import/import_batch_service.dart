// lib/import/import_batch_service.dart
// What happens around a batch: recognising a file that was already imported,
// adopting the rows an older import left unstamped, and removing a batch
// without touching the rows he has edited since.
//
// The rule this file exists to hold: nothing here replaces or re-imports
// anything until the user has chosen. Every method either reads or acts on a
// choice that was already made.
import '../database/db_helper.dart';
import '../models/models.dart';
import 'import_batches.dart';
import 'import_draft.dart';

/// The result of looking for an import's rows in a ledger that has no stamps.
class AdoptionScan {
  /// Unstamped rows that match this file exactly, category and all.
  final List<AppTransaction> identical;

  /// Unstamped rows that match the file on account, date, amount and direction
  /// but were filed under a different category - which is what his 131 import
  /// left behind, the transfer legs filed as spending and income.
  final List<AppTransaction> categoryDiffers;

  /// Unstamped rows that match on account, date and direction but whose amount
  /// differs: likely a row he edited after importing it.
  final List<AppTransaction> amountDiffers;

  const AdoptionScan({
    required this.identical,
    required this.categoryDiffers,
    required this.amountDiffers,
  });

  static const AdoptionScan empty = AdoptionScan(
    identical: [],
    categoryDiffers: [],
    amountDiffers: [],
  );

  bool get foundNothing =>
      identical.isEmpty && categoryDiffers.isEmpty && amountDiffers.isEmpty;

  /// The rows adoption would stamp: everything that matches the file.
  List<AppTransaction> get matchable => [...identical, ...categoryDiffers];

  int get total => identical.length + categoryDiffers.length + amountDiffers.length;
}

/// What removing a batch did.
class BatchRemoval {
  /// Rows deleted, with their balance movement reversed.
  final int removed;

  /// Rows kept because he had edited them since the import. Their stamp is
  /// cleared, so they are his rows now and not the import's.
  final int keptEdited;

  const BatchRemoval({required this.removed, required this.keptEdited});
}

class ImportBatchService {
  /// Looks for the rows of [draft] among the ledger's unstamped transactions.
  ///
  /// The category is deliberately not part of the match: the rows this is for
  /// are the ones the first import filed under the wrong category, and a match
  /// that required the category to agree would find nothing exactly where it
  /// is needed.
  static AdoptionScan scan({
    required ImportDraft draft,
    required List<AppTransaction> unstamped,
    required List<Account> accounts,
  }) {
    final idByName = <String, String>{
      for (final a in accounts) a.name.trim().toLowerCase(): a.id,
    };
    // (account, amount, direction, date) -> rows, so a scan over thousands of
    // rows stays linear instead of trying every pair.
    final byKey = <String, List<AppTransaction>>{};
    for (final t in unstamped) {
      final key = _key(t.accountId, t.amount, t.type, t.date);
      byKey.putIfAbsent(key, () => []).add(t);
    }

    final identical = <AppTransaction>[];
    final categoryDiffers = <AppTransaction>[];
    final amountDiffers = <AppTransaction>[];
    final used = <String>{};

    for (final line in draft.included) {
      final accountId = idByName[line.accountName.trim().toLowerCase()];
      if (accountId == null) continue;
      final candidates = byKey[_key(accountId, line.amount, line.type, line.date)];
      if (candidates == null) continue;
      for (final t in candidates) {
        if (used.contains(t.id)) continue;
        used.add(t.id);
        if (t.categoryId == line.categoryId) {
          identical.add(t);
        } else {
          categoryDiffers.add(t);
        }
        break;
      }
    }

    // A row whose amount he changed cannot match the file's amount, so it is
    // looked for on account, direction and day alone.
    for (final t in unstamped) {
      if (used.contains(t.id)) continue;
      final accountId = t.accountId;
      final sameDay = draft.included.any((line) =>
          idByName[line.accountName.trim().toLowerCase()] == accountId &&
          line.type == t.type &&
          line.date.year == t.date.year &&
          line.date.month == t.date.month &&
          line.date.day == t.date.day);
      if (sameDay) {
        amountDiffers.add(t);
        used.add(t.id);
      }
    }

    return AdoptionScan(
      identical: identical,
      categoryDiffers: categoryDiffers,
      amountDiffers: amountDiffers,
    );
  }

  static String _key(String accountId, double amount, String type, DateTime date) =>
      '$accountId|${amount.toStringAsFixed(2)}|$type|${date.toIso8601String()}';

  /// Stamps the rows a scan matched. Writes no transaction: adoption is only
  /// the ledger saying "these rows came from this file".
  static Future<int> adopt({
    required AdoptionScan scan,
    required String batchId,
    required ImportDraft draft,
    String fileName = '',
  }) async {
    final rows = scan.matchable;
    if (rows.isEmpty) return 0;
    await DBHelper.stampTransactions(
      rows.map((t) => t.id).toList(),
      batchId,
      {for (final t in rows) t.id: rowFingerprint(t)},
    );
    await DBHelper.insertImportBatch(ImportBatch(
      id: batchId,
      source: 'cashew',
      fingerprint: draftFingerprint(draft),
      importedAt: DateTime.now(),
      rowCount: rows.length,
      fileName: fileName,
    ));
    return rows.length;
  }

  /// Removes a batch: the rows it wrote whose content still matches what it
  /// wrote, with each row's balance movement reversed.
  ///
  /// A row he has edited since is kept, and its stamp is cleared - it is his
  /// row now, and a cleanup that deleted his own edit would be the one thing
  /// this whole feature must not do.
  static Future<BatchRemoval> removeBatch(String batchId) async {
    final rows = await DBHelper.transactionsForBatch(batchId);
    var removed = 0;
    var kept = 0;
    for (final row in rows) {
      final untouched = row.importRowHash != null &&
          row.importRowHash!.isNotEmpty &&
          rowFingerprint(row) == row.importRowHash;
      if (!untouched) {
        await DBHelper.clearBatchStamp(row.id);
        kept++;
        continue;
      }
      final delta = row.type == 'income'
          ? row.amount
          : (row.type == 'correction'
              ? (row.categoryId == 'sys_withdraw' ? -row.amount : row.amount)
              : -row.amount);
      await DBHelper.applyDeleteTransactionWithBalance(
          row.id, row.accountId, -delta);
      removed++;
    }
    await DBHelper.deleteImportBatch(batchId);
    return BatchRemoval(removed: removed, keptEdited: kept);
  }
}
