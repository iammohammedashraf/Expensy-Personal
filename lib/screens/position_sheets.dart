// note: The five sheets the Position screen opens. Each one is a list of what
// a figure is made of, and every row inside opens the object it names. They are
// drawn as glass panes, the same way every other sheet in the app is.
// lib/screens/position_sheets.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../providers/forecast.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/numerals.dart';
import '../utils/transfer_pairs.dart';
import '../widgets/motion.dart';
import 'accounts_screen.dart';
import 'insights_screen.dart';
import 'assets_screen.dart';
import 'card_instalments_screen.dart';
import 'certificates_screen.dart';
import 'debts_loans_screen.dart';
import 'gam3ya_screen.dart';
import 'goals_screen.dart';

/// A day, written the way the interface language writes a date. The sheet
/// titles and the dated rows both come through here, so Arabic reads
/// "٢٢ ديسمبر" and never "Dec ٢٢".
String _day(DateTime d, [String? locale]) =>
    Numerals.digits(DateFormat('d MMM', locale).format(d));

String? _loc(BuildContext context) =>
    Localizations.maybeLocaleOf(context)?.toString();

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
          subtitle: l10n.position_until(_day(plan.paydayWindowEnd, _loc(context))),
        ),
        _SRow(
          label: l10n.position_reserve,
          value: formatAmount(plan.minReserve, currency),
        ),
        _SRow(
          label: l10n.position_lowest,
          value: formatAmount(plan.lowest, currency),
          subtitle: _day(plan.lowestDate, _loc(context)),
        ),
        if (plan.obligations.isNotEmpty) ...[
          const _SHeading(),
          for (final i in plan.obligations)
            _SRow(
              label: i.label,
              value: formatAmount(i.amount, currency),
              subtitle: _day(i.date, _loc(context)),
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
        // Cards and overdrawn accounts are two debts with two names. They
        // are a partition of totalDebtAccounts, so the group total below them
        // and the headline above do not move.
        _SRow(
          label: l10n.position_cards,
          value: formatAmount(app.totalCardDebtAccounts, cur),
          onTap: () => push(const AccountsScreen()),
        ),
        if (app.totalOverdrawnAccounts.abs() >= 0.005)
          _SRow(
            label: l10n.position_overdrawnAccounts,
            value: formatAmount(app.totalOverdrawnAccounts, cur),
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
            subtitle: _day(i.date, _loc(context)),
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
            subtitle: _day(i.date, _loc(context)),
          ),
      ],
    ),
  );
}

/// A day's sheet: what is due on it, then the day's own transactions grouped
/// by what they are, in one fixed order - expenses, income, then transfers -
/// with each transfer drawn once and its fee inside it. The figure at the top
/// is the day's spending, counting every transaction once: a movement between
/// his own accounts is not spending, and a fee is counted inside the payment
/// that carried it.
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
  final all = app.transactions;
  final dayTxs = all
      .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
      .toList();

  final pairs = pairTransfers(all);
  final feesByTx = feesByParentTx(all);
  final allIds = {for (final t in all) t.id};
  final groupIds = {
    for (final t in all)
      if ((t.transferGroupId ?? '').isNotEmpty) t.transferGroupId!,
  };

  // A fee belongs inside the payment that carried it, never on a line of its
  // own. A fee whose parent is not loaded stays a row, so nothing is hidden.
  final unfolded = dayTxs
      .where((t) => !feeIsFolded(t,
          transactionIds: allIds, transferGroupIds: groupIds))
      .toList();

  // A transfer is stored as two legs, out and in. When both legs are on this
  // day the sheet draws the transfer once - the outgoing leg, with its fee
  // inside it - so two transfers never read as four lines.
  final todayIds = {for (final t in unfolded) t.id};
  final seen = <String>{};
  final rows = <AppTransaction>[];
  for (final t in unfolded) {
    final g = t.transferGroupId ?? '';
    final pair = g.isEmpty ? null : pairs[g];
    if (pair != null &&
        todayIds.contains(pair.out.id) &&
        todayIds.contains(pair.inn.id)) {
      if (seen.add(g)) rows.add(pair.out);
      continue;
    }
    rows.add(t);
  }

  final expenses = <AppTransaction>[];
  final income = <AppTransaction>[];
  final transfers = <AppTransaction>[];
  for (final t in rows) {
    if (t.isTransfer) {
      transfers.add(t);
    } else if (t.type == 'income') {
      income.add(t);
    } else {
      expenses.add(t);
    }
  }

  double toMain(AppTransaction t) {
    final acct = app.accountById(t.accountId);
    final txCur = t.currency.isNotEmpty ? t.currency : (acct?.currency ?? cur);
    return app.convertToMain(t.amount, txCur);
  }

  /// Every fee this row carries: an extra fee booked on the payment itself, or
  /// the fee of the transfer the row stands for.
  double feesOn(AppTransaction t) {
    final own = feesByTx[t.id];
    if (own != null) return feeTotal(own);
    final g = t.transferGroupId ?? '';
    final pair = g.isEmpty ? null : pairs[g];
    return pair?.feeAmount ?? 0;
  }

  final spent =
      expenses.fold<double>(0, (s, t) => s + toMain(t) + feesOn(t)) +
          transfers.fold<double>(0, (s, t) => s + feesOn(t));

  String titleOf(AppTransaction t) {
    final d = transferUserTitle(t);
    if (d.isNotEmpty) return d;
    final cat = app.categoryDisplayName(t.categoryId, fallback: '');
    return cat.isNotEmpty ? cat : t.description;
  }

  String subtitleOf(AppTransaction t) {
    if (t.isTransfer) {
      final from = app.accountById(t.accountId)?.name ?? '';
      final g = t.transferGroupId ?? '';
      final pair = g.isEmpty ? null : pairs[g];
      final to =
          pair == null ? null : app.accountById(pair.inn.accountId)?.name;
      if (from.isNotEmpty && to != null && to.isNotEmpty) return '$from › $to';
      return from;
    }
    final cat = app.categoryDisplayName(t.categoryId, fallback: '');
    return cat == titleOf(t) ? '' : cat;
  }

  Color colorOf(AppTransaction t) {
    if (t.isTransfer) return Ember.transfer;
    if (t.type == 'income') return Ember.income;
    return Ember.text;
  }

  Widget rowFor(AppTransaction t) {
    final fee = feesOn(t);
    return _SRow(
      label: titleOf(t),
      subtitle: subtitleOf(t),
      value: formatAmount(t.amount, cur),
      valueColor: colorOf(t),
      dotColor: t.isTransfer
          ? Ember.transfer
          : (t.type == 'income' ? Ember.income : Ember.accent),
      feeText: fee > 0.001
          ? l10n.transactions_feeTag(formatAmount(fee, cur))
          : null,
    );
  }

  return showGlassSheet(
    context,
    builder: (_) => _SheetShell(
      title: _day(day, _loc(context)),
      headline: formatAmount(spent, cur),
      headlineLabel: l10n.position_spent,
      children: [
        if (items.isNotEmpty) ...[
          for (final i in items)
            _SRow(
              label: i.label,
              value: formatAmount(i.amount, cur),
              dotColor: Ember.warn,
            ),
          if (expenses.isNotEmpty || income.isNotEmpty || transfers.isNotEmpty)
            const _SHeading(),
        ],
        if (expenses.isNotEmpty) ...[
          _SGroupTitle(l10n.home_expenses),
          for (final t in expenses) rowFor(t),
        ],
        if (income.isNotEmpty) ...[
          _SGroupTitle(l10n.home_income),
          for (final t in income) rowFor(t),
        ],
        if (transfers.isNotEmpty) ...[
          _SGroupTitle(l10n.position_transfers),
          for (final t in transfers) rowFor(t),
        ],
        if (items.isEmpty && rows.isEmpty)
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
    this.headlineLabel,
  });

  final String title;
  final String headline;
  final List<Widget> children;

  /// What the figure under the title is, so a number never stands alone.
  final String? headlineLabel;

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
                    if (headlineLabel != null && headlineLabel!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(headlineLabel!,
                            style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Ember.muted)),
                      ),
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

class _SGroupTitle extends StatelessWidget {
  const _SGroupTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 2),
        child: Text(label,
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Ember.muted,
                letterSpacing: 0.2)),
      );
}

class _SRow extends StatelessWidget {
  const _SRow({
    required this.label,
    required this.value,
    this.subtitle,
    this.onTap,
    this.dotColor,
    this.valueColor,
    this.feeText,
  });

  final String label;
  final String value;
  final String? subtitle;
  final VoidCallback? onTap;

  /// A small dot in the colour of what the row is: the sheet is a list of
  /// money, and the colour is the only thing that says which kind at a glance.
  final Color? dotColor;

  final Color? valueColor;

  /// The fee this payment carried, drawn under its own figure. A fee is part
  /// of the payment, never a row of its own.
  final String? feeText;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          if (dotColor != null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 9),
          ],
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (value.isNotEmpty)
                Text(value,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: valueColor ?? Ember.text)),
              if (feeText != null && feeText!.isNotEmpty)
                Text(feeText!,
                    style: const TextStyle(fontSize: 10.5, color: Ember.faint)),
            ],
          ),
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
