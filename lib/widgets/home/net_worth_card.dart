// lib/widgets/home/net_worth_card.dart
// Glanceable Net Worth hero: total, income/expense and transaction count for
// the shared Home/Insights period, with the period label and a filter icon
// that opens the Select Period sheet. Tapping the card opens Insights.
import 'package:flutter/material.dart';
import '../motion.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/aggregations.dart';
import '../../providers/app_provider.dart';
import '../../screens/analysis_screen.dart';
import '../../theme/app_theme.dart';
import '../../utils/haptics.dart';
import '../fintech_components.dart';
import 'select_period_sheet.dart';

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
    final end = range.to?.add(const Duration(days: 1));
    final totals = FinancialAggregations.periodTotals(
      app.transactions,
      start: range.from,
      end: end,
      resolveCurrency: app.txCurrency,
      convert: app.convertToMain,
    );

    Widget chip(IconData icon, Color color, String label, String value) {
      return Expanded(
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.25 : 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return FintechHeroCard(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        Navigator.push(
          context,
          ExpensyRoute(
              builder: (_) =>
                  const AnalysisScreen(initialTab: AnalysisScreen.trendsTab)),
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
          const SizedBox(height: 2),
          Text(
            l10n.home_transactionsCount(totals.count),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              chip(Icons.arrow_downward_rounded, kSuccessColor,
                  l10n.home_income, hideBalance ? '• • •' : fmt(totals.income)),
              const SizedBox(width: 12),
              chip(Icons.arrow_upward_rounded, kDangerColor,
                  l10n.home_expenses, hideBalance ? '• • •' : fmt(totals.expense)),
            ],
          ),
        ],
      ),
    );
  }
}
