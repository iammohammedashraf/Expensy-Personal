// note: Category & global budget management screen with rollover tracking, pace indicators, and historical period comparisons.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/budget_screen.dart
import 'package:flutter/material.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/motion.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../widgets/category_picker_sheets.dart';
import '../widgets/entry_card.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import '../utils/nav_metrics.dart';
import '../utils/numerals.dart';

// ── class BudgetScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for BudgetScreen.
class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  /// Opens the add/edit sheet. Public so a caller outside this screen - and
  /// the render harness - can reach the same form the add button opens.
  static void openSheet(BuildContext context, {Budget? existing}) {
    showGlassSheet(
      context,
      builder: (_) => _BudgetSheet(existing: existing),
    );
  }

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

// ── class _BudgetScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _BudgetScreenState.
class _BudgetScreenState extends State<BudgetScreen> {

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs  = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabRose = isDark ? const Color(0xFFF06292) : const Color(0xFFD81B60);
    final cur = app.settings.currency;

    final overCount = app.budgets.where(app.budgetExceeded).length;
    final nonOverlap = app.nonOverlappingBudgets;
    // Header totals are monthly equivalents: a weekly budget contributes its
    // allowance x 52/12 and its month-to-date spending, so the combined
    // totals and progress never mix periods. The two labels under the bar name
    // that period, because a header whose bar is a month and whose rows are a
    // week has to say which one it is rather than leave it to be read as the
    // rows added up.
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 1);
    double monthlyBudgeted(Budget b) {
      final eff = app.budgetEffectiveAllowance(b);
      return b.period == 'weekly' ? eff * 52.0 / 12.0 : eff;
    }
    double monthlySpent(Budget b) => b.period == 'weekly'
        ? app.budgetSpentInPeriod(b, monthStart, monthEnd)
        : app.budgetSpent(b);
    final totalBudgeted = nonOverlap.fold(0.0, (s, b) => s + monthlyBudgeted(b));
    final totalSpent    = nonOverlap.fold(0.0, (s, b) => s + monthlySpent(b));
    final overallPacing = app.overallMonthlyBudgetPacing();

    // Calculate total monthly recurring income in main currency
    final recurringIncomes = app.recurring.where((r) =>
        !r.isTransfer &&
        r.paymentType == 'income' &&
        !(r.isInstallment && r.isInstallmentEnded));
    double totalMonthlyIncome = 0.0;
    for (final r in recurringIncomes) {
      final amountInMain = app.convertToMain(r.amount, app.accountById(r.accountId)?.currency ?? cur);
      double multiplier = 1.0;
      switch (r.freqUnit) {
        case 'days':
          multiplier = 30.0 / r.freqVal;
          break;
        case 'weeks':
          multiplier = 52.0 / 12.0 / r.freqVal;
          break;
        case 'months':
          multiplier = 1.0 / r.freqVal;
          break;
        case 'years':
          multiplier = 1.0 / (12.0 * r.freqVal);
          break;
      }
      totalMonthlyIncome += amountInMain * multiplier;
    }

    // Calculate total monthly budgets in main currency
    double totalMonthlyBudgets = 0.0;
    for (final b in nonOverlap) {
      final eff = app.budgetEffectiveAllowance(b);
      if (b.period == 'weekly') {
        totalMonthlyBudgets += eff * 52.0 / 12.0;
      } else {
        totalMonthlyBudgets += eff;
      }
    }

    final leftToSpend = totalMonthlyIncome - totalMonthlyBudgets;

    final budgetProgress = totalBudgeted > 0 ? (totalSpent / totalBudgeted).clamp(0.0, 1.0) : 0.0;

    // Render Scaffold layout container.
    return Scaffold(
      body: Column(
        children: [
          // ── Transparent Edge-to-Edge Header ────────────────────────
          FintechHeader(
            title: l10n.budget_budgets,
            subtitle: l10n.more_budgetsSub(app.budgets.length, Numerals.count(app.budgets.length)),
          ),

          // ── Elevated Budget & Pacing Hero Card ──────────────────────
          FintechHeroCard(
            accentColor: tabRose,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: tabRose.withValues(alpha: isDark ? 0.25 : 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: tabRose.withValues(alpha: isDark ? 0.4 : 0.25),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.speed_rounded, size: 12, color: tabRose),
                                const SizedBox(width: 5),
                                Text(
                                  l10n.budget_budgets.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                    color: tabRose,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (overallPacing != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: overallPacing.isOnTrack
                                    ? kSuccessColor.withValues(alpha: isDark ? 0.25 : 0.12)
                                    : (overallPacing.isCaution
                                        ? Colors.orange.withValues(alpha: isDark ? 0.25 : 0.12)
                                        : kDangerColor.withValues(alpha: isDark ? 0.25 : 0.12)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                overallPacing.isOnTrack
                                    ? l10n.pacing_onTrack
                                    : (overallPacing.isCaution ? l10n.pacing_fast : l10n.pacing_alert),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: overallPacing.isOnTrack
                                      ? kSuccessColor
                                      : (overallPacing.isCaution
                                          ? kWarningColor
                                          : kDangerColor),
                                ),
                              ),
                            )
                          else if (overCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: cs.errorContainer.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                l10n.budget_overLimit,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: cs.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          EmberMoney(
                            overallPacing != null
                                ? formatAmount(overallPacing.safeDailyAllowance, cur)
                                : formatAmount(leftToSpend, cur),
                            size: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.fontSize ??
                                28,
                            color: cs.onSurface,
                            weight: FontWeight.w800,
                            variant: EmberMoneyVariant.hero,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            overallPacing != null
                                ? l10n.common_perDay
                                : l10n.budget_leftToSpend.toLowerCase(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                      if (overallPacing != null && overallPacing.committed > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            l10n.pacing_afterCommitted(
                              formatAmount(overallPacing.committed, cur),
                              AppDate('d MMM',
                                      Localizations.localeOf(context)
                                          .languageCode)
                                  .format(DateTime(DateTime.now().year,
                                      DateTime.now().month + 1, 0)),
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: tabRose.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: budgetProgress,
                          minHeight: 6,
                          backgroundColor: cs.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            budgetProgress >= 1.0 ? cs.error : tabRose,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Each label names its period now, which makes it
                          // longer: they share the width and wrap rather than
                          // running off the card.
                          Flexible(
                            child: Text(
                              '${l10n.budget_spentThisMonth}: ${formatAmount(totalSpent, cur)}',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurface.withValues(alpha: 0.6)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${l10n.budget_budgetedPerMonth}: ${formatAmount(totalBudgeted, cur)}',
                              textAlign: TextAlign.end,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurface.withValues(alpha: 0.6)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
          ),

          // ── Content ──────────────────────────────────────────────────
          Expanded(
            child: app.budgets.isEmpty
                ? EmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    message: l10n.budget_noBudgetsYet,
                    subMessage: l10n.budget_tapToAddBudget,
                  )
                : ListView.builder(
                    key: const ValueKey('budgets_list'),
                    padding: EdgeInsets.fromLTRB(
                        14, 4, 14, NavMetrics.scrollBottomPadding(context)),
                    itemCount: app.budgets.length,
                    itemBuilder: (_, i) => FadeSlideIn(
                        index: i,
                        // A tap from the activity log names this budget by id,
                        // and its row says "I am here" once.
                        child: FlashOnTarget(
                            kind: 'budget',
                            id: app.budgets[i].id,
                            radius: 18,
                            child: _BudgetCard(budget: app.budgets[i], app: app))),
                  ),
          ),
        ],
      ),
      floatingActionButtonLocation: NavAwareFabLocation(
        bottomOffset: NavMetrics.fabBottomOffset(context),
      ),
      floatingActionButton: ExpandableFab(
        label: l10n.home_add,
        color: tabRose,
        items: [
          ExpandableFabItem(
            label: l10n.budget_addBudget,
            icon: Icons.pie_chart_rounded,
            color: tabRose,
            onTap: () => BudgetScreen.openSheet(context),
          ),
        ],
      ),
    );
  }
}

// ── Budget card ───────────────────────────────────────────────────────────────
class _BudgetCard extends StatelessWidget {
  final Budget budget;
  final AppProvider app;
  const _BudgetCard({required this.budget, required this.app});

  // Helper method `_barColor`: handles user action or computes derived UI state.
  Color _barColor(double progress, ColorScheme cs) {
    if (progress >= 1.0) return cs.error;
    if (progress >= 0.75) return Colors.orange;
    return cs.primary;
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs        = Theme.of(context).colorScheme;
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final cat       = app.categoryById(budget.categoryId);
    final spent     = app.budgetSpent(budget);
    final allowance = app.budgetEffectiveAllowance(budget);
    final rollover  = app.budgetRollover(budget);
    final progress  = app.budgetProgress(budget);
    final exceeded  = app.budgetExceeded(budget);
    final barColor  = _barColor(progress, cs);
    final cur       = app.settings.currency;
    final pacing    = app.budgetPacing(budget);

    // Render Container layout container.
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => BudgetScreen.openSheet(context, existing: budget),
          onLongPress: () async {
            final catLabel = cat != null
                ? app.localizedCategoryName(cat, l10n)
                : l10n.budget_budget;
            if (await showDeleteConfirm(context, catLabel) &&
                context.mounted) {
              final undo = await context.read<AppProvider>().deleteBudgetWithUndo(budget.id);
              if (context.mounted) {
                showAppSnackbar(
                  context,
                  l10n.budget_deletedCategory(catLabel),
                  onUndo: undo,
                );
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CategoryDot(category: cat, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                        app.categoryDisplayName(budget.categoryId,
                            fallback: l10n.budget_unknown),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    // Period, amount and the rollover badge flow onto a second
                    // line when the amount is long, instead of overflowing.
                    Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                      Text(
                        budget.period == 'weekly' ? l10n.budget_weeklyLabel : l10n.budget_monthlyLabel,
                        style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.5)),
                      ),
                      Text(l10n.budget_empty,
                          style: TextStyle(
                              color: cs.onSurface.withValues(alpha: 0.3))),
                      EmberMoney(
                        formatAmount(budget.amount, cur),
                        size: 11,
                        color: cs.onSurface.withValues(alpha: 0.5),
                        weight: FontWeight.w500,
                      ),
                      if (budget.allowRollover) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.autorenew_rounded,
                                  size: 10, color: cs.onPrimaryContainer),
                              const SizedBox(width: 2),
                              Text(
                                l10n.budget_rolloverBadge,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ]),
                  ]),
                ),
                // Spent / remaining pill
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  EmberMoney(
                    formatAmount(spent, cur),
                    size: 14,
                    color: barColor,
                    weight: FontWeight.w800,
                  ),
                  Text(
                    exceeded
                        ? l10n.budget_overAmount(formatAmount(spent - allowance, cur))
                        : l10n.budget_leftAmount(formatAmount(allowance - spent, cur)),
                    style: TextStyle(
                        fontSize: 10,
                        color: exceeded
                            ? cs.error
                            : cs.onSurface.withValues(alpha: 0.5)),
                  ),
                ]),
              ]),
              const SizedBox(height: 10),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: barColor.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              ),
              const SizedBox(height: 5),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(
                  l10n.budget_percentUsed(Numerals.percent(progress * 100)),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: barColor),
                ),
                if (exceeded)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: cs.errorContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(l10n.budget_overBudget,
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: cs.onErrorContainer)),
                  ),
              ]),
              if (budget.allowRollover) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  // The base amount already sits beside the period above, so the
                  // strip carries the two figures that are not printed anywhere
                  // else, one per line instead of one truncated sentence.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.budget_rolloverFrom(
                          app.previousPeriodName(
                              budget, l10n.budget_lastWeek),
                          (rollover > 0 ? '+' : '') +
                              formatAmount(rollover, cur),
                        ),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withValues(alpha: 0.75),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.budget_totalAvailable(
                            formatAmount(allowance, cur)),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withValues(alpha: 0.85),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _BudgetPacingRow(pacing: pacing, cur: cur, l10n: l10n),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Budget Pacing Row ────────────────────────────────────────────────────────
class _BudgetPacingRow extends StatelessWidget {
  final BudgetPacingInfo pacing;
  final String cur;
  final AppLocalizations l10n;

  const _BudgetPacingRow({
    required this.pacing,
    required this.cur,
    required this.l10n,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgTint;
    final Color fgColor;
    final Color borderTint;
    final IconData statusIcon;
    final String statusMessage;

    switch (pacing.status) {
      case BudgetPacingStatus.onTrack:
        bgTint = kSuccessColor.withValues(alpha: isDark ? 0.16 : 0.08);
        fgColor = isDark ? const Color(0xFF81C784) : kSuccessColor;
        borderTint = kSuccessColor.withValues(alpha: isDark ? 0.35 : 0.22);
        statusIcon = Icons.check_circle_outline_rounded;
        // The category row answers a narrower question than the header: what
        // this budget alone has left a day. The header subtracts the bills
        // still to be paid, which are not this category's bills, so the row
        // says its own name instead of borrowing "safe to spend".
        statusMessage = l10n.pacing_leftInBudget(
          formatAmount(pacing.safeDailyAllowance, cur),
          pacing.daysRemaining,
          Numerals.count(pacing.daysRemaining),
        );
        break;
      case BudgetPacingStatus.caution:
        bgTint = Colors.orange.withValues(alpha: isDark ? 0.16 : 0.08);
        fgColor = isDark ? const Color(0xFFFFB74D) : kWarningColor;
        borderTint = Colors.orange.withValues(alpha: isDark ? 0.35 : 0.22);
        statusIcon = Icons.speed_rounded;
        statusMessage = l10n.pacing_caution(
          formatAmount(pacing.safeDailyAllowance, cur),
        );
        break;
      case BudgetPacingStatus.overPaced:
        bgTint = const Color(0xFFD32F2F).withValues(alpha: isDark ? 0.16 : 0.08);
        fgColor = isDark ? const Color(0xFFE57373) : kDangerColor;
        borderTint = const Color(0xFFD32F2F).withValues(alpha: isDark ? 0.35 : 0.22);
        statusIcon = Icons.warning_amber_rounded;
        statusMessage = l10n.pacing_overPaced;
        break;
      case BudgetPacingStatus.exceeded:
        bgTint = cs.errorContainer.withValues(alpha: isDark ? 0.25 : 0.4);
        fgColor = cs.error;
        borderTint = cs.error.withValues(alpha: isDark ? 0.35 : 0.25);
        statusIcon = Icons.error_outline_rounded;
        statusMessage = l10n.pacing_budgetExhausted;
        break;
    }

    // Render Container layout container.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgTint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderTint, width: 0.8),
      ),
      child: Row(
        children: [
          Icon(statusIcon, size: 14, color: fgColor),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              statusMessage,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
              // The pacing sentence names an amount and a number of days; it
              // wraps rather than losing the end of the sentence.
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Budget sheet ──────────────────────────────────────────────────────────────
class _BudgetSheet extends StatefulWidget {
  final Budget? existing;
  const _BudgetSheet({this.existing});
  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

// ── class _BudgetSheetState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _BudgetSheetState.
class _BudgetSheetState extends State<_BudgetSheet> {
  final _amtCtrl = TextEditingController();
  String? _categoryId;
  String  _period = 'monthly';
  bool _allowRollover = false;
  bool _submitted = false;
  bool _showKeypad = true;

  bool get isEdit => widget.existing != null;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    if (isEdit) {
      final e = widget.existing!;
      _amtCtrl.text = e.amount.toStringAsFixed(2);
      _categoryId   = e.categoryId;
      _period       = e.period;
      _allowRollover = e.allowRollover;
    } else {
      // Default to first expense category not yet budgeted
      final app = context.read<AppProvider>();
      final expCats = app.userCategories.where((c) => c.type == 'expense').toList();
      final budgetedIds = app.budgets.map((b) => b.categoryId).toSet();
      final free = expCats.where((c) => !budgetedIds.contains(c.id)).toList();
      if (free.isNotEmpty) {
        _categoryId = free.first.id;
      } else if (expCats.isNotEmpty) {
        _categoryId = expCats.first.id;
      }
    }
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _amtCtrl.dispose();
    super.dispose();
  }

  // Helper method `_submit`: handles user action or computes derived UI state.
  Future<void> _submit() async {
    setState(() => _submitted = true);
    final amount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    if (amount == null || amount <= 0 || _categoryId == null) return;
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;

    // Guard: if category already has another budget, block it
    final existing = app.budgetForCategory(_categoryId!);
    if (existing != null && existing.id != widget.existing?.id) {
      if (!mounted) return;
      showAppSnackbar(context, l10n.budget_thisCategoryAlreadyH);
      return;
    }

    final b = Budget(
      id: isEdit ? widget.existing!.id : app.newId(),
      categoryId: _categoryId!,
      amount: amount,
      period: _period,
      createdAt: isEdit ? widget.existing!.createdAt : DateTime.now(),
      allowRollover: _allowRollover,
    );

    if (isEdit) {
      await app.updateBudget(b);
    } else {
      await app.addBudget(b);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickCategory() async {
    final app = context.read<AppProvider>();
    final cur = app.settings.currency;
    final picked = await showCategoryGridSheet(
      context,
      type: 'expense',
      selectedId: _categoryId,
      splitFormat: (v) => formatAmount(v, cur),
    );
    if (picked == null || !mounted || picked.id == null) return;
    setState(() => _categoryId = picked.id);
  }

  /// What this budget will look like once it is saved: what is already spent
  /// against it, the allowance it gets, and the bar between them.
  Widget _preview(
      AppProvider app, AppLocalizations l10n, String cur, double baseAmt) {
    final testBudget = Budget(
      id: isEdit ? widget.existing!.id : '',
      categoryId: _categoryId!,
      amount: baseAmt,
      period: _period,
      createdAt: isEdit ? widget.existing!.createdAt : DateTime.now(),
      allowRollover: _allowRollover,
    );
    final spent = app.budgetSpent(testBudget);
    final allowance = app.budgetEffectiveAllowance(testBudget);
    final rollover = app.budgetRollover(testBudget);
    final pct = allowance > 0 ? (spent / allowance).clamp(0.0, 1.0) : 1.0;
    final catObj = app.categoryById(_categoryId!);
    final catName =
        catObj != null ? app.localizedCategoryName(catObj, l10n) : '';
    final cs = Theme.of(context).colorScheme;

    return Container(
      key: const Key('budgetPreview'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Ember.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(l10n.budget_previewFor(catName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(color: Ember.muted, fontSize: 11.5)),
              ),
              if (_allowRollover)
                Text(
                  '${l10n.budget_rolloverBadge}: ${(rollover >= 0 ? '+' : '') + formatAmount(rollover, cur)}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: rollover >= 0 ? Ember.income : Ember.danger,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.budget_spentAmount(formatAmount(spent, cur)),
                  style: const TextStyle(
                      color: Ember.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
              Text(
                _allowRollover
                    ? '${l10n.budget_ofAmount(formatAmount(allowance, cur))} (${formatAmount(baseAmt, cur)})'
                    : l10n.budget_ofAmount(formatAmount(baseAmt, cur)),
                style: const TextStyle(color: Ember.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 5,
              backgroundColor: cs.primary.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(
                pct >= 1.0
                    ? cs.error
                    : pct >= 0.75
                        ? kWarningColor
                        : cs.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final localeName = Localizations.localeOf(context).languageCode;
    final cur = app.settings.currency;
    final catObj = _categoryId == null ? null : app.categoryById(_categoryId!);
    final catName =
        catObj == null ? '' : app.localizedCategoryName(catObj, l10n);
    final expCats =
        app.userCategories.where((c) => c.type == 'expense').toList();
    final kbOpen = MediaQuery.viewInsetsOf(context).bottom > 100;
    final showPad = _showKeypad && !kbOpen;
    final typed = ExpressionEvaluator.evaluate(_amtCtrl.text) ?? 0;
    final amountBad = _submitted && typed <= 0;

    return EntryCard(
      title: isEdit ? l10n.budget_editBudget : l10n.budget_setBudget,
      hero: EntryAmountHero(
        controller: _amtCtrl,
        currencyLabel: emberCurrencyLabel(cur, localeName),
        eyebrow:
            _period == 'weekly' ? l10n.budget_weekly : l10n.budget_monthly,
        accent: Ember.accent,
        onTapAmount: () {
          FocusScope.of(context).unfocus();
          setState(() => _showKeypad = true);
        },
        errorText: amountBad ? l10n.error_required : null,
      ),
      rows: [
        EntryChoiceRow(
          icon: Icons.sell_outlined,
          label: l10n.budget_category,
          value: catName,
          placeholder: l10n.add_transaction_selectCategory,
          onTap: expCats.isEmpty ? null : _pickCategory,
        ),
        EmberRow(
          icon: Icons.autorenew_rounded,
          label: l10n.budget_rollover,
          accent: Ember.accent,
          trailing: Switch(
            key: const Key('budgetRollover'),
            value: _allowRollover,
            activeThumbColor: Ember.accent,
            onChanged: (val) {
              AppHaptics.tap(context, HapticStrength.selection);
              setState(() => _allowRollover = val);
            },
          ),
          onTap: () {
            AppHaptics.tap(context, HapticStrength.selection);
            setState(() => _allowRollover = !_allowRollover);
          },
        ),
      ],
      extras: [
        EntryPills(
          label: l10n.budget_period,
          options: [
            EntryPillOption(
              label: l10n.budget_monthly,
              selected: _period == 'monthly',
              onTap: () => setState(() => _period = 'monthly'),
            ),
            EntryPillOption(
              label: l10n.budget_weekly,
              selected: _period == 'weekly',
              onTap: () => setState(() => _period = 'weekly'),
            ),
          ],
        ),
        if (_categoryId != null && typed > 0) ...[
          const SizedBox(height: 12),
          _preview(app, l10n, cur, typed),
        ],
      ],
      keypad: showPad
          ? AppNumericKeypad(
              ember: true,
              compact: true,
              controller: _amtCtrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      saveLabel: isEdit ? l10n.budget_saveChanges : l10n.budget_setBudget,
      saveKey: const Key('budgetSubmit'),
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _submit();
      },
    );
  }
}
