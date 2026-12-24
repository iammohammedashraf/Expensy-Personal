// lib/widgets/import_batch_sheet.dart
// The question an import has to ask before it writes anything: this file, or
// these rows, are already in the ledger - what do you want done about it?
//
// It asks; it never decides. Both cases lead back here with the choice made by
// the user, and the caller acts on it.
import 'package:flutter/material.dart';

import '../import/import_batch_service.dart';
import '../import/import_batches.dart';
import '../l10n/app_localizations.dart';
import '../theme/ember.dart';
import '../utils/numerals.dart';

/// What the user chose.
enum ImportBatchChoice { cancel, adopt, replace }

/// Asks about a file that was already imported (case B: the ledger has the
/// stamps). Returns [ImportBatchChoice.cancel] when dismissed.
Future<ImportBatchChoice> showAlreadyImportedSheet(
  BuildContext context, {
  required ImportBatch batch,
  required int editedRows,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final choice = await showModalBottomSheet<ImportBatchChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Ember.surface,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.cashew_alreadyImportedTitle,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Ember.text)),
              const SizedBox(height: 8),
              Text(
                l10n.cashew_alreadyImportedBody(
                    batch.rowCount, Numerals.count(batch.rowCount)),
                style: const TextStyle(fontSize: 12, color: Ember.muted),
              ),
              const SizedBox(height: 6),
              // Which import, and when: with the category out of the file's
              // fingerprint, a re-export after he recategorised in Cashew
              // hashes the same as the first file, so the sheet has to name
              // the batch he is about to replace instead of leaving him to
              // guess whether this is the same import.
              Text(
                '${l10n.cashew_importedOn} '
                '${emberDateLong(batch.importedAt, Localizations.localeOf(context).languageCode)}'
                '${batch.fileName.isEmpty ? '' : ' · ${batch.fileName}'}',
                style: const TextStyle(fontSize: 12, color: Ember.muted),
              ),
              if (editedRows > 0) ...[
                const SizedBox(height: 6),
                Text(
                    l10n.cashew_batchEditedRows(
                        editedRows, Numerals.count(editedRows)),
                    style: const TextStyle(fontSize: 12, color: Ember.accentSoft)),
              ],
              const SizedBox(height: 16),
              _choiceButton(
                label: l10n.cashew_replace,
                filled: true,
                onTap: () => Navigator.pop(ctx, ImportBatchChoice.replace),
              ),
              const SizedBox(height: 8),
              _choiceButton(
                label: l10n.cashew_cancel,
                filled: false,
                onTap: () => Navigator.pop(ctx, ImportBatchChoice.cancel),
              ),
            ]),
      ),
    ),
  );
  return choice ?? ImportBatchChoice.cancel;
}

/// Asks about rows already in the ledger that match this file (case A: the
/// ledger has no stamps, which is where his 131 import left it).
Future<ImportBatchChoice> showAdoptionSheet(
  BuildContext context, {
  required AdoptionScan scan,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final choice = await showModalBottomSheet<ImportBatchChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Ember.surface,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.cashew_batchFoundTitle,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Ember.text)),
              const SizedBox(height: 8),
              Text(l10n.cashew_batchFoundBody,
                  style: const TextStyle(fontSize: 12, color: Ember.muted)),
              const SizedBox(height: 10),
              _countRow(l10n.cashew_batchIdentical, scan.identical.length),
              _countRow(l10n.cashew_batchOtherCategory, scan.categoryDiffers.length),
              _countRow(l10n.cashew_batchOtherAmount, scan.amountDiffers.length),
              const SizedBox(height: 16),
              _choiceButton(
                label: l10n.cashew_adopt,
                filled: true,
                onTap: () => Navigator.pop(ctx, ImportBatchChoice.adopt),
              ),
              const SizedBox(height: 8),
              _choiceButton(
                label: l10n.cashew_replace,
                filled: false,
                onTap: () => Navigator.pop(ctx, ImportBatchChoice.replace),
              ),
              const SizedBox(height: 8),
              _choiceButton(
                label: l10n.cashew_cancel,
                filled: false,
                onTap: () => Navigator.pop(ctx, ImportBatchChoice.cancel),
              ),
            ]),
      ),
    ),
  );
  return choice ?? ImportBatchChoice.cancel;
}

Widget _countRow(String label, int count) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Ember.muted)),
        Text(Numerals.count(count),
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: Ember.text)),
      ]),
    );

Widget _choiceButton({
  required String label,
  required bool filled,
  required VoidCallback onTap,
}) =>
    SizedBox(
      width: double.infinity,
      height: 44,
      child: filled
          ? FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Ember.surfaceAlt,
                foregroundColor: Ember.text,
                side: const BorderSide(color: Ember.lineStrong),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
              ),
              onPressed: onTap,
              child: Text(label),
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Ember.text,
                side: const BorderSide(color: Ember.line),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
              ),
              onPressed: onTap,
              child: Text(label),
            ),
    );
