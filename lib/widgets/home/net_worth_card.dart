// lib/widgets/home/net_worth_card.dart
// Glanceable Net Worth hero: the net worth, and what moved it since the last
// period, with the period label and a filter icon that opens the Select Period
// sheet. Income, expenses and transaction counts belong to the Analysis month
// tab, which owns them. Tapping the card opens Insights.
import 'package:flutter/material.dart';
import '../motion.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/aggregations.dart';
import '../../providers/app_provider.dart';
import '../../screens/net_worth_screen.dart';
import '../../theme/app_theme.dart';
import '../../utils/haptics.dart';
import '../fintech_components.dart';
import 'select_period_sheet.dart';
import '../../utils/numerals.dart';

/// The line under the figure, naming the window it measured: a single day is
/// "today", an open start is "since <date>", and all time says so. Without the
/// window in the sentence the line reads as spending, and the tile beside it
/// measures a different window.
String _movedLine(AppLocalizations l10n, String amount,
    {required DateTime? from, required bool singleDay}) {
  if (singleDay) return l10n.home_netChangedToday(amount);
  if (from != null) {
    return l10n.home_netChangedSince(amount, AppDate('d MMM').format(from));
  }
  return l10n.home_netChangedAllTime(amount);
}

/// The same window in words when nothing moved, so the quiet line and the
/// movement line speak the same language.
String _quietLine(AppLocalizations l10n,
    {required DateTime? from, required bool singleDay}) {
  if (singleDay) return l10n.home_netUnchangedToday;
  if (from != null) {
    return l10n.home_netUnchangedSince(AppDate('d MMM').format(from));
  }
  return l10n.home_netUnchangedAllTime;
}

class NetWorthCard extends StatelessWidget {
  const NetWorthCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = app.settings.currency;
    final hideBalance = app.settings.hideBalance;
    String fmt(double v) => formatAmount(v, currency);

    final range = app.periodRange;
    final from = range.from;
    final to = range.to;
    final singleDay = from != null && to != null && from == to;
    final end = to?.add(const Duration(days: 1));
    final totals = FinancialAggregations.periodTotals(
      app.transactions,
      start: range.from,
      end: end,
      resolveCurrency: app.txCurrency,
      convert: app.convertToMain,
    );

    return FintechHeroCard(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        Navigator.push(
          context,
          ExpensyRoute(builder: (_) => const NetWorthScreen()),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_graph_rounded,
                  size: 14, color: cs.onSurface.withValues(alpha: 0.7)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.home_netWorth,
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  showSelectPeriodSheet(context);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest
                        .withValues(alpha: isDark ? 0.4 : 0.6),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.filter_alt_outlined,
                          size: 13, color: cs.primary),
                      const SizedBox(width: 5),
                      Text(
                        periodLabel(context, app),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          hideBalance
              ? Text(
                  '• • • • • •',
                  style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                )
              : CountUpText(
                  value: app.liveNetWorth,
                  format: fmt,
                  style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
          if (!hideBalance && app.totalWealthLiabilities > 0.005)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              // The account bubbles on the same screen show balances only, so
              // the card says what it has already taken off. Tapping opens the
              // breakdown in Net Worth.
              child: Text(
                l10n.home_netAfterDebts(
                    formatAmount(app.totalWealthLiabilities, currency)),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
          const SizedBox(height: 4),
          // One line: what moved the number, or that nothing did. The card
          // answers one question; income, expenses and the count of
          // transactions live in Analysis, which owns them.
          Builder(builder: (context) {
            final moved = totals.net;
            final flat = moved.abs() < 0.005;
            final up = moved > 0;
            final color = flat
                ? cs.onSurface.withValues(alpha: 0.5)
                : (up ? kSuccessColor : kDangerColor);
            return Row(
              children: [
                if (!flat)
                  Icon(
                      up
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 15,
                      color: color),
                if (!flat) const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    hideBalance
                        ? '• • •'
                        : flat
                            ? _quietLine(l10n,
                                from: from, singleDay: singleDay)
                            : _movedLine(l10n,
                                signedAmount(moved, currency, up ? '+' : '-'),
                                from: from,
                                singleDay: singleDay),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
