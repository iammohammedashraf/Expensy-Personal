// lib/database/app_database.dart
import '../widgets/shared_widgets.dart' show kCategoryIconOptions;
import 'cashew_categories.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite show getDatabasesPath;
import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../import/import_batches.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Applied to every raw connection at open, in the app and in the
/// Workmanager auto-pay isolate, before drift runs any migration: WAL lets a
/// reader proceed while the other side writes, and busy_timeout makes a
/// blocked writer wait instead of failing with "database is locked"
/// (SqliteException code 5).
///
/// Top-level and capture-free on purpose: drift sends it across isolates.
@visibleForTesting
void configureExpensyRawDb(dynamic rawDb) {
  rawDb.execute('PRAGMA busy_timeout = 5000;');
  rawDb.execute('PRAGMA journal_mode = WAL;');
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await sqflite.getDatabasesPath();
    final file = File(p.join(dbFolder, 'expensy.db'));
    return NativeDatabase.createInBackground(file, setup: configureExpensyRawDb);
  });
}

@DriftDatabase(tables: [
  Accounts,
  Categories,
  Transactions,
  RecurringPayments,
  Wishlist,
  AssetItems,
  NetWorthSnapshots,
  LendedPeople,
  TrashItems,
  LendedMoneyTable,
  Assets,
  Budgets,
  RecurringHistory,
  SavingsGoals,
  SavingsContributions,
  Loans,
  LoanPayments,
  TransactionPresets,
  TransactionSplits,
  TransactionAccountSplits,
  Certificates,
  Gam3yas,
  Gam3yaPayments,
  LendedPayments,
  BalanceEdits,
  BillShares,
  ActivityLog,
  BankMessages,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  static AppDatabase? _instance;
  static AppDatabase get instance => _instance ??= AppDatabase();

  @visibleForTesting
  static void setInstanceForTesting(AppDatabase? db) {
    _instance = db;
  }

  // 49 is the bank reader's schema, already on main; this branch is 50's
  // successor, so it takes 51.
  static const int currentSchemaVersion = 52;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _ensureImportSchema();
          await customStatement(
              'CREATE UNIQUE INDEX IF NOT EXISTS idx_nws_date ON net_worth_snapshots(date);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_rh_recurring_id ON recurring_history(recurring_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_lp_loan_id ON loan_payments(loan_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_ts_transaction_id ON transaction_splits(transaction_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tp_order_index ON transaction_presets(order_index);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tx_date ON transactions(date DESC);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tx_account ON transactions(account_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tx_category ON transactions(category_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_cat_parent ON categories(parent_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_be_account ON balance_edits(account_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_bs_transaction_id ON bill_shares(transaction_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_activity_at ON activity_log(at DESC);');
          await _insertDefaultCategories();
        },
        onUpgrade: (m, from, to) async {
          if (from < 47) await _ensureImportSchema();
          if (from < 21) {
            await m.createTable(transactionPresets);
            await m.createTable(transactionSplits);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_ts_transaction_id ON transaction_splits(transaction_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tp_order_index ON transaction_presets(order_index);');
          }
          if (from < 22) {
            await m.addColumn(budgets, budgets.allowRollover);
          }
          if (from < 23) {
            await m.addColumn(wishlist, wishlist.goalId);
            await m.addColumn(savingsGoals, savingsGoals.wishlistItemId);
          }
          if (from < 24) {
            await m.addColumn(accounts, accounts.dontLinkToCard);
          }
          if (from < 25) {
            await m.addColumn(recurringPayments, recurringPayments.autoPayEnabled);
            await m.addColumn(recurringPayments, recurringPayments.autoPayTime);
          }
          if (from < 26) {
            await m.createTable(certificates);
            await m.addColumn(transactions, transactions.transferGroupId);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_date ON transactions(date DESC);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_account ON transactions(account_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_category ON transactions(category_id);');
          }
          if (from < 27) {
            await m.addColumn(certificates, certificates.reminderEarlyEnabled);
          }
          if (from < 28) {
            await m.addColumn(transactions, transactions.paidViaAccountId);
            await m.addColumn(transactions, transactions.certificateId);
            await m.addColumn(lendedMoneyTable, lendedMoneyTable.currency);
            await runDataMigrationDataFixes();
          }
          if (from < 29) {
            await m.addColumn(categories, categories.parentId);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_cat_parent ON categories(parent_id);');
            await _insertSystemCategories();
            await _repairTransferCategories();
            await _repairOrphanSubcategories();
          }
          if (from < 30) {
            await _syncRecurringProgressFromHistory();
          }
          if (from < 31) {
            await m.addColumn(recurringPayments, recurringPayments.toAccountId);
            await m.addColumn(recurringPayments, recurringPayments.toAmount);
            await m.addColumn(transactionPresets, transactionPresets.toAccountId);
            await m.addColumn(transactionPresets, transactionPresets.toAmount);
          }
          if (from < 32) {
            await m.createTable(gam3yas);
            await m.addColumn(savingsGoals, savingsGoals.monthlyTarget);
          }
          if (from < 34) {
            await m.addColumn(transactions, transactions.feeGroupId);
            await m.addColumn(accounts, accounts.walletPhone);
            await m.addColumn(accounts, accounts.savingsTarget);
            await m.addColumn(accounts, accounts.savingsYield);
            await m.addColumn(accounts, accounts.savingsLockUntil);
            await m.addColumn(loans, loans.interestMode);
            await m.addColumn(loans, loans.interestFixed);
            await m.addColumn(loans, loans.interestTiming);
            await m.addColumn(gam3yas, gam3yas.memberCount);
            await m.addColumn(gam3yas, gam3yas.adminFee);
            await m.addColumn(gam3yas, gam3yas.frequency);
            await m.addColumn(gam3yas, gam3yas.reminderEnabled);
            await m.addColumn(gam3yas, gam3yas.reminderDay);
            await m.addColumn(gam3yas, gam3yas.reminderTime);
            await m.addColumn(gam3yas, gam3yas.autoPay);
            await m.createTable(gam3yaPayments);
          }
          if (from < 33) {
            await m.createTable(lendedPayments);
            await m.addColumn(lendedMoneyTable, lendedMoneyTable.paidAmount);
          }
          if (from < 35) {
            await m.createTable(transactionAccountSplits);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tas_transaction_id ON transaction_account_splits(transaction_id);');
          }
          if (from < 37) {
            await m.createTable(trashItems);
          }
          // Only when lended_payments already exists: a from < 33 upgrade
          // creates it above with every current column.
          if (from < 38 && from >= 33) {
            await m.addColumn(lendedPayments, lendedPayments.accountId);
            await m.addColumn(lendedPayments, lendedPayments.noTransaction);
          }
          if (from < 36) {
            final cols = await customSelect('PRAGMA table_info(lended_people)').get();
            if (!cols.any((c) => c.data['name'] == 'folder')) {
              await m.addColumn(lendedPeople, lendedPeople.folder);
            }
          }
          // Only an existing gam3yas table needs the column: an upgrade from
          // before 32 creates the table above with every current column.
          if (from < 39 && from >= 32) {
            await m.addColumn(gam3yas, gam3yas.turnMonthSet);
          }
          if (from < 40) {
            await m.createTable(balanceEdits);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_be_account ON balance_edits(account_id);');
          }
          if (from < 52) {
            // An instalment plan keeps its own interest now: a rate on what is
            // financed, or a fixed amount financed the same way. Additive only
            // - two nullable columns, nothing rewritten, and every plan
            // written before this build reads exactly as it did.
            final cols = await customSelect(
                'PRAGMA table_info(recurring_payments)').get();
            if (cols.isNotEmpty &&
                !cols.any((c) => c.data['name'] == 'interest_type')) {
              await m.addColumn(
                  recurringPayments, recurringPayments.interestType);
            }
            if (cols.isNotEmpty &&
                !cols.any((c) => c.data['name'] == 'interest_value')) {
              await m.addColumn(
                  recurringPayments, recurringPayments.interestValue);
            }
            if (cols.isNotEmpty &&
                !cols.any((c) => c.data['name'] == 'extra_fee_amount')) {
              await m.addColumn(
                  recurringPayments, recurringPayments.extraFeeAmount);
            }
            if (cols.isNotEmpty &&
                !cols.any((c) => c.data['name'] == 'advance_fee_amount')) {
              await m.addColumn(
                  recurringPayments, recurringPayments.advanceFeeAmount);
            }
            if (cols.isNotEmpty && !cols.any((c) => c.data['name'] == 'price')) {
              await m.addColumn(recurringPayments, recurringPayments.price);
            }
          }
          if (from < 51) {
            // Which instalment a payment settled, so a payment made in one
            // month for another month's instalment stops marking the wrong
            // month paid. 49 is the bank reader's schema and 50 is the number
            // this branch would have taken if the reader had landed second;
            // both are below this block so neither can skip it.
            final cols = await customSelect('PRAGMA table_info(loan_payments)').get();
            if (cols.isNotEmpty) {
              // Guarded one column at a time: a crash between the two used to
              // leave origin permanently missing, because the guard keyed on
              // settled_month and that would already exist.
              if (!cols.any((c) => c.data['name'] == 'settled_month')) {
                await m.addColumn(loanPayments, loanPayments.settledMonth);
              }
              if (!cols.any((c) => c.data['name'] == 'origin')) {
                await m.addColumn(loanPayments, loanPayments.origin);
              }
              // Both of these touch the table too, so they sit inside the same
              // guard as the columns rather than behind a second check that
              // can drift from it. An upgrade from before the table existed
              // has an empty column list, and the UPDATE used to run anyway
              // and throw "no such table: loan_payments".
              //
              // Rows written before the month was recorded: their date is the
              // best statement of which month they answered - and it is the
              // *only* one, because the old code keyed a settled month off the
              // payment's date too. So this is inherited, not correct: a
              // February instalment paid on 25 January derives January here,
              // exactly as the old build read it. Nothing in the stored data
              // distinguishes the two, so it cannot be reconstructed better.
              await customStatement(
                  "UPDATE loan_payments SET settled_month = substr(date, 1, 7) "
                  "WHERE settled_month IS NULL AND date IS NOT NULL");
              // Settles recorded before this build moved the account and left
              // no row behind them, so the ledger could not explain itself and
              // deleting one credited the account a second time.
              await backfillSettledLendPayments();
            }
          }
          if (from < 43) {
            // The plan a payment came from, so the row can carry a chip
            // without the description carrying "(recurring)".
            final cols =
                await customSelect('PRAGMA table_info(transactions)').get();
            if (cols.isNotEmpty &&
                !cols.any((c) => c.data['name'] == 'recurring_id')) {
              await m.addColumn(transactions, transactions.recurringId);
            }
            await _migrateRecurringSuffixOutOfDescriptions();
          }
          if (from < 42) {
            final cols =
                await customSelect('PRAGMA table_info(categories)').get();
            if (cols.isNotEmpty &&
                !cols.any((c) => c.data['name'] == 'name_ar')) {
              await m.addColumn(categories, categories.nameAr);
            }
          }
          if (from < 41) {
            // Checked rather than assumed: a database rebuilt by a test or
            // half-upgraded can already carry the column, and adding it twice
            // would fail the whole upgrade.
            final cols =
                await customSelect('PRAGMA table_info(accounts)').get();
            // A fixture that builds a partial database has no accounts table
            // at all; nothing to add and nothing to fill there.
            if (cols.isNotEmpty) {
              if (!cols.any((c) => c.data['name'] == 'set_aside')) {
                await m.addColumn(accounts, accounts.setAside);
              }
              // A savings account was already money he set aside. Reading it
              // as spendable for one launch would move 10,000 into the figure
              // he can spend, so the column is filled in as the type implies.
              await customStatement(
                  "UPDATE accounts SET set_aside = 1 WHERE type = 'savings';");
            }
          }

          if (from < 45) {
            // Guarded: a database rebuilt from the current DDL already has the
            // column, and adding it twice is a hard error.
            final exists = await customSelect(
                    "SELECT 1 FROM sqlite_master WHERE type='table' AND name='transactions'")
                .get();
            if (exists.isNotEmpty) {
              final cols =
                  await customSelect('PRAGMA table_info(transactions)').get();
              final has = cols.any((c) => c.data['name'] == 'settled');
              if (!has) await m.addColumn(transactions, transactions.settled);
            }
          }
          if (from < 46) {
            final cols =
                await customSelect('PRAGMA table_info(balance_edits)').get();
            if (cols.isNotEmpty &&
                !cols.any((c) => c.data['name'] == 'transaction_id')) {
              await m.addColumn(balanceEdits, balanceEdits.transactionId);
            }
            await linkBalanceEditsToCorrections();
          }
          if (from < 44) {
            await m.createTable(billShares);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_bs_transaction_id ON bill_shares(transaction_id);');
          }
          if (from < 48) {
            // One bump for three rounds, in one migration: the categories
            // repair, then the activity log, then the preset columns.
            //
            // The same category can arrive twice: once from the app's own
            // seed, once from a row an import or an older backup wrote with
            // the same English name under an id of its own. They are one
            // category, so they are merged into one - the row the most
            // entries point at.
            await repairDuplicateCategories();
            // A row that came in without an Arabic name is given the one the
            // app knows for that name - but only on a database that already
            // had the column. One coming from before 42 never carried Arabic
            // names at all: there the column arrives empty on purpose and the
            // English name is shown, so naming those rows would put a
            // translation on a category that never had one.
            if (from >= 42) await fillCategoryArabicNames();
            await m.createTable(activityLog);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_activity_at ON activity_log(at DESC);');
            // A template remembers how it was used: whether it fixes the amount
            // or asks for it, and when it was last tapped. Guarded, because a
            // fixture or a half-built database can carry the table already, or
            // not at all, and an upgrade must not fail over that.
            if (await _hasTable('transaction_presets')) {
              if (!await _hasColumn('transaction_presets', 'amount_mode')) {
                await m.addColumn(
                    transactionPresets, transactionPresets.amountMode);
              }
              if (!await _hasColumn('transaction_presets', 'last_used_at')) {
                await m.addColumn(
                    transactionPresets, transactionPresets.lastUsedAt);
              }
            }
          }
          if (from < 49) {
            // The bank reader: one row per message the bank sent, with the
            // parse kept beside the raw text, and the statement figure the
            // card page reads with where it came from.
            if (!await _hasTable('bank_messages')) {
              await m.createTable(bankMessages);
              await customStatement(
                  'CREATE INDEX IF NOT EXISTS idx_bm_state ON bank_messages(state);');
            }
            if (await _hasTable('accounts')) {
              for (final col in const [
                'statement_amount',
                'statement_amount_date',
                'statement_amount_source',
              ]) {
                if (!await _hasColumn('accounts', col)) {
                  await customStatement(
                      'ALTER TABLE accounts ADD COLUMN $col '
                      '${col == 'statement_amount' ? 'REAL' : 'TEXT'}');
                }
              }
            }
          }
        },
        beforeOpen: (details) async {
          try {
            await customStatement('PRAGMA foreign_keys = ON;');
          } catch (e) {
            debugPrint('PRAGMA foreign_keys enable error: $e');
          }
          // WAL and busy_timeout are set in the connection setup hook
          // (_openConnection) so they are active before migration runs.
        },
      );

  /// Links the hand edits that already wrote a row to that row, once, on the
  /// upgrade that adds the column. Only a unique match is taken: two edits of
  /// the same amount on the same account on the same day leave both unlinked,
  /// because an unlinked row is honest and a wrongly linked one sends him to
  /// someone else's edit.
  @visibleForTesting
  Future<void> linkBalanceEditsToCorrections() async {
    final edits = await customSelect(
      "SELECT id, account_id, delta, created_at FROM balance_edits "
      "WHERE transaction_id IS NULL AND source = 'edit'",
    ).get();
    for (final e in edits) {
      final accountId = e.data['account_id'] as String;
      final delta = (e.data['delta'] as num).toDouble();
      final created = (e.data['created_at'] as String?) ?? '';
      if (created.length < 10) continue;
      final day = created.substring(0, 10);
      final matches = await customSelect(
        "SELECT id FROM transactions WHERE type = 'correction' "
        "AND account_id = ? AND ABS(amount - ?) < 0.005 "
        "AND substr(date, 1, 10) = ? AND category_id = ? "
        "AND id NOT IN (SELECT transaction_id FROM balance_edits "
        "WHERE transaction_id IS NOT NULL)",
        variables: [
          Variable<String>(accountId),
          Variable<double>(delta.abs()),
          Variable<String>(day),
          Variable<String>(delta > 0 ? 'sys_deposit' : 'sys_withdraw'),
        ],
      ).get();
      if (matches.length != 1) continue;
      await customUpdate(
        'UPDATE balance_edits SET transaction_id = ? WHERE id = ?',
        variables: [
          Variable<String>(matches.first.data['id'] as String),
          Variable<String>(e.data['id'] as String),
        ],
      );
    }
  }

  /// Makes sure the system categories exist (older installs may lack the
  /// newer neutral-flow ones).
  Future<void> ensureSystemCategories() async {
    await _insertSystemCategories();
    await _migrateToCashewCategories();
    // Contributions recorded before this build landed in whatever category
    // was last used. Re-file them by source.
    try {
      await customStatement(
          "UPDATE transactions SET category_id = 'cw_fin_gam3ya' "
          "WHERE id IN (SELECT transaction_id FROM gam3ya_payments "
          "WHERE transaction_id IS NOT NULL)");
    } catch (_) {}
  }

  Future<void> _insertSystemCategories() async {
    // One list, shared with the localization, so a system category can never
    // be seeded with a name the Arabic screen has never heard of.
    for (final c in kSystemCategories) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: c.id,
          name: c.name,
          nameAr: Value(c.nameAr),
          type: c.type,
          colorValue: c.color,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  Future<void> _insertDefaultCategories() async {
    // Names and Arabic names both live here: a row seeded without its Arabic
    // name reads in Latin on an Arabic screen, and the transfer category was
    // seeded that way.
    const systemCats = [
      (
        'sys_transfer',
        'Transfers between accounts',
        'تحويل بين الحسابات',
        'transfer',
        0xFF4CAF50
      ),
      ('sys_investment', 'Investment', 'استثمار', 'investment', 0xFF2196F3),
      ('sys_transfer_fee', 'Transfer fee', 'رسوم تحويل', 'expense', 0xFF8E6E53),
    ];
    for (final c in systemCats) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: c.$1,
          name: c.$2,
          nameAr: Value(c.$3),
          type: c.$4,
          colorValue: c.$5,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
    await _insertCashewCategories();
  }

  static int _iconIndex(String label) {
    final i = kCategoryIconOptions.indexWhere((o) => o.label == label);
    return i < 0 ? 0 : i + 1; // stored 1-based, 0 = auto
  }

  Future<void> _insertCashewCategories() async {
    var order = 0;
    for (final c in kCashewCategories) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: c.id,
          name: c.name,
          nameAr: Value(c.nameAr),
          type: c.type,
          colorValue: c.color,
          iconCodePoint: Value(_iconIndex(c.icon)),
          orderIndex: Value(order++),
          parentId: Value(c.parent),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  /// One-time move from the upstream default categories to the Cashew tree.
  /// Rows used by data are merged into their Cashew equivalent (transactions,
  /// recurring, budgets, presets, splits), so nothing is orphaned.
  Future<void> _migrateToCashewCategories() async {
    // Any Cashew category means the migration already ran. Checking only
    // 'cw_food' re-seeded all 54 defaults when the user deleted that one.
    final existing = await customSelect(
      "SELECT id FROM categories WHERE id LIKE 'cw!_%' ESCAPE '!' LIMIT 1",
    ).get();
    if (existing.isNotEmpty) return;
    await _insertCashewCategories();
    for (final e in kLegacyCategoryMap.entries) {
      for (final t in const [
        'transactions',
        'recurring_payments',
        'budgets',
        'transaction_presets',
        'transaction_splits'
      ]) {
        try {
          await customStatement(
              'UPDATE OR IGNORE $t SET category_id = ? WHERE category_id = ?',
              [e.value, e.key]);
        } catch (_) {}
      }
      await customStatement(
          'UPDATE categories SET parent_id = ? WHERE parent_id = ?',
          [e.value, e.key]);
      await customStatement('DELETE FROM categories WHERE id = ?', [e.key]);
    }
  }

  // ── Generic Map Helpers ───────────────────────────────────────────────────
  /// Gives every lend that was settled before payments were recorded the row
  /// the old Settle button never wrote.
  ///
  /// That button credited the entry account by exactly what was still
  /// outstanding and left no history, so an entry marked settled with no
  /// payment rows is one whose account was credited once already. Writing the
  /// same amount as a payment is an exact reconstruction: the ledger now
  /// explains the balance, deleting the entry reverses the history instead of
  /// crediting it again, and the reconcile preview stops reporting drift.
  ///
  /// Idempotent: entries that already have rows are left alone, which is why
  /// it is safe to run on every upgrade into this schema.
  Future<int> backfillSettledLendPayments() async {
    final settled = await customSelect(
        'SELECT * FROM lended_money WHERE is_settled = 1').get();
    var written = 0;
    for (final row in settled) {
      final id = row.data['id'] as String;
      final existing = await customSelect(
          'SELECT COUNT(*) AS c FROM lended_payments WHERE lended_id = ?',
          variables: [Variable<String>(id)]).getSingle();
      if (((existing.data['c'] as num?) ?? 0) > 0) continue;
      final amount = ((row.data['amount'] as num?) ?? 0).toDouble();
      final paid = ((row.data['paid_amount'] as num?) ?? 0).toDouble();
      final rest = amount - paid;
      if (rest <= 0.005) continue;
      final accountId = row.data['account_id'] as String?;
      final date = (row.data['due_date'] as String?) ??
          (row.data['date'] as String?) ??
          DateTime.now().toIso8601String();
      await insertMap('lended_payments', {
        'id': 'lp_settled_$id',
        'lended_id': id,
        'amount': rest,
        // No account on the entry means the old settle moved nothing.
        'account_id': accountId,
        'no_transaction': accountId == null ? 1 : 0,
        'date': date,
        'notes': '',
        'created_at': DateTime.now().toIso8601String(),
      });
      written++;
    }
    return written;
  }

  Future<void> insertMap(String table, Map<String, dynamic> map) async {
    final tableInfo = allTables.firstWhereOrNull((t) => t.actualTableName == table);
    final validCols = tableInfo?.$columns.map((c) => c.$name).toSet();
    final filteredEntries = map.entries
        .where((e) => validCols == null || validCols.contains(e.key))
        .toList();
    if (filteredEntries.isEmpty) return;

    final keys = filteredEntries.map((e) => e.key).toList();
    final placeholders = List.filled(keys.length, '?').join(', ');
    final cols = keys.join(', ');
    final sql = 'INSERT OR REPLACE INTO $table ($cols) VALUES ($placeholders)';
    final values = filteredEntries.map((e) => Variable<Object>(e.value)).toList();
    await customInsert(sql, variables: values);
  }

  Future<void> updateMap(
      String table, Map<String, dynamic> map, String idCol, String idVal) async {
    final keys = map.keys.where((k) => k != idCol).toList();
    final setClause = keys.map((k) => '$k = ?').join(', ');
    final sql = 'UPDATE $table SET $setClause WHERE $idCol = ?';
    final values = [
      ...keys.map((k) => Variable<Object>(map[k])),
      Variable<String>(idVal)
    ];
    await customUpdate(sql, variables: values);
  }

  Future<void> deleteRow(String table, String idCol, String idVal) async {
    await customUpdate('DELETE FROM $table WHERE $idCol = ?',
        variables: [Variable<String>(idVal)]);
  }

  // ── Accounts ─────────────────────────────────────────────────────────────
  Future<List<Account>> getAccounts() async {
    final rows = await customSelect(
        'SELECT * FROM accounts ORDER BY order_index ASC').get();
    return rows.map((r) => Account.fromMap(r.data)).toList();
  }

  Future<void> insertAccount(Account a) async => insertMap('accounts', a.toMap());

  /// Saves an account's fields and, when the balance moves, writes the
  /// balance change in the same transaction as the move.
  ///
  /// [balanceSource] names why the balance moved: `edit` for the account and
  /// card editors, `gold` for a repricing. The old and new balance are read
  /// from the row itself, so a save that does not move the balance writes no
  /// row, and a gold account (whose balance [applyBalanceDelta] refuses to
  /// touch) records only the change the caller actually made.
  Future<void> updateAccount(Account a,
      {double? balanceDelta,
      String balanceSource = 'edit',
      String? balanceNote,
      String? balanceTransactionId}) async {
    // Gold repricing moves the price, not his money, so it never carries a row
    // even if a caller passes one.
    if (balanceSource == 'gold') balanceTransactionId = null;
    await transaction(() async {
      final before = await _storedBalance(a.id);
      if (balanceDelta == null) {
        await updateMap('accounts', a.toMap(), 'id', a.id);
      } else {
        final metaMap = Map<String, dynamic>.from(a.toMap())..remove('balance');
        await updateMap('accounts', metaMap, 'id', a.id);
        if (balanceDelta != 0) {
          await applyBalanceDelta(a.id, balanceDelta);
        }
      }
      final after = await _storedBalance(a.id);
      if (before != null && after != null) {
        await _insertBalanceEdit(
          accountId: a.id,
          oldBalance: before,
          newBalance: after,
          source: balanceSource,
          note: balanceNote,
          transactionId: balanceTransactionId,
        );
      }
    });
  }

  /// The account's stored balance, or null when the row is gone.
  Future<double?> _storedBalance(String accountId) async {
    final rows = await customSelect(
      'SELECT balance FROM accounts WHERE id = ?',
      variables: [Variable<String>(accountId)],
    ).get();
    if (rows.isEmpty) return null;
    return (rows.first.data['balance'] as num?)?.toDouble();
  }

  /// Writes one balance change. Called inside the transaction that moves the
  /// balance, never on its own. A change below half a piastre is not a change.
  Future<void> _insertBalanceEdit({
    required String accountId,
    required double oldBalance,
    required double newBalance,
    required String source,
    String? note,
    String? transactionId,
    DateTime? at,
  }) async {
    final delta = newBalance - oldBalance;
    if (delta.abs() < 0.0000005) return;
    await into(balanceEdits).insert(BalanceEditsCompanion.insert(
      id: const Uuid().v4(),
      accountId: accountId,
      oldBalance: oldBalance,
      newBalance: newBalance,
      delta: delta,
      source: source,
      note: Value(note),
      transactionId: Value(transactionId),
      createdAt: (at ?? DateTime.now()).toIso8601String(),
    ));
  }

  /// Applies a balance change the user made outside a transaction (the card's
  /// reconcile action) and records it in the same transaction. No transaction
  /// row is written: this is a balance correction, not spending.
  Future<void> applyManualBalanceDelta(String accountId, double delta,
      {required String source, String? note, String? transactionId}) async {
    if (delta == 0) return;
    await transaction(() async {
      final before = await _storedBalance(accountId);
      await applyBalanceDelta(accountId, delta);
      final after = await _storedBalance(accountId);
      if (before != null && after != null) {
        await _insertBalanceEdit(
          accountId: accountId,
          oldBalance: before,
          newBalance: after,
          source: source,
          note: note,
          transactionId: transactionId,
        );
      }
    });
  }

  /// Every recorded balance change, newest first, optionally for one account.
  /// Puts a recorded edit back exactly as it was. Used by the undo of a
  /// deleted correction: the entry comes back, so the record of it must too.
  Future<void> restoreBalanceEdit(BalanceEdit e) async {
    await customInsert(
      'INSERT OR REPLACE INTO balance_edits '
      '(id, account_id, old_balance, new_balance, delta, source, note, '
      'transaction_id, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable<String>(e.id),
        Variable<String>(e.accountId),
        Variable<double>(e.oldBalance),
        Variable<double>(e.newBalance),
        Variable<double>(e.delta),
        Variable<String>(e.source.key),
        Variable<String>(e.note),
        Variable<String>(e.transactionId),
        Variable<String>(e.createdAt.toIso8601String()),
      ],
    );
  }

  Future<List<BalanceEdit>> getBalanceEdits({String? accountId}) async {
    final rows = await customSelect(
      accountId == null
          ? 'SELECT * FROM balance_edits ORDER BY created_at DESC'
          : 'SELECT * FROM balance_edits WHERE account_id = ? '
              'ORDER BY created_at DESC',
      variables: accountId == null
          ? const []
          : [Variable<String>(accountId)],
    ).get();
    return rows.map((r) => BalanceEdit.fromMap(r.data)).toList();
  }

  Future<void> updateAccountOrder(List<String> accountIds) async {
    await transaction(() async {
      for (int i = 0; i < accountIds.length; i++) {
        await customUpdate(
          'UPDATE accounts SET order_index = ? WHERE id = ?',
          variables: [Variable<int>(i), Variable<String>(accountIds[i])],
        );
      }
    });
  }

  // ── Categories ───────────────────────────────────────────────────────────
  Future<List<AppCategory>> getCategories() async {
    final rows = await customSelect(
        'SELECT * FROM categories ORDER BY order_index ASC').get();
    return rows.map((r) => AppCategory.fromMap(r.data)).toList();
  }

  Future<void> insertCategory(AppCategory c) async =>
      insertMap('categories', c.toMap());

  Future<void> updateCategory(AppCategory c) async =>
      updateMap('categories', c.toMap(), 'id', c.id);

  /// How many rows are filed under a category. A category in use cannot be
  /// deleted without saying where its rows go.
  Future<int> categoryUsageCount(String id) async {
    var total = 0;
    for (final spec in const [
      ['transactions', 'category_id'],
      ['recurring_payments', 'category_id'],
      ['budgets', 'category_id'],
      ['transaction_presets', 'category_id'],
      ['transaction_splits', 'category_id'],
    ]) {
      try {
        final row = await customSelect(
          'SELECT COUNT(*) AS n FROM ${spec[0]} WHERE ${spec[1]} = ?',
          variables: [Variable<String>(id)],
        ).getSingle();
        total += row.data['n'] as int? ?? 0;
      } catch (_) {}
    }
    return total;
  }

  /// Deletes [id] and files everything that pointed at it under
  /// [replacementId], in one transaction, so no row is ever left pointing at a
  /// category that is gone. Subcategories are promoted to root, as before.
  Future<void> deleteCategoryReplacing(
          String id, String replacementId) =>
      transaction(() async {
        if (id == replacementId) {
          throw ArgumentError('A category cannot replace itself');
        }
        for (final spec in const [
          ['transactions', 'category_id'],
          ['recurring_payments', 'category_id'],
          ['budgets', 'category_id'],
          ['transaction_presets', 'category_id'],
          ['transaction_splits', 'category_id'],
        ]) {
          await customUpdate(
            'UPDATE ${spec[0]} SET ${spec[1]} = ? WHERE ${spec[1]} = ?',
            variables: [Variable<String>(replacementId), Variable<String>(id)],
          );
        }
        await customUpdate(
          'UPDATE categories SET parent_id = NULL WHERE parent_id = ?',
          variables: [Variable<String>(id)],
        );
        await deleteRow('categories', 'id', id);
      });

  Future<void> deleteCategory(String id) => transaction(() async {
        // Promote any child subcategories to root before deleting parent.
        await customUpdate(
          'UPDATE categories SET parent_id = NULL WHERE parent_id = ?',
          variables: [Variable<String>(id)],
        );
        await deleteRow('categories', 'id', id);
      });

  Future<void> updateCategoryOrder(List<String> orderedIds) =>
      transaction(() async {
        for (int i = 0; i < orderedIds.length; i++) {
          await customUpdate(
            'UPDATE categories SET order_index = ? WHERE id = ?',
            variables: [Variable<int>(i), Variable<String>(orderedIds[i])],
          );
        }
      });

  Future<void> batchImportExternal({
    required List<Account> newAccounts,
    required List<AppCategory> newCategories,
    required List<AppTransaction> newTransactions,
    required Map<String, double> accountBalanceDeltas,
  }) =>
      transaction(() async {
        for (final acc in newAccounts) {
          await insertMap('accounts', acc.toMap());
        }
        for (final cat in newCategories) {
          await insertMap('categories', cat.toMap());
        }
        for (final tx in newTransactions) {
          await insertMap('transactions', tx.toMap());
          // The stamp columns are not in the Drift table definition, so
          // insertMap's column filter drops them; they are written here.
          if (tx.importBatchId != null || tx.importRowHash != null) {
            await customUpdate(
              'UPDATE transactions SET import_batch_id = ?, '
              'import_row_hash = ? WHERE id = ?',
              variables: [
                Variable<String>(tx.importBatchId ?? ''),
                Variable<String>(tx.importRowHash ?? ''),
                Variable<String>(tx.id),
              ],
            );
          }
        }
        for (final entry in accountBalanceDeltas.entries) {
          if (entry.value != 0) {
            await applyBalanceDelta(entry.key, entry.value);
          }
        }
      });

  // ── Transactions ─────────────────────────────────────────────────────────
  Future<List<AppTransaction>> getTransactions({int? limit, int offset = 0}) async {
    String query = 'SELECT * FROM transactions ORDER BY date DESC';
    if (limit != null) {
      query += ' LIMIT $limit OFFSET $offset';
    } else if (offset > 0) {
      query += ' LIMIT -1 OFFSET $offset';
    }
    final rows = await customSelect(query).get();
    return rows.map((r) => AppTransaction.fromMap(r.data)).toList();
  }

  Future<List<AppTransaction>> getTransactionsForAccount(String accountId,
      {int? limit, int offset = 0}) async {
    String query = 'SELECT * FROM transactions WHERE account_id = ? ORDER BY date DESC';
    if (limit != null) {
      query += ' LIMIT $limit OFFSET $offset';
    } else if (offset > 0) {
      query += ' LIMIT -1 OFFSET $offset';
    }
    final rows = await customSelect(query,
        variables: [Variable<String>(accountId)]).get();
    return rows.map((r) => AppTransaction.fromMap(r.data)).toList();
  }

  Future<void> insertTransaction(AppTransaction t) async =>
      insertMap('transactions', t.toMap());

  Future<void> applyTransactionWithBalance(
      AppTransaction t, double balanceDelta) async {
    await transaction(() async {
      await insertTransaction(t);
      if (balanceDelta != 0) {
        await customUpdate(
          "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
          variables: [
            Variable<double>(balanceDelta),
            Variable<String>(t.accountId),
          ],
          updates: {accounts},
        );
      }
    });
  }

  Future<void> updateTransaction(AppTransaction t) async =>
      updateMap('transactions', t.toMap(), 'id', t.id);

  Future<void> deleteTransaction(String id) async {
    await transaction(() async {
      // A bill's other people go with the bill, before it. Their link is the
      // bill's own id and that column takes no empty value, so blanking the
      // link is not an option: a share cannot outlive the entry it was filed
      // under. Trying to blank it made every bill that has other people's
      // parts impossible to delete - the statement raised a NOT NULL
      // constraint and the whole delete rolled back. The money those parts
      // brought in is reversed by the caller before it gets here.
      // gam3ya_payments is deliberately left alone: its row is not a
      // bystander, it is the payment itself, and the provider's two-way sync
      // deletes it (and un-marks the circle's month) right after this call.
      await customUpdate(
          'DELETE FROM bill_shares WHERE transaction_id = ?',
          variables: [Variable<String>(id)]);
      // A hand edit's log row names the entry it wrote, so the entry going
      // takes the log row with it: deleting the correction is the undo, and
      // the tile must not go on claiming an edit that no longer holds.
      await customUpdate('DELETE FROM balance_edits WHERE transaction_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate(
          'DELETE FROM transaction_splits WHERE transaction_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate(
          'DELETE FROM transaction_account_splits WHERE transaction_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM transactions WHERE id = ?',
          variables: [Variable<String>(id)]);
    });
  }

  Future<void> applyBalanceDelta(String accountId, double delta) async {
    if (delta == 0) return;
    await customUpdate(
      "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
      variables: [
        Variable<double>(delta),
        Variable<String>(accountId),
      ],
      updates: {accounts},
    );
  }

  Future<void> applyTransactionEdit({
    required AppTransaction updated,
    required String oldAccountId,
    required double oldDelta,
    required String newAccountId,
    required double newDelta,
  }) async {
    await transaction(() async {
      await updateTransaction(updated);
      if (oldAccountId == newAccountId) {
        final netDelta = oldDelta + newDelta;
        if (netDelta != 0) {
          await applyBalanceDelta(oldAccountId, netDelta);
        }
      } else {
        if (oldDelta != 0) {
          await applyBalanceDelta(oldAccountId, oldDelta);
        }
        if (newDelta != 0) {
          await applyBalanceDelta(newAccountId, newDelta);
        }
      }
    });
  }

  /// A loan payment edit as one step.
  ///
  /// The old debit comes back, the new one goes out and the row is written
  /// inside one transaction. Before this, the two deltas and the row were three
  /// writes with nothing between them, so a throw in the second or the third
  /// left the account holding the reversal and not the new debit - money out of
  /// nowhere, on a row that still said what it said before.
  Future<void> applyLoanPaymentEdit({
    required LoanPayment updated,
    required String? oldAccountId,
    required double oldDelta,
    required String? newAccountId,
    required double newDelta,
  }) async {
    await transaction(() async {
      // One account takes the net in a single write, the way a transaction
      // edit does: two writes on one row would be two chances to fail.
      if (oldAccountId != null &&
          newAccountId != null &&
          oldAccountId == newAccountId) {
        final net = oldDelta + newDelta;
        if (net != 0) await applyBalanceDelta(oldAccountId, net);
      } else {
        if (oldAccountId != null && oldDelta != 0) {
          await applyBalanceDelta(oldAccountId, oldDelta);
        }
        if (newAccountId != null && newDelta != 0) {
          await applyBalanceDelta(newAccountId, newDelta);
        }
      }
      await updateLoanPayment(updated);
    });
  }

  Future<void> applyUpdateTransactionWithBalance(
      AppTransaction t, double balanceDelta) async {
    await transaction(() async {
      await updateTransaction(t);
      if (balanceDelta != 0) {
        await applyBalanceDelta(t.accountId, balanceDelta);
      }
    });
  }

  Future<void> applyDeleteTransactionWithBalance(
      String id, String accountId, double balanceDelta) async {
    await transaction(() async {
      await deleteTransaction(id);
      if (balanceDelta != 0) {
        await customUpdate(
          "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
          variables: [
            Variable<double>(balanceDelta),
            Variable<String>(accountId),
          ],
          updates: {accounts},
        );
      }
    });
  }

  Future<void> applyTransferWithBalances(
    AppTransaction outTx,
    AppTransaction inTx,
    double fromAccountDelta,
    double toAccountDelta,
  ) async {
    await transaction(() async {
      await insertTransaction(outTx);
      await insertTransaction(inTx);
      if (fromAccountDelta != 0) {
        await customUpdate(
          "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
          variables: [
            Variable<double>(fromAccountDelta),
            Variable<String>(outTx.accountId),
          ],
          updates: {accounts},
        );
      }
      if (toAccountDelta != 0) {
        await customUpdate(
          "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
          variables: [
            Variable<double>(toAccountDelta),
            Variable<String>(inTx.accountId),
          ],
          updates: {accounts},
        );
      }
    });
  }

  Future<void> deleteAccountCascade(String accountId) async {
    await transaction(() async {
      // Everything that must go with the account: its own transactions,
      // the other legs of its transfers, fee rows attached to any of
      // them, and account-split parts naming it. Leaving any of these
      // orphans rows that point at a deleted account.
      final doomed = <String>{};
      final groups = <String>{};
      final own = await customSelect(
        'SELECT id, transfer_group_id FROM transactions WHERE account_id = ? OR paid_via_account_id = ?',
        variables: [Variable<String>(accountId), Variable<String>(accountId)],
      ).get();
      for (final r in own) {
        doomed.add(r.read<String>('id'));
        final g = r.readNullable<String>('transfer_group_id');
        if (g != null && g.isNotEmpty) groups.add(g);
      }
      for (final g in groups) {
        final legs = await customSelect(
          'SELECT id FROM transactions WHERE transfer_group_id = ?',
          variables: [Variable<String>(g)],
        ).get();
        doomed.addAll(legs.map((x) => x.read<String>('id')));
      }
      for (final id in List.of(doomed)) {
        final fees = await customSelect(
          'SELECT id FROM transactions WHERE fee_group_id = ?',
          variables: [Variable<String>('xfee:$id')],
        ).get();
        doomed.addAll(fees.map((x) => x.read<String>('id')));
      }
      for (final g in groups) {
        final fees = await customSelect(
          'SELECT id FROM transactions WHERE fee_group_id = ?',
          variables: [Variable<String>(g)],
        ).get();
        doomed.addAll(fees.map((x) => x.read<String>('id')));
      }

      for (final id in doomed) {
        // A bill's other people named this entry, so they go with it, before
        // the entry does.
        await customUpdate(
          'DELETE FROM bill_shares WHERE transaction_id = ?',
          variables: [Variable<String>(id)],
        );
        await customUpdate(
          'DELETE FROM transaction_splits WHERE transaction_id = ?',
          variables: [Variable<String>(id)],
        );
        await customUpdate(
          'DELETE FROM transaction_account_splits WHERE transaction_id = ?',
          variables: [Variable<String>(id)],
        );
        await customUpdate(
          'DELETE FROM transactions WHERE id = ?',
          variables: [Variable<String>(id)],
        );
      }
      // Split parts on surviving transactions that named this account.
      await customUpdate(
        'DELETE FROM transaction_account_splits WHERE account_id = ?',
        variables: [Variable<String>(accountId)],
      );
      // Every other record that named the account. A link that can be empty
      // is emptied; a record that is only an audit of this account goes with
      // it; a template pointing at a gone account is worthless.
      for (final spec in const [
        ['loans', 'account_id'],
        ['loans', 'transfer_account_id'],
        ['lended_money', 'account_id'],
        ['lended_payments', 'account_id'],
        ['bill_shares', 'account_id'],
        ['gam3ya_payments', 'account_id'],
        ['recurring_payments', 'to_account_id'],
        ['accounts', 'linked_account_id'],
      ]) {
        await customUpdate(
          'UPDATE ${spec[0]} SET ${spec[1]} = NULL WHERE ${spec[1]} = ?',
          variables: [Variable<String>(accountId)],
        );
      }
      for (final spec in const [
        ['balance_edits', 'account_id'],
        ['transaction_presets', 'account_id'],
      ]) {
        await customUpdate(
          'DELETE FROM ${spec[0]} WHERE ${spec[1]} = ?',
          variables: [Variable<String>(accountId)],
        );
      }
      await customUpdate(
        'DELETE FROM accounts WHERE id = ?',
        variables: [Variable<String>(accountId)],
      );
    });
  }

  Future<void> restoreAccountSnapshot(
    Account account,
    List<AppTransaction> transactions,
    List<TransactionSplit> splits,
  ) async {
    await transaction(() async {
      await insertAccount(account);
      for (final t in transactions) {
        await insertTransaction(t);
      }
      for (final s in splits) {
        await insertMap('transaction_splits', s.toMap());
      }
    });
  }

  // ── Certificates ──────────────────────────────────────────────────────────
  Future<List<Certificate>> getCertificates() async {
    final rows = await customSelect(
        'SELECT * FROM certificates ORDER BY start_date DESC').get();
    return rows.map((r) => Certificate.fromMap(r.data)).toList();
  }

  Future<void> insertCertificate(Certificate c) async =>
      insertMap('certificates', c.toMap());

  Future<void> updateCertificate(Certificate c) async =>
      updateMap('certificates', c.toMap(), 'id', c.id);

  Future<void> deleteCertificate(String id) async =>
      deleteRow('certificates', 'id', id);

  // ── Recurring Payments ───────────────────────────────────────────────────
  Future<List<RecurringPayment>> getRecurring() async {
    final rows = await customSelect(
        'SELECT * FROM recurring_payments ORDER BY start_date ASC').get();
    return rows.map((r) => RecurringPayment.fromMap(r.data)).toList();
  }

  Future<void> insertRecurring(RecurringPayment r) async =>
      insertMap('recurring_payments', r.toMap());

  Future<void> updateRecurring(RecurringPayment r) async =>
      updateMap('recurring_payments', r.toMap(), 'id', r.id);

  /// Deletes the plan and the history that names it. History first: a row
  /// that points at the plan must not outlive it, and the order is the one a
  /// declared constraint would require.
  Future<void> deleteRecurring(String id) async {
    await transaction(() async {
      await customUpdate('DELETE FROM recurring_history WHERE recurring_id = ?',
          variables: [Variable<String>(id)]);
      await deleteRow('recurring_payments', 'id', id);
    });
  }

  // ── Wishlist ─────────────────────────────────────────────────────────────
  Future<List<WishlistItem>> getWishlist() async {
    final rows = await customSelect(
        'SELECT * FROM wishlist ORDER BY created_at DESC').get();
    return rows.map((r) => WishlistItem.fromMap(r.data)).toList();
  }

  Future<void> insertWishlist(WishlistItem w) async =>
      insertMap('wishlist', w.toMap());

  Future<void> updateWishlist(WishlistItem w) async =>
      updateMap('wishlist', w.toMap(), 'id', w.id);

  Future<void> deleteWishlist(String id) async =>
      deleteRow('wishlist', 'id', id);

  // ── Trash ────────────────────────────────────────────────────────────────
  Future<List<TrashEntry>> getTrash() async {
    final rows = await customSelect(
        'SELECT * FROM trash_items ORDER BY deleted_at DESC').get();
    return rows.map((r) => TrashEntry.fromMap(r.data)).toList();
  }

  Future<void> insertTrash(TrashEntry t) async =>
      insertMap('trash_items', t.toMap());

  Future<void> deleteTrash(String id) async => customUpdate(
      'DELETE FROM trash_items WHERE id = ?',
      variables: [Variable<String>(id)]);

  Future<void> clearTrash() async => customUpdate('DELETE FROM trash_items');

  // ── Activity log ─────────────────────────────────────────────────────────
  /// Everything kept, newest first. The caller passes the cut-off so the
  /// 24-hour window is one rule in one place rather than a literal here.
  Future<List<ActivityEntry>> getActivitySince(DateTime since) async {
    final rows = await customSelect(
      'SELECT * FROM activity_log WHERE at >= ? ORDER BY at DESC',
      variables: [Variable<String>(since.toIso8601String())],
    ).get();
    return rows.map((r) => ActivityEntry.fromMap(r.data)).toList();
  }

  /// Writes one row and prunes anything older than [keepFrom] in the same
  /// statement pair: the table never grows past the window, and no background
  /// job is needed to keep it that way.
  Future<void> insertActivity(ActivityEntry e, DateTime keepFrom) async {
    await customUpdate(
      'DELETE FROM activity_log WHERE at < ?',
      variables: [Variable<String>(keepFrom.toIso8601String())],
    );
    await insertMap('activity_log', e.toMap());
  }

  /// Drops what has aged out of the window. Runs on open as well as on every
  /// write, so a phone left alone for days comes back to an empty log.
  Future<void> pruneActivity(DateTime keepFrom) async => customUpdate(
      'DELETE FROM activity_log WHERE at < ?',
      variables: [Variable<String>(keepFrom.toIso8601String())]);

  Future<void> clearActivity() async =>
      customUpdate('DELETE FROM activity_log');

  // ── Lended People ────────────────────────────────────────────────────────
  Future<List<LendedPerson>> getLendedPeople() async {
    final rows = await customSelect(
        'SELECT * FROM lended_people ORDER BY created_at ASC').get();
    return rows.map((r) => LendedPerson.fromMap(r.data)).toList();
  }

  Future<void> insertLendedPerson(LendedPerson p) async =>
      insertMap('lended_people', p.toMap());

  Future<void> updateLendedPerson(LendedPerson p) async =>
      updateMap('lended_people', p.toMap(), 'id', p.id);

  /// Deletes a person with everything filed against them, in one transaction
  /// and in the only order that never leaves a row pointing at something that
  /// is already gone: the bill lines lose their links, then the payments, then
  /// the lend records, then the person.
  Future<void> deleteLendedPerson(String id) async {
    await transaction(() async {
      await _clearBillShareLinksForPerson(id);
      await customUpdate(
          'DELETE FROM lended_payments WHERE lended_id IN (SELECT id FROM lended_money WHERE person_id = ?)',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM lended_money WHERE person_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM lended_people WHERE id = ?',
          variables: [Variable<String>(id)]);
    });
  }

  /// The bills that named [personId], or named money they owed, keep their
  /// line and the name typed on it and lose the link. Run before the lend
  /// records are deleted, so the lookup still finds them.
  Future<void> _clearBillShareLinksForPerson(String personId) async {
    await customUpdate(
        'UPDATE bill_shares SET person_id = NULL '
        'WHERE person_id = ? OR lended_id IN '
        '(SELECT id FROM lended_money WHERE person_id = ?)',
        variables: [Variable<String>(personId), Variable<String>(personId)]);
    await customUpdate('UPDATE bill_shares SET lended_id = NULL '
        'WHERE lended_id IN (SELECT id FROM lended_money WHERE person_id = ?)',
        variables: [Variable<String>(personId)]);
  }

  // ── Bill shares ──────────────────────────────────────────────────────────
  /// Every line on one bill, oldest first: who else was in it and what became
  /// of their part.
  Future<List<BillShare>> getBillSharesFor(String transactionId) async {
    final rows = await customSelect(
        'SELECT * FROM bill_shares WHERE transaction_id = ? ORDER BY created_at, id',
        variables: [Variable<String>(transactionId)]).get();
    return rows.map((r) => BillShare.fromMap(r.data)).toList();
  }

  Future<List<BillShare>> getAllBillShares() async {
    final rows =
        await customSelect('SELECT * FROM bill_shares ORDER BY created_at, id')
            .get();
    return rows.map((r) => BillShare.fromMap(r.data)).toList();
  }

  Future<void> insertBillShare(BillShare s) async =>
      insertMap('bill_shares', s.toMap());

  Future<void> deleteBillSharesFor(String transactionId) async =>
      customUpdate('DELETE FROM bill_shares WHERE transaction_id = ?',
          variables: [Variable<String>(transactionId)]);

  // ── Lended Money ─────────────────────────────────────────────────────────
  Future<List<LendedMoney>> getLended() async {
    final rows = await customSelect(
        'SELECT * FROM lended_money ORDER BY date DESC').get();
    return rows.map((r) => LendedMoney.fromMap(r.data)).toList();
  }

  Future<List<LendedMoney>> getLendedForPerson(String personId) async {
    final rows = await customSelect(
        'SELECT * FROM lended_money WHERE person_id = ? ORDER BY date DESC',
        variables: [Variable<String>(personId)]).get();
    return rows.map((r) => LendedMoney.fromMap(r.data)).toList();
  }

  Future<void> insertLended(LendedMoney l) async =>
      insertMap('lended_money', l.toMap());

  Future<void> updateLended(LendedMoney l) async =>
      updateMap('lended_money', l.toMap(), 'id', l.id);

  /// Deletes one lend/borrow record and the payments against it. The bill
  /// line that named it loses its link first, then the payments, then the
  /// record: nothing is left pointing at a row that is already gone.
  Future<void> deleteLended(String id) async {
    await transaction(() async {
      await customUpdate('UPDATE bill_shares SET lended_id = NULL WHERE lended_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM lended_payments WHERE lended_id = ?',
          variables: [Variable<String>(id)]);
      await deleteRow('lended_money', 'id', id);
    });
  }

  Future<void> deleteLendedForPerson(String personId) async {
    await transaction(() async {
      await _clearBillShareLinksForPerson(personId);
      await customUpdate(
          'DELETE FROM lended_payments WHERE lended_id IN (SELECT id FROM lended_money WHERE person_id = ?)',
          variables: [Variable<String>(personId)]);
      await customUpdate('DELETE FROM lended_money WHERE person_id = ?',
          variables: [Variable<String>(personId)]);
    });
  }

  // ── Assets ───────────────────────────────────────────────────────────────
  Future<List<AssetItem>> getAssets() async {
    final rows =
        await customSelect('SELECT * FROM assets ORDER BY created_at ASC').get();
    return rows.map((r) => AssetItem.fromMap(r.data)).toList();
  }

  Future<void> insertAsset(AssetItem a) async => insertMap('assets', a.toMap());

  Future<void> updateAsset(AssetItem a) async =>
      updateMap('assets', a.toMap(), 'id', a.id);

  Future<void> deleteAsset(String id) async => deleteRow('assets', 'id', id);

  // ── Budgets ──────────────────────────────────────────────────────────────
  Future<List<Budget>> getBudgets() async {
    final rows =
        await customSelect('SELECT * FROM budgets ORDER BY created_at ASC').get();
    return rows.map((r) => Budget.fromMap(r.data)).toList();
  }

  Future<void> insertBudget(Budget b) async => insertMap('budgets', b.toMap());

  Future<void> updateBudget(Budget b) async =>
      updateMap('budgets', b.toMap(), 'id', b.id);

  Future<void> deleteBudget(String id) async => deleteRow('budgets', 'id', id);

  // ── Savings Goals ────────────────────────────────────────────────────────
  Future<List<SavingsGoal>> getSavingsGoals() async {
    final rows = await customSelect(
        'SELECT * FROM savings_goals ORDER BY created_at ASC').get();
    return rows.map((r) => SavingsGoal.fromMap(r.data)).toList();
  }

  Future<void> insertSavingsGoal(SavingsGoal g) async =>
      insertMap('savings_goals', g.toMap());

  Future<void> updateSavingsGoal(SavingsGoal g) async =>
      updateMap('savings_goals', g.toMap(), 'id', g.id);

  Future<void> deleteSavingsGoal(String id) async {
    await transaction(() async {
      await customUpdate(
          'DELETE FROM savings_contributions WHERE goal_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM savings_goals WHERE id = ?',
          variables: [Variable<String>(id)]);
    });
  }

  // ── Savings Contributions ────────────────────────────────────────────────
  Future<List<SavingsContribution>> getSavingsContributionsFor(
      String goalId) async {
    final rows = await customSelect(
        'SELECT * FROM savings_contributions WHERE goal_id = ? ORDER BY date DESC',
        variables: [Variable<String>(goalId)]).get();
    return rows.map((r) => SavingsContribution.fromMap(r.data)).toList();
  }

  Future<List<SavingsContribution>> getAllSavingsContributions() async {
    final rows = await customSelect(
        'SELECT * FROM savings_contributions ORDER BY date DESC').get();
    return rows.map((r) => SavingsContribution.fromMap(r.data)).toList();
  }

  Future<void> insertSavingsContribution(SavingsContribution c) async =>
      insertMap('savings_contributions', c.toMap());

  Future<void> deleteSavingsContribution(String id) async =>
      deleteRow('savings_contributions', 'id', id);

  // ── Recurring History ────────────────────────────────────────────────────
  Future<List<RecurringHistoryEntry>> getRecurringHistory(
      String recurringId) async {
    final rows = await customSelect(
        'SELECT * FROM recurring_history WHERE recurring_id = ? ORDER BY date DESC',
        variables: [Variable<String>(recurringId)]).get();
    return rows.map((r) => RecurringHistoryEntry.fromMap(r.data)).toList();
  }

  Future<List<RecurringHistoryEntry>> getAllRecurringHistory() async {
    final rows = await customSelect(
        'SELECT * FROM recurring_history ORDER BY date DESC').get();
    return rows.map((r) => RecurringHistoryEntry.fromMap(r.data)).toList();
  }

  Future<int> getRecurringHistoryCount() async {
    final rows =
        await customSelect('SELECT COUNT(*) AS c FROM recurring_history').get();
    return (rows.first.data['c'] as int?) ?? 0;
  }

  Future<void> insertRecurringHistory(RecurringHistoryEntry e) async =>
      insertMap('recurring_history', e.toMap());

  Future<void> updateRecurringHistoryEntry(
          String id, String action, DateTime date) async =>
      customUpdate(
          'UPDATE recurring_history SET action = ?, date = ? WHERE id = ?',
          variables: [
            Variable<String>(action),
            Variable<String>(date.toIso8601String()),
            Variable<String>(id)
          ]);

  Future<void> deleteRecurringHistoryEntry(String id) async =>
      customUpdate('DELETE FROM recurring_history WHERE id = ?',
          variables: [Variable<String>(id)]);

  Future<void> deleteRecurringHistoryFor(String recurringId) async =>
      customUpdate('DELETE FROM recurring_history WHERE recurring_id = ?',
          variables: [Variable<String>(recurringId)]);

  // ── Loans ────────────────────────────────────────────────────────────────
  Future<List<Gam3ya>> getGam3yas() async {
    final rows = await customSelect(
            'SELECT * FROM gam3yas ORDER BY created_at ASC')
        .get();
    return rows.map((r) => Gam3ya.fromMap(r.data)).toList();
  }

  Future<void> insertGam3ya(Gam3ya g) async => insertMap('gam3yas', g.toMap());

  Future<void> updateGam3ya(Gam3ya g) async =>
      updateMap('gam3yas', g.toMap(), 'id', g.id);

  /// Deletes the circle and the contributions recorded against it. The
  /// payments go first: they name the circle, and deleting the circle while
  /// they still pointed at it would fail the moment that link is enforced.
  Future<void> deleteGam3ya(String id) async {
    await transaction(() async {
      await customStatement(
          'DELETE FROM gam3ya_payments WHERE gam3ya_id = ?', [id]);
      await customStatement('DELETE FROM gam3yas WHERE id = ?', [id]);
    });
  }

  // ── Gam3ya payments (tracked contributions, two-way linked to txs) ─────
  Future<List<Gam3yaPaymentRecord>> getGam3yaPayments() async {
    final rows = await customSelect(
            'SELECT * FROM gam3ya_payments ORDER BY date ASC')
        .get();
    return rows.map((r) => Gam3yaPaymentRecord.fromMap(r.data)).toList();
  }

  Future<void> insertGam3yaPayment(Gam3yaPaymentRecord p) async =>
      insertMap('gam3ya_payments', p.toMap());

  Future<void> deleteGam3yaPayment(String id) async {
    await customStatement('DELETE FROM gam3ya_payments WHERE id = ?', [id]);
  }

  /// Removes payment rows whose linked transaction was deleted. Returns the
  /// removed rows so an undo can restore them.
  Future<List<Gam3yaPaymentRecord>> deleteGam3yaPaymentsByTransaction(
      String transactionId) async {
    final rows = await customSelect(
            'SELECT * FROM gam3ya_payments WHERE transaction_id = ?',
            variables: [Variable.withString(transactionId)])
        .get();
    final found = rows.map((r) => Gam3yaPaymentRecord.fromMap(r.data)).toList();
    if (found.isNotEmpty) {
      await customStatement(
          'DELETE FROM gam3ya_payments WHERE transaction_id = ?',
          [transactionId]);
    }
    return found;
  }

  // ── Lended payments (partial payments against a lend/borrow entry) ───────
  Future<List<LendedPayment>> getLendedPayments() async {
    final rows = await customSelect(
            'SELECT * FROM lended_payments ORDER BY date ASC')
        .get();
    return rows.map((r) => LendedPayment.fromMap(r.data)).toList();
  }

  Future<void> insertLendedPayment(LendedPayment p) async =>
      insertMap('lended_payments', p.toMap());

  Future<void> deleteLendedPayment(String id) async {
    await customStatement('DELETE FROM lended_payments WHERE id = ?', [id]);
  }

  Future<void> deleteLendedPaymentsFor(String lendedId) async {
    await customStatement(
        'DELETE FROM lended_payments WHERE lended_id = ?', [lendedId]);
  }

  Future<List<Loan>> getLoans() async {
    final rows =
        await customSelect('SELECT * FROM loans ORDER BY created_at ASC').get();
    return rows.map((r) => Loan.fromMap(r.data)).toList();
  }

  Future<void> insertLoan(Loan l) async => insertMap('loans', l.toMap());

  Future<void> updateLoan(Loan l) async =>
      updateMap('loans', l.toMap(), 'id', l.id);

  Future<void> deleteLoan(String id) async {
    await transaction(() async {
      await customUpdate('DELETE FROM loan_payments WHERE loan_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM loans WHERE id = ?',
          variables: [Variable<String>(id)]);
    });
  }

  // ── Loan Payments ────────────────────────────────────────────────────────
  Future<List<LoanPayment>> getLoanPayments(String loanId) async {
    final rows = await customSelect(
        'SELECT * FROM loan_payments WHERE loan_id = ? ORDER BY date DESC',
        variables: [Variable<String>(loanId)]).get();
    return rows.map((r) => LoanPayment.fromMap(r.data)).toList();
  }

  Future<List<LoanPayment>> getAllLoanPayments() async {
    final rows = await customSelect(
        'SELECT * FROM loan_payments ORDER BY date DESC').get();
    return rows.map((r) => LoanPayment.fromMap(r.data)).toList();
  }

  Future<void> insertLoanPayment(LoanPayment p) async =>
      insertMap('loan_payments', p.toMap());

  Future<void> updateLoanPayment(LoanPayment p) async =>
      updateMap('loan_payments', p.toMap(), 'id', p.id);

  Future<void> deleteLoanPayment(String id) async =>
      deleteRow('loan_payments', 'id', id);

  Future<void> deleteLoanPaymentsFor(String loanId) async =>
      deleteRow('loan_payments', 'loan_id', loanId);

  // ── Transaction Presets ──────────────────────────────────────────────────
  Future<List<TransactionPreset>> getPresets() async {
    final rows = await customSelect(
        'SELECT * FROM transaction_presets ORDER BY order_index ASC, created_at DESC').get();
    return rows.map((r) => TransactionPreset.fromMap(r.data)).toList();
  }

  Future<void> insertPreset(TransactionPreset p) async =>
      insertMap('transaction_presets', p.toMap());

  Future<void> updatePreset(TransactionPreset p) async =>
      updateMap('transaction_presets', p.toMap(), 'id', p.id);

  Future<void> deletePreset(String id) async =>
      deleteRow('transaction_presets', 'id', id);

  // ── Transaction Splits ───────────────────────────────────────────────────
  Future<List<TransactionSplit>> getAllSplits() async {
    final rows = await customSelect('SELECT * FROM transaction_splits').get();
    return rows.map((r) => TransactionSplit.fromMap(r.data)).toList();
  }

  Future<List<TransactionSplit>> getSplitsForTransaction(
      String transactionId) async {
    final rows = await customSelect(
        'SELECT * FROM transaction_splits WHERE transaction_id = ?',
        variables: [Variable<String>(transactionId)]).get();
    return rows.map((r) => TransactionSplit.fromMap(r.data)).toList();
  }

  Future<void> saveTransactionSplits(
      String transactionId, List<TransactionSplit> splits) async {
    await transaction(() async {
      await customUpdate(
          'DELETE FROM transaction_splits WHERE transaction_id = ?',
          variables: [Variable<String>(transactionId)]);
      for (final s in splits) {
        await insertMap('transaction_splits', s.toMap());
      }
    });
  }

  Future<List<AccountSplit>> getAllAccountSplits() async {
    final rows =
        await customSelect('SELECT * FROM transaction_account_splits').get();
    return rows.map((r) => AccountSplit.fromMap(r.data)).toList();
  }

  Future<List<AccountSplit>> getAccountSplitsForTransaction(
      String transactionId) async {
    final rows = await customSelect(
        'SELECT * FROM transaction_account_splits WHERE transaction_id = ?',
        variables: [Variable<String>(transactionId)]).get();
    return rows.map((r) => AccountSplit.fromMap(r.data)).toList();
  }

  Future<void> saveTransactionAccountSplits(
      String transactionId, List<AccountSplit> splits) async {
    await transaction(() async {
      await customUpdate(
          'DELETE FROM transaction_account_splits WHERE transaction_id = ?',
          variables: [Variable<String>(transactionId)]);
      for (final s in splits) {
        await insertMap('transaction_account_splits', s.toMap());
      }
    });
  }

  Future<void> deleteAccountSplitsForTransaction(String transactionId) async {
    await customUpdate(
        'DELETE FROM transaction_account_splits WHERE transaction_id = ?',
        variables: [Variable<String>(transactionId)]);
  }

  /// Every link in the money model, as child column to parent column. The
  /// schema declares no constraints, so these are the only places a dangling
  /// reference can come from, and this is the list the census walks. It is
  /// every foreign-key column the tables have: 42 of them, all of them.
  static const List<List<String>> linkRegistry = [
    ['transactions', 'account_id', 'accounts', 'id'],
    ['transactions', 'category_id', 'categories', 'id'],
    ['transactions', 'paid_via_account_id', 'accounts', 'id'],
    ['transactions', 'certificate_id', 'certificates', 'id'],
    ['transactions', 'recurring_id', 'recurring_payments', 'id'],
    ['categories', 'parent_id', 'categories', 'id'],
    ['accounts', 'linked_account_id', 'accounts', 'id'],
    ['recurring_payments', 'account_id', 'accounts', 'id'],
    ['recurring_payments', 'category_id', 'categories', 'id'],
    ['recurring_payments', 'to_account_id', 'accounts', 'id'],
    ['lended_money', 'person_id', 'lended_people', 'id'],
    ['lended_money', 'account_id', 'accounts', 'id'],
    ['lended_payments', 'lended_id', 'lended_money', 'id'],
    ['lended_payments', 'account_id', 'accounts', 'id'],
    ['budgets', 'category_id', 'categories', 'id'],
    ['recurring_history', 'recurring_id', 'recurring_payments', 'id'],
    ['savings_contributions', 'goal_id', 'savings_goals', 'id'],
    ['savings_contributions', 'account_id', 'accounts', 'id'],
    ['loans', 'account_id', 'accounts', 'id'],
    ['loans', 'transfer_account_id', 'accounts', 'id'],
    ['loan_payments', 'loan_id', 'loans', 'id'],
    ['loan_payments', 'account_id', 'accounts', 'id'],
    ['bill_shares', 'transaction_id', 'transactions', 'id'],
    ['bill_shares', 'person_id', 'lended_people', 'id'],
    ['bill_shares', 'account_id', 'accounts', 'id'],
    ['bill_shares', 'lended_id', 'lended_money', 'id'],
    ['transaction_presets', 'account_id', 'accounts', 'id'],
    ['transaction_presets', 'category_id', 'categories', 'id'],
    ['transaction_splits', 'transaction_id', 'transactions', 'id'],
    ['transaction_splits', 'category_id', 'categories', 'id'],
    ['transaction_account_splits', 'transaction_id', 'transactions', 'id'],
    ['transaction_account_splits', 'account_id', 'accounts', 'id'],
    ['certificates', 'account_id', 'accounts', 'id'],
    ['gam3yas', 'account_id', 'accounts', 'id'],
    ['gam3ya_payments', 'gam3ya_id', 'gam3yas', 'id'],
    ['gam3ya_payments', 'transaction_id', 'transactions', 'id'],
    ['gam3ya_payments', 'account_id', 'accounts', 'id'],
    ['balance_edits', 'account_id', 'accounts', 'id'],
    ['balance_edits', 'transaction_id', 'transactions', 'id'],
    ['wishlist', 'goal_id', 'savings_goals', 'id'],
    ['savings_goals', 'wishlist_item_id', 'wishlist', 'id'],
    ['transaction_presets', 'to_account_id', 'accounts', 'id'],
    ['bill_shares', 'settled_transaction_id', 'transactions', 'id'],
  ];

  /// Counts rows whose reference points at nothing, link by link. Read-only:
  /// it exists so the size of the problem is known before anything is
  /// enforced, and so a person can see it rather than a log.
  Future<Map<String, int>> orphanCensus() async {
    final out = <String, int>{};
    for (final link in linkRegistry) {
      final child = link[0], col = link[1], parent = link[2], key = link[3];
      try {
        final rows = await customSelect(
          'SELECT COUNT(*) AS n FROM $child '
          'WHERE $col IS NOT NULL AND $col <> \'\' '
          'AND $col NOT IN (SELECT $key FROM $parent)',
        ).getSingle();
        final n = rows.data['n'] as int? ?? 0;
        if (n > 0) out['$child.$col -> $parent.$key'] = n;
      } catch (_) {
        // A table that does not exist in this build is not an orphan.
      }
    }
    return out;
  }

  Future<void> deleteSplitsForTransaction(String transactionId) async =>
      deleteRow('transaction_splits', 'transaction_id', transactionId);

  // ── Net Worth Snapshots ──────────────────────────────────────────────────
  Future<List<NetWorthSnapshot>> getNetWorthSnapshots(
      {DateTime? since, int? limit}) async {
    final dateStr =
        since != null ? DateFormat('yyyy-MM-dd', 'en_US').format(since) : null;
    String query;
    List<Variable> vars = [];
    if (dateStr != null) {
      query =
          'SELECT * FROM net_worth_snapshots WHERE date >= ? ORDER BY date ASC';
      vars.add(Variable<String>(dateStr));
    } else {
      query = 'SELECT * FROM net_worth_snapshots ORDER BY date ASC';
    }
    if (limit != null) {
      query += ' LIMIT $limit';
    }
    final rows = await customSelect(query, variables: vars).get();
    return rows.map((r) => NetWorthSnapshot.fromMap(r.data)).toList();
  }

  Future<NetWorthSnapshot?> getNetWorthSnapshotForDate(String date) async {
    final rows = await customSelect(
        'SELECT * FROM net_worth_snapshots WHERE date = ?',
        variables: [Variable<String>(date)]).get();
    if (rows.isEmpty) return null;
    return NetWorthSnapshot.fromMap(rows.first.data);
  }

  Future<void> insertNetWorthSnapshot(NetWorthSnapshot snap) async =>
      insertMap('net_worth_snapshots', snap.toMap());

  // ── Backup / Export / Import ──────────────────────────────────────────────
  /// The import batch a row belongs to, and the hash of the row's content when
  /// it was written. Additive and nullable, so every existing row is untouched
  /// and a backup taken before this schema restores with both empty.
  ///
  /// Written as raw statements rather than Drift columns so the change needs no
  /// code generation and reads the same on a fresh install and an upgrade.
  static const List<String> _importSchemaStatements = [
    'ALTER TABLE transactions ADD COLUMN import_batch_id TEXT',
    'ALTER TABLE transactions ADD COLUMN import_row_hash TEXT',
    'CREATE TABLE IF NOT EXISTS import_batches ('
        'id TEXT PRIMARY KEY, source TEXT NOT NULL, fingerprint TEXT NOT NULL, '
        "imported_at TEXT NOT NULL, row_count INTEGER NOT NULL DEFAULT 0, "
        "file_name TEXT NOT NULL DEFAULT '')",
    'CREATE INDEX IF NOT EXISTS idx_tx_import_batch '
        'ON transactions(import_batch_id)',
  ];

  /// Idempotent: a column that already exists is not an error here, because
  /// this runs both on a fresh database and on an upgrade from any version.
  Future<void> _ensureImportSchema() async {
    for (final statement in _importSchemaStatements) {
      try {
        await customStatement(statement);
      } catch (_) {
        // already there
      }
    }
  }

  // ── Import batches ────────────────────────────────────────────────────
  Future<void> insertImportBatch(ImportBatch batch) async =>
      insertMap('import_batches', batch.toMap());

  Future<List<ImportBatch>> getImportBatches() async {
    final rows = await customSelect(
        'SELECT * FROM import_batches ORDER BY imported_at DESC').get();
    return rows.map((r) => ImportBatch.fromMap(r.data)).toList();
  }

  Future<ImportBatch?> findImportBatch(String fingerprint) async {
    final rows = await customSelect(
      'SELECT * FROM import_batches WHERE fingerprint = ? LIMIT 1',
      variables: [Variable<String>(fingerprint)],
    ).get();
    if (rows.isEmpty) return null;
    return ImportBatch.fromMap(rows.first.data);
  }

  Future<List<AppTransaction>> transactionsForBatch(String batchId) async {
    final rows = await customSelect(
      'SELECT * FROM transactions WHERE import_batch_id = ? ORDER BY date DESC',
      variables: [Variable<String>(batchId)],
    ).get();
    return rows.map((r) => AppTransaction.fromMap(r.data)).toList();
  }

  /// Rows in the ledger that no import wrote, newest first. The adoption scan
  /// reads these: his 131 import left no stamps, so the only way to find it is
  /// by content.
  Future<List<AppTransaction>> unstampedTransactions() async {
    final rows = await customSelect(
      'SELECT * FROM transactions WHERE import_batch_id IS NULL '
      'ORDER BY date DESC',
    ).get();
    return rows.map((r) => AppTransaction.fromMap(r.data)).toList();
  }

  Future<void> stampTransactions(List<String> ids, String batchId,
      Map<String, String> rowHashes) async {
    await transaction(() async {
      for (final id in ids) {
        await customUpdate(
          'UPDATE transactions SET import_batch_id = ?, import_row_hash = ? '
          'WHERE id = ?',
          variables: [
            Variable<String>(batchId),
            Variable<String>(rowHashes[id] ?? ''),
            Variable<String>(id),
          ],
        );
      }
    });
  }

  Future<void> clearBatchStamp(String id) async {
    await customUpdate(
      'UPDATE transactions SET import_batch_id = NULL, import_row_hash = NULL '
      'WHERE id = ?',
      variables: [Variable<String>(id)],
    );
  }

  Future<void> deleteImportBatch(String id) async {
    await customUpdate('DELETE FROM import_batches WHERE id = ?',
        variables: [Variable<String>(id)]);
  }

  static const List<String> backupTables = [
    'accounts',
    'categories',
    'transactions',
    'recurring_payments',
    'wishlist',
    'lended_people',
    'lended_money',
    'assets',
    'budgets',
    'recurring_history',
    'savings_goals',
    'savings_contributions',
    'loans',
    'loan_payments',
    'transaction_presets',
    'transaction_splits',
    'transaction_account_splits',
    'certificates',
    'net_worth_snapshots',
    'gam3yas',
    'gam3ya_payments',
    'lended_payments',
    'trash_items',
    'balance_edits',
    'import_batches',
  ];

  /// True when [table] exists at all.
  Future<bool> _hasTable(String table) async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable<String>(table)],
    ).get();
    return rows.isNotEmpty;
  }

  /// True when [table] exists and carries [column]. Used by repairs that must
  /// not fail an upgrade on a database that was never fully built.
  Future<bool> _hasColumn(String table, String column) async {
    final table_ = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable<String>(table)],
    ).get();
    if (table_.isEmpty) return false;
    final cols = await customSelect('PRAGMA table_info($table)').get();
    return cols.any((c) => c.data['name'] == column);
  }

  /// Merges categories that carry the same name, in the same direction, into
  /// one row.
  ///
  /// A duplicate is not cosmetic: two "Healthcare" rows split one picker in
  /// two, so an entry lands under whichever one is tapped and no total sees
  /// both. The row kept is the one the most entries already point at, because
  /// that is the one whose history is longest; a tie goes to the row with an
  /// Arabic name, then to the app's own seeded row, then to the lower order.
  /// Everything the other row held - entries, plans, budgets, presets, splits,
  /// children - is moved onto the kept row before the other is deleted, and a
  /// name the loser had and the keeper did not is carried over.
  ///
  /// Idempotent: a second run finds no pair and writes nothing.
  Future<int> repairDuplicateCategories() async {
    // A fixture or a half-built database can have no categories table at all,
    // and a database older than the Arabic column has no name_ar: neither is
    // something to fail an upgrade over.
    if (!await _hasColumn('categories', 'name_ar')) return 0;
    final rows = await customSelect(
      'SELECT id, name, name_ar, type, order_index FROM categories',
    ).get();
    if (rows.length < 2) return 0;

    final groups = <String, List<QueryRow>>{};
    for (final row in rows) {
      final id = (row.data['id'] as String?) ?? '';
      // System rows are the app's own single rows; never merged.
      if (id.startsWith('sys_')) continue;
      final type = (row.data['type'] as String?) ?? 'expense';
      final key = categoryNameKey((row.data['name'] as String?) ?? '');
      if (key.isEmpty) continue;
      groups.putIfAbsent('$type|$key', () => []).add(row);
    }

    var merged = 0;
    for (final group in groups.values) {
      if (group.length < 2) continue;

      final scored = <(QueryRow, int)>[];
      for (final row in group) {
        final r = await customSelect(
          'SELECT COUNT(*) AS n FROM transactions WHERE category_id = ?',
          variables: [Variable<String>(row.data['id'] as String)],
        ).getSingle();
        scored.add((row, (r.data['n'] as int?) ?? 0));
      }
      scored.sort((a, b) {
        final byUsage = b.$2.compareTo(a.$2);
        if (byUsage != 0) return byUsage;
        final aAr = ((a.$1.data['name_ar'] as String?) ?? '').trim().isNotEmpty;
        final bAr = ((b.$1.data['name_ar'] as String?) ?? '').trim().isNotEmpty;
        if (aAr != bAr) return aAr ? -1 : 1;
        final aSeed = (a.$1.data['id'] as String).startsWith('cw_');
        final bSeed = (b.$1.data['id'] as String).startsWith('cw_');
        if (aSeed != bSeed) return aSeed ? -1 : 1;
        final aOrder = (a.$1.data['order_index'] as int?) ?? 0;
        final bOrder = (b.$1.data['order_index'] as int?) ?? 0;
        if (aOrder != bOrder) return aOrder.compareTo(bOrder);
        return (a.$1.data['id'] as String).compareTo(b.$1.data['id'] as String);
      });

      final keeper = scored.first.$1;
      final keeperId = keeper.data['id'] as String;
      var keeperAr = ((keeper.data['name_ar'] as String?) ?? '').trim();

      for (final entry in scored.skip(1)) {
        final loserId = entry.$1.data['id'] as String;
        final loserAr = ((entry.$1.data['name_ar'] as String?) ?? '').trim();

        for (final table in const [
          'transactions',
          'recurring_payments',
          'budgets',
          'transaction_presets',
          'transaction_splits',
        ]) {
          try {
            await customUpdate(
              'UPDATE OR IGNORE $table SET category_id = ? WHERE category_id = ?',
              variables: [
                Variable<String>(keeperId),
                Variable<String>(loserId),
              ],
            );
          } catch (_) {
            // A table this database has not got; nothing to move there.
          }
        }
        // A subcategory of the duplicate is now the kept row's child.
        await customUpdate(
          'UPDATE OR IGNORE categories SET parent_id = ? WHERE parent_id = ?',
          variables: [Variable<String>(keeperId), Variable<String>(loserId)],
        );
        if (keeperAr.isEmpty && loserAr.isNotEmpty) {
          keeperAr = loserAr;
          await customUpdate(
            'UPDATE categories SET name_ar = ? WHERE id = ?',
            variables: [Variable<String>(loserAr), Variable<String>(keeperId)],
          );
        }
        await customUpdate(
          'DELETE FROM categories WHERE id = ?',
          variables: [Variable<String>(loserId)],
        );
        merged++;
      }
    }
    return merged;
  }

  /// Gives a category with no Arabic name the one the app knows for its
  /// English name, and leaves every other row exactly as it is. A row he
  /// renamed to something the app does not know keeps reading as he typed it.
  /// Idempotent: a second run finds nothing empty it can name.
  Future<int> fillCategoryArabicNames() async {
    if (!await _hasColumn('categories', 'name_ar')) return 0;
    final rows = await customSelect(
      "SELECT id, name FROM categories WHERE name_ar IS NULL OR TRIM(name_ar) = ''",
    ).get();
    var filled = 0;
    for (final row in rows) {
      final arabic =
          kCategoryArabicByEnglishName[categoryNameKey((row.data['name'] as String?) ?? '')];
      if (arabic == null || arabic.isEmpty) continue;
      await customUpdate(
        'UPDATE categories SET name_ar = ? WHERE id = ?',
        variables: [
          Variable<String>(arabic),
          Variable<String>(row.data['id'] as String),
        ],
      );
      filled++;
    }
    return filled;
  }

  /// Executes idempotent data-integrity repairs.
  /// Pre-v28 repairs (D1, D3, D5) only run when [fromVersion] < 28 so that
  /// legitimate v28+ states (e.g. positive credit card overpayments) are never
  /// corrupted. Pre-v30 recurring progress sync only runs when [fromVersion] < 30.
  /// Structural self-heals (D2, system categories, transfer categories, orphan
  /// subcategories) always run safely.
  Future<void> runDataMigrationDataFixes({int? fromVersion}) async {
    final effectiveFrom = fromVersion ?? 27;

    if (effectiveFrom < 28) {
      // 1. D5: Move stray debit card balances into parent bank account and zero the debit card
      final debitCards = await customSelect(
        "SELECT id, linked_account_id, balance FROM accounts WHERE type = 'debit' AND balance != 0.0",
      ).get();
      for (final card in debitCards) {
        final cardId = card.data['id'] as String;
        final parentId = card.data['linked_account_id'] as String?;
        final bal = (card.data['balance'] as num).toDouble();
        if (parentId != null && parentId.isNotEmpty && bal != 0) {
          await customUpdate(
            "UPDATE accounts SET balance = balance + ? WHERE id = ?",
            variables: [Variable<double>(bal), Variable<String>(parentId)],
          );
        }
        await customUpdate(
          "UPDATE accounts SET balance = 0.0 WHERE id = ?",
          variables: [Variable<String>(cardId)],
        );
      }

      // 2. D5: Redirect legacy debit card transactions to parent bank account, preserving card id in paid_via_account_id
      await customUpdate('''
        UPDATE transactions
        SET paid_via_account_id = account_id,
            account_id = (SELECT linked_account_id FROM accounts WHERE accounts.id = transactions.account_id)
        WHERE account_id IN (SELECT id FROM accounts WHERE type = 'debit' AND linked_account_id IS NOT NULL AND linked_account_id != '')
      ''');

      // 3. D1: Pair legacy "Transfer out" and "Transfer in" transactions that have an actual counterpart
      await customUpdate('''
        UPDATE transactions
        SET transfer_group_id = 'tr_migrated_' || substr(date, 1, 16) || '_' || CAST(amount AS TEXT),
            category_id = 'sys_transfer'
        WHERE (transfer_group_id IS NULL OR transfer_group_id = '')
          AND (
            (description LIKE '%Transfer out%' AND EXISTS (
              SELECT 1 FROM transactions in_tx
              WHERE in_tx.id != transactions.id
                AND in_tx.description LIKE '%Transfer in%'
                AND in_tx.amount = transactions.amount
                AND in_tx.account_id != transactions.account_id
                AND substr(in_tx.date, 1, 16) = substr(transactions.date, 1, 16)
            ))
            OR
            (description LIKE '%Transfer in%' AND EXISTS (
              SELECT 1 FROM transactions out_tx
              WHERE out_tx.id != transactions.id
                AND out_tx.description LIKE '%Transfer out%'
                AND out_tx.amount = transactions.amount
                AND out_tx.account_id != transactions.account_id
                AND substr(out_tx.date, 1, 16) = substr(transactions.date, 1, 16)
            ))
          )
      ''');

      // Also tag any remaining single-leg legacy transfer rows so they are excluded from expense/income stats
      await customUpdate('''
        UPDATE transactions
        SET transfer_group_id = 'tr_migrated_single_' || id,
            category_id = 'sys_transfer'
        WHERE (transfer_group_id IS NULL OR transfer_group_id = '')
          AND (description LIKE '%Transfer out%' OR description LIKE '%Transfer in%')
      ''');

      // 5. D3: Flip positive credit card balances to negative debt representation
      await customUpdate('''
        UPDATE accounts
        SET balance = -balance
        WHERE type = 'credit' AND balance > 0.0
      ''');
    }

    // 4. D2: Remove orphan recurring_history rows whose parent recurring_payment was deleted
    await customUpdate('''
      DELETE FROM recurring_history
      WHERE recurring_id NOT IN (SELECT id FROM recurring_payments)
    ''');

    // 6. Ensure system categories exist
    await _insertSystemCategories();

    // 7. Repair any transfer rows whose category_id was overwritten
    await _repairTransferCategories();
    // The transfer category is the app's own and is named here, on every
    // database that already carries the old "Transfer" row.
    await _nameTransferCategory();

    // 8. Promote any orphan subcategories whose parent category is missing
    await _repairOrphanSubcategories();

    // 9. Sync recurring paid_payments from paid + skipped payment history (pre-v30 backups only)
    if (effectiveFrom < 30) {
      await _syncRecurringProgressFromHistory();
    }
  }

  /// Syncs each recurring payment's [paid_payments] counter from its recorded
  /// 'paid' and 'skipped' entries in [recurring_history].
  /// Moves the "(recurring)" suffix out of stored descriptions and into the
  /// [Transactions.recurringId] column.
  ///
  /// Every payment the app wrote for a plan carried the suffix as its only
  /// link back to the plan. The row now draws a chip from the column, so the
  /// description goes back to the plan's own name and the column carries the
  /// link. Rows whose plan no longer exists keep their text minus the suffix:
  /// the suffix was never part of what he typed.
  Future<void> _migrateRecurringSuffixOutOfDescriptions() async {
    const suffix = ' (recurring)';
    // A fixture that builds a partial database can hold neither table; there
    // is nothing to move and no plan to move it to.
    final tables = await customSelect(
      "SELECT name FROM sqlite_master WHERE type='table' "
      "AND name IN ('transactions', 'recurring_payments')",
    ).get();
    final names = {for (final t in tables) t.data['name'] as String};
    if (!names.contains('transactions')) return;
    final plans = names.contains('recurring_payments')
        ? await customSelect('SELECT id, name FROM recurring_payments').get()
        : <QueryRow>[];
    for (final plan in plans) {
      final id = plan.data['id'] as String?;
      final name = plan.data['name'] as String?;
      if (id == null || name == null) continue;
      await customUpdate(
        'UPDATE transactions SET recurring_id = ?, description = ? '
        'WHERE description = ?',
        variables: [
          Variable<String>(id),
          Variable<String>(name),
          Variable<String>('$name$suffix'),
        ],
        updateKind: UpdateKind.update,
      );
    }
    // Anything left with the suffix belonged to a plan that is gone.
    await customUpdate(
      'UPDATE transactions SET description = substr(description, 1, '
      'length(description) - ${suffix.length}) '
      "WHERE description LIKE '%$suffix' AND recurring_id IS NULL",
      updateKind: UpdateKind.update,
    );
  }

  Future<void> _syncRecurringProgressFromHistory() async {
    await customUpdate('''
      UPDATE recurring_payments
      SET paid_payments = (
        SELECT COUNT(*)
        FROM recurring_history rh
        WHERE rh.recurring_id = recurring_payments.id
          AND rh.action IN ('paid', 'skipped')
      )
      WHERE EXISTS (
        SELECT 1
        FROM recurring_history rh
        WHERE rh.recurring_id = recurring_payments.id
          AND rh.action IN ('paid', 'skipped')
      )
    ''');
  }

  /// Repairs any transfer transaction (identified by transfer_group_id, type,
  /// or transfer/credit-settlement description) so its category_id is always
  /// 'sys_transfer' and it has a non-empty transfer_group_id.
  Future<void> _repairTransferCategories() async {
    await customUpdate('''
      UPDATE transactions
      SET category_id = 'sys_transfer'
      WHERE (
        (transfer_group_id IS NOT NULL AND transfer_group_id != '')
        OR type = 'transfer'
        OR description = 'Transfer out'
        OR description = 'Transfer in'
        OR description LIKE '%(Transfer out)'
        OR description LIKE '%(Transfer in)'
        OR description LIKE 'Credit card bill payment%'
      )
      AND category_id != 'sys_transfer'
    ''');
    await customUpdate('''
      UPDATE transactions
      SET transfer_group_id = 'tr_repaired_' || id
      WHERE (transfer_group_id IS NULL OR transfer_group_id = '')
        AND (
          category_id = 'sys_transfer'
          OR type = 'transfer'
          OR description = 'Transfer out'
          OR description = 'Transfer in'
          OR description LIKE '%(Transfer out)'
          OR description LIKE '%(Transfer in)'
          OR description LIKE 'Credit card bill payment%'
        )
    ''');
  }

  /// Names the transfer category for what it is, on every database that
  /// already carries it: it was seeded as "Transfer" with no Arabic name, so an
  /// Arabic screen fell back to the Latin word. It also clears away an empty
  /// category he once made by hand under the same name, so the app never shows
  /// two. A hand-made category that still has rows is left alone: its rows are
  /// not transfers (the repair above moved those), and filing real spending
  /// under a locked category would be worse than a duplicate name.
  Future<void> _nameTransferCategory() async {
    await customUpdate(
      "UPDATE categories SET name = 'Transfers between accounts', "
      "name_ar = 'تحويل بين الحسابات' WHERE id = 'sys_transfer'",
    );
    final tables = await customSelect(
      "SELECT name FROM sqlite_master WHERE type='table' "
      "AND name IN ('transactions', 'transaction_splits')",
    ).get();
    final names = {for (final t in tables) t.data['name'] as String};
    final unused = <String>[
      if (names.contains('transactions'))
        "id NOT IN (SELECT DISTINCT category_id FROM transactions "
            "WHERE category_id IS NOT NULL)",
      if (names.contains('transaction_splits'))
        "id NOT IN (SELECT DISTINCT category_id FROM transaction_splits "
            "WHERE category_id IS NOT NULL)",
    ];
    await customUpdate(
      "DELETE FROM categories WHERE id != 'sys_transfer' "
      "AND (trim(name_ar) IN ('تحويل بين الحسابات', 'تحويلات بين الحسابات') "
      "OR trim(name) = 'Transfers between accounts') "
      "${unused.isEmpty ? '' : 'AND ${unused.join(' AND ')}'}",
    );
  }

  /// Promotes any subcategory whose parent_id points to a missing or non-root
  /// category so it remains visible and usable after selective restores.
  Future<void> _repairOrphanSubcategories() async {
    await customUpdate('''
      UPDATE categories
      SET parent_id = NULL
      WHERE parent_id IS NOT NULL
        AND parent_id != ''
        AND parent_id NOT IN (
          SELECT id FROM categories WHERE parent_id IS NULL OR parent_id = ''
        )
    ''');
  }

  Future<Map<String, dynamic>> exportAll() => transaction(() async {
    final out = <String, dynamic>{};
    for (final t in backupTables) {
      final rows = await customSelect('SELECT * FROM $t').get();
      out[t] = rows.map((r) => r.data).toList();
    }
    out['version'] = currentSchemaVersion;
    return out;
  });

  Future<Map<String, dynamic>> exportSelective(Set<String> tables) =>
      transaction(() async {
        final out = <String, dynamic>{};
        for (final t in tables) {
          final rows = await customSelect('SELECT * FROM $t').get();
          out[t] = rows.map((r) => r.data).toList();
        }
        out['version'] = currentSchemaVersion;
        out['selective'] = true;
        return out;
      });

  Future<void> importAll(Map<String, dynamic> rawData) async {
    final backupVersion = (rawData['version'] as num?)?.toInt() ?? 1;
    final data = _normaliseBackup(rawData);
    await transaction(() async {
      // Clear net_worth_snapshots unconditionally on full restore so legacy
      // backups without snapshots do not mix with pre-restore timeline data (B8).
      await customStatement('DELETE FROM net_worth_snapshots');
      // A backup made before these tables existed has no key for them. A full
      // restore must still empty them, or pre-restore rows survive next to the
      // restored data.
      for (final t in const [
        'import_batches',
        'gam3yas',
        'gam3ya_payments',
        'lended_payments',
        'transaction_account_splits',
        'trash_items',
        'balance_edits',
      ]) {
        await customStatement('DELETE FROM $t');
      }

      for (final table in backupTables) {
        if (!data.containsKey(table)) continue;
        await customStatement('DELETE FROM $table');
        final rows = _rows(data, table);
        for (final row in rows) {
          await insertMap(table, row);
        }
      }
      if (_rows(data, 'categories').isEmpty) {
        await _insertDefaultCategories();
      } else {
        await _insertSystemCategories();
        await _repairOrphanSubcategories();
      }
      await runDataMigrationDataFixes(fromVersion: backupVersion);
      // A backup written before the merge existed can carry the same category
      // twice; restoring it must not put the duplicates back.
      if (backupVersion < 48) {
        await repairDuplicateCategories();
        if (backupVersion >= 42) await fillCategoryArabicNames();
      }
    });
  }

  Future<void> importSelective(
      Map<String, dynamic> rawData, Set<String> tables) async {
    final backupVersion = (rawData['version'] as num?)?.toInt() ?? 1;
    final data = _normaliseBackup(rawData);
    await transaction(() async {
      for (final table in tables) {
        if (!data.containsKey(table)) continue;
        await customStatement('DELETE FROM $table');
        final rows = _rows(data, table);
        for (final row in rows) {
          await insertMap(table, row);
        }
      }
      // Always guarantee system categories survive selective category restores (B7)
      if (tables.contains('categories')) {
        if (_rows(data, 'categories').isEmpty) {
          await _insertDefaultCategories();
        } else {
          await _insertSystemCategories();
          await _repairOrphanSubcategories();
        }
      }
      // The pre-v28 fixes rewrite accounts and transactions. Run them only when
      // those tables were actually restored, never against unrelated live data.
      if (tables.contains('accounts') || tables.contains('transactions')) {
        await runDataMigrationDataFixes(fromVersion: backupVersion);
      }
    });
  }

  static void _ensureDefault(
      Map<String, dynamic> row, String key, Object? defaultVal) {
    if (!row.containsKey(key) || row[key] == null) {
      row[key] = defaultVal;
    }
  }

  static Map<String, dynamic> _normaliseBackup(Map<String, dynamic> rawData) {
    final data = <String, dynamic>{};
    for (final entry in rawData.entries) {
      if (entry.value is List) {
        data[entry.key] = (entry.value as List)
            .map((item) => item is Map ? Map<String, dynamic>.from(item) : item)
            .toList();
      } else {
        data[entry.key] = entry.value;
      }
    }

    final settingsMap =
        rawData['settings'] is Map ? rawData['settings'] as Map : null;
    final fallbackCurrency =
        (settingsMap?['currency'] as String?)?.isNotEmpty == true
            ? settingsMap!['currency'] as String
            : 'EGP';
    final nowIso = DateTime.now().toIso8601String();

    for (final row in _rows(data, 'categories')) {
      _ensureDefault(row, 'icon_code_point', 0);
      _ensureDefault(row, 'order_index', 0);
      row.putIfAbsent('parent_id', () => null);
    }

    for (final row in _rows(data, 'transaction_presets')) {
      _ensureDefault(row, 'currency', '');
      _ensureDefault(row, 'note', '');
      _ensureDefault(row, 'icon_code_point', 0);
      _ensureDefault(row, 'order_index', 0);
      _ensureDefault(row, 'created_at', nowIso);
      row.putIfAbsent('to_account_id', () => null);
      row.putIfAbsent('to_amount', () => null);
    }

    for (final row in _rows(data, 'transaction_splits')) {
      _ensureDefault(row, 'note', '');
    }

    for (final row in _rows(data, 'accounts')) {
      _ensureDefault(row, 'exclude_from_total', 0);
      _ensureDefault(row, 'exclude_from_bank_total', 0);
      _ensureDefault(row, 'dont_link_to_card', 0);
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'created_at', nowIso);
      _ensureDefault(row, 'credit_reminder_enabled', 0);
      _ensureDefault(row, 'credit_reminder_time', '09:00');
      _ensureDefault(row, 'credit_early_reminder_enabled', 0);
      _ensureDefault(row, 'order_index', 0);
      if (!row.containsKey('gold_karat')) row['gold_karat'] = null;
      if (!row.containsKey('gold_grams')) row['gold_grams'] = null;
      if (!row.containsKey('linked_account_id')) {
        row['linked_account_id'] = null;
      }
    }

    for (final row in _rows(data, 'transactions')) {
      _ensureDefault(row, 'note', '');
      _ensureDefault(row, 'currency', '');
      row.putIfAbsent('transfer_group_id', () => null);
      row.putIfAbsent('fee_group_id', () => null);
      row.putIfAbsent('recurring_id', () => null);
      row.putIfAbsent('paid_via_account_id', () => null);
      row.putIfAbsent('certificate_id', () => null);
    }

    for (final row in _rows(data, 'certificates')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'collection_type', 'monthly');
      _ensureDefault(row, 'collection_day', 1);
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_time', '09:00');
      _ensureDefault(row, 'reminder_early_enabled', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'is_settled', 0);
      _ensureDefault(row, 'created_at', nowIso);
      _ensureDefault(row, 'total_collected_amount', 0.0);
    }

    for (final row in _rows(data, 'recurring_payments')) {
      _ensureDefault(row, 'payment_type', 'expense');
      _ensureDefault(row, 'freq_val', 1);
      _ensureDefault(row, 'freq_unit', 'months');
      _ensureDefault(row, 'paid_payments', 0);
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_time', '09:00');
      _ensureDefault(row, 'early_reminder_enabled', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'recurring_type', 'subscription');
      _ensureDefault(row, 'auto_pay_enabled', 0);
      _ensureDefault(row, 'auto_pay_time', '09:00');
      row.putIfAbsent('to_account_id', () => null);
      row.putIfAbsent('to_amount', () => null);
      if (row.containsKey('freq_unit') && row['freq_unit'] is String) {
        final u = row['freq_unit'] as String;
        const map = {
          'day': 'days',
          'week': 'weeks',
          'month': 'months',
          'year': 'years',
        };
        row['freq_unit'] = map[u] ?? u;
      }
    }

    for (final row in _rows(data, 'wishlist')) {
      _ensureDefault(row, 'is_purchased', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'priority', 'low');
      _ensureDefault(row, 'created_at', nowIso);
      row.putIfAbsent('goal_id', () => null);
    }

    for (final row in _rows(data, 'lended_money')) {
      _ensureDefault(row, 'is_settled', 0);
      _ensureDefault(row, 'notes', '');
      row.putIfAbsent('due_date', () => null);
      row.putIfAbsent('account_id', () => null);
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_time', '09:00');
      // v33.
      _ensureDefault(row, 'paid_amount', 0.0);
    }

    // v33 table; v38 added account_id / no_transaction.
    data.putIfAbsent('lended_payments', () => <dynamic>[]);
    for (final row in _rows(data, 'lended_payments')) {
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'created_at', nowIso);
      row.putIfAbsent('account_id', () => null);
      _ensureDefault(row, 'no_transaction', 0);
    }

    data.putIfAbsent('lended_people', () => <dynamic>[]);
    final peopleRows = _rows(data, 'lended_people');
    final lendedRows = _rows(data, 'lended_money');
    final needsBackfill =
        lendedRows.isNotEmpty && lendedRows.any((r) => r['person_id'] == null);
    if (needsBackfill) {
      final nameToId = <String, String>{};
      for (final r in peopleRows) {
        final name = (r['name'] as String?)?.trim();
        final id = r['id'] as String?;
        if (name != null && name.isNotEmpty && id != null) {
          nameToId[name] = id;
        }
      }
      var colorIdx = 0;
      const palette = [
        0xFF1E88E5,
        0xFF43A047,
        0xFFE53935,
        0xFFFB8C00,
        0xFF8E24AA,
        0xFF00ACC1,
        0xFF3949AB,
        0xFFD81B60,
      ];
      for (final row in lendedRows) {
        if (row['person_id'] != null) continue;
        final rawName = (row['person_name'] as String?)?.trim();
        final name =
            (rawName != null && rawName.isNotEmpty) ? rawName : 'Unknown';
        var personId = nameToId[name];
        if (personId == null) {
          personId =
              'migrated_${DateTime.now().microsecondsSinceEpoch}_$colorIdx';
          nameToId[name] = personId;
          peopleRows.add({
            'id': personId,
            'name': name,
            'color_value': palette[colorIdx % palette.length],
            'notes': '',
            'created_at': nowIso,
          });
          colorIdx++;
        }
        row['person_id'] = personId;
      }
    }

    for (final row in _rows(data, 'lended_people')) {
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'color_value', 0xFF1E88E5);
      _ensureDefault(row, 'created_at', nowIso);
    }

    final accCurrencyById = <String, String>{
      for (final a in _rows(data, 'accounts'))
        if (a['id'] is String && a['currency'] is String && (a['currency'] as String).isNotEmpty)
          a['id'] as String: a['currency'] as String,
    };

    for (final row in _rows(data, 'lended_money')) {
      if (!row.containsKey('currency') ||
          row['currency'] == null ||
          (row['currency'] as String).isEmpty) {
        final accId = row['account_id'] as String?;
        row['currency'] = (accId != null ? accCurrencyById[accId] : null) ??
            fallbackCurrency;
      }
    }

    for (final row in _rows(data, 'assets')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'created_at', nowIso);
    }

    for (final row in _rows(data, 'budgets')) {
      _ensureDefault(row, 'period', 'monthly');
      _ensureDefault(row, 'created_at', nowIso);
      _ensureDefault(row, 'allow_rollover', 0);
    }

    for (final row in _rows(data, 'savings_goals')) {
      _ensureDefault(row, 'current_amount', 0);
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'is_completed', 0);
      _ensureDefault(row, 'color_value', 0xFF2E7D32);
      _ensureDefault(row, 'created_at', nowIso);
      row.putIfAbsent('wishlist_item_id', () => null);
    }

    for (final row in _rows(data, 'savings_contributions')) {
      _ensureDefault(row, 'note', '');
    }

    for (final row in _rows(data, 'loans')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_day', 1);
      _ensureDefault(row, 'reminder_time', '09:00');
      _ensureDefault(row, 'is_settled', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'created_at', nowIso);
      // v34: interest configuration.
      _ensureDefault(row, 'interest_mode', 'percent');
      row.putIfAbsent('interest_fixed', () => null);
      _ensureDefault(row, 'interest_timing', 'amortized');
    }

    // v32: gam3ya circles and their payment log.
    data.putIfAbsent('gam3yas', () => <dynamic>[]);
    for (final row in _rows(data, 'gam3yas')) {
      _ensureDefault(row, 'months_paid', 0);
      _ensureDefault(row, 'turn_month', 1);
      row.putIfAbsent('account_id', () => null);
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'payout_received', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'created_at', nowIso);
      _ensureDefault(row, 'member_count', 0);
      row.putIfAbsent('admin_fee', () => null);
      _ensureDefault(row, 'frequency', 'monthly');
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_day', 1);
      _ensureDefault(row, 'reminder_time', '09:00');
      _ensureDefault(row, 'auto_pay', 0);
    }

    data.putIfAbsent('gam3ya_payments', () => <dynamic>[]);
    for (final row in _rows(data, 'gam3ya_payments')) {
      _ensureDefault(row, 'month_index', 0);
      row.putIfAbsent('transaction_id', () => null);
      _ensureDefault(row, 'amount', 0.0);
      _ensureDefault(row, 'currency', fallbackCurrency);
      row.putIfAbsent('account_id', () => null);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'created_at', nowIso);
    }

    // v35: account-split parts. Rows missing their required foreign keys
    // would violate NOT NULL constraints; drop them rather than fail the
    // whole restore.
    data.putIfAbsent('transaction_account_splits', () => <dynamic>[]);
    final tasRows = _rows(data, 'transaction_account_splits');
    tasRows.removeWhere((row) =>
        row['transaction_id'] == null ||
        row['account_id'] == null ||
        row['amount'] == null);
    data['transaction_account_splits'] = tasRows;

    // v37: Trash.
    data.putIfAbsent('trash_items', () => <dynamic>[]);
    for (final row in _rows(data, 'trash_items')) {
      _ensureDefault(row, 'kind', '');
      _ensureDefault(row, 'label', '');
      _ensureDefault(row, 'payload', '{}');
      _ensureDefault(row, 'deleted_at', nowIso);
    }

    // Schema 40. A backup from before this table has no key for it, and a
    // hand-edited file may be missing a field: nothing here may fail the
    // restore of the money itself.
    data.putIfAbsent('balance_edits', () => <dynamic>[]);
    for (final row in _rows(data, 'balance_edits')) {
      _ensureDefault(row, 'source', 'edit');
      _ensureDefault(row, 'created_at', nowIso);
      _ensureDefault(row, 'delta',
          ((row['new_balance'] as num?) ?? 0) - ((row['old_balance'] as num?) ?? 0));
      row.putIfAbsent('note', () => null);
      // A backup written before the link existed has none, and the row comes
      // back unlinked rather than pointing at an entry it does not carry.
      row.putIfAbsent('transaction_id', () => null);
    }

    for (final row in _rows(data, 'loan_payments')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'notes', '');
    }

    for (final row in _rows(data, 'net_worth_snapshots')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
    }
    return data;
  }

  static List<Map<String, dynamic>> _rows(
      Map<String, dynamic> data, String table) {
    final rawList = data[table] as List?;
    if (rawList == null) return <Map<String, dynamic>>[];
    return rawList.whereType<Map<String, dynamic>>().toList();
  }
}
