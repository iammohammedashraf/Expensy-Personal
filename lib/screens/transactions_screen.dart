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
import '../theme/glass.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/transactions/bulk_edit_sheet.dart';
import '../widgets/fintech_components.dart';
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
import '../widgets/transfer_pair_tile.dart';
import '../widgets/coming_sheet.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/transactions/transaction_detail_sheet.dart';
import '../widgets/transactions/transaction_row.dart';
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

  /// Opens filtered to a period, so a period figure on another screen can be
  /// opened as the transactions behind it. Both ends are inclusive; either may
  /// be null, and the range then runs to the end of the list in that direction.
  final DateTime? initialFrom;
  final DateTime? initialTo;
  const TransactionsScreen(
      {super.key,
      this.initialAccountId,
      this.initialCategoryId,
      this.initialType,
      this.initialFrom,
      this.initialTo});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

// ── class _TransactionsScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _TransactionsScreenState.
class _TransactionsScreenState extends State<TransactionsScreen> {
  String _search = '';
  late String _filter = widget.initialType ?? 'all'; // all|income|expense

  /// The lift behind the page, in the colour of the filter that is on. The
  /// figures keep their own meaning colours; only the ground's warmth moves.
  Color get _filterGlow => switch (_filter) {
        // Mint and indigo are far more luminous than the warm red, so they
        // carry a lower alpha: at the red's alpha they flood the page instead
        // of lifting it.
        'income' => const Color(0x1E35D6BE),
        'expense' => const Color(0x59FF5A45),
        'transfer' => const Color(0x267B8CF7),
        _ => Ember.glow,
      };

  /// The page's own accent, the same hue as the ground's warmth.
  Color get _filterAccent => switch (_filter) {
        'income' => Ember.income,
        'expense' => Ember.accent,
        'transfer' => Ember.transfer,
        _ => Ember.accent,
      };
  late String? _accFilter = widget.initialAccountId;

  // New selections & advanced filters
  final Set<String> _selectedIds = {};

  // Bringing a row into view for the activity log: the controller the list
  // scrolls with, and the keys the rows register themselves under.
  final ScrollController _scroll = ScrollController();
  final Map<String, GlobalKey> _rowKeys = {};
  AppProvider? _revealApp;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.read<AppProvider>();
    if (app != _revealApp) {
      _revealApp?.revealNotifier.removeListener(_onReveal);
      _revealApp = app;
      app.revealNotifier.addListener(_onReveal);
      _onReveal();
    }
  }

  @override
  void dispose() {
    _revealApp?.revealNotifier.removeListener(_onReveal);
    _scroll.dispose();
    super.dispose();
  }

  void _onReveal() {
    final app = _revealApp;
    final req = app?.reveal;
    if (app == null || req == null || !mounted) return;
    final cut = req.indexOf(':');
    if (cut < 0) return;
    final kind = req.substring(0, cut);
    final id = req.substring(cut + 1);
    if (kind != 'transaction' && kind != 'lended') return;
    app.clearReveal();
    _revealRow(app, kind, id);
  }

  /// Walks the list down until the row exists, brings it into view, and only
  /// then asks for the highlight: a row lit while it is still off screen is a
  /// flash nobody sees. Bounded, so a row that is not in this list ends the
  /// walk instead of spinning.
  Future<void> _revealRow(AppProvider app, String kind, String id) async {
    for (var step = 0; step < 40; step++) {
      if (!mounted) return;
      final ctx = _rowKeys[id]?.currentContext;
      if (ctx != null) {
        await Scrollable.ensureVisible(ctx,
            alignment: 0.35, duration: const Duration(milliseconds: 220));
        if (mounted) app.requestHighlight(kind, id);
        return;
      }
      if (!_scroll.hasClients) break;
      final pos = _scroll.position;
      final next = (pos.pixels + pos.viewportDimension * 0.8)
          .clamp(0.0, pos.maxScrollExtent);
      if ((next - pos.pixels).abs() < 1) break;
      _scroll.jumpTo(next);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) app.requestHighlight(kind, id);
  }

  // A day ahead of today reads as closed and opens itself once 48 hours or
  // less remain before it. These two sets remember what he did by hand.
  final Set<String> _daysClosedByHand = {};
  final Set<String> _daysOpenedByHand = {};

  bool _dayOpen(String key, DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (!day.isAfter(today)) return true;
    if (_daysClosedByHand.contains(key)) return false;
    if (_daysOpenedByHand.contains(key)) return true;
    return day.difference(now).inHours <= 48;
  }

  void _toggleDay(String key, DateTime day) {
    setState(() {
      if (_dayOpen(key, day)) {
        _daysClosedByHand.add(key);
        _daysOpenedByHand.remove(key);
      } else {
        _daysOpenedByHand.add(key);
        _daysClosedByHand.remove(key);
      }
    });
  }
  double? _minAmount;
  double? _maxAmount;
  late DateTime? _from = widget.initialFrom;
  late DateTime? _to = widget.initialTo;
  late String? _advCategoryFilter = widget.initialCategoryId;

  int get _activeFilterCount =>
      (_minAmount != null || _maxAmount != null ? 1 : 0) +
      (_from != null || _to != null ? 1 : 0) +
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
      _from,
      _to,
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
        // A bill's parts are drawn on the bill itself, not as rows of their
        // own: the money still moves, and Cash still shows it in its own
        // history, but the ledger counts the day the way he spent it.
        if (t.categoryId == 'sys_bill_share') continue;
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
      // A receivable a bill wrote belongs to that bill's row, not to a row of
      // its own; it still counts in People owe you and on the person's page.
      final billWrittenDebts = {
        for (final s in app.billShares)
          if ((s.lendedId ?? '').isNotEmpty) s.lendedId!,
      };
      for (final l in app.lended) {
        if (billWrittenDebts.contains(l.id)) continue;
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

    // A period, when the list was opened to one. Both ends are inclusive: the
    // start of the first day and the last instant of the last day, so a range
    // picked as a single day holds that day rather than nothing.
    if (_from != null || _to != null) {
      final lo = _from == null
          ? null
          : DateTime(_from!.year, _from!.month, _from!.day);
      final hi = _to == null
          ? null
          : DateTime(_to!.year, _to!.month, _to!.day, 23, 59, 59, 999);
      allItems.removeWhere((it) =>
          (lo != null && it.date.isBefore(lo)) ||
          (hi != null && it.date.isAfter(hi)));
    }

    // Sort by date descending
    allItems.sort((a, b) => b.date.compareTo(a.date));

    _lastFilterSignature = currentSignature;
    _cachedItems = allItems;
    return allItems;
  }

  // One end of the period, in the reader's own digits. A missing end prints as
  // an ellipsis rather than as a date, because "no end" is not a day.
  String _rangeEnd(DateTime? d) =>
      d == null ? '…' : Numerals.digits(DateFormat('d/M/yyyy').format(d));

  // Helper method `_clearSelection`: handles user action or computes derived UI state.
  void _clearSelection() {
    if (_selectedIds.isNotEmpty) {
      setState(() => _selectedIds.clear());
      context.read<AppProvider>().setTransactionSelectionMode(false);
    }
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    // ── Memoized filtered item list ─────────────────────────────────────
    final allItems = _getFilteredItems(app);

    // No future entry sits in the ledger at all. The ones inside 48 hours
    // have their own list, so they are not buried; the rest are reached
    // through a list of dates.
    final soon = allItems
        .map((i) => i.tx)
        .whereType<AppTransaction>()
        .where(isDueSoon)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final coming = allItems
        .map((i) => i.tx)
        .whereType<AppTransaction>()
        .where((t) => isComingEntry(t) && !isDueSoon(t))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final futureIds = {...soon.map((t) => t.id), ...coming.map((t) => t.id)};
    final mainItems = allItems
        .where((i) => i.tx == null || !futureIds.contains(i.tx!.id))
        .toList();

    // Group by date
    final groups = <String, List<_TxItem>>{};
    for (final item in mainItems) {
      final key = DateFormat('yyyy-MM-dd', 'en_US').format(item.date);
      (groups[key] ??= []).add(item);
    }
    // Today first, then the past days newest first. No future day is here.
    final todayKey = DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now());
    final pastKeys = groups.keys.where((k) => k != todayKey).toList()
      ..sort((a, b) => b.compareTo(a));
    final keys = [
      if (groups.containsKey(todayKey)) todayKey,
      ...pastKeys,
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: _selectedIds.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIds.isNotEmpty) {
          _clearSelection();
        }
      },
      // The ground's warmth follows the filter that is on: neutral on All,
      // mint on Income, the expense red on Expenses, the transfer indigo on
      // Transfers. A hue shift in the lift behind the cards, never a wash.
      child: EmberPage(
      screenId: 'transactions',
        glowColor: _filterGlow,
        child: Scaffold(
        // Transparent, so the page is EmberPage's ground and its warm lift
        // rather than a flat black sheet painted over them.
        backgroundColor: Colors.transparent,
        appBar: null,
        body: Column(
          children: [
            // ── Edge-to-Edge Header (Normal or Selection Mode) ──────────
            if (_selectedIds.isNotEmpty)
              FintechHeader(
                title: l10n.transactions_selectedCount(
                    _selectedIds.length,
                    Numerals.count(_selectedIds.length)),
                subtitle:
                    l10n.transactions_selectedItemsCount(_selectedIds.length, Numerals.count(_selectedIds.length)),
                leading: FintechCircleButton(
                  icon: Icons.close_rounded,
                  tooltip: l10n.transactions_clearSelection,
                  onTap: _clearSelection,
                ),
                actions: [
                  if (_selectedIds.every(
                      (id) => app.transactions.any((t) => t.id == id))) ...[
                    FintechCircleButton(
                      icon: Icons.edit_outlined,
                      tooltip: l10n.transactions_bulkEdit,
                      color: Ember.muted.withValues(alpha: isDark ? 0.25 : 0.15),
                      iconColor: Ember.muted,
                      onTap: () => _bulkEdit(context, app),
                    ),
                    const SizedBox(width: 8),
                  ],
                  FintechCircleButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: l10n.transactions_deleteSelected,
                    color: cs.error.withValues(alpha: isDark ? 0.25 : 0.15),
                    iconColor: cs.error,
                    onTap: () => _bulkDelete(context, app),
                  ),
                ],
              )
            else
              FintechHeader(
                title: l10n.transactions_transactions,
                subtitle: l10n.transactions_entriesCount(allItems.length, Numerals.count(allItems.length)),
                actions: [
                  Badge(
                    isLabelVisible: _activeFilterCount > 0,
                    label: Text('$_activeFilterCount'),
                    child: FintechCircleButton(
                      icon: Icons.filter_alt_outlined,
                      tooltip: l10n.transactions_advancedFilters,
                      color: (_activeFilterCount > 0)
                          ? Ember.muted.withValues(alpha: isDark ? 0.25 : 0.15)
                          : null,
                      iconColor: (_activeFilterCount > 0) ? Ember.muted : null,
                      onPressed: () => _openAdvancedFilter(context, app),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FintechCircleButton(
                    icon: Icons.add_rounded,
                    tooltip: l10n.home_add,
                    color: Ember.tint(_filterAccent, 0.18),
                    iconColor: _filterAccent,
                    onPressed: () => _showAddActionSheet(context),
                  ),
                ],
              ),

            // ── The period, when the list was opened to one ─────────────
            // A range arrives from a period figure on another screen, so the
            // list says so and offers to clear it: a filter the reader cannot
            // see is a filter they will read as missing money.
            if (_from != null || _to != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                child: Row(children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Ember.tint(_filterAccent, isDark ? 0.14 : 0.10),
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: Ember.tint(_filterAccent, 0.25)),
                      ),
                      child: Row(children: [
                        Icon(Icons.date_range_rounded,
                            size: 16, color: _filterAccent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${l10n.transactions_dateRange}: '
                            '${_rangeEnd(_from)} – ${_rangeEnd(_to)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FintechCircleButton(
                    icon: Icons.close_rounded,
                    tooltip: l10n.transactions_dateRangeClear,
                    onTap: () => setState(() {
                      _from = null;
                      _to = null;
                    }),
                  ),
                ]),
              ),

            // ── Modern Search Bar ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Ember.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Ember.line),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: l10n.transactions_searchTransactions,
                    hintStyle: TextStyle(
                      fontSize: 13.5,
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => setState(() => _search = ''),
                          )
                        : null,
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
            ),

            // ── Modern Filter Pills ─────────────────────────────────────
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                children: [
                  for (final f in [
                    ('all', l10n.transactions_all, kSuccessColorValue),
                    ('income', l10n.transactions_income, kSuccessColorValue),
                    ('expense', l10n.transactions_expenses, kDangerColorValue),
                    (
                      'transfer',
                      l10n.transactions_transfers,
                      cs.primary.toARGB32()
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: _FilterPill(
                        label: f.$2,
                        color: Color(f.$3),
                        selected: _filter == f.$1,
                        onTap: () => setState(() => _filter = f.$1),
                      ),
                    ),
                ],
              ),
            ),

            // ── Two quiet lines: due soon, and further out ──────────────
            if (soon.isNotEmpty)
              _quietLine(
                key: const Key('soonLine'),
                label: l10n.coming_soonLine(Numerals.count(soon.length)),
                onTap: () => showDueSoonSheet(context, entries: soon),
              ),
            if (coming.isNotEmpty)
              _quietLine(
                key: const Key('comingLine'),
                label: l10n.coming_line(Numerals.count(coming.length)),
                onTap: () => showComingSheet(context, entries: coming),
              ),

            // ── The day ledgers ─────────────────────────────────────────
            Expanded(
              child: mainItems.isEmpty
                  ? EmptyState(
                      icon: Icons.receipt_long_outlined,
                      message: l10n.transactions_noTransactions,
                      subMessage: l10n.transactions_tapPlusToAddOne,
                    )
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(0, 6, 0, 140),
                      itemCount: keys.length,
                      itemBuilder: (_, i) {
                        final key = keys[i];
                        final items = groups[key]!;
                        final date = DateFormat('yyyy-MM-dd', 'en_US').parse(key);
                        final now = DateTime.now();
                        String label;
                        if (DateFormat('yyyy-MM-dd', 'en_US').format(now) == key) {
                          label = l10n.transactions_today;
                        } else if (DateFormat('yyyy-MM-dd', 'en_US').format(
                                now.subtract(const Duration(days: 1))) ==
                            key) {
                          label = l10n.transactions_yesterday;
                        } else {
                          // The same helper the row's own date uses, told the
                          // language this screen is drawing in: the header and
                          // the row under it cannot disagree about the month
                          // or the day's position.
                          label = emberDateLong(date,
                              Localizations.localeOf(context).languageCode,
                              pattern: 'd MMMM yyyy');
                        }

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
                            // An extra fee folded into this payment is still a
                            // real expense, even though its row is not drawn.
                            for (final f in item.fees) {
                              dayTotal -= app.convertToMain(
                                  f.amount, app.txCurrency(f));
                            }
                            if (FinancialAggregations.isExcludedFromTotals(
                                item.tx!)) continue;
                            final amt = app.convertToMain(
                              item.tx!.amount,
                              app.txCurrency(item.tx!),
                            );
                            dayTotal += item.tx!.type == 'income' ? amt : -amt;
                          } else if (item.isLended) {
                            // A debt with no account behind it moved no money:
                            // it records who owes what, it is not a movement in
                            // the day. A bill's receivable is exactly that - the
                            // bill is already the spending.
                            if (item.lended!.accountId == null) continue;
                            final amt = app.convertToMain(
                              item.lended!.amount,
                              app.lendedCurrency(item.lended!),
                            );
                            dayTotal +=
                                item.lended!.type == 'borrowed' ? amt : -amt;
                          } else if (item.isContribution) {
                            final goal = app.savingsGoals
                                .where((g) => g.id == item.contribution!.goalId)
                                .firstOrNull;
                            final cCur =
                                goal?.currency ?? app.settings.currency;
                            final amt = app.convertToMain(
                                item.contribution!.amount, cCur);
                            dayTotal += item.contribution!.type == 'withdrawal'
                                ? amt
                                : -amt;
                          } else if (item.isLoanPayment) {
                            final loan = app.loans
                                .where((l) => l.id == item.loanPayment!.loanId)
                                .firstOrNull;
                            final lCur =
                                loan?.currency ?? app.settings.currency;
                            final amt = app.convertToMain(
                                item.loanPayment!.amount, lCur);
                            dayTotal -= amt;
                          } else if (item.isLoanTaken) {
                            dayTotal += app.convertToMain(
                                item.loanTaken!.principal,
                                item.loanTaken!.currency);
                          }
                        }

                        return FadeSlideIn(
                            index: i,
                            child: FintechContainedLedger(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              dividerIndent: 66,
                              header: GestureDetector(
                                key: Key('dayHeader_$key'),
                                behavior: HitTestBehavior.opaque,
                                onTap: date.isAfter(DateTime.now())
                                    ? () => _toggleDay(key, date)
                                    : null,
                                child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 12, 16, 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.2,
                                        color: Ember.muted,
                                      ),
                                    ),
                                    // The header carries a figure whenever
                                    // the rows are hidden, and whenever there
                                    // is more than one row to add up.
                                    if (items.length > 1 ||
                                        !_dayOpen(key, date))
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // The account page's day header answers
                                        // what the day did to the account. This
                                        // one answers what came in minus what
                                        // went out, so it says so: two headers
                                        // that look alike should not disagree
                                        // without a word between them.
                                        Text(
                                          l10n.transactions_dayNet,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Ember.faint,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        EmberMoney(
                                      signedAmount(
                                          dayTotal.abs(),
                                          app.settings.currency,
                                          dayTotal >= 0 ? '+' : '-'),
                                      size: 12,
                                      weight: FontWeight.w700,
                                      // Closed, it reads as pending money
                                      // does: muted, so the day says what it
                                      // is worth without shouting.
                                      color: !_dayOpen(key, date)
                                          ? Ember.muted
                                          : (dayTotal > 0
                                              ? Ember.income
                                              : (dayTotal < 0
                                                  ? Ember.accent
                                                  : cs.onSurface.withValues(
                                                      alpha: 0.5))),
                                        ),
                                      ],
                                    ),
                                    if (date.isAfter(DateTime.now()))
                                      Icon(
                                        _dayOpen(key, date)
                                            ? Icons.keyboard_arrow_up_rounded
                                            : Icons.keyboard_arrow_down_rounded,
                                        size: 18,
                                        color: Ember.faint,
                                      ),
                                  ],
                                ),
                              ),
                              ),
                              children: [
                                if (_dayOpen(key, date))
                                  for (int idx = 0; idx < items.length; idx++)
                                    _flashWrap(items[idx],
                                        _buildItemTile(context, items[idx], app)),
                              ],
                            ));
                      },
                    ),
            ),
          ],
        ),
      ),
        ),
      );
  }

  Widget _quietLine({
    required Key key,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
      child: GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          children: [
            const Icon(Icons.schedule_rounded, size: 15, color: Ember.muted),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    color: Ember.muted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700)),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: Ember.faint),
          ],
        ),
      ),
    );
  }

  // Helper method `_showAddActionSheet`: handles user action or computes derived UI state.
  void _showAddActionSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    showGlassSheet(
      context,
      builder: (ctx) => SheetShell(
        showHandle: true,
        children: [
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Ember.accent.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  const Icon(Icons.arrow_upward_rounded, color: Ember.accent),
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
          )),
          const SizedBox(height: 8),
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Ember.income.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_downward_rounded,
                  color: Ember.income),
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
          )),
          const SizedBox(height: 8),
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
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
          )),
        ],
      ),
    );
  }

  /// Wraps a row so a request from the activity log can light it up where it
  /// sits. The kind is the one the log records for that row.
  Widget _flashWrap(_TxItem item, Widget child) {
    final String? id;
    final String kind;
    if (item.tx != null) {
      id = item.tx!.id;
      kind = 'transaction';
    } else if (item.pair != null) {
      id = item.pair!.out.id;
      kind = 'transaction';
    } else if (item.lended != null) {
      id = item.lended!.id;
      kind = 'lended';
    } else if (item.contribution != null) {
      id = item.contribution!.id;
      kind = 'goal';
    } else if (item.loanPayment != null) {
      id = item.loanPayment!.id;
      kind = 'loan';
    } else {
      id = null;
      kind = 'transaction';
    }
    if (id == null) return child;
    return FlashOnTarget(
      // One stable key per row, so the reveal can find it after a scroll.
      key: _rowKeys.putIfAbsent(id, () => GlobalKey()),
      kind: kind,
      id: id,
      radius: 14,
      child: child,
    );
  }

  // Helper method `_buildItemTile`: handles user action or computes derived UI state.
  Widget _buildItemTile(BuildContext context, _TxItem item, AppProvider app) {
    if (item.pair != null) {
      final pr = item.pair!;
      final outCur = app.txCurrency(pr.out);
      final inCur = app.txCurrency(pr.inn);
      final same = outCur == inCur && pr.out.amount == pr.inn.amount;
      String acc(AppTransaction t) =>
          app.accountById(t.paidViaAccountId ?? t.accountId)?.name ?? '';
      // The tab under the row's name is blended from the two accounts' own
      // colours, so the tile needs them, not just their names.
      final outAcc = app.accountById(pr.out.paidViaAccountId ?? pr.out.accountId);
      final inAcc = app.accountById(pr.inn.paidViaAccountId ?? pr.inn.accountId);
      return TransferPairTile(
        fromName: acc(pr.out),
        toName: acc(pr.inn),
        fromColor:
            outAcc == null ? Ember.transfer : Color(outAcc.colorValue),
        toColor: inAcc == null ? Ember.transfer : Color(inAcc.colorValue),
        title: transferUserTitle(pr.out),
        // The whole line as one run in the app's own language: without it,
        // bidi lifts the day off the front and strands it at the end
        // ("Dec · 6:30 PM 22" instead of "22 Dec · 6:30 PM").
        timeText: '\u2066'
            '${emberDateTimeShort(pr.out.date, Localizations.localeOf(context).languageCode)}'
            '\u2069',
        // The figure and its currency are one left-to-right run, the same
        // shape the shared row draws: without it, Arabic bidi puts the
        // currency in front of a figure that carries no sign to anchor it, and
        // two rows in one list would disagree about which side it goes on.
        outText: Numerals.signedRun('', formatAmount(pr.out.amount, outCur)),
        inText: same
            ? null
            : Numerals.signedRun('', formatAmount(pr.inn.amount, inCur)),
        feeText: pr.fees.isEmpty
            ? null
            : formatAmount(pr.feeAmount, app.txCurrency(pr.fee!)),
        hasNote: pr.out.note.isNotEmpty,
        isSelected: _selectedIds.contains(pr.out.id),
        selectionMode: _selectedIds.isNotEmpty,
        onTap: () {
          if (_selectedIds.isNotEmpty) {
            _toggleSelection(pr.out.id);
          } else {
            // A transfer opens the card every other entry opens: the transfer
            // is read first, and edit and delete sit where they sit on a
            // payment. It is still one movement: the card's delete removes
            // both legs and the fee together.
            showTransactionDetailSheet(context,
                transaction: pr.out, fees: pr.fees);
          }
        },
        onLongPress: () => _toggleSelection(pr.out.id),
      );
    }
    if (item.isTx) {
      final isSelected = _selectedIds.contains(item.tx!.id);
      return _TxTile(
        t: item.tx!,
        app: app,
        fees: item.fees,
        isSelected: isSelected,
        selectionMode: _selectedIds.isNotEmpty,
        onTap: () {
          if (_selectedIds.isNotEmpty) {
            _toggleSelection(item.tx!.id);
          } else if (app.isTransactionSplit(item.tx!.id)) {
            SplitTransactionSheet.show(
              context,
              transaction: item.tx!,
              splits: app.getSplits(item.tx!.id),
              app: app,
            );
          } else if (item.tx!.isTransfer) {
            showTransactionDetailSheet(context,
                transaction: item.tx!, fees: item.fees);
          } else if (item.tx!.isInvestment) {
            showCertificateTransactionDialog(context, item.tx!);
          } else {
            // A tap looks at the entry; the card's Edit is what opens the form.
            showTransactionDetailSheet(context,
                transaction: item.tx!, fees: item.fees);
          }
        },
        onLongPress: () {
          _toggleSelection(item.tx!.id);
        },
      );
    } else if (item.isLended) {
      final isSelected = _selectedIds.contains(item.lended!.id);
      return _LendedTile(
        l: item.lended!,
        app: app,
        isSelected: isSelected,
        selectionMode: _selectedIds.isNotEmpty,
        onTap: () {
          if (_selectedIds.isNotEmpty) {
            _toggleSelection(item.lended!.id);
          } else {
            final person = app.personById(item.lended!.personId);
            if (person != null) {
              Navigator.push(
                context,
                ExpensyRoute(
                    builder: (_) => LendedPersonScreen(person: person)),
              );
            }
          }
        },
        onLongPress: () {
          _toggleSelection(item.lended!.id);
        },
      );
    } else if (item.isContribution) {
      final isSelected = _selectedIds.contains(item.contribution!.id);
      return _ContributionTile(
        c: item.contribution!,
        app: app,
        isSelected: isSelected,
        selectionMode: _selectedIds.isNotEmpty,
        onTap: () {
          if (_selectedIds.isNotEmpty) {
            _toggleSelection(item.contribution!.id);
          } else {
            final goal = app.savingsGoals
                .where((g) => g.id == item.contribution!.goalId)
                .firstOrNull;
            if (goal != null) {
              Navigator.push(
                context,
                ExpensyRoute(
                    builder: (_) => SavingsGoalDetailScreen(goal: goal)),
              );
            }
          }
        },
        onLongPress: () {
          _toggleSelection(item.contribution!.id);
        },
      );
    } else if (item.isLoanPayment) {
      final isSelected = _selectedIds.contains(item.loanPayment!.id);
      return _LoanPaymentTile(
        p: item.loanPayment!,
        app: app,
        isSelected: isSelected,
        selectionMode: _selectedIds.isNotEmpty,
        onTap: () {
          if (_selectedIds.isNotEmpty) {
            _toggleSelection(item.loanPayment!.id);
          } else {
            final loan = app.loans
                .where((l) => l.id == item.loanPayment!.loanId)
                .firstOrNull;
            if (loan != null) {
              Navigator.push(
                context,
                ExpensyRoute(builder: (_) => LoanDetailScreen(loan: loan)),
              );
            }
          }
        },
        onLongPress: () {
          _toggleSelection(item.loanPayment!.id);
        },
      );
    } else if (item.isLoanTaken) {
      final l = item.loanTaken!;
      return _LoanTakenTile(
        loan: l,
        app: app,
        onTap: () {
          if (_selectedIds.isEmpty) {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => LoanDetailScreen(loan: l)),
            );
          }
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
    showGlassSheet(
      context,
      builder: (_) => _AdvancedFilterSheet(
        initialMinAmount: _minAmount,
        initialMaxAmount: _maxAmount,
        initialCategory: _advCategoryFilter,
        initialDebt:
            (_filter == 'lent' || _filter == 'borrowed') ? _filter : null,
        initialAccountId: _accFilter,
        initialFrom: _from,
        initialTo: _to,
        app: app,
        onApply: (minAmt, maxAmt, catId, debt, accId, from, to) {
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
            _from = from;
            _to = to;
          });
        },
      ),
    );
  }
}

// ── Transaction tile ────────────────────────────────────────────────────────
class _TxTile extends StatelessWidget {
  final AppTransaction t;
  final AppProvider app;
  final List<AppTransaction> fees;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;


  const _TxTile({
    required this.t,
    required this.app,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
    this.fees = const [],
  });

  @override
  Widget build(BuildContext context) {
    final row = TransactionRow(
      data: transactionRowData(app, t,
          fees: fees,
          localeName: Localizations.localeOf(context).languageCode,
          feeTag: AppLocalizations.of(context)!.transactions_feeTag,
          splitLabel: AppLocalizations.of(context)!.chip_split,
          correctionLabel: AppLocalizations.of(context)!.correction_title, transferLabel: AppLocalizations.of(context)!.transfer_transfer,
          correctionDepositLabel: AppLocalizations.of(context)!.correction_deposit,
          correctionWithdrawalLabel: AppLocalizations.of(context)!.correction_withdrawal),
      isSelected: isSelected,
      selectionMode: selectionMode,
      onTap: onTap,
      onLongPress: onLongPress,
    );
    return row;
  }
}

// ── Colored filter pill ───────────────────────────────────────────────────────
class _FilterPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? color.withValues(alpha: 0.3) : color)
              : (isDark
                  ? color.withValues(alpha: 0.08)
                  : color.withValues(alpha: 0.08)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? (isDark ? color.withValues(alpha: 0.5) : Colors.transparent)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : color.withValues(alpha: 0.18)),
            width: 1,
          ),
          boxShadow: selected && !isDark
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? (isDark ? color : Colors.white)
                  : (isDark ? Colors.white.withValues(alpha: 0.8) : color),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Lent / Borrowed tile ────────────────────────────────────────────────────
class _LendedTile extends StatelessWidget {
  final LendedMoney l;
  final AppProvider app;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _LendedTile({
    required this.l,
    required this.app,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final person = app.personById(l.personId);
    final isLent = l.type == 'lent';
    final acc = l.accountId != null ? app.accountById(l.accountId!) : null;
    // The entry's own currency wins when set (it can differ from both the
    // account and the main currency).
    final displayCurrency = app.lendedCurrency(l);

    final personColor =
        Color(person?.colorValue ?? (isLent ? kAssetsColorValue : 0xFFE65140));
    final amountColor = isLent ? kAssetsColor : const Color(0xFFE65140);

    return Material(
      color: isSelected
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: selectionMode
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: personColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isLent
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: personColor,
                  size: 20,
                ),
              ),
        title: Text(
          l.notes.isNotEmpty
              ? l.notes
              : (isLent
                  ? l10n.transactions_lentTo(
                      person?.name ?? l10n.transactions_unknown)
                  : l10n.transactions_borrowedFrom(
                      person?.name ?? l10n.transactions_unknown)),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        // Coloured chips like the other rows: person (when a note is the
        // title), account, lent/borrowed, and settled / due / unsettled.
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Wrap(spacing: 6, runSpacing: 3, children: [
            if (l.notes.isNotEmpty)
              TintedPill(
                  label: isLent
                      ? l10n.transactions_lentTo(
                          person?.name ?? l10n.transactions_unknown)
                      : l10n.transactions_borrowedFrom(
                          person?.name ?? l10n.transactions_unknown),
                  color: personColor),
            if (acc != null)
              TintedPill(label: acc.name, color: Color(acc.colorValue)),
            TintedPill(
                label: isLent
                    ? l10n.transactions_lent
                    : l10n.transactions_borrowed,
                color: amountColor),
            TintedPill(
                label: l.isSettled
                    ? l10n.transactions_settled
                    : (l.dueDate != null
                        ? l10n.transactions_due(
                            AppDate('d MMM yyyy').format(l.dueDate!))
                        : l10n.transactions_unsettled),
                color: l.isSettled ? Ember.income : kWarningColor),
          ]),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              ledgerDateLabel(l.date),
              style: TextStyle(
                  fontSize: 10.5, color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 2),
            EmberMoney(
              signedAmount(l.amount, displayCurrency, isLent ? '-' : '+'),
              size: 13,
              weight: FontWeight.w700,
              color: l.isSettled
                  ? cs.onSurface.withValues(alpha: 0.4)
                  : amountColor,
            ),
            if (l.isSettled)
              Text(
                l10n.transactions_settled,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.4),
                ),
              )
            else if (l.notes.isNotEmpty)
              Icon(
                Icons.sticky_note_2_outlined,
                size: 12,
                color: cs.onSurface.withValues(alpha: 0.4),
              ),
          ],
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      )),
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

// ── class _LoanPaymentTile ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _LoanPaymentTile.
class _LoanPaymentTile extends StatelessWidget {
  final LoanPayment p;
  final AppProvider app;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _LoanPaymentTile({
    required this.p,
    required this.app,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final loan = app.loans.where((l) => l.id == p.loanId).firstOrNull;
    final acc = p.accountId != null ? app.accountById(p.accountId!) : null;
    final displayCurrency = acc?.currency ?? p.currency;
    const loanColor = Color(0xFF4A148C);

    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: isSelected
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: selectionMode
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: loanColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.account_balance_outlined,
                    color: loanColor, size: 20),
              ),
        title: Text(loan?.name ?? l10n.transactions_loanFallback,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Wrap(spacing: 6, runSpacing: 3, children: [
            if (acc != null)
              TintedPill(label: acc.name, color: Color(acc.colorValue)),
            TintedPill(label: l10n.transactions_loanPayment, color: loanColor),
          ]),
        ),
        trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                ledgerDateLabel(p.date),
                style: TextStyle(
                    fontSize: 10.5, color: cs.onSurface.withValues(alpha: 0.5)),
              ),
              const SizedBox(height: 2),
              EmberMoney(signedAmount(p.amount, displayCurrency, '-'),
                  size: 13.5, weight: FontWeight.w800, color: loanColor),
            ]),
        onTap: onTap,
        onLongPress: onLongPress,
      )),
    );
  }
}

// ── Loan taken tile: principal received into an account (not income) ─────────
class _LoanTakenTile extends StatelessWidget {
  final Loan loan;
  final AppProvider app;
  final VoidCallback onTap;
  const _LoanTakenTile(
      {required this.loan, required this.app, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final acc = app.accountById(loan.transferAccountId!);
    const loanColor = Color(0xFF4A148C);
    return PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: loanColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.account_balance_outlined,
            color: loanColor, size: 20),
      ),
      title: Text(loan.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Wrap(spacing: 6, runSpacing: 3, children: [
          if (acc != null)
            TintedPill(label: acc.name, color: Color(acc.colorValue)),
          const TintedPill(label: 'Loan received', color: loanColor),
        ]),
      ),
      trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              ledgerDateLabel(loan.startDate),
              style: TextStyle(
                  fontSize: 10.5, color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 2),
            EmberMoney(
                signedAmount(loan.principal, acc?.currency ?? loan.currency,
                    '+'),
                size: 13.5,
                weight: FontWeight.w800,
                color: loanColor),
          ]),
      onTap: onTap,
    ));
  }
}

// ── Contribution Tile ─────────────────────────────────────────────────────────
class _ContributionTile extends StatelessWidget {
  final SavingsContribution c;
  final AppProvider app;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ContributionTile({
    required this.c,
    required this.app,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isContrib = c.type == 'contribution';
    final goal = app.savingsGoals.where((g) => g.id == c.goalId).firstOrNull;
    final acc = app.accountById(c.accountId);

    final color = goal != null ? Color(goal.colorValue) : cs.primary;
    final amountColor =
        isContrib ? cs.error : Ember.income; // Contrib is money OUT of account

    return Material(
      color: isSelected
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: selectionMode
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.savings_outlined,
                  color: color,
                  size: 20,
                ),
              ),
        title: Text(
          isContrib
              ? l10n.transactions_goalContribution
              : l10n.transactions_goalWithdrawal,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          [
            if (goal != null) goal.name,
            if (acc != null) acc.name,
            if (c.note.isNotEmpty) c.note,
          ].join('  ·  '),
          style: TextStyle(
            fontSize: 11,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
        ),
        trailing: EmberMoney(
          signedAmount(c.amount, goal?.currency ?? app.settings.currency,
              isContrib ? '-' : '+'),
          size: 13,
          weight: FontWeight.w700,
          color: amountColor,
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      )),
    );
  }
}

// ── Advanced Filter Sheet ───────────────────────────────────────────────────
class _AdvancedFilterSheet extends StatefulWidget {
  final double? initialMinAmount;
  final double? initialMaxAmount;
  final String? initialCategory;
  final String? initialDebt;
  final String? initialAccountId;
  final DateTime? initialFrom;
  final DateTime? initialTo;
  final AppProvider app;
  final void Function(double? min, double? max, String? category, String? debt,
      String? accountId, DateTime? from, DateTime? to) onApply;

  const _AdvancedFilterSheet({
    this.initialMinAmount,
    this.initialMaxAmount,
    this.initialCategory,
    this.initialDebt,
    this.initialAccountId,
    this.initialFrom,
    this.initialTo,
    required this.app,
    required this.onApply,
  });

  @override
  State<_AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

// ── class _AdvancedFilterSheetState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _AdvancedFilterSheetState.
class _AdvancedFilterSheetState extends State<_AdvancedFilterSheet> {
  final _minCtrl = TextEditingController();
  final _maxCtrl = TextEditingController();
  String? _catId;
  String? _debt;
  String? _accId;
  DateTime? _from;
  DateTime? _to;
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
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    if (widget.initialMinAmount != null)
      _minCtrl.text = widget.initialMinAmount.toString();
    if (widget.initialMaxAmount != null)
      _maxCtrl.text = widget.initialMaxAmount.toString();
    _catId = widget.initialCategory;
    _debt = widget.initialDebt;
    _accId = widget.initialAccountId;
    _from = widget.initialFrom;
    _to = widget.initialTo;
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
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
      _from,
      _to,
    );
    Navigator.pop(context);
  }

  /// What is on right now, in the order the sheet asks for it. One entry per
  /// filter that has a value, so the strip at the top can be read at a glance
  /// and each one can be taken off without scrolling to find it.
  /// The category the filter is pinned to, named the way the ledger names
  /// it. "Any category" when nothing is chosen.
  String _categoryLabel(AppLocalizations l10n) {
    if (_catId == null) return l10n.transactions_anyCategory;
    final c = widget.app.userCategories.where((c) => c.id == _catId).firstOrNull;
    if (c != null) return AppProvider.localizeCategoryName(c, l10n);
    if (_catId == 'cw_balance') {
      return widget.app.categoryDisplayName('cw_balance', fallback: 'Balance');
    }
    if (_catId == 'cw_fin_gam3ya') {
      final n = widget.app.categoryDisplayName('cw_fin_gam3ya', fallback: '');
      return n.isNotEmpty ? n : l10n.gam3ya_title;
    }
    return l10n.transactions_instalmentsFilter;
  }

  Color _categoryColor() {
    if (_catId == null) return Ember.muted;
    final c = widget.app.userCategories.where((c) => c.id == _catId).firstOrNull;
    if (c != null) return Color(c.colorValue);
    if (_catId == 'cw_fin_gam3ya') return Ember.income;
    if (_catId == '__instalment') return Ember.transfer;
    return Ember.muted;
  }

  /// The category picker, the same one the add screen opens: every option as a
  /// chip in a sheet of its own, so the filter sheet stays short and the value
  /// that is on is the one thing it names.
  Future<void> _pickCategory() async {
    final l10n = AppLocalizations.of(context)!;
    final balanceName =
        widget.app.categoryDisplayName('cw_balance', fallback: '');
    final gam3yaName =
        widget.app.categoryDisplayName('cw_fin_gam3ya', fallback: '');
    final options = <_CatOption>[
      _CatOption('', l10n.transactions_anyCategory, Ember.muted),
      for (final c in widget.app.userCategories.where((c) => c.id != 'cw_balance'))
        _CatOption(
            c.id, AppProvider.localizeCategoryName(c, l10n), Color(c.colorValue)),
      if (balanceName.isNotEmpty)
        _CatOption('cw_balance', balanceName, Ember.muted),
      _CatOption(
          'cw_fin_gam3ya',
          gam3yaName.isNotEmpty ? gam3yaName : l10n.gam3ya_title,
          Ember.income),
      _CatOption(
          '__instalment', l10n.transactions_instalmentsFilter, Ember.transfer),
    ];
    final picked = await showGlassSheet<String>(
      context,
      builder: (ctx) => EmberPage(
        ground: false,
        glow: false,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.7,
          ),
          decoration: glassDecoration(base: Ember.surfaceSunken),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 10),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.transactions_whatKind,
                      style: const TextStyle(
                        color: Ember.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final o in options)
                          EmberPill(
                            label: o.label,
                            accent: o.color,
                            selected: o.id == (_catId ?? ''),
                            onTap: () => Navigator.pop(ctx, o.id),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked != null) {
      setState(() => _catId = picked.isEmpty ? null : picked);
    }
  }

  List<({String label, VoidCallback clear})> _activeFilters(
      AppLocalizations l10n) {
    final out = <({String label, VoidCallback clear})>[];
    if (_catId != null) {
      final name = _catId == 'cw_balance'
          ? widget.app.categoryDisplayName('cw_balance', fallback: '')
          : _catId == 'cw_fin_gam3ya'
              ? widget.app.categoryDisplayName('cw_fin_gam3ya',
                  fallback: l10n.gam3ya_title)
              : _catId == '__instalment'
                  ? l10n.transactions_instalmentsFilter
                  : widget.app.categoryDisplayName(_catId!, fallback: _catId!);
      out.add((
        label: name,
        clear: () => setState(() => _catId = null),
      ));
    }
    if (_accSel.isNotEmpty) {
      final names = [
        for (final id in _accSel)
          widget.app.accountById(id)?.name ?? id
      ];
      out.add((
        label: names.join(' · '),
        clear: () => setState(() => _accId = null),
      ));
    }
    if (_minCtrl.text.trim().isNotEmpty || _maxCtrl.text.trim().isNotEmpty) {
      final lo = _minCtrl.text.trim();
      final hi = _maxCtrl.text.trim();
      final body = lo.isEmpty
          ? '≤ ${formatAmount(ExpressionEvaluator.evaluate(hi) ?? 0, _cur)}'
          : hi.isEmpty
              ? '≥ ${formatAmount(ExpressionEvaluator.evaluate(lo) ?? 0, _cur)}'
              : '${formatAmount(ExpressionEvaluator.evaluate(lo) ?? 0, _cur)} – '
                  '${formatAmount(ExpressionEvaluator.evaluate(hi) ?? 0, _cur)}';
      out.add((
        label: body,
        clear: () => setState(() {
          _minCtrl.clear();
          _maxCtrl.clear();
        }),
      ));
    }
    if (_from != null || _to != null) {
      out.add((
        label: '${_rangeEnd(_from)} – ${_rangeEnd(_to)}',
        clear: () => setState(() {
          _from = null;
          _to = null;
        }),
      ));
    }
    if (_debt != null) {
      out.add((
        label: _debt == 'lent'
            ? l10n.transactions_lent
            : l10n.transactions_borrowed,
        clear: () => setState(() => _debt = null),
      ));
    }
    return out;
  }

  // One end of the period in the reader's own digits; a missing end is an
  // ellipsis rather than a date, because "no end" is not a day.
  String _rangeEnd(DateTime? d) =>
      d == null ? '…' : Numerals.digits(DateFormat('d/M/yyyy').format(d));

  // Both ends are picked together: a period with one end chosen and the other
  // still open is a state the reader would have to reason about.
  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
      initialDateRange: (_from != null && _to != null)
          ? DateTimeRange(start: _from!, end: _to!)
          : null,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _from = picked.start;
      _to = picked.end;
    });
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsetsDirectional.only(bottom: 8, top: 18, start: 2),
        child: Text(
          text,
          style: const TextStyle(
            color: Ember.muted,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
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
    final active = _activeFilters(l10n);

    return EmberPage(
      ground: false,
      glow: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: glassDecoration(base: Ember.surfaceSunken),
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
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  if (active.isNotEmpty)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() {
                        _minCtrl.clear();
                        _maxCtrl.clear();
                        _catId = null;
                        _debt = null;
                        _accId = null;
                        _from = null;
                        _to = null;
                        _activeNumericCtrl = null;
                        _showKeypad = false;
                      }),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          l10n.transactions_reset,
                          style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ── What is on, before anything is scrolled ────────────────
            if (active.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 18, 0),
                child: SizedBox(
                  height: 30,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final f in active)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: _ActiveChip(
                            label: f.label,
                            onClear: f.clear,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            Flexible(
              // A scroll view over a Column, not a ListView: a ListView takes
              // every pixel it is offered, which left a dead band between the
              // last group and the action bar. The Column hugs its content and
              // the sheet ends where the groups end.
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  // What it was: the decision that narrows the list most, so
                  // it comes first and carries the most colour.
                  _sectionLabel(l10n.transactions_whatKind),
                  _FilterPickerRow(
                    label: _categoryLabel(l10n),
                    color: _categoryColor(),
                    onTap: _pickCategory,
                  ),

                  // Where the money moved.
                  _sectionLabel(l10n.transactions_where),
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

                  // How much.
                  _sectionLabel(l10n.transactions_amountRange),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _amountField(
                            _minCtrl,
                            '${l10n.transactions_minAmount} (${Numerals.currency(currency)})'),
                      ),
                      const Padding(
                        padding: EdgeInsetsDirectional.only(top: 26),
                        child: SizedBox(
                          width: 26,
                          child: Center(
                            child: Text('—',
                                style: TextStyle(
                                    color: Ember.faint, fontSize: 13)),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _amountField(
                            _maxCtrl,
                            '${l10n.transactions_maxAmount} (${Numerals.currency(currency)})'),
                      ),
                    ],
                  ),

                  // The period. It sits beside the amount range because both
                  // answer "which of these rows", and it reads the same as the
                  // chip on the list so one period never looks like two.
                  _sectionLabel(l10n.transactions_dateRange),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _pickRange,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: Ember.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Ember.line),
                      ),
                      child: Row(children: [
                        const Icon(Icons.date_range_rounded,
                            size: 16, color: Ember.muted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _from == null && _to == null
                                ? l10n.transactions_dateRangeAny
                                : '${_rangeEnd(_from)} – ${_rangeEnd(_to)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _from == null && _to == null
                                  ? Ember.faint
                                  : Ember.text,
                            ),
                          ),
                        ),
                        if (_from != null || _to != null)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() {
                              _from = null;
                              _to = null;
                            }),
                            child: const Padding(
                              padding: EdgeInsets.all(2),
                              child: Icon(Icons.close_rounded,
                                  size: 16, color: Ember.muted),
                            ),
                          ),
                      ]),
                    ),
                  ),

                  // Whose money it is: nothing, something he lent, something
                  // he borrowed.
                  _sectionLabel(l10n.transactions_debtsSection),
                  EmberSegmented(
                    segments: [
                      EmberSegment(l10n.transactions_anyDebt, Ember.muted),
                      EmberSegment(l10n.transactions_lent, Ember.transferSoft),
                      EmberSegment(l10n.transactions_borrowed, Ember.accentSoft),
                    ],
                    index: _debt == null ? 0 : (_debt == 'lent' ? 1 : 2),
                    onChanged: (i) => setState(
                        () => _debt = i == 0 ? null : (i == 1 ? 'lent' : 'borrowed')),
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
            ),

            // ── The one action, carrying how much is on ────────────────
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        active.isEmpty
                            ? l10n.transactions_noFilters
                            : l10n.transactions_filtersOn(
                                Numerals.count(active.length)),
                        style: const TextStyle(
                          color: Ember.faint,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      key: const Key('applyFilters'),
                      behavior: HitTestBehavior.opaque,
                      onTap: _apply,
                      child: Container(
                        height: 46,
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            20, 0, 20, 0),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Ember.saveExpense,
                          borderRadius: BorderRadius.circular(23),
                          boxShadow: [
                            BoxShadow(
                              color: Ember.tint(Ember.saveExpense, 0.35),
                              blurRadius: 18,
                              spreadRadius: -6,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Text(
                          l10n.transactions_applyFilters,
                          style: const TextStyle(
                            color: Ember.saveText,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One filter that is on, with a way to take it off without hunting for the
/// row it came from.
class _ActiveChip extends StatelessWidget {
  final String label;
  final VoidCallback onClear;
  const _ActiveChip({required this.label, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onClear,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 8, 5),
        decoration: BoxDecoration(
          color: Ember.tint(Ember.accent, 0.14),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Ember.tint(Ember.accent, 0.34)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 170),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Ember.accentSoft,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(width: 5),
          const Icon(Icons.close_rounded, size: 12, color: Ember.accent),
        ]),
      ),
    );
  }
}

/// A category as one chip in the row that decides what the entry was. The
/// colour is the category's own, so the row reads like the categories screen
/// rather than like a list of toggles.

/// A filter group that names one value instead of listing every option: the
/// value that is on, and a chevron for the picker behind it.
class _FilterPickerRow extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _FilterPickerRow({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsetsDirectional.only(start: 14, end: 12),
        decoration: BoxDecoration(
          color: Ember.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Ember.line),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Ember.text,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded,
                color: Ember.muted, size: 20),
          ],
        ),
      ),
    );
  }
}

class _CatOption {
  final String id, label;
  final Color color;
  const _CatOption(this.id, this.label, this.color);
}
