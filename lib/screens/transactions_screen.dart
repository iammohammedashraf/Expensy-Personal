// note: Full ledger screen with multi-criteria search, category/account/tag filtering, date grouping, and swipe actions.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/transactions_screen.dart
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../providers/aggregations.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/transactions/bulk_edit_sheet.dart';
import 'add_transaction_screen.dart';
import 'lended_person_screen.dart';
import 'savings_goal_detail_screen.dart';
import 'loan_detail_screen.dart';
import '../widgets/split_transaction_sheet.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import '../utils/transfer_pairs.dart';
import '../utils/record_time.dart';
import '../widgets/transactions/transaction_row.dart';
import '../widgets/transactions/ember_ledger.dart';
import '../utils/numerals.dart';

// ── class TransactionsScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for TransactionsScreen.
class TransactionsScreen extends StatefulWidget {
  /// Pre-selects the account filter, e.g. when opened from a card detail.
  final String? initialAccountId;

  /// Opens with this category (and its sub-categories) as the filter.
  final String? initialCategoryId;

  /// Opens already filtered to one side of the ledger ('income' or 'expense'),
  /// so a figure on another screen can be opened as the transactions behind it.
  final String? initialType;
  const TransactionsScreen(
      {super.key,
      this.initialAccountId,
      this.initialCategoryId,
      this.initialType});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

// ── class _TransactionsScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _TransactionsScreenState.
class _TransactionsScreenState extends State<TransactionsScreen> {
  String _search = '';
  late String _filter = widget.initialType ?? 'all'; // all|income|expense
  late String? _accFilter = widget.initialAccountId;

  // New selections & advanced filters
  final Set<String> _selectedIds = {};
  double? _minAmount;
  double? _maxAmount;
  late String? _advCategoryFilter = widget.initialCategoryId;

  int get _activeFilterCount =>
      (_minAmount != null || _maxAmount != null ? 1 : 0) +
      (_advCategoryFilter != null ? 1 : 0) +
      (_accFilter != null ? 1 : 0) +
      (_filter == 'lent' || _filter == 'borrowed' ? 1 : 0);

  // Helper method `_toggleSelection`: handles user action or computes derived UI state.
  void _toggleSelection(String id) {
    final wasEmpty = _selectedIds.isEmpty;
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
    if (wasEmpty != _selectedIds.isEmpty) {
      context
          .read<AppProvider>()
          .setTransactionSelectionMode(_selectedIds.isNotEmpty);
    }
  }

  // Memoization cache for filtered items
  List<_TxItem>? _cachedItems;
  Object? _lastFilterSignature;

  // Helper method `_getFilteredItems`: handles user action or computes derived UI state.
  List<_TxItem> _getFilteredItems(AppProvider app) {
    final currentSignature = (
      _search,
      _filter,
      _accFilter,
      _minAmount,
      _maxAmount,
      _advCategoryFilter,
      app.transactions,
      app.transactions.length,
      app.transactions.firstOrNull?.id,
      app.lended,
      app.savingsContributions,
      app.loanPayments,
      app.loans,
      app.splits,
      app.exchangeRates,
      app.settings.currency,
      app.categories,
      app.accounts,
    );

    if (_cachedItems != null && _lastFilterSignature == currentSignature) {
      return _cachedItems!;
    }

    final List<_TxItem> allItems = [];
    // Both legs of a transfer show as ONE merged row (display only). Pairs are
    // built for every filter so a transfer's fee can never be left standing
    // alone in the Income, Expense or search views.
    final allPairs = pairTransfers(app.transactions);
    final pairs = (_filter == 'all' || _filter == 'transfer')
        ? allPairs
        : const <String, TransferPair>{};
    // A fee belongs to the payment that carried it. It is never a row of its
    // own, on any surface: the parent row shows a tab instead.
    final feesByTx = feesByParentTx(app.transactions);
    final feeTxIds = {for (final t in app.transactions) t.id};
    final feeGroupIds = {
      for (final t in app.transactions)
        if (t.transferGroupId != null && t.transferGroupId!.isNotEmpty)
          t.transferGroupId!
    };
    final passingPairs = <String>{};

    // 1. Add matching regular transactions
    if (_filter == 'all' ||
        _filter == 'income' ||
        _filter == 'expense' ||
        _filter == 'transfer') {
      for (final t in app.transactions) {
        if (feeIsFolded(t,
            transactionIds: feeTxIds, transferGroupIds: feeGroupIds)) {
          continue;
        }
        if (_filter == 'transfer') {
          if (!t.isTransfer) continue;
        } else if (_filter != 'all') {
          if (t.isTransfer || t.type != _filter) continue;
        }
        if (_accFilter != null) {
          final fam = <String>{
            for (final id in _accFilter!.split(',')) ..._accountFamily(app, id)
          };
          if (!fam.contains(t.accountId) && !fam.contains(t.paidViaAccountId)) {
            continue;
          }
        }
        if (_minAmount != null && t.amount < _minAmount!) continue;
        if (_maxAmount != null && t.amount > _maxAmount!) continue;
        if (_advCategoryFilter == '__instalment') {
          // Instalment payments carry the plan they came from.
          final planIds = {
            for (final r in app.recurring)
              if (r.recurringType == 'installment') r.id
          };
          if (t.recurringId == null || !planIds.contains(t.recurringId)) {
            continue;
          }
        } else if (_advCategoryFilter != null) {
          final family = app.categoryFamilyIds(_advCategoryFilter!);
          final matchesTx = family.contains(t.categoryId) ||
              (app.isTransactionSplit(t.id) &&
                  app
                      .getSplits(t.id)
                      .any((s) => family.contains(s.categoryId)));
          if (!matchesTx) continue;
        }
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          final cat = app.categoryDisplayName(t.categoryId).toLowerCase();
          final acc = app
                  .accountById(t.paidViaAccountId ?? t.accountId)
                  ?.name
                  .toLowerCase() ??
              '';
          final matchesSplitCat = app.isTransactionSplit(t.id) &&
              app.getSplits(t.id).any((s) => app
                  .categoryDisplayName(s.categoryId)
                  .toLowerCase()
                  .contains(q));
          if (!t.description.toLowerCase().contains(q) &&
              !t.note.toLowerCase().contains(q) &&
              !cat.contains(q) &&
              !acc.contains(q) &&
              !matchesSplitCat) {
            continue;
          }
        }
        final pg = t.transferGroupId;
        if (pg != null && pairs.containsKey(pg)) {
          // Either leg passing the filters shows the merged row.
          passingPairs.add(pg);
          continue;
        }
        allItems.add(_TxItem.fromTx(t, fees: feesByTx[t.id] ?? const []));
      }
      if (passingPairs.isNotEmpty) {
        for (final g in passingPairs) {
          allItems.add(_TxItem.fromTransfer(pairs[g]!));
        }
      }
    }

    // 2. Add matching lent & borrowed records
    if (_filter == 'all' || _filter == 'lent' || _filter == 'borrowed') {
      for (final l in app.lended) {
        if (_filter != 'all' && l.type != _filter) continue;
        if (_accFilter != null && !_accFilter!.split(',').contains(l.accountId))
          continue;
        if (_minAmount != null && l.amount < _minAmount!) continue;
        if (_maxAmount != null && l.amount > _maxAmount!) continue;
        if (_advCategoryFilter != null) continue;
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          final person = app.personById(l.personId)?.name.toLowerCase() ?? '';
          final acc = l.accountId != null
              ? (app.accountById(l.accountId!)?.name.toLowerCase() ?? '')
              : '';
          final typeStr = l.type.toLowerCase();
          if (!l.notes.toLowerCase().contains(q) &&
              !person.contains(q) &&
              !acc.contains(q) &&
              !typeStr.contains(q)) {
            continue;
          }
        }
        allItems.add(_TxItem.fromLended(l));
      }
    }

    // 3. Add savings contributions
    if (_filter == 'all' || _filter == 'expense' || _filter == 'income') {
      for (final c in app.savingsContributions) {
        if (_filter == 'expense' && c.type != 'contribution') continue;
        if (_filter == 'income' && c.type != 'withdrawal') continue;
        if (_accFilter != null && !_accFilter!.split(',').contains(c.accountId))
          continue;
        if (_minAmount != null && c.amount < _minAmount!) continue;
        if (_maxAmount != null && c.amount > _maxAmount!) continue;
        if (_advCategoryFilter != null) continue;
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          final goal = app.savingsGoals
                  .where((g) => g.id == c.goalId)
                  .firstOrNull
                  ?.name
                  .toLowerCase() ??
              '';
          final note = c.note.toLowerCase();
          if (!goal.contains(q) && !note.contains(q)) continue;
        }
        allItems.add(_TxItem.fromContribution(c));
      }
    }

    // 4. Add loan payments
    if (_filter == 'all' || _filter == 'expense') {
      for (final p in app.loanPayments) {
        if (_accFilter != null && !_accFilter!.split(',').contains(p.accountId))
          continue;
        if (_minAmount != null && p.amount < _minAmount!) continue;
        if (_maxAmount != null && p.amount > _maxAmount!) continue;
        if (_advCategoryFilter != null) continue;
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          final loan = app.loans
                  .where((l) => l.id == p.loanId)
                  .firstOrNull
                  ?.name
                  .toLowerCase() ??
              '';
          final acc = p.accountId != null
              ? (app.accountById(p.accountId!)?.name.toLowerCase() ?? '')
              : '';
          if (!loan.contains(q) &&
              !acc.contains(q) &&
              !p.notes.toLowerCase().contains(q)) continue;
        }
        allItems.add(_TxItem.fromLoanPayment(p));
      }
    }

    // 5. Loans taken: the principal that landed in an account.
    if (_filter == 'all') {
      for (final l in app.loans) {
        if (l.transferAccountId == null) continue;
        if (_accFilter != null &&
            !_accFilter!.split(',').contains(l.transferAccountId)) continue;
        if (_minAmount != null && l.principal < _minAmount!) continue;
        if (_maxAmount != null && l.principal > _maxAmount!) continue;
        if (_advCategoryFilter != null) continue;
        if (_search.isNotEmpty &&
            !l.name.toLowerCase().contains(_search.toLowerCase())) continue;
        allItems.add(_TxItem.fromLoanTaken(l));
      }
    }

    // Sort by date descending
    allItems.sort((a, b) => b.date.compareTo(a.date));

    _lastFilterSignature = currentSignature;
    _cachedItems = allItems;
    return allItems;
  }

  // Helper method `_clearSelection`: handles user action or computes derived UI state.
  void _clearSelection() {
    if (_selectedIds.isNotEmpty) {
      setState(() => _selectedIds.clear());
      context.read<AppProvider>().setTransactionSelectionMode(false);
    }
  }

  // The search field's text, so the clear button empties the field it sits in.
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final localeName = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();

    // ── The ledger, newest day first ───────────────────────────────────
    final allItems = _getFilteredItems(app);
    final groups = <String, List<_TxItem>>{};
    for (final item in allItems) {
      final key = DateFormat('yyyy-MM-dd', 'en_US').format(item.date);
      (groups[key] ??= []).add(item);
    }
    final keys = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return PopScope(
      canPop: _selectedIds.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIds.isNotEmpty) {
          _clearSelection();
        }
      },
      child: Scaffold(
        backgroundColor: Ember.bg,
        body: EmberPage(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _ledgerHeader(context, l10n, app, allItems.length),
                _searchRow(l10n),
                _typeRow(l10n),
                Expanded(
                  child: allItems.isEmpty
                      ? EmberLedgerEmpty(
                          title: l10n.transactions_noTransactions,
                          hint: l10n.transactions_tapPlusToAddOne,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 140),
                          itemCount: keys.length,
                          itemBuilder: (_, i) => _dayCard(
                            context,
                            app,
                            l10n,
                            localeName,
                            now,
                            keys[i],
                            groups[keys[i]]!,
                            i,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The top of the screen: what the ledger is and how many entries are in it,
  /// or, while rows are selected, what can be done to them.
  Widget _ledgerHeader(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    int count,
  ) {
    if (_selectedIds.isNotEmpty) {
      final n = _selectedIds.length;
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 12, 6),
        child: Row(
          children: [
            _CircleAction(
              icon: Icons.close_rounded,
              tooltip: l10n.transactions_clearSelection,
              onTap: _clearSelection,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.transactions_selectedCount(n),
                    style: const TextStyle(
                      color: Ember.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.transactions_selectedItemsCount(
                        n, Numerals.count(n)),
                    style: const TextStyle(
                      color: Ember.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (_selectedIds.every(
                (id) => app.transactions.any((t) => t.id == id)))
              _CircleAction(
                icon: Icons.edit_outlined,
                tooltip: l10n.transactions_bulkEdit,
                onTap: () => _bulkEdit(context, app),
              ),
            const SizedBox(width: 8),
            _CircleAction(
              icon: Icons.delete_outline_rounded,
              tooltip: l10n.transactions_deleteSelected,
              color: Ember.danger,
              onTap: () => _bulkDelete(context, app),
            ),
          ],
        ),
      );
    }
    return EmberHeader(
      title: l10n.transactions_transactions,
      subtitle:
          l10n.transactions_entriesCount(count, Numerals.count(count)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CircleAction(
            icon: Icons.filter_alt_outlined,
            tooltip: l10n.transactions_advancedFilters,
            active: _activeFilterCount > 0,
            badge: _activeFilterCount > 0
                ? Numerals.count(_activeFilterCount)
                : null,
            onTap: () => _openAdvancedFilter(context, app),
          ),
          const SizedBox(width: 8),
          _CircleAction(
            icon: Icons.add_rounded,
            tooltip: l10n.home_add,
            filled: true,
            onTap: () => _showAddActionSheet(context),
          ),
        ],
      ),
    );
  }

  /// The search field: one line on the ground, the same shape as the fields on
  /// the entry screen.
  Widget _searchRow(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: Ember.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Ember.lineStrong),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            const Icon(Icons.search_rounded, size: 19, color: Ember.faint),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                cursorColor: Ember.accent,
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: l10n.transactions_searchTransactions,
                  hintStyle:
                      const TextStyle(color: Ember.faint, fontSize: 13.5),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            if (_search.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    _searchCtrl.clear();
                    setState(() => _search = '');
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.close_rounded,
                        size: 17, color: Ember.muted),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// All / income / expenses / transfers, each in its own colour so the row of
  /// pills says which side of the ledger it shows before it is read.
  Widget _typeRow(AppLocalizations l10n) {
    final options = <(String, String, Color)>[
      ('all', l10n.transactions_all, Ember.text),
      ('income', l10n.transactions_income, Ember.income),
      ('expense', l10n.transactions_expenses, Ember.accent),
      ('transfer', l10n.transactions_transfers, Ember.transfer),
    ];
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: [
          for (final o in options)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Center(
                child: EmberPill(
                  label: o.$2,
                  accent: o.$3,
                  selected: _filter == o.$1,
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    setState(() => _filter = o.$1);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// One day of the ledger: the date badge, the day's word, the count, the
  /// day's net, and the rows that make it up.
  Widget _dayCard(
    BuildContext context,
    AppProvider app,
    AppLocalizations l10n,
    String localeName,
    DateTime now,
    String key,
    List<_TxItem> items,
    int index,
  ) {
    final date = DateFormat('yyyy-MM-dd', 'en_US').parse(key);

    double dayTotal = 0.0;
    for (final item in items) {
      if (item.isTx) {
        if (item.pair?.fee != null) {
          // A transfer fee is a real expense.
          dayTotal -= app.convertToMain(
            item.pair!.feeAmount,
            app.txCurrency(item.pair!.fee!),
          );
        }
        // An extra fee folded into this payment is still a real expense, even
        // though its row is not drawn.
        for (final f in item.fees) {
          dayTotal -= app.convertToMain(f.amount, app.txCurrency(f));
        }
        if (FinancialAggregations.isExcludedFromTotals(item.tx!)) continue;
        final amt = app.convertToMain(
          item.tx!.amount,
          app.txCurrency(item.tx!),
        );
        dayTotal += item.tx!.type == 'income' ? amt : -amt;
      } else if (item.isLended) {
        final amt = app.convertToMain(
          item.lended!.amount,
          app.lendedCurrency(item.lended!),
        );
        dayTotal += item.lended!.type == 'borrowed' ? amt : -amt;
      } else if (item.isContribution) {
        final goal = app.savingsGoals
            .where((g) => g.id == item.contribution!.goalId)
            .firstOrNull;
        final cCur = goal?.currency ?? app.settings.currency;
        final amt =
            app.convertToMain(item.contribution!.amount, cCur);
        dayTotal += item.contribution!.type == 'withdrawal' ? amt : -amt;
      } else if (item.isLoanPayment) {
        final loan =
            app.loans.where((l) => l.id == item.loanPayment!.loanId).firstOrNull;
        final lCur = loan?.currency ?? app.settings.currency;
        final amt = app.convertToMain(item.loanPayment!.amount, lCur);
        dayTotal -= amt;
      } else if (item.isLoanTaken) {
        dayTotal += app.convertToMain(
            item.loanTaken!.principal, item.loanTaken!.currency);
      }
    }

    final count = items.length;
    final countText =
        l10n.transactions_dayEntries(count, Numerals.count(count));
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      rows.add(_buildItemRow(context, items[i], app, l10n, localeName));
    }

    return FadeSlideIn(
      index: index,
      child: EmberDayCard(
        dayNumber: Numerals.count(date.day),
        month: emberMonthBadge(date),
        label: emberDayWord(
          date,
          now,
          today: l10n.transactions_today,
          yesterday: l10n.transactions_yesterday,
        ),
        detail: date.year == now.year
            ? countText
            : '$countText · ${Numerals.count(date.year)}',
        net: signedAmount(dayTotal.abs(), app.settings.currency,
            dayTotal >= 0 ? '+' : '-'),
        netColor:
            dayTotal > 0 ? Ember.income : (dayTotal < 0 ? Ember.accent : Ember.muted),
        children: rows,
      ),
    );
  }

  // Helper method `_showAddActionSheet`: handles user action or computes derived UI state.
  void _showAddActionSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SheetShell(
        showHandle: true,
        children: [
          ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: kDangerColor.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  const Icon(Icons.arrow_upward_rounded, color: kDangerColor),
            ),
            title: Text(
              l10n.add_transaction_expense,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                ExpensySlideUpRoute(
                  builder: (_) =>
                      const AddTransactionScreen(initialType: 'expense'),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: kSuccessColor.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_downward_rounded,
                  color: kSuccessColor),
            ),
            title: Text(
              l10n.add_transaction_income,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                ExpensySlideUpRoute(
                  builder: (_) =>
                      const AddTransactionScreen(initialType: 'income'),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.swap_horiz_rounded, color: cs.primary),
            ),
            title: Text(
              l10n.presets_transfer,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                ExpensySlideUpRoute(
                  builder: (_) =>
                      const AddTransactionScreen(initialType: 'transfer'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper method `_buildItemTile`: handles user action or computes derived UI state.
  /// One row of the ledger. Every kind of entry the ledger holds is drawn the
  /// same way: what it was, where it came from, when, and the figure. What
  /// changes between them is the mark, the colour and the tags.
  Widget _buildItemRow(
    BuildContext context,
    _TxItem item,
    AppProvider app,
    AppLocalizations l10n,
    String localeName,
  ) {
    final selectionMode = _selectedIds.isNotEmpty;

    if (item.pair != null) {
      final pr = item.pair!;
      final outCur = app.txCurrency(pr.out);
      final inCur = app.txCurrency(pr.inn);
      final same = outCur == inCur && pr.out.amount == pr.inn.amount;
      String accName(AppTransaction t) =>
          app.accountById(t.paidViaAccountId ?? t.accountId)?.name ?? '';
      final title = transferUserTitle(pr.out);
      return EmberLedgerRow(
        leading: const EmberIconWell(
            icon: Icons.swap_horiz_rounded, color: Ember.transfer),
        title: title.isNotEmpty ? title : l10n.transfer_transfer,
        subtitle: l10n.transactions_transferRoute(accName(pr.out), accName(pr.inn)),
        meta: recordedTimeLabel(pr.out.date),
        amount: formatAmount(pr.out.amount, outCur),
        amountColor: Ember.transferSoft,
        badges: [
          if (!same)
            EmberTag(
                label: formatAmount(pr.inn.amount, inCur),
                color: Ember.transfer),
          if (pr.fees.isNotEmpty)
            EmberTag(
                label: l10n.transactions_feeTag(
                    formatAmount(pr.feeAmount, app.txCurrency(pr.fee!))),
                color: Ember.accentSoft),
        ],
        hasNote: pr.out.note.isNotEmpty,
        selected: _selectedIds.contains(pr.out.id),
        selectionMode: selectionMode,
        onTap: () {
          if (selectionMode) {
            _toggleSelection(pr.out.id);
          } else {
            showTransferTransactionDialog(context, pr.out);
          }
        },
        onLongPress: () => _toggleSelection(pr.out.id),
      );
    }

    if (item.isTx) {
      final t = item.tx!;
      final data = transactionRowData(app, t, fees: item.fees);
      final cat = data.category;
      final acc = app.accountById(t.paidViaAccountId ?? t.accountId);
      final catName = cat == null
          ? ''
          : app.categoryDisplayName(cat.id, fallback: cat.name);
      // A payment drawn from several accounts names them all, joined: the row
      // must not claim it came from one of them alone.
      // A certificate's principal is stored with an English description; the
      // row names the certificate itself instead, in the app's language.
      final cert = t.certificateId == null
          ? null
          : app.certificates
              .where((c) => c.id == t.certificateId)
              .firstOrNull;
      final accountLabel = app.isAccountSplit(t.id)
          ? app
              .getAccountSplits(t.id)
              .map((sp) => app.accountById(sp.accountId)?.name ?? '')
              .where((n) => n.isNotEmpty)
              .join(' + ')
          : (acc?.name ?? '');
      return EmberLedgerRow(
        leading: CategoryDot(category: cat, size: 38, ember: true),
        title: cert?.name ?? data.title,
        subtitle: [catName, accountLabel]
            .where((s) => s.isNotEmpty)
            .join(' · '),
        meta: recordedTimeLabel(t.date),
        // A deposit into a certificate moves money out of the account and into
        // an asset; the app's own totals leave it out of income and spending
        // (FinancialAggregations.isExcludedFromTotals) and net worth does not
        // move, so the row reads as a movement, not as spending: no sign and
        // the transfer's indigo, the same as a transfer's figure.
        amount: cert != null
            ? formatAmount(
                t.amount,
                t.currency.isNotEmpty
                    ? t.currency
                    : (acc?.currency ?? app.settings.currency))
            : data.amountText,
        amountColor: cert != null
            ? Ember.transferSoft
            : (data.isIncome ? Ember.income : Ember.accent),
        badges: [
          if (cert != null)
            EmberTag(
                label: l10n.transactions_certificateTag,
                color: Ember.transferSoft,
                icon: Icons.savings_outlined),
          if (data.isSplit)
            EmberTag(
                label: l10n.transactions_splitBadge,
                color: Ember.transferSoft,
                icon: Icons.call_split_rounded),
          if (t.recurringId != null)
            EmberTag(
                label: l10n.transactions_repeatsBadge,
                color: Ember.transferSoft,
                icon: Icons.repeat_rounded),
          if (item.fees.isNotEmpty)
            EmberTag(
                label: l10n.transactions_feeTag(formatAmount(
                    feeTotal(item.fees),
                    item.fees.first.currency.isEmpty
                        ? app.settings.currency
                        : item.fees.first.currency)),
                color: Ember.accentSoft),
        ],
        hasNote: data.hasNote,
        selected: _selectedIds.contains(t.id),
        selectionMode: selectionMode,
        onTap: () {
          if (selectionMode) {
            _toggleSelection(t.id);
          } else if (app.isTransactionSplit(t.id)) {
            SplitTransactionSheet.show(
              context,
              transaction: t,
              splits: app.getSplits(t.id),
              app: app,
            );
          } else if (t.isTransfer) {
            showTransferTransactionDialog(context, t);
          } else if (t.isInvestment) {
            showCertificateTransactionDialog(context, t);
          } else {
            Navigator.push(
              context,
              ExpensySlideUpRoute(
                builder: (_) => AddTransactionScreen(existing: t),
              ),
            );
          }
        },
        onLongPress: () => _toggleSelection(t.id),
      );
    }

    if (item.isLended) {
      final l = item.lended!;
      final person = app.personById(l.personId);
      final isLent = l.type == 'lent';
      final displayCurrency = app.lendedCurrency(l);
      final personName = person?.name ?? l10n.transactions_unknown;
      final acc = l.accountId != null ? app.accountById(l.accountId!) : null;
      final color = isLent ? Ember.transferSoft : Ember.accent;
      return EmberLedgerRow(
        leading: EmberIconWell(
            icon: isLent
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            color: color),
        title: l.notes.isNotEmpty
            ? l.notes
            : (isLent
                ? l10n.transactions_lentTo(personName)
                : l10n.transactions_borrowedFrom(personName)),
        subtitle: [
          isLent ? l10n.transactions_lent : l10n.transactions_borrowed,
          acc?.name ?? '',
        ].where((s) => s.isNotEmpty).join(' · '),
        meta: recordedTimeLabel(l.date),
        amount: signedAmount(l.amount, displayCurrency, isLent ? '-' : '+'),
        amountColor: l.isSettled ? Ember.faint : color,
        amountSettled: l.isSettled,
        // The row always says where the debt stands: settled, due on a date,
        // or unsettled. A row that said nothing left the reader to guess.
        badges: [
          if (l.isSettled)
            EmberTag(label: l10n.transactions_settled, color: Ember.muted)
          else if (l.dueDate != null)
            EmberTag(
                label: l10n.transactions_due(
                    AppDate('d MMM').format(l.dueDate!)),
                color: Ember.accentSoft,
                icon: Icons.event_outlined)
          else
            EmberTag(
                label: l10n.transactions_unsettled, color: Ember.accentSoft),
        ],
        selected: _selectedIds.contains(l.id),
        selectionMode: selectionMode,
        onTap: () {
          if (selectionMode) {
            _toggleSelection(l.id);
          } else if (person != null) {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => LendedPersonScreen(person: person)),
            );
          }
        },
        onLongPress: () => _toggleSelection(l.id),
      );
    }

    if (item.isContribution) {
      final c = item.contribution!;
      final isContrib = c.type == 'contribution';
      final goal =
          app.savingsGoals.where((g) => g.id == c.goalId).firstOrNull;
      final acc = app.accountById(c.accountId);
      final color = goal != null ? Color(goal.colorValue) : Ember.income;
      return EmberLedgerRow(
        leading: EmberIconWell(icon: Icons.savings_outlined, color: color),
        title: isContrib
            ? l10n.transactions_goalContribution
            : l10n.transactions_goalWithdrawal,
        subtitle: [goal?.name ?? '', acc?.name ?? '', c.note]
            .where((s) => s.isNotEmpty)
            .join(' · '),
        meta: recordedTimeLabel(c.date),
        amount: signedAmount(c.amount,
            goal?.currency ?? app.settings.currency, isContrib ? '-' : '+'),
        amountColor: isContrib ? Ember.accent : Ember.income,
        selected: _selectedIds.contains(c.id),
        selectionMode: selectionMode,
        onTap: () {
          if (selectionMode) {
            _toggleSelection(c.id);
          } else if (goal != null) {
            Navigator.push(
              context,
              ExpensyRoute(
                  builder: (_) => SavingsGoalDetailScreen(goal: goal)),
            );
          }
        },
        onLongPress: () => _toggleSelection(c.id),
      );
    }

    if (item.isLoanPayment) {
      final p = item.loanPayment!;
      final loan = app.loans.where((l) => l.id == p.loanId).firstOrNull;
      final acc = p.accountId != null ? app.accountById(p.accountId!) : null;
      final displayCurrency = acc?.currency ?? p.currency;
      return EmberLedgerRow(
        leading: const EmberIconWell(
            icon: Icons.account_balance_outlined, color: Ember.transferSoft),
        title: loan?.name ?? l10n.transactions_loanFallback,
        subtitle: [acc?.name ?? '', l10n.transactions_loanPayment]
            .where((s) => s.isNotEmpty)
            .join(' · '),
        meta: recordedTimeLabel(p.date),
        amount: signedAmount(p.amount, displayCurrency, '-'),
        amountColor: Ember.accent,
        selected: _selectedIds.contains(p.id),
        selectionMode: selectionMode,
        onTap: () {
          if (selectionMode) {
            _toggleSelection(p.id);
          } else if (loan != null) {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => LoanDetailScreen(loan: loan)),
            );
          }
        },
        onLongPress: () => _toggleSelection(p.id),
      );
    }

    if (item.isLoanTaken) {
      final l = item.loanTaken!;
      final acc = app.accountById(l.transferAccountId!);
      return EmberLedgerRow(
        leading: const EmberIconWell(
            icon: Icons.account_balance_outlined, color: Ember.income),
        title: l.name,
        subtitle: [acc?.name ?? '', l10n.transactions_loanReceived]
            .where((s) => s.isNotEmpty)
            .join(' · '),
        meta: recordedTimeLabel(l.startDate),
        amount:
            signedAmount(l.principal, acc?.currency ?? l.currency, '+'),
        amountColor: Ember.income,
        onTap: () {
          Navigator.push(
            context,
            ExpensyRoute(builder: (_) => LoanDetailScreen(loan: l)),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }

  // Bulk Edit: change any ONE of Date/Category/Amount/Account/Title/Note
  // for every selected transaction via the shared sheet.
  Future<void> _bulkEdit(BuildContext context, AppProvider app) async {
    final l10n = AppLocalizations.of(context)!;
    final ids = _selectedIds.toList();
    final updated = await showBulkEditSheet(context, ids);
    if (updated != null) {
      _clearSelection();
      if (context.mounted) {
        showAppSnackbar(context, l10n.bulkEdit_updatedCount(updated, Numerals.count(updated)));
      }
    }
  }

  // Helper method `_bulkDelete`: handles user action or computes derived UI state.
  Future<void> _bulkDelete(BuildContext context, AppProvider app) async {
    final idsToDelete = _selectedIds.toList();
    _clearSelection();

    final undoActions = <VoidCallback>[];
    for (final id in idsToDelete) {
      if (app.transactions.any((t) => t.id == id)) {
        undoActions.add(await app.deleteTransactionWithUndo(id));
      } else if (app.lended.any((l) => l.id == id)) {
        undoActions.add(await app.deleteLendedWithUndo(id));
      } else if (app.loanPayments.any((p) => p.id == id)) {
        undoActions.add(await app.deleteLoanPaymentWithUndo(id));
      } else if (app.savingsContributions.any((c) => c.id == id)) {
        undoActions.add(await app.deleteSavingsContributionWithUndo(id));
      }
    }

    if (context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      showAppSnackbar(
        context,
        l10n.transactions_deletedCount(idsToDelete.length, Numerals.count(idsToDelete.length)),
        onUndo: () {
          for (final undo in undoActions.reversed) {
            undo();
          }
        },
      );
    }
  }

  /// The account plus any debit cards linked to it.
  Set<String> _accountFamily(AppProvider app, String id) => {
        id,
        for (final a in app.accounts)
          if (a.isDebit && a.linkedAccountId == id) a.id,
      };

  // Helper method `_openAdvancedFilter`: handles user action or computes derived UI state.
  void _openAdvancedFilter(BuildContext context, AppProvider app) {
    showModalBottomSheet(
      sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      builder: (_) => _AdvancedFilterSheet(
        initialMinAmount: _minAmount,
        initialMaxAmount: _maxAmount,
        initialCategory: _advCategoryFilter,
        initialDebt:
            (_filter == 'lent' || _filter == 'borrowed') ? _filter : null,
        initialAccountId: _accFilter,
        app: app,
        onApply: (minAmt, maxAmt, catId, debt, accId) {
          setState(() {
            if (debt != null) {
              _filter = debt;
            } else if (_filter == 'lent' || _filter == 'borrowed') {
              _filter = 'all';
            }
            _accFilter = accId;
            _minAmount = minAmt;
            _maxAmount = maxAmt;
            _advCategoryFilter = catId;
          });
        },
      ),
    );
  }
}

// ── Unified display item wrapper ────────────────────────────────────────────
class _TxItem {
  /// Set for a merged transfer row; [tx] is then the money-out leg.
  TransferPair? pair;
  final AppTransaction? tx;
  /// Fee rows charged on [tx] itself (an extra fee on a single payment). A
  /// transfer's fee travels inside [pair] instead.
  final List<AppTransaction> fees;
  final LendedMoney? lended;
  final SavingsContribution? contribution;
  final LoanPayment? loanPayment;
  final Loan? loanTaken;
  final DateTime date;

  _TxItem.fromTransfer(TransferPair p)
      : pair = p,
        tx = p.out,
        fees = const [],
        lended = null,
        contribution = null,
        loanPayment = null,
        loanTaken = null,
        date = p.out.date;
  _TxItem.fromTx(this.tx, {this.fees = const []})
      : lended = null,
        contribution = null,
        loanPayment = null,
        loanTaken = null,
        date = tx!.date;
  _TxItem.fromLended(this.lended)
      : tx = null,
        fees = const [],
        contribution = null,
        loanPayment = null,
        loanTaken = null,
        date = lended!.date;
  _TxItem.fromContribution(this.contribution)
      : tx = null,
        fees = const [],
        lended = null,
        loanPayment = null,
        loanTaken = null,
        date = contribution!.date;
  _TxItem.fromLoanPayment(this.loanPayment)
      : tx = null,
        fees = const [],
        lended = null,
        contribution = null,
        loanTaken = null,
        date = loanPayment!.date;
  _TxItem.fromLoanTaken(this.loanTaken)
      : tx = null,
        fees = const [],
        lended = null,
        contribution = null,
        loanPayment = null,
        date = loanTaken!.startDate;

  bool get isTx => tx != null;
  bool get isLended => lended != null;
  bool get isContribution => contribution != null;
  bool get isLoanPayment => loanPayment != null;
  bool get isLoanTaken => loanTaken != null;
}

// ── Advanced Filter Sheet ───────────────────────────────────────────────────
class _AdvancedFilterSheet extends StatefulWidget {
  final double? initialMinAmount;
  final double? initialMaxAmount;
  final String? initialCategory;
  final String? initialDebt;
  final String? initialAccountId;
  final AppProvider app;
  final void Function(double? min, double? max, String? category, String? debt,
      String? accountId) onApply;

  const _AdvancedFilterSheet({
    this.initialMinAmount,
    this.initialMaxAmount,
    this.initialCategory,
    this.initialDebt,
    this.initialAccountId,
    required this.app,
    required this.onApply,
  });

  @override
  State<_AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<_AdvancedFilterSheet> {
  final _minCtrl = TextEditingController();
  final _maxCtrl = TextEditingController();
  String? _catId;
  String? _debt;
  String? _accId;
  Set<String> get _accSel =>
      _accId == null ? <String>{} : _accId!.split(',').toSet();
  TextEditingController? _activeNumericCtrl;
  bool _showKeypad = false;
  String get _cur => widget.app.settings.currency;

  /// One chip per real account: a debit card linked to a bank is the same
  /// money as that bank (it used to show up as a second NBE / CIB chip).
  List<Account> get _filterAccounts => widget.app.accounts
      .where((a) => !(a.isDebit &&
          a.linkedAccountId != null &&
          a.linkedAccountId!.isNotEmpty))
      .toList();

  @override
  void initState() {
    super.initState();
    if (widget.initialMinAmount != null) {
      _minCtrl.text = widget.initialMinAmount.toString();
    }
    if (widget.initialMaxAmount != null) {
      _maxCtrl.text = widget.initialMaxAmount.toString();
    }
    _catId = widget.initialCategory;
    _debt = widget.initialDebt;
    _accId = widget.initialAccountId;
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  void _apply() {
    AppHaptics.tap(context, HapticStrength.light);
    widget.onApply(
      ExpressionEvaluator.evaluate(_minCtrl.text),
      ExpressionEvaluator.evaluate(_maxCtrl.text),
      _catId,
      _debt,
      _accId,
    );
    Navigator.pop(context);
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsetsDirectional.only(bottom: 8, top: 16, start: 2),
        child: Text(
          text,
          style: const TextStyle(
            color: Ember.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      );

  /// One bound of the amount range. The field is read-only and opens the
  /// keypad, so a range can hold an expression the way every amount field in
  /// the app can.
  Widget _amountField(TextEditingController ctrl, String label) {
    final active = _activeNumericCtrl == ctrl;
    return EmberField(
      label: label,
      child: TextField(
        controller: ctrl,
        readOnly: true,
        showCursor: true,
        onTap: () {
          FocusScope.of(context).unfocus();
          setState(() {
            _activeNumericCtrl = ctrl;
            _showKeypad = true;
          });
        },
        style: const TextStyle(
            color: Ember.text, fontSize: 15, fontWeight: FontWeight.w700),
        decoration: const InputDecoration(
          isDense: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: '0',
          hintStyle: TextStyle(color: Ember.faint, fontSize: 15),
          contentPadding: EdgeInsets.zero,
        ),
      ),
      trailing: IconButton(
        icon: Icon(
          _showKeypad && active
              ? Icons.keyboard_hide_outlined
              : Icons.dialpad_outlined,
          size: 19,
          color: Ember.accent,
        ),
        onPressed: () {
          AppHaptics.tap(context, HapticStrength.light);
          FocusScope.of(context).unfocus();
          setState(() {
            if (_showKeypad && _activeNumericCtrl == ctrl) {
              _showKeypad = false;
            } else {
              _activeNumericCtrl = ctrl;
              _showKeypad = true;
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kbOpen = MediaQuery.of(context).viewInsets.bottom > 100;
    final showPad = _showKeypad && !kbOpen;
    final currency = Numerals.currency(_cur);
    // The three category filters the ledger can be opened at, named the way
    // the rest of the app names them rather than in English on an Arabic
    // screen.
    final balanceName =
        widget.app.categoryDisplayName('cw_balance', fallback: '');
    final gam3yaName =
        widget.app.categoryDisplayName('cw_fin_gam3ya', fallback: '');
    return EmberPage(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: Ember.surfaceSunken,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Ember.lineStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 12, 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.transactions_advancedFilters,
                      style: const TextStyle(
                        color: Ember.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      widget.onApply(null, null, null, null, null);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        l10n.transactions_clearAll,
                        style: const TextStyle(
                          color: Ember.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                children: [
                  _sectionLabel(l10n.transactions_amountRange),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _amountField(
                            _minCtrl,
                            '${l10n.transactions_minAmount} ($currency)'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _amountField(
                            _maxCtrl,
                            '${l10n.transactions_maxAmount} ($currency)'),
                      ),
                    ],
                  ),
                  _sectionLabel(l10n.home_accounts),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in _filterAccounts)
                        EmberPill(
                          label: a.name,
                          accent: Color(a.colorValue),
                          selected: _accSel.contains(a.id),
                          onTap: () => setState(() {
                            final set = {..._accSel};
                            set.contains(a.id)
                                ? set.remove(a.id)
                                : set.add(a.id);
                            _accId = set.isEmpty ? null : set.join(',');
                          }),
                        ),
                    ],
                  ),
                  _sectionLabel(l10n.transactions_debtsSection),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      EmberPill(
                        label: l10n.transactions_lent,
                        accent: Ember.transferSoft,
                        selected: _debt == 'lent',
                        onTap: () => setState(
                            () => _debt = _debt == 'lent' ? null : 'lent'),
                      ),
                      EmberPill(
                        label: l10n.transactions_borrowed,
                        accent: Ember.accentSoft,
                        selected: _debt == 'borrowed',
                        onTap: () => setState(() =>
                            _debt = _debt == 'borrowed' ? null : 'borrowed'),
                      ),
                    ],
                  ),
                  _sectionLabel(l10n.recurring_category),
                  CategoryChipPicker(
                    categories: widget.app.userCategories
                        .where((c) => c.id != 'cw_balance')
                        .toList(),
                    selectedId: _catId,
                    onSelected: (id) => setState(() => _catId = id),
                  ),
                  _sectionLabel(l10n.transactions_moreFilters),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (balanceName.isNotEmpty)
                        EmberPill(
                          label: balanceName,
                          accent: Ember.muted,
                          selected: _catId == 'cw_balance',
                          onTap: () => setState(() => _catId =
                              _catId == 'cw_balance' ? null : 'cw_balance'),
                        ),
                      EmberPill(
                        label: gam3yaName.isNotEmpty
                            ? gam3yaName
                            : l10n.gam3ya_title,
                        accent: Ember.income,
                        selected: _catId == 'cw_fin_gam3ya',
                        onTap: () => setState(() => _catId =
                            _catId == 'cw_fin_gam3ya' ? null : 'cw_fin_gam3ya'),
                      ),
                      EmberPill(
                        label: l10n.transactions_instalmentsFilter,
                        accent: Ember.transfer,
                        selected: _catId == '__instalment',
                        onTap: () => setState(() => _catId =
                            _catId == '__instalment' ? null : '__instalment'),
                      ),
                    ],
                  ),
                  if (showPad && _activeNumericCtrl != null) ...[
                    const SizedBox(height: 14),
                    AppNumericKeypad(
                      controller: _activeNumericCtrl!,
                      compact: true,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                child: EmberSaveButton(
                  label: l10n.transactions_applyFilters,
                  color: Ember.saveExpense,
                  onPressed: _apply,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round action on the ledger's top edge: filter, add, or one of the
/// selection actions. One shape for all of them, so the header reads as one
/// row of controls in both languages.
class _CircleAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;
  final bool filled;
  final bool active;
  final String? badge;

  const _CircleAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
    this.filled = false,
    this.active = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final ink = filled ? Ember.accent : (color ?? (active ? Ember.accent : Ember.muted));
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: filled ? Ember.tint(Ember.accent, 0.18) : Ember.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: filled || active
                ? Ember.tint(Ember.accent, 0.45)
                : Ember.lineStrong,
          ),
        ),
        child: Icon(icon, size: 19, color: ink),
      ),
    );
    return Tooltip(
      message: tooltip,
      child: badge == null
          ? button
          : Stack(
              clipBehavior: Clip.none,
              children: [
                button,
                PositionedDirectional(
                  top: -4,
                  end: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Ember.accent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Ember.bg, width: 1.5),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Color(0xFF1A0705),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
