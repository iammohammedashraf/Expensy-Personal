// lib/widgets/home/safe_to_spend_card.dart
// Compact daily safe-to-spend row: budget pacing when a budget exists, or the
// daily average pace as a prompt to set one. Tap opens Budgets.
import '../../utils/numerals.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/aggregations.dart';
import '../../providers/app_provider.dart';
import '../../screens/budget_screen.dart';
import '../../theme/app_theme.dart';
import '../../theme/ember.dart';
import '../../utils/haptics.dart';

class SafeToSpendCard extends StatelessWidget {
  const SafeToSpendCard({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final currency = app.settings.currency;
    String fmt(double v) => formatAmount(v, currency);

    final now = DateTime.now();
    final pacing = app.overallMonthlyBudgetPacing(now);
    final monthStart = DateTime(now.year, now.month, 1);
    final monthExpense = FinancialAggregations.periodTotals(
      app.transactions,
      start: monthStart,
      end: DateTime(now.year, now.month + 1, 1),
      resolveCurrency: app.txCurrency,
      convert: app.convertToMain,
    ).expense;
    final dailyAvg = now.day > 0 ? monthExpense / now.day : 0.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Material(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            AppHaptics.tap(context, HapticStrength.light);
            if (!app.goToTab('budgets')) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BudgetScreen()),
              );
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: pacing != null
                    ? (pacing.isOnTrack
                        ? Ember.income.withValues(alpha: 0.35)
                        : (pacing.isCaution
                            ? kWarningColor.withValues(alpha: 0.4)
                            : cs.error.withValues(alpha: 0.4)))
                    : Ember.lineStrong,
              ),
            ),
            child: pacing != null
                ? _PacingRow(pacing: pacing, fmt: fmt)
                : _DailyAvgRow(dailyAvg: dailyAvg, fmt: fmt),
          ),
        ),
      ),
    );
  }
}

class _PacingRow extends StatelessWidget {
  final BudgetPacingInfo pacing;
  final String Function(double) fmt;
  const _PacingRow({required this.pacing, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;


    final IconData icon;
    final Color color;
    final String badge;
    switch (pacing.status) {
      case BudgetPacingStatus.onTrack:
        icon = Icons.speed_rounded;
        color = Ember.income;
        badge = l10n.pacing_onTrack;
        break;
      case BudgetPacingStatus.caution:
        icon = Icons.speed_rounded;
        color = kWarningColor;
        badge = l10n.pacing_fast;
        break;
      case BudgetPacingStatus.overPaced:
        icon = Icons.warning_amber_rounded;
        color = Ember.accent;
        badge = l10n.pacing_alert;
        break;
      case BudgetPacingStatus.exceeded:
        icon = Icons.error_outline_rounded;
        color = cs.error;
        badge = l10n.budget_overLimit;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.pacing_dailyBudget,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Ember.muted,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                badge,
                style: TextStyle(
                    fontSize: 9.5, fontWeight: FontWeight.w700, color: color),
              ),
            ),
          ],
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.pacing_perDay(fmt(pacing.safeDailyAllowance)),
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w800, color: color),
            ),
            Text(
              l10n.pacing_daysLeft(Numerals.count(pacing.daysRemaining)),
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
                color: Ember.text.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ],
        ),
        // The figure above is smaller when bills are waiting, so the card says
        // what it took off instead of leaving it a mystery. Full width, under
        // the row: inside it the line was wider than the space left.
        if (pacing.committed > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 24),
            child: Text(
              l10n.pacing_afterCommitted(
                fmt(pacing.committed),
                AppDate('d MMM').format(DateTime(
                    DateTime.now().year, DateTime.now().month + 1, 0)),
              ),
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: Ember.accent.withValues(alpha: 0.85),
              ),
            ),
          ),
      ],
    );
  }
}

class _DailyAvgRow extends StatelessWidget {
  final double dailyAvg;
  final String Function(double) fmt;
  const _DailyAvgRow({required this.dailyAvg, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.local_fire_department_rounded,
                size: 16, color: kWarningColor),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.pacing_dailyAvgPace,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Ember.muted,
                  ),
                ),
                Text(
                  l10n.pacing_setBudgetPrompt,
                  style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: cs.primary),
                ),
              ],
            ),
          ],
        ),
        Text(
          l10n.pacing_perDay(fmt(dailyAvg)),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
