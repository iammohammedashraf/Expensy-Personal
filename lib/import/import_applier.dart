// lib/import/import_applier.dart
// Writes an approved draft into the ledger, in one transaction: the accounts
// that do not exist yet, the lines the user left in, and the balance each
// account gains from them. Nothing outside the draft is touched.
import 'package:uuid/uuid.dart';

import '../database/db_helper.dart';
import '../models/models.dart';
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
        // A correction moves the balance and writes no transaction, which is
        // what the app's own Balance changes log records.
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
      newTransactions.add(AppTransaction(
        id: uuid.v4(),
        type: line.type,
        amount: amount,
        description: description,
        accountId: accountId,
        categoryId: line.categoryId!,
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

    if (newTransactions.isEmpty && newAccounts.isEmpty) {
      return const CashewImportResult(0, 0);
    }

    await DBHelper.batchImportExternal(
      newAccounts: newAccounts,
      newCategories: const [],
      newTransactions: newTransactions,
      accountBalanceDeltas: deltas,
    );

    return CashewImportResult(newTransactions.length, newAccounts.length);
  }
}
