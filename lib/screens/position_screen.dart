// note: The Position screen, the app's fourth tab: what he holds now, what is
// coming next, and what the period already did. Every figure is read from the
// provider or from the insights engine; this file lays them out and gives each
// row a door. Nothing here computes money.
// lib/screens/position_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../providers/forecast.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/nav_metrics.dart';
import '../utils/numerals.dart';
import '../utils/position_parts.dart';
import '../widgets/section_header_inset.dart';
import '../widgets/motion.dart';
import 'analysis_screen.dart';
import 'card_instalments_screen.dart';
import 'debts_loans_screen.dart';
import 'insights_screen.dart';
import 'position_sheets.dart';
import 'recurring_screen.dart';
import 'transactions_screen.dart';

/// What the screen should open to when another screen sends him here. The
/// bands are one scroll, so only the worth sheet and the Past band need a
/// target; everything else just lands at the top.
enum PositionOpen { none, worth, past }

class PositionScreen extends StatefulWidget {
  final PositionOpen open;
  const PositionScreen({super.key, this.open = PositionOpen.none});

  @override
  State<PositionScreen> createState() => _PositionScreenState();
}

class _PositionScreenState extends State<PositionScreen> {
  InsightsData? _past;
  bool _loading = true;
  final _kPast = GlobalKey();

  // What the band last drew from. Identity, not a count: an amount edited in
  // place, a split changed, rates arriving after the first paint, a category
  // renamed or an account toggled out of the totals all move a figure without
  // changing how many rows there are, and a count would leave the band on old
  // numbers while the Trends sheet, which tests identity, was already right.
  // This is the same test InsightsScreen makes.
  List<AppTransaction>? _lastTxs;
  List<TransactionSplit>? _lastSplits;
  Map<String, double>? _lastRates;
  String? _lastCurrency;
  String? _lastPeriodKey;
  List<AppCategory>? _lastCategories;

  @override
  void initState() {
    super.initState();
    if (widget.open == PositionOpen.none) return;
    // After the first frame, so the sheet has a context and the band has a
    // size to scroll to.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.open == PositionOpen.worth) {
        showWorthSheet(context);
      } else {
        final target = _kPast.currentContext;
        if (target != null) {
          Scrollable.ensureVisible(target,
              duration: const Duration(milliseconds: 260), alignment: 0.05);
        }
      }
    });
  }

  /// The Past band runs on the same engine Insights runs on, with the payload
  /// built by the same function, so the two can never disagree about a period.
  Future<void> _loadPast() async {
    final app = context.read<AppProvider>();
    final payload = buildInsightsPayload(app);
    final data = await compute(computeInsights, payload);
    if (!mounted) return;
    setState(() {
      _past = data;
      _loading = false;
    });
  }

  String _day(DateTime d) => Numerals.digits(DateFormat(
    'd MMM', Localizations.maybeLocaleOf(context)?.toString()).format(d));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cur = app.settings.currency;

    // Reload the period figures when anything they are made of moves. The
    // comparison is the cheap part; the engine runs off the frame.
    final range = app.periodRange;
    final periodKey = '${app.settings.periodType}|'
        '${range.from?.toIso8601String() ?? ''}|'
        '${range.to?.toIso8601String() ?? ''}';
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
      Future.microtask(_loadPast);
    }

    if (app.transactions.isEmpty && app.accounts.isEmpty) {
      return _EmptyState(title: l10n.position_title, body: l10n.position_empty);
    }

    final plan = app.buildCashFlowPlanView();
    final months = app.buildOutlook(months: 3);

    return Scaffold(
      backgroundColor: Ember.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              20, 14, 20, NavMetrics.scrollBottomPadding(context)),
          children: [
            Text(
              l10n.position_title,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Ember.text,
                  letterSpacing: -0.4),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.position_subtitle,
              style: const TextStyle(fontSize: 12.5, color: Ember.muted),
            ),
            const SizedBox(height: 26),

            // ── الآن ──────────────────────────────────────────────────
            _BandHeading(title: l10n.position_bandNow),
            const SizedBox(height: 10),
            PressLift(
              borderRadius: BorderRadius.circular(18),
              shadowBlur: 26,
              onTap: () => showSafeToSpendSheet(context, plan, cur),
              child: _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.position_safeToSpend,
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Ember.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatAmount(plan.safeToSpend, cur),
                    style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Ember.text,
                        letterSpacing: -0.8),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.position_nowLines(
                        formatAmount(plan.availableNow, cur),
                        formatAmount(plan.committed, cur),
                        Numerals.count(plan.daysLeft)),
                    style: const TextStyle(fontSize: 12, color: Ember.muted),
                  ),
                  if (plan.hasShortfall) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.position_shortfall(
                          formatAmount(plan.shortfall, cur)),
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Ember.warn),
                    ),
                  ],
                ],
              ),
              ),
            ),
            const SizedBox(height: 10),
            _Card(
              child: Column(
                children: [
                  _Row(
                    icon: Icons.account_balance_wallet_outlined,
                    label: l10n.position_netWorth,
                    value: formatAmount(app.liveNetWorth, cur),
                    onTap: () => showWorthSheet(context),
                  ),
                  const _RowDivider(),
                  _Row(
                    icon: Icons.savings_outlined,
                    label: l10n.position_reserve,
                    value: formatAmount(plan.minReserve, cur),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // ── الجاي ─────────────────────────────────────────────────
            _BandHeading(title: l10n.position_bandNext),
            const SizedBox(height: 10),
            _NextBand(plan: plan, months: months, currency: cur, day: _day),
            const SizedBox(height: 30),

            // ── اللي فات ──────────────────────────────────────────────
            KeyedSubtree(
              key: _kPast,
              child: _BandHeading(title: l10n.position_bandPast),
            ),
            const SizedBox(height: 10),
            _PastBand(
              data: _past,
              loading: _loading,
              currency: cur,
              app: app,
              day: _day,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

}

// ── The Next band ──────────────────────────────────────────────────────────
class _NextBand extends StatelessWidget {
  const _NextBand({
    required this.plan,
    required this.months,
    required this.currency,
    required this.day,
  });

  final CashFlowPlan plan;
  final List<ForecastMonth> months;
  final String currency;
  final String Function(DateTime) day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final end = start.add(const Duration(days: 30));
    final due = plan.upcoming
        .where((i) => !i.date.isBefore(start) && !i.date.isAfter(end))
        .toList();

    // Grouped by where each line came from, so a bank loan and money borrowed
    // from a person are two parts even though they share a money kind.
    final parts = partitionDue(due);
    final firstFive = due.take(5).toList();

    return Column(
      children: [
        PressLift(
          borderRadius: BorderRadius.circular(18),
          shadowBlur: 26,
          onTap: () => showForwardListSheet(context,
              title: l10n.position_due30(
                  formatAmount(parts.total, currency), Numerals.count(30)),
              items: due,
              currency: currency),
          child: _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.position_due30(formatAmount(parts.total, currency),
                    Numerals.count(30)),
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Ember.text),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.position_due30Sub(
                    due.length, Numerals.count(due.length)),
                style: const TextStyle(fontSize: 11.5, color: Ember.muted),
              ),
              const SizedBox(height: 12),
              _Row(
                icon: Icons.receipt_long_outlined,
                label: l10n.position_partBills,
                value: formatAmount(parts.bills, currency),
                onTap: () => Navigator.of(context)
                    .push(ExpensyRoute(builder: (_) => const RecurringScreen())),
              ),
              const _RowDivider(),
              _Row(
                icon: Icons.credit_score_outlined,
                label: l10n.position_partInstalments,
                value: formatAmount(parts.instalments, currency),
                onTap: () => Navigator.of(context).push(
                    ExpensyRoute(builder: (_) => const CardInstalmentsScreen())),
              ),
              const _RowDivider(),
              _Row(
                icon: Icons.account_balance_outlined,
                label: l10n.position_partLoans,
                value: formatAmount(parts.loans, currency),
                onTap: () => Navigator.of(context).push(
                    ExpensyRoute(builder: (_) => const DebtsLoansScreen(initialTab: 3))),
              ),
              const _RowDivider(),
              _Row(
                icon: Icons.handshake_outlined,
                label: l10n.position_partOwed,
                value: formatAmount(parts.owedToPeople, currency),
                onTap: () => Navigator.of(context).push(
                    ExpensyRoute(builder: (_) => const DebtsLoansScreen(initialTab: 2))),
              ),

            ],
          ),
          ),
        ),
        const SizedBox(height: 10),
        _MonthGrid(due: due, day: day),
        const SizedBox(height: 10),
        if (firstFive.isNotEmpty)
          _Card(
            child: Column(
              children: [
                for (var i = 0; i < firstFive.length; i++) ...[
                  if (i > 0) const _RowDivider(),
                  _Row(
                    icon: Icons.event_outlined,
                    label: firstFive[i].label,
                    value: '${day(firstFive[i].date)} · '
                        '${formatAmount(firstFive[i].amount, currency)}',
                    onTap: () {
                      final d = firstFive[i].date;
                      showDaySheet(context,
                          day: d,
                          items: due
                              .where((it) =>
                                  it.date.year == d.year &&
                                  it.date.month == d.month &&
                                  it.date.day == d.day)
                              .toList());
                    },
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 10),
        _Card(
          child: Column(
            children: [
              for (var i = 0; i < months.length; i++) ...[
                if (i > 0) const _RowDivider(),
                _Row(
                  icon: Icons.calendar_month_outlined,
                  label: Numerals.digits(DateFormat('MMMM',
                          Localizations.maybeLocaleOf(context)?.toString())
                      .format(months[i].month)),
                  value: formatAmount(months[i].safeToSpend, currency),
                  onTap: () => showMonthSheet(context, months[i], currency),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ── The month grid ─────────────────────────────────────────────────────────
/// The current month, one cell per day. A day carries a dot for each kind of
/// commitment that falls on it, in the colour the rest of the app uses for
/// that kind; today keeps its own ring, and the day whose sheet was last
/// opened stays filled, so the grid answers "what is coming" without a tap
/// and "where am I" without a guess.
class _MonthGrid extends StatefulWidget {
  const _MonthGrid({required this.due, required this.day});

  final List<ForecastItem> due;
  final String Function(DateTime) day;

  @override
  State<_MonthGrid> createState() => _MonthGridState();
}

class _MonthGridState extends State<_MonthGrid> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// One colour per part of what is due, in the same order as the rows in the
  /// card above the grid: bills, instalments, loans, then money owed to
  /// people. Two lines of the same kind on one day draw one dot, not two.
  static Color _colorFor(ForecastSource source) {
    switch (source) {
      case ForecastSource.recurring:
      case ForecastSource.card:
        return Ember.warn;
      case ForecastSource.installment:
        return Ember.transferSoft;
      case ForecastSource.loan:
        return Ember.accent;
      case ForecastSource.person:
        return Ember.income;
      case ForecastSource.savings:
      case ForecastSource.gam3ya:
        return Ember.ok;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final days = DateTime(now.year, now.month + 1, 0).day;
    // The week starts on Saturday here; DateTime.weekday is Mon=1..Sun=7.
    final lead = (first.weekday - 6 + 7) % 7;

    return _Card(
      child: Column(
        children: [
          Row(
            children: [
              Text(
                Numerals.digits(DateFormat(
                        'MMMM', Localizations.maybeLocaleOf(context)?.toString())
                    .format(first)),
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Ember.text),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            children: [
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (var d = 1; d <= days; d++)
                _cell(context, DateTime(now.year, now.month, d)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, DateTime date) {
    final colors = <Color>[];
    for (final i in widget.due) {
      // Money coming in is not a commitment: the dots answer what is due.
      if (i.isIncome || !_sameDay(i.date, date)) continue;
      final c = _colorFor(i.source);
      if (!colors.contains(c)) colors.add(c);
    }

    final now = DateTime.now();
    final isToday = _sameDay(date, now);
    final isSelected = _sameDay(date, _selected);

    return PressLift(
      key: ValueKey('posDay-${date.day}'),
      borderRadius: BorderRadius.circular(10),
      shadowBlur: 8,
      onTap: () {
        setState(() => _selected = date);
        showDaySheet(
            context,
            day: date,
            items: widget.due.where((i) => _sameDay(i.date, date)).toList());
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? Ember.accent.withValues(alpha: 0.16)
              : (isToday ? Ember.surfaceAlt : Colors.transparent),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? Ember.accent.withValues(alpha: 0.65)
                : (isToday
                    ? Ember.accent.withValues(alpha: 0.38)
                    : Colors.transparent),
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              Numerals.count(date.day),
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight:
                      isToday || isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected
                      ? Ember.text
                      : (isToday ? Ember.accentSoft : Ember.muted)),
            ),
            if (colors.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final c in colors.take(4))
                      Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration:
                            BoxDecoration(color: c, shape: BoxShape.circle),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── The Past band ──────────────────────────────────────────────────────────
class _PastBand extends StatelessWidget {
  const _PastBand({
    required this.data,
    required this.loading,
    required this.currency,
    required this.app,
    required this.day,
  });

  final InsightsData? data;
  final bool loading;
  final String currency;
  final AppProvider app;
  final String Function(DateTime) day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = data;
    if (d == null || loading) {
      return const _Card(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text('…', style: TextStyle(color: Ember.muted)),
        ),
      );
    }

    final change = d.pctChange;
    // A percentage of nothing is not a number: when the window before this one
    // spent nothing there is no comparison to draw, so the row says that
    // instead of claiming this period is "100% up" on an empty base.
    final changeText = change == null
        ? l10n.compare_nothingToCompare
        : change == 0
            ? ''
            : (change > 0 ? '▲ ' : '▼ ') +
                Numerals.digits(change.abs().toStringAsFixed(0)) +
                '%';

    return Column(
      children: [
        _Card(
          child: Column(
            children: [
              _Row(
                icon: Icons.south_west_rounded,
                label: l10n.position_spent,
                value: formatAmount(d.thisExp, currency),
                trailing: changeText.isEmpty
                    ? null
                    : Text(changeText,
                        style: const TextStyle(
                            fontSize: 11.5, color: Ember.muted)),
                onTap: () => Navigator.of(context).push(ExpensyRoute(
                    builder: (_) => TransactionsScreen(
                        initialType: 'expense',
                        initialFrom: d.periodStart,
                        initialTo: d.periodEnd))),
              ),
              const _RowDivider(),
              _Row(
                icon: Icons.north_east_rounded,
                label: l10n.position_income,
                value: formatAmount(d.thisInc, currency),
                onTap: () => Navigator.of(context).push(ExpensyRoute(
                    builder: (_) => TransactionsScreen(
                        initialType: 'income',
                        initialFrom: d.periodStart,
                        initialTo: d.periodEnd))),
              ),
              if (d.biggestTx != null) ...[
                const _RowDivider(),
                _Row(
                  icon: Icons.local_fire_department_outlined,
                  label: l10n.position_biggestExpense,
                  value: formatAmount(d.biggestAmt, currency),
                  onTap: () => Navigator.of(context).push(ExpensyRoute(
                      builder: (_) => TransactionsScreen(
                          initialType: 'expense',
                          initialFrom: d.periodStart,
                          initialTo: d.periodEnd))),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (d.topCats.isNotEmpty)
          _Card(
            child: Column(
              children: [
                for (var i = 0; i < d.topCats.length && i < 6; i++) ...[
                  if (i > 0) const _RowDivider(),
                  _Row(
                    icon: Icons.label_outline_rounded,
                    label: app.categoryDisplayName(d.topCats[i].key,
                        fallback: d.topCats[i].key),
                    value: formatAmount(d.topCats[i].value, currency),
                    onTap: () => Navigator.of(context).push(ExpensyRoute(
                        builder: (_) => TransactionsScreen(
                            initialCategoryId: d.topCats[i].key,
                            initialFrom: d.periodStart,
                            initialTo: d.periodEnd))),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 10),
        _Card(
          child: _Row(
            icon: Icons.trending_up_rounded,
            label: l10n.analysis_tabTrends,
            value: '',
            onTap: () => showTrendsSheet(context),
          ),
        ),
        const SizedBox(height: 10),
        _Card(
          child: _Row(
            icon: Icons.insights_outlined,
            label: l10n.position_fullAnalysis,
            value: '${day(d.periodStart)} – ${day(d.periodEnd)}',
            onTap: () => Navigator.of(context)
                .push(ExpensyRoute(builder: (_) => const AnalysisScreen())),
          ),
        ),
      ],
    );
  }
}

// ── Shared pieces ──────────────────────────────────────────────────────────
class _BandHeading extends StatelessWidget {
  final String title;
  const _BandHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    // Arabic joins its letters: the spacing that makes the Latin capitals read
    // as a label pulls an Arabic word apart, so it is for the capitals only.
    final isArabic =
        Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
    return SectionHeaderInset(
      child: Text(
        title,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: isArabic ? 0 : 0.8,
            color: Ember.accent),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Ember.line),
      ),
      child: child,
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: Ember.line);
}

/// One row: an icon, what it is, what it reads, and what it opens. A row with
/// no [onTap] is a figure that has no list of its own yet, and it does not
/// pretend otherwise.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Ember.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Ember.text),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Ember.text),
          ),
          // The trailing words have to be able to wrap: "nothing to compare"
          // is longer than a percentage, and an unbounded child in a Row
          // overflows the row instead of shrinking the label beside it.
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Flexible(child: trailing!),
          ],
          if (onTap != null) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                size: 16, color: Ember.faint),
          ],
        ],
      ),
    );

    if (onTap == null) return body;
    return PressLift(
      borderRadius: BorderRadius.circular(12),
      shadowBlur: 10,
      onTap: onTap,
      child: body,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Ember.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Ember.text),
              ),
              const SizedBox(height: 12),
              Text(body,
                  style: const TextStyle(fontSize: 13, color: Ember.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
