// lib/import/import_applier.dart
// Writes an approved draft into the ledger, in one transaction: the accounts
// that do not exist yet, the lines the user left in, and the balance each
// account gains from them. Nothing outside the draft is touched.
import 'package:uuid/uuid.dart';

import '../database/db_helper.dart';
import '../models/models.dart';
import 'import_batches.dart';
import 'import_draft.dart';

class CashewImportResult {
  final int transactions;
  final int accountsCreated;
  const CashewImportResult(this.transactions, this.accountsCreated);
}

class CashewImportApplier {
  static const _palette = <int>[
    0xFF1E88E5, 0xFF43A047, 0xFFE53935, 0xFF8E24AA,
    0xFFFB8C00, 0xFF00897B, 0xFF3949AB, 0xFF6D4C41,
  ];

  /// Applies [draft] and returns what was written.
  ///
  /// A line whose account the user unticked is left out; a line with no
  /// category is refused rather than filed somewhere plausible, so a wrong
  /// filing cannot happen by omission.
  static Future<CashewImportResult> apply({
    required ImportDraft draft,
    required List<Account> existingAccounts,
    required String batchId,
    List<AppCategory> existingCategories = const <AppCategory>[],
  }) async {
    const uuid = Uuid();
    final accountsByName = {
      for (final a in existingAccounts) a.name.toLowerCase(): a,
    };
    final newAccounts = <Account>[];
    final accountIdByFile = <String, String>{};
    final accountById = <String, Account>{
      for (final a in existingAccounts) a.id: a,
    };

    for (final draftAccount in draft.accounts) {
      if (!draftAccount.include) continue;
      final existing = accountsByName[draftAccount.name.toLowerCase()];
      if (existing != null) {
        accountIdByFile[draftAccount.name] = existing.id;
        continue;
      }
      final account = Account(
        id: uuid.v4(),
        name: draftAccount.name,
        type: 'bank',
        balance: 0,
        currency: draftAccount.currency,
        colorValue: _palette[(existingAccounts.length + newAccounts.length) %
            _palette.length],
        orderIndex: existingAccounts.length + newAccounts.length,
      );
      newAccounts.add(account);
      accountById[account.id] = account;
      accountsByName[account.name.toLowerCase()] = account;
      accountIdByFile[draftAccount.name] = account.id;
    }

    // A category the file named and we could not map is created with that
    // name, unchanged: it is his data, in the file's own language, and the app
    // leaves it alone because it is not one of the seeded names.
    final newCategories = <AppCategory>[];
    final idByPending = <String, String>{};
    final categoryByName = <String, String>{
      for (final c in existingCategories) normalizeForMatch(c.name): c.id,
    };
    // Parents before subcategories, so a kept subcategory can be nested under
    // a parent this same import is creating: the file's tree keeps its shape,
    // and a subcategory does not arrive as a loose root.
    // A parent the file named is only created while something still hangs
    // under it: if he has mapped every child onto his own categories, the
    // parent has no lines and no children, and creating it would leave an
    // empty category in his tree that nothing asked for.
    bool hasKeptChild(DraftCategory parent) => draft.keptCategories.any((c) =>
        c.foreignSubName.isNotEmpty &&
        c.type == parent.type &&
        normalizeForMatch(c.foreignName) == normalizeForMatch(parent.foreignName));
    final keptOrdered = <DraftCategory>[
      ...draft.keptCategories.where(
          (c) => c.foreignSubName.isEmpty && (c.lineCount > 0 || hasKeptChild(c))),
      ...draft.keptCategories.where((c) => c.foreignSubName.isNotEmpty),
    ];
    for (final kept in keptOrdered) {
      final id = uuid.v4();
      idByPending[kept.pendingId] = id;
      DraftCategory? keptParent;
      if (kept.foreignSubName.isNotEmpty) {
        for (final c in draft.keptCategories) {
          if (c.foreignSubName.isNotEmpty || c.type != kept.type) continue;
          if (normalizeForMatch(c.foreignName) ==
              normalizeForMatch(kept.foreignName)) {
            keptParent = c;
            break;
          }
        }
      }
      final parentId = kept.foreignSubName.isEmpty
          ? null
          : (keptParent != null
              ? idByPending[keptParent.pendingId]
              : (kept.parentMappedId ??
                  categoryByName[normalizeForMatch(kept.foreignName)]));
      newCategories.add(AppCategory(
        id: id,
        name: kept.foreignSubName.isEmpty ? kept.foreignName : kept.foreignSubName,
        type: kept.type,
        colorValue: _palette[(existingCategories.length + newCategories.length) %
            _palette.length],
        orderIndex: existingCategories.length + newCategories.length,
        parentId: parentId,
      ));
    }

    final newTransactions = <AppTransaction>[];
    final deltas = <String, double>{};

    // Transfer halves are written as a pair, so the group id is shared.
    final transferGroupByPair = <String, String>{};

    for (final line in draft.included) {
      final accountId = accountIdByFile[line.accountName];
      if (accountId == null) continue; // its account was unticked
      final amount = line.amount;
      final isIncome = line.type == 'income';

      if (line.isBalanceEdit) {
        // A balance correction is a row of its own, the same shape the app
        // writes when he edits a balance by hand (type 'correction', filed
        // under deposit or withdraw): the ledger shows it, and a batch removal
        // can reverse it per row. The balance itself moves once, through the
        // delta below.
        newTransactions.add(AppTransaction(
          id: uuid.v4(),
          type: 'correction',
          amount: amount,
          description: '',
          accountId: accountId,
          categoryId: isIncome ? 'sys_deposit' : 'sys_withdraw',
          date: line.date,
          note: '',
        ));
        deltas[accountId] =
            (deltas[accountId] ?? 0) + (isIncome ? amount : -amount);
        continue;
      }

      String? transferGroupId;
      String description;
      if (line.transferPairId != null) {
        transferGroupId =
            transferGroupByPair.putIfAbsent(line.transferPairId!, () => uuid.v4());
        description = isIncome ? 'Transfer in' : 'Transfer out';
      } else {
        description = line.title.trim().isNotEmpty
            ? line.title.trim()
            : (line.note.trim().isNotEmpty ? line.note.trim() : line.row.categoryName);
      }

      final account = accountById[accountId]!;
      final resolvedCategoryId = line.categoryId!.startsWith(kNewCategoryPrefix)
          ? idByPending[line.categoryId]
          : line.categoryId;
      // Nothing is written without a category it can point at, and nothing is
      // dropped in silence either: a line whose category this draft cannot
      // resolve is a defect in the draft, not a row to lose quietly.
      if (resolvedCategoryId == null) {
        throw StateError('import line ${line.index} has a category id that '
            'this import does not create: ${line.categoryId}');
      }
      // When the caller told us what the ledger holds, the id has to be one of
      // them: a stale id would file the row under a category that no longer
      // exists. A caller that passed no categories at all is a test building a
      // draft by hand, and is not second-guessed.
      final known = existingCategories.isEmpty ||
          existingCategories.any((c) => c.id == resolvedCategoryId) ||
          newCategories.any((c) => c.id == resolvedCategoryId) ||
          resolvedCategoryId.startsWith('sys_');
      if (!known) {
        throw StateError('import line ${line.index} points at category '
            '$resolvedCategoryId, which is not in the ledger');
      }
      newTransactions.add(AppTransaction(
        id: uuid.v4(),
        type: line.type,
        amount: amount,
        description: description,
        accountId: accountId,
        categoryId: resolvedCategoryId,
        date: line.date,
        note: line.note,
        currency: line.currency.isEmpty ||
                line.currency == account.currency
            ? ''
            : line.row.currency,
        transferGroupId: transferGroupId,
      ));
      deltas[accountId] =
          (deltas[accountId] ?? 0) + (isIncome ? amount : -amount);
    }

    // A transfer's fee belongs to the transfer, not to a row of its own: it is
    // written as an expense linked to the outgoing leg by its fee group, which
    // is how the app already folds a fee under its transfer.
    for (final line in draft.included) {
      if (line.transferFee <= 0 || line.transferPairId == null) continue;
      final accountId = accountIdByFile[line.accountName];
      if (accountId == null) continue;
      final group = transferGroupByPair[line.transferPairId!];
      final parent = newTransactions
          .where((t) =>
              t.transferGroupId == group && t.type == 'expense')
          .firstOrNull;
      if (parent == null) continue;
      newTransactions.add(AppTransaction(
        id: uuid.v4(),
        type: 'expense',
        amount: line.transferFee,
        description: '',
        accountId: accountId,
        categoryId: 'sys_transfer_fee',
        date: line.date,
        note: '',
        feeGroupId: 'xfee:${parent.id}',
      ));
      deltas[accountId] = (deltas[accountId] ?? 0) - line.transferFee;
    }

    // Every row carries the batch that wrote it and its own content hash, so a
    // second import can recognise this one and a removal can tell his edits
    // from what the import wrote.
    for (var i = 0; i < newTransactions.length; i++) {
      final t = newTransactions[i];
      newTransactions[i] = t.copyWith(
        importBatchId: batchId,
        importRowHash: rowFingerprint(t),
      );
    }

    if (newTransactions.isEmpty && newAccounts.isEmpty) {
      return const CashewImportResult(0, 0);
    }

    await DBHelper.batchImportExternal(
      newAccounts: newAccounts,
      newCategories: newCategories,
      newTransactions: newTransactions,
      accountBalanceDeltas: deltas,
    );

    return CashewImportResult(newTransactions.length, newAccounts.length);
  }
}
