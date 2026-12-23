// note: The five sheets the Position screen opens. Each one is a list of what
// a figure is made of, and every row inside opens the object it names. They are
// drawn as glass panes, the same way every other sheet in the app is.
// lib/screens/position_sheets.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../providers/forecast.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/numerals.dart';
import 'accounts_screen.dart';
import 'insights_screen.dart';
import 'assets_screen.dart';
import 'card_instalments_screen.dart';
import 'certificates_screen.dart';
import 'debts_loans_screen.dart';
import 'gam3ya_screen.dart';
import 'goals_screen.dart';

String _day(DateTime d) => Numerals.digits(DateFormat('d MMM').format(d));

// ── 1. Safe to spend ───────────────────────────────────────────────────────
Future<void> showSafeToSpendSheet(
    BuildContext context, CashFlowPlan plan, String currency) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassSheet(
    context,
    builder: (_) => _SheetShell(
      title: l10n.position_safeToSpend,
      headline: formatAmount(plan.safeToSpend, currency),
      children: [
        _SRow(
          label: l10n.position_available,
          value: formatAmount(plan.availableNow, currency),
        ),
        _SRow(
          label: l10n.position_committed,
          value: formatAmount(plan.committed, currency),
          subtitle: l10n.position_until(_day(plan.paydayWindowEnd)),
        ),
        _SRow(
          label: l10n.position_reserve,
          value: formatAmount(plan.minReserve, currency),
        ),
        _SRow(
          label: l10n.position_lowest,
          value: formatAmount(plan.lowest, currency),
          subtitle: _day(plan.lowestDate),
        ),
        if (plan.obligations.isNotEmpty) ...[
          const _SHeading(),
          for (final i in plan.obligations)
            _SRow(
              label: i.label,
              value: formatAmount(i.amount, currency),
              subtitle: _day(i.date),
            ),
        ],
        if (plan.assumedNoPayout.isNotEmpty) ...[
          const _SHeading(),
          for (final name in plan.assumedNoPayout)
            _SRow(label: l10n.position_assumedNoPayout(name), value: ''),
        ],
        if (plan.leftOutNoTurn.isNotEmpty)
          for (final name in plan.leftOutNoTurn)
            _SRow(label: l10n.position_leftOutNoTurn(name), value: ''),
      ],
    ),
  );
}

// ── 2. Worth ───────────────────────────────────────────────────────────────
Future<void> showWorthSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final app = context.read<AppProvider>();
  final cur = app.settings.currency;
  void push(Widget screen) => Navigator.of(context)
      .push(ExpensyRoute(builder: (_) => screen));

  return showGlassSheet(
    context,
    builder: (_) => _SheetShell(
      title: l10n.position_netWorth,
      headline: formatAmount(app.liveNetWorth, cur),
      children: [
        _SRow(
          label: l10n.position_cash,
          value: formatAmount(app.totalLiquidAccountsValue, cur),
          onTap: () => push(const AccountsScreen()),
        ),
        _SRow(
          label: l10n.position_gold,
          value: formatAmount(app.totalGoldValue, cur),
          onTap: () => push(const AccountsScreen()),
        ),
        _SRow(
          label: l10n.position_assets,
          value: formatAmount(app.totalAssetsValue, cur),
          onTap: () => push(const AssetsScreen()),
        ),
        _SRow(
          label: l10n.position_certificates,
          value: formatAmount(app.totalCertificatesValue, cur),
          onTap: () => push(const CertificatesScreen()),
        ),
        _SRow(
          label: l10n.position_lent,
          value: formatAmount(app.totalLentMoneyValue, cur),
          onTap: () => push(const DebtsLoansScreen(initialTab: 1)),
        ),
        _SRow(
          label: l10n.position_savingsGoals,
          value: formatAmount(app.totalSaved, cur),
          onTap: () => push(const GoalsScreen()),
        ),
        // The asset rows above are exactly what totalWealthAssets adds up, and
        // this line is that sum, so the headline can be checked by reading.
        _SRow(
          label: l10n.position_totalAssets,
          value: formatAmount(app.totalWealthAssets, cur),
        ),
        const _SHeading(),
        _SRow(
          label: l10n.position_cards,
          value: formatAmount(app.totalDebtAccounts, cur),
          onTap: () => push(const AccountsScreen()),
        ),
        _SRow(
          label: l10n.position_loans,
          value: formatAmount(app.totalOutstandingLoanDebt, cur),
          onTap: () => push(const DebtsLoansScreen(initialTab: 3)),
        ),
        _SRow(
          label: l10n.position_instalments,
          value: formatAmount(app.totalInstalmentCommitments, cur),
          onTap: () => push(const CardInstalmentsScreen()),
        ),
        _SRow(
          label: l10n.position_borrowed,
          value: formatAmount(app.totalBorrowedMoneyValue, cur),
          onTap: () => push(const DebtsLoansScreen(initialTab: 2)),
        ),
        _SRow(
          label: l10n.position_totalLiabilities,
          value: formatAmount(app.totalWealthLiabilities, cur),
        ),
        const _SHeading(),
        // Not a liability: net worth does not subtract it, the cash is still
        // in his account. It gets its own group so it can be read without
        // being added to the sum above it.
        _SRow(
          label: l10n.position_circlesNotCounted,
          value: formatAmount(app.totalGam3yaCommitments, cur),
          onTap: () => push(const Gam3yaScreen()),
        ),
        const _SHeading(),
        _SRow(
          label: l10n.position_addAsset,
          value: '',
          onTap: () => AssetsScreen.openAssetSheet(context),
        ),
      ],
    ),
  );
}

// ── 3. A set of lines: the forward list, a month, a day ────────────────────
Future<void> showForwardListSheet(
  BuildContext context, {
  required String title,
  required List<ForecastItem> items,
  required String currency,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassSheet(
    context,
    builder: (_) => _SheetShell(
      title: title,
      headline: formatAmount(
          items.fold<double>(0, (a, i) => a + i.amount), currency),
      children: [
        _SRow(
            label: l10n.position_itemsCount(
                items.length, Numerals.count(items.length)),
            value: ''),
        const _SHeading(),
        for (final i in items)
          _SRow(
            label: i.label,
            value: formatAmount(i.amount, currency),
            subtitle: _day(i.date),
          ),
      ],
    ),
  );
}

Future<void> showMonthSheet(
    BuildContext context, ForecastMonth month, String currency) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassSheet(
    context,
    builder: (_) => _SheetShell(
      title: Numerals.digits(DateFormat('MMMM yyyy').format(month.month)),
      headline: formatAmount(month.safeToSpend, currency),
      children: [
        _SRow(
            label: l10n.position_income,
            value: formatAmount(month.income, currency)),
        _SRow(
            label: l10n.position_committed,
            value: formatAmount(month.commitments, currency)),
        _SRow(
            label: l10n.position_variable,
            value: formatAmount(month.variableEstimate, currency)),
        const _SHeading(),
        for (final i in month.items)
          _SRow(
            label: i.label,
            value: formatAmount(i.amount, currency),
            subtitle: _day(i.date),
          ),
      ],
    ),
  );
}

Future<void> showDaySheet(
  BuildContext context, {
  required DateTime day,
  required List<ForecastItem> items,
}) {
  final l10n = AppLocalizations.of(context)!;
  final app = context.read<AppProvider>();
  final cur = app.settings.currency;
  final start = DateTime(day.year, day.month, day.day);
  final end = start.add(const Duration(days: 1));
  final txs = app.transactions
      .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
      .toList();

  return showGlassSheet(
    context,
    builder: (_) => _SheetShell(
      title: _day(day),
      headline: '',
      children: [
        for (final i in items)
          _SRow(
            label: i.label,
            value: formatAmount(i.amount, cur),
          ),
        if (items.isNotEmpty && txs.isNotEmpty) const _SHeading(),
        for (final t in txs)
          _SRow(
            label: app.categoryDisplayName(t.categoryId,
                fallback: t.categoryId),
            value: formatAmount(t.amount, cur),
          ),
        if (items.isEmpty && txs.isEmpty)
          _SRow(label: l10n.position_nothingThatDay, value: ''),
      ],
    ),
  );
}

// ── 5. Trends ──────────────────────────────────────────────────────────────
/// What the Analysis screen's Trends tab used to draw, in the place the round
/// moved it to. The body is the same widget on the same engine: nothing is
/// recomputed, it is only hosted here instead of inside a tab.
Future<void> showTrendsSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final app = context.read<AppProvider>();
  return showGlassSheet(
    context,
    builder: (sheetContext) => FractionallySizedBox(
      heightFactor: 0.94,
      child: Container(
        decoration: const BoxDecoration(
          color: Ember.surfaceAlt,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: Ember.lineStrong)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l10n.analysis_tabTrends,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Ember.text)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Ember.muted),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ],
              ),
            ),
            // The body was drawn for the page it used to be a tab of, and a
            // sheet is a dark pane whatever the page behind it is. It is drawn
            // on the app's own dark theme, built from the same settings the app
            // builds its dark theme from, so every colour role in it is one the
            // app already uses rather than a hand-picked scheme that fixes the
            // labels and breaks the rest.
            Expanded(
              child: Theme(
                data: buildTheme(
                  seed: app.settings.themeSeed,
                  dark: true,
                  amoled: app.settings.amoledSurfaces,
                  appFont: app.settings.appFont,
                ),
                // A Theme alone does not restyle a Text that carries no
                // colour of its own: those inherit the DefaultTextStyle, and
                // the sheet's transparency Material set that from the page's
                // theme. A Material inside this Theme sets it from the pane's.
                child: const Material(
                  type: MaterialType.transparency,
                  child: InsightsScreen(embedded: true),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ── The shell and its rows ─────────────────────────────────────────────────
class _SheetShell extends StatelessWidget {
  const _SheetShell({
    required this.title,
    required this.headline,
    required this.children,
  });

  final String title;
  final String headline;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, controller) => Container(
        decoration: const BoxDecoration(
          color: Ember.surfaceAlt,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: Ember.lineStrong)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Ember.lineStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Ember.text)),
                  if (headline.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(headline,
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Ember.text,
                            letterSpacing: -0.6)),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SHeading extends StatelessWidget {
  const _SHeading();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 18, color: Ember.line);
}

class _SRow extends StatelessWidget {
  const _SRow({
    required this.label,
    required this.value,
    this.subtitle,
    this.onTap,
  });

  final String label;
  final String value;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Ember.text)),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(subtitle!,
                      style:
                          const TextStyle(fontSize: 11, color: Ember.faint)),
              ],
            ),
          ),
          if (value.isNotEmpty)
            Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Ember.text)),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                size: 16, color: Ember.faint),
          ],
        ],
      ),
    );
    if (onTap == null) return body;
    return GestureDetector(
        behavior: HitTestBehavior.opaque, onTap: onTap, child: body);
  }
}
