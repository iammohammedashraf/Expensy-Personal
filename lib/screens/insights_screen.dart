// note: Smart financial insights screen computing month-over-month category anomalies, budget forecasts, and debt outflow summaries.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/insights_screen.dart
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../widgets/home/select_period_sheet.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'package:flutter/foundation.dart';
import '../providers/aggregations.dart';
import '../services/exchange_rate_service.dart';
import 'net_worth_screen.dart';
import 'transactions_screen.dart';
import 'wrapped_screen.dart';
import '../utils/haptics.dart';

// ── class InsightsPayload ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for InsightsPayload.
class InsightsPayload {
  final List<AppTransaction> txs;
  final Map<String, List<TransactionSplit>> splitsByTxId;
  final String mainCurrency;
  final Map<String, double> rates;
  final Map<String, String> accountCurrencies;
  final DateTime now;
  final Map<String, String> parentByCatId;
  final DateTime? periodFrom;
  final DateTime? periodTo;
  // Report-only loan interest, so Insights matches Home and Statistics.
  final List<InterestItem> interest;
  // Transactions auto-logged by a Gam3ya circle stay neutral here too; the
  // isolate cannot see FinancialAggregations.gam3yaLinkedTxIdsSource.
  final Set<String> gam3yaLinkedTxIds;

  InsightsPayload({
    required this.txs,
    required this.splitsByTxId,
    required this.mainCurrency,
    required this.rates,
    required this.accountCurrencies,
    required this.now,
    required this.parentByCatId,
    this.periodFrom,
    this.periodTo,
    this.interest = const [],
    this.gam3yaLinkedTxIds = const {},
  });
}

// ── class InsightsData ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for InsightsData.
class InsightsData {
  final List<AppTransaction> periodTxs;
  final List<AppTransaction> prevTxs;
  final double thisExp;
  final double lastExp;
  final double thisInc;
  final double pctChange;
  final double dailyAverage;
  final int daysElapsed;
  final int periodDays;
  final bool isCurrentPeriod;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime prevStart;
  final DateTime prevEnd;
  final Map<String, double> thisCatMap;
  final Map<String, double> lastCatMap;
  final Map<String, Map<String, double>> thisSubcatMap;
  final List<MapEntry<String, double>> topCats;
  final AppTransaction? biggestTx;
  final double biggestAmt;
  final List<DateTime> periodBuckets;
  final List<FlSpot> periodExpSpots;
  final List<FlSpot> periodIncSpots;
  final Map<String, List<double>> accountPeriodTotals;

  InsightsData({
    required this.periodTxs, required this.prevTxs, required this.thisExp, required this.lastExp,
    required this.thisInc, required this.pctChange, required this.dailyAverage, required this.daysElapsed,
    required this.periodDays, required this.isCurrentPeriod,
    required this.periodStart, required this.periodEnd, required this.prevStart, required this.prevEnd,
    required this.thisCatMap, required this.lastCatMap, required this.thisSubcatMap, required this.topCats,
    this.biggestTx, required this.biggestAmt,
    required this.periodBuckets, required this.periodExpSpots, required this.periodIncSpots,
    required this.accountPeriodTotals,
  });
}

InsightsData computeInsights(InsightsPayload p) {
  final er = ExchangeRateService();
  // Helper method `converted`: handles user action or computes derived UI state.
  double converted(AppTransaction t) {
    final acctCur = p.accountCurrencies[t.accountId];
    final cur = t.currency.isNotEmpty ? t.currency : (acctCur ?? p.mainCurrency);
    if (cur == p.mainCurrency || p.rates.isEmpty) return t.amount;
    return er.convert(t.amount, cur, p.mainCurrency, p.rates) ?? t.amount;
  }

  // Excluded from income/expense totals, including circle-logged Gam3ya
  // transactions (the static source is not visible inside this isolate).
  bool excluded(AppTransaction t) =>
      FinancialAggregations.isExcludedFromTotals(t) ||
      p.gam3yaLinkedTxIds.contains(t.id);

  // Helper method `sum`: handles user action or computes derived UI state.
  double sum(List<AppTransaction> ts, String type) =>
      ts.where((t) => t.type == type && !excluded(t)).fold(0.0, (s, t) => s + converted(t));

  // Interest between two dates, converted. Expense-side only.
  double interestBetween(DateTime start, DateTime endExclusive) => p.interest
      .where((i) => !i.date.isBefore(start) && i.date.isBefore(endExclusive))
      .fold(0.0, (s, i) =>
          s +
          ((i.currency == p.mainCurrency || p.rates.isEmpty)
              ? i.amount
              : (er.convert(i.amount, i.currency, p.mainCurrency, p.rates) ??
                  i.amount)));

  // Helper method `byCategory`: aggregates by root category ID (rolling up subcategories & splits).
  Map<String, double> byCategory(List<AppTransaction> ts, String type) {
    final map = <String, double>{};
    for (final t in ts.where((x) => x.type == type && !excluded(x))) {
      final txSplits = p.splitsByTxId[t.id];
      if (txSplits != null && txSplits.isNotEmpty) {
        final acctCur = p.accountCurrencies[t.accountId];
        final cur = t.currency.isNotEmpty ? t.currency : (acctCur ?? p.mainCurrency);
        for (final s in txSplits) {
          final rootId = p.parentByCatId[s.categoryId] ?? s.categoryId;
          final sAmt = (cur == p.mainCurrency || p.rates.isEmpty)
              ? s.amount
              : (er.convert(s.amount, cur, p.mainCurrency, p.rates) ?? s.amount);
          map[rootId] = (map[rootId] ?? 0) + sAmt;
        }
      } else {
        final rootId = p.parentByCatId[t.categoryId] ?? t.categoryId;
        map[rootId] = (map[rootId] ?? 0) + converted(t);
      }
    }
    return map;
  }

  Map<String, Map<String, double>> bySubcategory(List<AppTransaction> ts, String type) {
    final map = <String, Map<String, double>>{};
    for (final t in ts.where((x) => x.type == type && !excluded(x))) {
      final txSplits = p.splitsByTxId[t.id];
      if (txSplits != null && txSplits.isNotEmpty) {
        final acctCur = p.accountCurrencies[t.accountId];
        final cur = t.currency.isNotEmpty ? t.currency : (acctCur ?? p.mainCurrency);
        for (final s in txSplits) {
          final parentId = p.parentByCatId[s.categoryId];
          if (parentId == null) continue;
          final sAmt = (cur == p.mainCurrency || p.rates.isEmpty)
              ? s.amount
              : (er.convert(s.amount, cur, p.mainCurrency, p.rates) ?? s.amount);
          final inner = map.putIfAbsent(parentId, () => {});
          inner[s.categoryId] = (inner[s.categoryId] ?? 0) + sAmt;
        }
      } else {
        final parentId = p.parentByCatId[t.categoryId];
        if (parentId == null) continue;
        final inner = map.putIfAbsent(parentId, () => {});
        inner[t.categoryId] = (inner[t.categoryId] ?? 0) + converted(t);
      }
    }
    return map;
  }
  
  // Everything on this screen follows the active period (shared with Home),
  // so a custom range compares against the equivalent window just before it
  // instead of falling back to calendar months.
  DateTime pFrom;
  if (p.periodFrom != null) {
    pFrom = p.periodFrom!;
  } else if (p.txs.isEmpty) {
    pFrom = DateTime(p.now.year, p.now.month, 1);
  } else {
    pFrom = p.txs.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b);
  }
  DateTime pTo = p.periodTo ?? p.now;
  pFrom = DateTime(pFrom.year, pFrom.month, pFrom.day);
  pTo = DateTime(pTo.year, pTo.month, pTo.day);
  if (pTo.isBefore(pFrom)) pTo = pFrom;
  final spanDays = pTo.difference(pFrom).inDays + 1;

  final today = DateTime(p.now.year, p.now.month, p.now.day);
  final isCurrentPeriod = !pTo.isBefore(today);
  final daysElapsed = isCurrentPeriod
      ? (today.difference(pFrom).inDays + 1).clamp(1, spanDays)
      : spanDays;

  List<AppTransaction> txsIn(DateTime start, DateTime endExclusive) => p.txs
      .where((t) => !t.date.isBefore(start) && t.date.isBefore(endExclusive))
      .toList();

  final periodTxs = txsIn(pFrom, pTo.add(const Duration(days: 1)));
  // Preceding window of the same length, for the comparison card.
  final prevStart = pFrom.subtract(Duration(days: spanDays));
  final prevTxs = txsIn(prevStart, pFrom);

  final pEndExclusive = pTo.add(const Duration(days: 1));
  final thisExp = sum(periodTxs, 'expense') + interestBetween(pFrom, pEndExclusive);
  final lastExp = sum(prevTxs, 'expense') + interestBetween(prevStart, pFrom);
  final thisInc = sum(periodTxs, 'income');
  final pctChange = lastExp > 0 ? ((thisExp - lastExp) / lastExp * 100) : (thisExp > 0 ? 100.0 : 0.0);
  final dailyAverage = thisExp / spanDays;

  final thisCatMap = byCategory(periodTxs, 'expense');
  final lastCatMap = byCategory(prevTxs, 'expense');
  void addInterest(Map<String, double> map, DateTime start, DateTime endExclusive) {
    final v = interestBetween(start, endExclusive);
    if (v > 0) map['cw_fin_loans'] = (map['cw_fin_loans'] ?? 0) + v;
  }
  addInterest(thisCatMap, pFrom, pEndExclusive);
  addInterest(lastCatMap, prevStart, pFrom);
  final thisSubcatMap = bySubcategory(periodTxs, 'expense');

  final topCats = (thisCatMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(3).toList();

  AppTransaction? biggestTx;
  double biggestAmt = 0;
  for (final t in periodTxs.where((t) => t.type == 'expense' && !excluded(t))) {
    final a = converted(t);
    if (a > biggestAmt) { biggestAmt = a; biggestTx = t; }
  }

  // Bucket granularity: daily up to ~2 months, weekly up to ~13 months,
  // monthly beyond that.
  final periodBuckets = <DateTime>[];
  final periodBucketEnds = <DateTime>[];
  if (spanDays <= 62) {
    for (var d = pFrom;
        !d.isAfter(pTo);
        d = d.add(const Duration(days: 1))) {
      periodBuckets.add(d);
      periodBucketEnds.add(d.add(const Duration(days: 1)));
    }
  } else if (spanDays <= 400) {
    for (var d = pFrom;
        !d.isAfter(pTo);
        d = d.add(const Duration(days: 7))) {
      periodBuckets.add(d);
      final e = d.add(const Duration(days: 7));
      periodBucketEnds.add(e.isAfter(pTo) ? pTo.add(const Duration(days: 1)) : e);
    }
  } else {
    for (var d = DateTime(pFrom.year, pFrom.month, 1);
        !d.isAfter(pTo);
        d = DateTime(d.year, d.month + 1, 1)) {
      periodBuckets.add(d);
      periodBucketEnds.add(DateTime(d.year, d.month + 1, 1));
    }
  }

  final periodExpSpots = <FlSpot>[];
  final periodIncSpots = <FlSpot>[];
  for (var i = 0; i < periodBuckets.length; i++) {
    final bStart = periodBuckets[i];
    final bEnd = periodBucketEnds[i];
    final ts = p.txs.where(
        (t) => !t.date.isBefore(bStart) && t.date.isBefore(bEnd)).toList();
    periodExpSpots.add(FlSpot(
        i.toDouble(), sum(ts, 'expense') + interestBetween(bStart, bEnd)));
    periodIncSpots.add(FlSpot(i.toDouble(), sum(ts, 'income')));
  }

  final accountPeriodTotals = <String, List<double>>{};
  final pEnd = pTo.add(const Duration(days: 1));
  for (final t in p.txs) {
    if (excluded(t)) continue;
    if (t.date.isBefore(pFrom) || !t.date.isBefore(pEnd)) continue;
    final key = t.paidViaAccountId ?? t.accountId;
    final entry =
        accountPeriodTotals.putIfAbsent(key, () => [0.0, 0.0]);
    if (t.type == 'income') {
      entry[0] += converted(t);
    } else if (t.type == 'expense') {
      entry[1] += converted(t);
    }
  }

  return InsightsData(
    periodTxs: periodTxs, prevTxs: prevTxs, thisExp: thisExp, lastExp: lastExp,
    thisInc: thisInc, pctChange: pctChange, dailyAverage: dailyAverage, daysElapsed: daysElapsed,
    periodDays: spanDays, isCurrentPeriod: isCurrentPeriod,
    periodStart: pFrom, periodEnd: pTo, prevStart: prevStart,
    prevEnd: pFrom.subtract(const Duration(days: 1)),
    thisCatMap: thisCatMap, lastCatMap: lastCatMap, thisSubcatMap: thisSubcatMap, topCats: topCats, biggestTx: biggestTx, biggestAmt: biggestAmt,
    periodBuckets: periodBuckets, periodExpSpots: periodExpSpots, periodIncSpots: periodIncSpots,
    accountPeriodTotals: accountPeriodTotals,
  );
}

// ── class InsightsScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for InsightsScreen.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

// ── class _InsightsScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _InsightsScreenState.
class _InsightsScreenState extends State<InsightsScreen> {
  bool _isLoading = true;
  InsightsData? _data;
  List<AppTransaction>? _lastTxs;
  List<TransactionSplit>? _lastSplits;
  Map<String, double>? _lastRates;
  String? _lastCurrency;
  List<AppCategory>? _lastCategories;
  int _lastLoadTime = 0;
  String? _lastPeriodKey;
  final Set<String> _expandedTopCats = {};

  // Helper method `_loadData`: handles user action or computes derived UI state.
  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final app = context.read<AppProvider>();
    
    final allTxs = app.transactions; 

    final payload = InsightsPayload(
      txs: allTxs,
      splitsByTxId: {
        for (final t in allTxs)
          if (app.isTransactionSplit(t.id)) t.id: app.getSplits(t.id),
      },
      mainCurrency: app.settings.currency,
      rates: app.exchangeRates,
      accountCurrencies: { for (var a in app.accounts) a.id: a.currency },
      now: DateTime.now(),
      parentByCatId: {
        for (var c in app.categories)
          if (c.isSubcategory) c.id: c.parentId!,
      },
      periodFrom: app.periodRange.from,
      periodTo: app.periodRange.to,
      interest: app.loanInterestItems(),
      gam3yaLinkedTxIds: app.gam3yaLinkedTransactionIds,
    );

    final data = await compute(computeInsights, payload);
    
    if (mounted) {
      setState(() {
        _data = data;
        _isLoading = false;
        _lastLoadTime = DateTime.now().millisecondsSinceEpoch;
      });
    }
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs  = Theme.of(context).colorScheme;
    final cur = app.settings.currency;
    // Helper method `fmt`: handles user action or computes derived UI state.
    String fmt(double v) => formatAmount(v, cur);

    // Trigger reload if transactions, splits, rates, currency, or categories changed
    final periodRange = app.periodRange;
    final periodKey = '${app.settings.periodType}|'
        '${periodRange.from?.toIso8601String() ?? ''}|'
        '${periodRange.to?.toIso8601String() ?? ''}';
    if (!identical(_lastTxs, app.transactions) ||
        !identical(_lastSplits, app.splits) ||
        !identical(_lastRates, app.exchangeRates) ||
        _lastCurrency != app.settings.currency ||
        _lastPeriodKey != periodKey ||
        !identical(_lastCategories, app.categories)) {
      _lastTxs = app.transactions;
      _lastSplits = app.splits;
      _lastRates = app.exchangeRates;
      _lastCurrency = app.settings.currency;
      _lastPeriodKey = periodKey;
      _lastCategories = app.categories;
      if (DateTime.now().millisecondsSinceEpoch - _lastLoadTime > 100) {
        Future.microtask(_loadData);
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (app.transactions.isEmpty && !_isLoading) {
      // Render Scaffold layout container.
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.insights_insights,
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: EmptyState(
          icon: Icons.insights_outlined,
          message: l10n.insights_noDataYet,
          subMessage: l10n.insights_addSomeTransactions,
        ),
      );
    }
    
    if (_isLoading || _data == null) {
      // Render Scaffold layout container.
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.insights_insights,
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    final data = _data!;
    final now = DateTime.now();
    final thisExp = data.thisExp;
    final lastExp = data.lastExp;
    final thisInc = data.thisInc;
    final pctChange = data.pctChange;
    final dailyAverage = data.dailyAverage;
    final daysElapsed = data.daysElapsed;
    final thisCatMap = data.thisCatMap;
    final lastCatMap = data.lastCatMap;
    final topCats = data.topCats;
    final biggestTx = data.biggestTx;
    final biggestAmt = data.biggestAmt;
    final periodBuckets = data.periodBuckets;
    final incSpots = data.periodIncSpots;
    final expSpots = data.periodExpSpots;
    final accountTotals = data.accountPeriodTotals;

    final periodDays = data.periodDays;
    // A projection needs a window that ends in the future. An open-ended
    // period ("All Time") has no end, so it is projected to the end of the
    // current month; reporting "0 days left" against today only ever restated
    // what had already been spent.
    final today = DateTime(now.year, now.month, now.day);
    final DateTime? projectionEnd;
    if (!data.isCurrentPeriod) {
      projectionEnd = null;
    } else if (data.periodEnd.isAfter(today)) {
      projectionEnd = data.periodEnd;
    } else {
      projectionEnd = DateTime(today.year, today.month + 1, 0);
    }
    final projectionDays = projectionEnd == null
        ? periodDays
        : projectionEnd.difference(data.periodStart).inDays + 1;
    final projectedTotal = dailyAverage * projectionDays;
    final remainingDays =
        projectionEnd == null ? 0 : projectionEnd.difference(today).inDays;
    // Normalize weekly budgets to monthly equivalent and include rollover (C4)
    final totalBudget = app.nonOverlappingBudgets.fold(0.0, (s, b) {
      final eff = app.budgetEffectiveAllowance(b);
      return s + (b.period == 'weekly' ? eff * (52.0 / 12.0) : eff);
    });
    final periodLoanPayments = app.periodLoanPaymentsTotal(
      data.periodStart,
      data.periodEnd.add(const Duration(days: 1)),
    );
    final forecastColor = totalBudget > 0
        ? (projectedTotal >= totalBudget
            ? cs.error
            : (projectedTotal >= totalBudget * 0.75
                ? kWarningColor
                : cs.primary))
        : cs.primary;

    final liveTotalAssets = app.totalWealthAssets;
    final liveTotalLiabilities = app.totalWealthLiabilities;
    final liveNetWorth = app.liveNetWorth;

    // Render Scaffold layout container.
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.insights_insights,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: RefreshIndicator(
        onRefresh: app.refreshRates,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 60),
        children: _stagger([
          // ── Period bar (shared with Home) ──────────────────────────
          Material(
            color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                AppHaptics.tap(context);
                showSelectPeriodSheet(context);
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                  children: [
                    Icon(Icons.filter_alt_outlined,
                        size: 16, color: cs.primary),
                    const SizedBox(width: 8),
                    Text(
                      l10n.period_selectPeriod,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      periodLabel(context, app),
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.expand_more_rounded,
                        size: 18, color: cs.onSurface.withValues(alpha: 0.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Expensy Wrapped Banner ──────────────────────────────────
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.primary.withValues(alpha: isDark ? 0.35 : 0.2)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  AppHaptics.tap(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WrappedScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        cs.primaryContainer.withValues(alpha: isDark ? 0.6 : 0.8),
                        cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.4 : 0.6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: cs.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.auto_awesome_rounded,
                            color: cs.onPrimary, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              // Only a month that has finished can be
                              // "ready": naming the running month claims a
                              // wrap-up of data that is still changing.
                              l10n.wrapped_bannerTitle(DateFormat('MMMM')
                                  .format(DateTime(now.year, now.month - 1, 1))),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.wrapped_bannerSub,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 16, color: cs.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Selected period vs the equivalent window before it ──────
          _SectionLabel(
              label: l10n.insights_periodVsPrevious(
                _rangeLabel(data.periodStart, data.periodEnd),
                _rangeLabel(data.prevStart, data.prevEnd),
              )),
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: _MonthCol(
                  title: _rangeLabel(data.periodStart, data.periodEnd),
                  value: fmt(thisExp),
                  color: cs.primary,
                )),
                Container(width: 1, height: 48, color: cs.outlineVariant.withValues(alpha: 0.3)),
                Expanded(child: _MonthCol(
                  title: _rangeLabel(data.prevStart, data.prevEnd),
                  value: fmt(lastExp),
                  color: cs.onSurface.withValues(alpha: 0.45),
                )),
                const SizedBox(width: 12),
                _TrendBadge(pct: pctChange),
              ]),
            ),
          ),
          const SizedBox(height: 12),

          // ── Daily average ───────────────────────────────────────────
          if (periodLoanPayments > 0) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.account_balance_outlined, size: 18, color: cs.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.insights_loanPaymentsThisMonth,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  Text(
                    fmt(periodLoanPayments),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          _SectionLabel(label: l10n.insights_dailyAverage),
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.today_outlined, color: cs.primary, size: 22),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(fmt(dailyAverage),
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: cs.primary)),
                  Text(l10n.insights_perDayBasedOn(periodDays.toString()),
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.5))),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 12),

          // ── Spending Forecast: only while the period is still running ─
          if (remainingDays > 0 && daysElapsed >= 3) ...[
            _SectionLabel(
                label:
                    '${l10n.insights_spendingForecast} · ${_rangeLabel(data.periodStart, projectionEnd ?? data.periodEnd)}'),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.insights_rounded,
                        color: cs.tertiary, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: cs.onSurface),
                            children: [
                              TextSpan(
                                  text: l10n.insights_forecastPrefix),
                              TextSpan(
                                  text: fmt(projectedTotal),
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: forecastColor)),
                              TextSpan(
                                  text: l10n.insights_forecastSuffixPeriod(
                                    remainingDays,
                                  )),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.insights_forecastDisclaimer,
                          style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.5)),
                        ),
                      ])),
                ]),
              ),
            ),
            const SizedBox(height: 12),
          ] else if (data.isCurrentPeriod && remainingDays > 0) ...[
            _SectionLabel(label: l10n.insights_spendingForecast),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Icon(Icons.info_outline,
                      size: 20, color: cs.onSurface.withValues(alpha: 0.5)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.insights_forecastAccuracy(daysElapsed),
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.6)),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── Income vs Expense ratio ─────────────────────────────────
          if (thisInc > 0 || thisExp > 0) ...[
            _SectionLabel(label: l10n.insights_incomeVsExpenses),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _RatioBar(income: thisInc, expense: thisExp, cs: cs),
                  const SizedBox(height: 10),
                  Row(children: [
                    _DotLabel(color: kSuccessColor, label: l10n.insights_incomeAmount(fmt(thisInc))),
                    const SizedBox(width: 14),
                    _DotLabel(color: kDangerColor, label: l10n.insights_expensesAmount(fmt(thisExp))),
                  ]),
                  if (thisInc > 0 && thisInc > thisExp) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.insights_percentSaved(((thisInc - thisExp) / thisInc * 100).toStringAsFixed(0)),
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: kSuccessColor),
                    ),
                  ],
                ]),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── Top 3 categories ────────────────────────────────────────
          if (topCats.isNotEmpty) ...[
            _SectionLabel(label: l10n.insights_topSpendingCategories),
            Builder(builder: (context) {
              final topChartColors = resolveCategoryChartColors(
                topCats
                    .map((e) => app.categoryById(e.key)?.colorValue)
                    .toList(),
                cs,
              );
              return Container(
                decoration: BoxDecoration(
                  color: cs.surfaceContainer
                      .withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.05),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 200,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 40,
                            sections: topCats.asMap().entries.map((entry) {
                              final i = entry.key;
                              final e = entry.value;
                              final color = topChartColors[i];
                              return PieChartSectionData(
                                value: e.value,
                                title:
                                    '${(e.value / thisExp * 100).toStringAsFixed(0)}%',
                                radius: 50,
                                titleStyle: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                                color: color,
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Column(
                        children: topCats.asMap().entries.map((entry) {
                          final i = entry.key;
                          final e = entry.value;
                          final cat = app.categoryById(e.key);
                          final sliceColor = topChartColors[i];
                          final pct = thisExp > 0 ? e.value / thisExp : 0.0;
                          final subMap = data.thisSubcatMap[e.key];
                          final hasSubs =
                              subMap != null && subMap.isNotEmpty;
                          final isExpanded =
                              _expandedTopCats.contains(e.key);
                          final sortedSubs = hasSubs
                              ? (subMap.entries.toList()
                                ..sort((a, b) => b.value.compareTo(a.value)))
                              : const <MapEntry<String, double>>[];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onLongPress: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => TransactionsScreen(
                                              initialCategoryId: e.key))),
                                  onTap: !hasSubs
                                      ? () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  TransactionsScreen(
                                                      initialCategoryId:
                                                          e.key)))
                                      : () => setState(() {
                                            if (isExpanded) {
                                              _expandedTopCats.remove(e.key);
                                            } else {
                                              _expandedTopCats.add(e.key);
                                            }
                                          }),
                                  child: Row(children: [
                                    CategoryDot(category: cat, size: 36),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Flexible(
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Flexible(
                                                          child: Text(
                                                            cat != null
                                                                ? app.localizedCategoryName(
                                                                    cat, l10n)
                                                                : l10n
                                                                    .statistics_other,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    fontSize:
                                                                        13),
                                                          ),
                                                        ),
                                                        if (hasSubs) ...[
                                                          const SizedBox(
                                                              width: 4),
                                                          Icon(
                                                            isExpanded
                                                                ? Icons
                                                                    .expand_less_rounded
                                                                : Icons
                                                                    .expand_more_rounded,
                                                            size: 16,
                                                            color: cs.onSurface
                                                                .withValues(
                                                                    alpha:
                                                                        0.55),
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(fmt(e.value),
                                                      style: TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: sliceColor)),
                                                ]),
                                            const SizedBox(height: 4),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                              child: LinearProgressIndicator(
                                                value: pct.clamp(0.0, 1.0),
                                                minHeight: 4,
                                                backgroundColor: sliceColor
                                                    .withValues(alpha: 0.14),
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(sliceColor),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                    l10n.insights_percentOfTotal(
                                                        (pct * 100)
                                                            .toStringAsFixed(
                                                                1)),
                                                    style: TextStyle(
                                                        fontSize: 10,
                                                        color: cs.onSurface
                                                            .withValues(
                                                                alpha: 0.45))),
                                                if (data.isCurrentPeriod && daysElapsed >= 3)
                                                  Builder(builder: (ctx) {
                                                    final catDaily =
                                                        e.value / daysElapsed;
                                                    final catProj =
                                                        catDaily * periodDays;
                                                    final b = cat != null
                                                        ? app.budgetForCategory(
                                                            cat.id)
                                                        : null;
                                                    final catBudget = b == null
                                                        ? 0.0
                                                        : (b.period == 'weekly'
                                                            ? app.budgetEffectiveAllowance(
                                                                    b) *
                                                                (52.0 / 12.0)
                                                            : app.budgetEffectiveAllowance(
                                                                b));
                                                    String txt =
                                                        l10n.insights_projAmount(
                                                            fmt(catProj));
                                                    if (catBudget > 0) {
                                                      final projPct =
                                                          (catProj /
                                                                  catBudget *
                                                                  100)
                                                              .toStringAsFixed(
                                                                  0);
                                                      txt += l10n
                                                          .insights_projOfBudget(
                                                              projPct);
                                                    }
                                                    final cColor = catBudget > 0
                                                        ? (catProj >= catBudget
                                                            ? cs.error
                                                            : (catProj >=
                                                                    catBudget *
                                                                        0.75
                                                                ? kWarningColor
                                                                : cs.onSurface
                                                                    .withValues(
                                                                        alpha:
                                                                            0.45)))
                                                        : cs.onSurface
                                                            .withValues(
                                                                alpha: 0.45);
                                                    return Text(
                                                      txt,
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          color: cColor,
                                                          fontWeight:
                                                              FontWeight.w600),
                                                    );
                                                  }),
                                              ],
                                            ),
                                          ]),
                                    ),
                                  ]),
                                ),
                                if (hasSubs && isExpanded)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        left: 46, top: 8),
                                    child: Column(
                                      children: [
                                        Align(
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: TextButton.icon(
                                            style: TextButton.styleFrom(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                padding: EdgeInsets.zero),
                                            icon: const Icon(
                                                Icons.list_alt_rounded,
                                                size: 16),
                                            label: const Text(
                                                'View transactions'),
                                            onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        TransactionsScreen(
                                                            initialCategoryId:
                                                                e.key))),
                                          ),
                                        ),
                                        ...sortedSubs.map((sub) {
                                        final subCat =
                                            app.categoryById(sub.key);
                                        final subPct = e.value > 0
                                            ? (sub.value / e.value * 100)
                                            : 0.0;
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 6),
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            onTap: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        TransactionsScreen(
                                                            initialCategoryId:
                                                                sub.key))),
                                          child: Row(
                                            children: [
                                              CategoryDot(
                                                  category: subCat, size: 22),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  subCat != null
                                                      ? app.localizedCategoryName(
                                                          subCat, l10n)
                                                      : l10n.statistics_other,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: cs.onSurface
                                                        .withValues(
                                                            alpha: 0.8),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                '${fmt(sub.value)} (${subPct.toStringAsFixed(0)}%)',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: cs.onSurface
                                                      .withValues(alpha: 0.65),
                                                ),
                                              ),
                                            ],
                                          ),
                                          ),
                                        );
                                      }),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
          ],

          // ── Biggest single expense ──────────────────────────────────
          if (biggestTx != null) ...[
            _SectionLabel(label: l10n.insights_biggestExpenseThisMonth),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  CategoryDot(
                      category: app.categoryById(biggestTx.categoryId),
                      size: 44),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(biggestTx.description,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(
                      '${DateFormat('d MMMM').format(biggestTx.date)} · ${app.categoryDisplayName(biggestTx.categoryId)}',
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.5)),
                    ),
                  ])),
                  Text(fmt(biggestAmt),
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: cs.error)),
                ]),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── Category trends ─────────────────────────────────────────
          if (thisCatMap.isNotEmpty || lastCatMap.isNotEmpty) ...[
            _SectionLabel(label: l10n.insights_categoryTrends),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: _buildTrendRows(app, thisCatMap, lastCatMap, cs, l10n, fmt),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── Period trend chart (follows the shared period) ───────────
          _SectionLabel(label: periodLabel(context, app)),
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(children: [
                _DotLabel(
                    color: kSuccessColor, label: l10n.insights_incomeLabel),
                const SizedBox(width: 12),
                _DotLabel(
                    color: kDangerColor, label: l10n.insights_expensesLabel),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                height: 160,
                child: LineChart(LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: incSpots,
                      isCurved: true,
                      color: kSuccessColor,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: kSuccessColor.withValues(alpha: 0.08),
                      ),
                    ),
                    LineChartBarData(
                      spots: expSpots,
                      isCurved: true,
                      color: kDangerColor,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: kDangerColor.withValues(alpha: 0.08),
                      ),
                    ),
                  ],
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        interval:
                            (periodBuckets.length / 5).ceilToDouble(),
                        getTitlesWidget: (val, _) {
                          final idx = val.toInt();
                          if (idx < 0 || idx >= periodBuckets.length) {
                            return const SizedBox();
                          }
                          final b = periodBuckets[idx];
                          final label = periodBuckets.length <= 62
                              ? DateFormat('d MMM').format(b)
                              : (periodBuckets.length <= 60
                                  ? DateFormat('d MMM').format(b)
                                  : DateFormat('MMM yy').format(b));
                          return Text(
                            label,
                            style: const TextStyle(fontSize: 9),
                          );
                        },
                      ),
                    ),
                  ),
                )),
              ),
            ]),
          )),

          // ── By Account (follows the shared period) ───────────────────
          Builder(builder: (context) {
            final rows = app.accounts
                .where((a) {
                  final t = accountTotals[a.id];
                  return t != null && (t[0] != 0 || t[1] != 0);
                })
                .toList();
            if (rows.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionLabel(label: l10n.insights_byAccount),
                Container(
                  decoration: BoxDecoration(
                    color: cs.surfaceContainer
                        .withValues(alpha: isDark ? 0.45 : 0.65),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        for (var i = 0; i < rows.length; i++) ...[
                          Builder(builder: (context) {
                            final a = rows[i];
                            final t = accountTotals[a.id]!;
                            final net = t[0] - t[1];
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: Color(a.colorValue),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      a.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${net >= 0 ? '+' : ''}${fmt(net)}',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: net >= 0
                                              ? kSuccessColor
                                              : kDangerColor,
                                        ),
                                      ),
                                      Text(
                                        '+${fmt(t[0])} · -${fmt(t[1])}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: cs.onSurface
                                              .withValues(alpha: 0.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (i < rows.length - 1)
                            Divider(
                              height: 1,
                              thickness: 0.6,
                              color: cs.outlineVariant
                                  .withValues(alpha: 0.25),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),

          // ── Net Worth ───────────────────────────────────────────────
          if (app.netWorthSnapshots.isNotEmpty || liveNetWorth != 0) ...[
            _SectionLabel(label: l10n.netWorth_title),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    Navigator.push(context, ExpensyRoute(builder: (_) => const NetWorthScreen()));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.netWorth_current,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface.withValues(alpha: 0.5))),
                        const SizedBox(height: 4),
                        Text(fmt(liveNetWorth),
                            style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: liveNetWorth >= 0 ? cs.primary : cs.error)),
                        const SizedBox(height: 12),
                        if (app.netWorthSnapshots.isNotEmpty) ...[
                          Builder(builder: (context) {
                            final spots = <FlSpot>[];
                            for (int i = 0; i < app.netWorthSnapshots.length; i++) {
                              spots.add(FlSpot(i.toDouble(), app.netWorthSnapshots[i].netWorth));
                            }
                            // Append live point to show immediate changes
                            spots.add(FlSpot(app.netWorthSnapshots.length.toDouble(), liveNetWorth));

                            return SizedBox(
                              height: 80,
                              child: LineChart(LineChartData(
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: spots,
                                    isCurved: true,
                                    color: cs.primary,
                                    barWidth: 2,
                                    dotData: const FlDotData(show: false),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      color: cs.primary.withValues(alpha: 0.1),
                                    ),
                                  ),
                                ],
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                titlesData: const FlTitlesData(show: false),
                                lineTouchData: const LineTouchData(enabled: false),
                              )),
                            );
                          }),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: cs.primaryContainer.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(l10n.netWorth_totalAssets,
                                          style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: cs.onSurface
                                                  .withValues(alpha: 0.55))),
                                      const SizedBox(height: 2),
                                      Text(
                                          fmt(liveTotalAssets),
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: cs.primary)),
                                    ]),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: cs.errorContainer.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(l10n.netWorth_totalLiabilities,
                                          style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: cs.onSurface
                                                  .withValues(alpha: 0.55))),
                                      const SizedBox(height: 2),
                                      Text(
                                          fmt(liveTotalLiabilities),
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: cs.error)),
                                    ]),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── Loans ────────────────────────────────────────────────────
          if (app.loans.isNotEmpty) ...[
            _SectionLabel(label: l10n.more_loans),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.insights_outstanding,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                fmt(app.totalOutstandingLoanDebt),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.insights_monthlyObligation,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                fmt(app.totalMonthlyLoanObligation),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...app.loans.where((l) => !l.isSettled).map((l) {
                      final progress = app.loanProgress(l);
                      final Color barColor;
                      if (progress >= 0.8) {
                        barColor = kSuccessColor; // Green
                      } else if (progress >= 0.4) {
                        barColor = kWarningColor; // Orange
                      } else {
                        barColor = kDangerColor; // Red
                      }

                      // Render Padding layout container.
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                Text(
                                  '${(progress * 100).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                    color: barColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            LinearProgressCard(value: progress, color: barColor),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

        ]),
      ),
    ));
  }

  // Helper method `_buildTrendRows`: handles user action or computes derived UI state.
  /// Compact label for a date window: "1 Sep – 1 Nov", or with years when
  /// the two ends fall in different years.
  String _rangeLabel(DateTime a, DateTime b) {
    if (a.year == b.year && a.month == b.month && a.day == b.day) {
      return DateFormat('d MMM').format(a);
    }
    final fromFmt = DateFormat(a.year == b.year ? 'd MMM' : 'd MMM yyyy');
    return '${fromFmt.format(a)} – ${DateFormat('d MMM').format(b)}';
  }

  List<Widget> _buildTrendRows(
    AppProvider app,
    Map<String, double> current,
    Map<String, double> previous,
    ColorScheme cs,
    AppLocalizations l10n,
    // Helper method `Function`: handles user action or computes derived UI state.
    String Function(double) fmt,
  ) {
    final allCats = {...current.keys, ...previous.keys}.toList()
      ..sort((a, b) =>
          (current[b] ?? 0).compareTo(current[a] ?? 0));

    return allCats.take(6).map((catId) {
      final cur = current[catId] ?? 0;
      final prev = previous[catId] ?? 0;
      final cat = app.categoryById(catId);
      final catName = cat != null
          ? app.localizedCategoryName(cat, l10n)
          : l10n.statistics_other;

      final double pct;
      final Color trendColor;
      final IconData trendIcon;
      if (prev == 0 && cur > 0) {
        pct = 100;
        trendColor = kDangerColor;
        trendIcon = Icons.arrow_upward_rounded;
      } else if (cur == 0 && prev > 0) {
        pct = -100;
        trendColor = kSuccessColor;
        trendIcon = Icons.arrow_downward_rounded;
      } else if (prev > 0) {
        pct = (cur - prev) / prev * 100;
        trendColor = pct > 0
            ? kDangerColor
            : kSuccessColor;
        trendIcon = pct > 0
            ? Icons.arrow_upward_rounded
            : Icons.arrow_downward_rounded;
      } else {
        pct = 0;
        trendColor = cs.onSurface.withValues(alpha: 0.4);
        trendIcon = Icons.remove_rounded;
      }

      // Render Padding layout container.
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          CategoryDot(category: cat, size: 32),
          const SizedBox(width: 10),
          Expanded(child: Text(catName,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          Text(fmt(cur),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: trendColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(trendIcon, size: 10, color: trendColor),
              const SizedBox(width: 2),
              Text(
                '${pct.abs().toStringAsFixed(0)}%',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: trendColor),
              ),
            ]),
          ),
        ]),
      );
    }).toList();
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

// ── class _SectionLabel ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _SectionLabel.
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});
  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(label.toUpperCase(),
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.45))),
      );
}

// ── class _MonthCol ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _MonthCol.
class _MonthCol extends StatelessWidget {
  final String title, value;
  final Color color;
  const _MonthCol({required this.title, required this.value, required this.color});
  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5))),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800, color: color)),
        ]),
      );
}

// ── class _TrendBadge ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _TrendBadge.
class _TrendBadge extends StatelessWidget {
  final double pct;
  const _TrendBadge({required this.pct});
  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final isUp = pct > 0;
    final isFlat = pct == 0;
    final color = isFlat
        ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)
        : isUp
            ? kDangerColor
            : kSuccessColor;
    // Render Container layout container.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(
          isFlat
              ? Icons.remove_rounded
              : isUp
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
          size: 14,
          color: color,
        ),
        Text(
          '${pct.abs().toStringAsFixed(0)}%',
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w800, color: color),
        ),
      ]),
    );
  }
}

// ── class _RatioBar ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _RatioBar.
class _RatioBar extends StatelessWidget {
  final double income, expense;
  final ColorScheme cs;
  const _RatioBar({required this.income, required this.expense, required this.cs});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final total = income + expense;
    if (total == 0) return const SizedBox();
    final incRatio = income / total;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 14,
        child: Row(children: [
          Expanded(
            flex: (incRatio * 100).round(),
            child: Container(color: kSuccessColor),
          ),
          Expanded(
            flex: ((1 - incRatio) * 100).round().clamp(0, 100),
            child: Container(color: kDangerColor),
          ),
        ]),
      ),
    );
  }
}

// ── class _DotLabel ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _DotLabel.
class _DotLabel extends StatelessWidget {
  final Color color;
  final String label;
  const _DotLabel({required this.color, required this.label});
  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 10,
              height: 10,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      );
}

/// Eases the first few Insights sections in one after another.
List<Widget> _stagger(List<Widget> items) => [
      for (var i = 0; i < items.length; i++)
        i < 8 ? FadeSlideIn(index: i, child: items[i]) : items[i],
    ];
