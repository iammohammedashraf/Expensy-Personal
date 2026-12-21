import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/motion.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/savings_goal_sheet.dart';
import 'savings_goal_detail_screen.dart';
import '../utils/nav_metrics.dart';
import '../utils/numerals.dart';

/// Goals: what the user is saving towards, in one place. Budgets own the
/// limits on spending; goals own the money being put aside.
class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabRose = isDark ? const Color(0xFFF48FB1) : const Color(0xFFC2185B);
    final cur = app.settings.currency;
    final goals = app.savingsGoals;
    final totalSaved = app.totalSaved;
    final totalTarget = goals.fold(
        0.0, (s, g) => s + app.convertToMain(g.targetAmount, g.currency));
    final goalsProgress =
        totalTarget > 0 ? (totalSaved / totalTarget).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      body: Column(
        children: [
          FintechHeader(
            title: l10n.budget_goalsTab,
            subtitle: l10n.more_goalsSub(goals.length, Numerals.count(goals.length)),
          ),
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
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                          Icon(Icons.savings_outlined, size: 12, color: tabRose),
                          const SizedBox(width: 5),
                          Text(
                            l10n.budget_savingsGoalsCaps,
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
                    Text(
                      l10n.budget_percentSaved(
                          Numerals.percent(goalsProgress * 100)),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: tabRose,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                EmberMoney(
                  formatAmount(totalSaved, cur),
                  size: Theme.of(context).textTheme.headlineMedium?.fontSize ?? 28,
                  color: cs.onSurface,
                  weight: FontWeight.w800,
                  variant: EmberMoneyVariant.hero,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.budget_ofTarget(formatAmount(totalTarget, cur)),
                  style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.55)),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: goalsProgress,
                    minHeight: 6,
                    backgroundColor: cs.surfaceContainerHighest,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(kSuccessColor),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: goals.isEmpty
                ? EmptyState(
                    icon: Icons.savings_outlined,
                    message: l10n.savings_noGoalsYet,
                    subMessage: l10n.savings_tapToAddGoal,
                  )
                : ListView.builder(
                    key: const ValueKey('goals_list'),
                    padding: EdgeInsets.fromLTRB(
                        14, 4, 14, NavMetrics.scrollBottomPadding(context)),
                    itemCount: goals.length,
                    itemBuilder: (_, i) =>
                        FadeSlideIn(index: i, child: GoalCard(goal: goals[i], app: app)),
                  ),
          ),
        ],
      ),
      floatingActionButtonLocation: NavAwareFabLocation(
        bottomOffset: NavMetrics.fabBottomOffset(context),
      ),
      // The same add control the rest of the app uses, so the button reads
      // the same here as on every other list.
      floatingActionButton: ExpandableFab(
        label: l10n.home_add,
        color: tabRose,
        items: [
          ExpandableFabItem(
            label: l10n.budget_addGoal,
            icon: Icons.savings_rounded,
            color: tabRose,
            onTap: () => showModalBottomSheet(
              sheetAnimationStyle: kSheetMotion,
              context: context,
              isScrollControlled: true,
              builder: (_) => const SavingsGoalSheet(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Goal card ───────────────────────────────────────────────────────────────
class GoalCard extends StatelessWidget {
  final SavingsGoal goal;
  final AppProvider app;
  const GoalCard({required this.goal, required this.app});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = app.goalProgress(goal);
    final isCompleted = goal.isCompleted;
    final barColor = isCompleted ? kSuccessColor : cs.primary;
    final color = Color(goal.colorValue);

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
          onTap: () {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => SavingsGoalDetailScreen(goal: goal)),
            );
          },
          onLongPress: () async {
            if (await showDeleteConfirm(context, goal.name) && context.mounted) {
              final undo = await context.read<AppProvider>().deleteSavingsGoalWithUndo(goal.id);
              if (context.mounted) {
                showAppSnackbar(
                  context,
                  l10n.common_itemDeleted(goal.name),
                  onUndo: undo,
                );
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.savings_outlined, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(goal.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    if (goal.targetDate != null)
                      Text(
                        l10n.savings_targetDate(
                          AppDate('d MMM yyyy').format(goal.targetDate!),
                        ),
                        style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.5)),
                      ),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  EmberMoney(
                    formatAmount(goal.currentAmount, goal.currency),
                    size: 14,
                    color: barColor,
                    weight: FontWeight.w800,
                  ),
                  Text(
                    isCompleted
                        ? l10n.budget_completed
                        : l10n.budget_ofTarget(
                            formatAmount(goal.targetAmount, goal.currency),
                          ),
                    style: TextStyle(
                        fontSize: 10,
                        color: isCompleted ? kSuccessColor : cs.onSurface.withValues(alpha: 0.5)),
                  ),
                ]),
              ]),
              // A goal with no date and no monthly target gives the forecast
              // nothing to project. Said on its own line, full width, instead
              // of squeezed into the figure column.
              if (!isCompleted &&
                  goal.targetDate == null &&
                  (goal.monthlyTarget == null || goal.monthlyTarget! <= 0))
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l10n.goals_noPlan,
                    style: TextStyle(
                      fontSize: 10,
                      color: kWarningColor.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: barColor,
                  backgroundColor: barColor.withValues(alpha: 0.15),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
