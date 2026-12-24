// lib/import/import_batches.dart
// Every row an import writes carries the id of the import that wrote it, and a
// hash of its own content at the moment it was written. Together they answer
// the two questions an import into a real ledger has to answer:
//
//   - is this the same file he already imported? (the batch's fingerprint)
//   - which of its rows has he since changed? (the row's hash)
//
// The fingerprint is computed from the draft, never from the file's bytes: a
// re-export of the same data is not byte-identical, and the same data exported
// as CSV or as .sql has to come out the same, because he moved between the two
// formats himself.
import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/models.dart';
import 'import_draft.dart';

/// One import, as the app remembers it.
class ImportBatch {
  final String id;
  final String source;
  final String fingerprint;
  final DateTime importedAt;
  final int rowCount;
  final String fileName;

  const ImportBatch({
    required this.id,
    required this.source,
    required this.fingerprint,
    required this.importedAt,
    required this.rowCount,
    this.fileName = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'source': source,
        'fingerprint': fingerprint,
        'imported_at': importedAt.toIso8601String(),
        'row_count': rowCount,
        'file_name': fileName,
      };

  static ImportBatch fromMap(Map<String, dynamic> m) => ImportBatch(
        id: (m['id'] as String?) ?? '',
        source: (m['source'] as String?) ?? '',
        fingerprint: (m['fingerprint'] as String?) ?? '',
        importedAt:
            DateTime.tryParse((m['imported_at'] as String?) ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0),
        rowCount: (m['row_count'] as num?)?.toInt() ?? 0,
        fileName: (m['file_name'] as String?) ?? '',
      );
}

String _digest(String text) => sha256.convert(utf8.encode(text)).toString();

/// The identity of an import: everything the draft would write, canonicalised.
///
/// Two drafts with the same lines produce the same fingerprint whatever file
/// they came from. A line's own generated ids are not in it - they differ on
/// every run - and neither is anything the user typed in the review screen, so
/// a batch is the same batch even if he re-imports it after fixing a mapping
/// (that is a replacement, not a new batch).
String draftFingerprint(ImportDraft draft) {
  final rows = <String>[];
  for (final line in draft.included) {
    rows.add([
      line.date.toIso8601String(),
      line.type,
      line.amount.toStringAsFixed(2),
      line.accountName.trim().toLowerCase(),
      // Not the category: he can map a kept name onto one of ours in the
      // review screen, and that is the same file imported once, not a new
      // import. Only whether the line is a balance movement is kept, because
      // that changes what gets written.
      line.isBalanceEdit ? 'balance' : '',
      line.title.trim(),
      line.note.trim(),
      line.transferPairId ?? '',
    ].join('\u0001'));
  }
  rows.sort();
  return _digest('cashew\u0000${rows.length}\u0000${rows.join('\u0002')}');
}

/// A row's own content, for telling an untouched row from one he has edited.
String rowFingerprint(AppTransaction t) => _digest([
      t.date.toIso8601String(),
      t.type,
      t.amount.toStringAsFixed(2),
      t.accountId,
      t.categoryId,
      t.description,
      t.note,
      t.currency,
      t.transferGroupId ?? '',
      t.feeGroupId ?? '',
    ].join('\u0001'));
