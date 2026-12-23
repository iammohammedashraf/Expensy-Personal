// note: Secondary navigation hub providing quick access to financial tools, analytics, debt trackers, and app settings.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/more_screen.dart
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/theme_tints.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';
import '../widgets/fintech_components.dart';
import 'accounts_screen.dart';
import 'recurring_screen.dart';
import 'net_worth_screen.dart';
import 'card_instalments_screen.dart';
import 'gam3ya_screen.dart';
import 'outlook_screen.dart';
import 'analysis_screen.dart';
import 'financial_calendar_screen.dart';
import 'budget_screen.dart';
import 'goals_screen.dart';

import 'debts_loans_screen.dart';
import 'categories_screen.dart';
import 'export_screen.dart';
import 'backup_screen.dart';
import 'settings_screen.dart';
import '../utils/numerals.dart';

// ── class MoreScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for MoreScreen.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final app = context.watch<AppProvider>();

    final tabTeal = isDark ? const Color(0xFF4DB6AC) : kCertificateColor;

    final lendedLen = app.lended.where((l) => !l.isSettled).length;
    final budgetsLen = app.budgets.length;
    final goalsLen = app.savingsGoals.length;
    final categoriesLen = app.userCategories.length;
    final loansLen = app.loans.where((l) => !l.isSettled).length;

    final sections = [
      // ── Section 0: Money hubs (left the bottom bar in 1.8.0) ─────────────
      _Section(
        title: l10n.more_sectionMoney,
        items: [
          _Item(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.main_accounts,
            sub: l10n.more_accountsSub(app.accounts.length, Numerals.count(app.accounts.length)),
            color: const Color(0xFFF57C00),
            screen: const AccountsScreen(),
            beforeOpen: (ctx) =>
                ctx.read<AppProvider>().accountsTabNotifier.value = 0,
          ),
          _Item(
            icon: Icons.credit_card_outlined,
            label: l10n.more_cards,
            sub: l10n.more_cardsSub(
                app.accounts.where((a) => a.isCard).length,
                Numerals.count(
                    app.accounts.where((a) => a.isCard).length)),
            color: const Color(0xFF00838F),
            screen: const AccountsScreen(),
            beforeOpen: (ctx) =>
                ctx.read<AppProvider>().accountsTabNotifier.value = 1,
          ),
          _Item(
            icon: Icons.repeat_rounded,
            label: l10n.main_recurring,
            sub: l10n.more_recurringSub(app.recurring.length, Numerals.count(app.recurring.length)),
            color: const Color(0xFF8E24AA),
            screen: const RecurringScreen(),
          ),
          _Item(
            icon: Icons.settings_outlined,
            label: l10n.settings_title,
            sub: '',
            color: const Color(0xFF546E7A),
            screen: const SettingsScreen(),
          ),
        ],
      ),
      // ── Section 1: Financial Tools ─────────────────────────────────────────
      _Section(
        title: l10n.more_sectionTools,
        items: [
          _Item(
            icon: Icons.insights_outlined,
            label: l10n.outlook_title,
            sub: l10n.outlook_subtitle,
            color: const Color(0xFF006874),
            screen: const OutlookScreen(),
          ),
          _Item(
            icon: Icons.handshake_outlined,
            label: l10n.home_debtsLoans,
            sub: l10n.more_activeCount(Numerals.count(lendedLen + loansLen)),
            color: const Color(0xFFE65140),
            screen: const DebtsLoansScreen(),
          ),
          _Item(
            icon: Icons.groups_2_outlined,
            label: l10n.gam3ya_title,
            sub: l10n.gam3ya_subtitle,
            color: const Color(0xFF00695C),
            screen: const Gam3yaScreen(),
          ),
          _Item(
            icon: Icons.credit_score_outlined,
            label: l10n.card_instalments,
            sub: l10n.card_instalmentNew,
            color: const Color(0xFF7D5260),
            screen: const CardInstalmentsScreen(),
          ),
          // Budgets and goals answer different questions, so the hub lists
          // each one where it is: a limit on spending, and money put aside.
          _Item(
            icon: Icons.pie_chart_outline_rounded,
            label: l10n.budget_budgets,
            sub: l10n.more_budgetsSub(budgetsLen, Numerals.count(budgetsLen)),
            color: const Color(0xFFC2185B),
            screen: const BudgetScreen(),
          ),
          _Item(
            icon: Icons.savings_outlined,
            label: l10n.budget_goalsTab,
            sub: l10n.more_goalsSub(goalsLen, Numerals.count(goalsLen)),
            color: const Color(0xFF2E7D32),
            screen: const GoalsScreen(),
          ),
        ],
      ),

      // ── Section 2: Analytics & Insights ────────────────────────────────────
      // One card: Statistics, Insights, Yearly Analysis and Wrapped are four
      // tabs of one screen now, so the hub lists one place to ask each question
      // instead of four entries that report overlapping numbers.
      _Section(
        title: l10n.more_sectionAnalytics,
        items: [
          _Item(
            icon: Icons.analytics_outlined,
            label: l10n.analysis_title,
            sub: l10n.analysis_subtitle,
            color: kAssetsColor,
            screen: const AnalysisScreen(),
          ),
          _Item(
            icon: Icons.account_balance_rounded,
            label: l10n.netWorth_title,
            sub: l10n.netWorth_subtitle,
            color: kCertificateColor,
            screen: const NetWorthScreen(),
          ),
          _Item(
            icon: Icons.calendar_today_rounded,
            label: l10n.calendar_title,
            sub: l10n.calendar_subtitle,
            color: kWarningColor,
            screen: const FinancialCalendarScreen(),
          ),
        ],
      ),

      // ── Section 3: Preferences & Data ──────────────────────────────────────
      _Section(
        title: l10n.more_sectionPreferences,
        items: [
          _Item(
            icon: Icons.label_outline_rounded,
            label: l10n.more_categories,
            sub: l10n.more_categoriesSub(categoriesLen),
            color: kCertificateColor,
            screen: const CategoriesScreen(),
          ),
          _Item(
            icon: Icons.save_alt_outlined,
            label: l10n.more_exportTransactions,
            sub: l10n.more_exportTransactionsSub,
            color: const Color(0xFF00838F),
            screen: const ExportScreen(),
          ),
          _Item(
            icon: Icons.backup_outlined,
            label: l10n.more_backupRestore,
            sub: l10n.more_backupRestoreSub,
            color: const Color(0xFF37474F),
            screen: const BackupScreen(),
          ),
        ],
      ),
    ];

    final totalTools = sections.fold<int>(0, (sum, s) => sum + s.items.length);

    // Render Scaffold layout container. The tools hub is a destination of its
    // own, so it takes the ground colour picked for it on the theming screen.
    return Scaffold(
      // Settings follows the app's own light or dark surface rather than the
      // Ember ground, so the tint is mixed into that colour and the
      // screen stays legible in either mode.
      backgroundColor: ThemeTints.applyScreen(
          Theme.of(context).scaffoldBackgroundColor, 'more'),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            FintechHeader(
              title: l10n.more_more,
              subtitle: l10n.more_toolsSubtitle(Numerals.count(totalTools)),
              padding: const EdgeInsetsDirectional.only(
                top: 8,
                start: 20,
                end: 16,
                bottom: 8,
              ),
              actions: [
                FintechCircleButton(
                  icon: Icons.settings_outlined,
                  tooltip: l10n.more_settings,
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    Navigator.push(context, ExpensyRoute(builder: (_) => const SettingsScreen()));
                  },
                ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: _buildNetWorthHero(context, app, tabTeal, isDark),
                    ),
                  ),
                  for (final section in sections) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 16, 10),
                        child: Text(
                          section.title.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: tabTeal,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.36,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildCard(context, section.items[index], isDark),
                          childCount: section.items.length,
                        ),
                      ),
                    ),
                  ],
                  // The settings rows themselves, embedded here while the
                  // merge lands in pieces: the gear still opens them alone.
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(16, 26, 16, 0),
                      child: SettingsBody(),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 140),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method `_buildNetWorthHero`: handles user action or computes derived UI state.
  Widget _buildNetWorthHero(BuildContext context, AppProvider app, Color tabTeal, bool isDark) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final netWorth = app.liveNetWorth;
    final cur = app.settings.currency;
    final assets = app.totalWealthAssets;
    final liabilities = app.totalWealthLiabilities;

    return FintechHeroCard(
      accentColor: tabTeal,
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        Navigator.push(context, ExpensyRoute(builder: (_) => const NetWorthScreen()));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tabTeal.withValues(alpha: isDark ? 0.25 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: tabTeal.withValues(alpha: isDark ? 0.4 : 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.account_balance_rounded, size: 12, color: tabTeal),
                    const SizedBox(width: 5),
                    Text(
                      l10n.more_totalWealthCaps,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: tabTeal,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.netWorth_title,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: tabTeal,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 16, color: tabTeal),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // The figure keeps the size the theme gives it rather than a size
          // of its own: the theme still decides how big the headline is, and
          // EmberMoney decides how the money inside it is drawn.
          EmberMoney(
            formatAmount(netWorth, cur),
            size: Theme.of(context).textTheme.headlineMedium?.fontSize ?? 28,
            weight: FontWeight.w800,
          ),
          const SizedBox(height: 3),
          Text(
            l10n.more_liveNetWorthSub,
            style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.55)),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: kSuccessColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        // The amount shrinks to fit instead of being cut off:
                        // a half-shown figure is worse than a smaller one.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l10n.more_assetsAmount(formatAmount(assets, cur)),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface.withValues(alpha: 0.8),
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 12,
                  width: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: cs.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l10n.more_liabilitiesAmount(formatAmount(liabilities, cur)),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface.withValues(alpha: 0.8),
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method `_buildCard`: handles user action or computes derived UI state.
  Widget _buildCard(BuildContext context, _Item item, bool isDark) {
    final cs = Theme.of(context).colorScheme;
    // Render Container layout container.
    return Container(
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
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            AppHaptics.tap(context, HapticStrength.selection);
            item.beforeOpen?.call(context);
            Navigator.push(context, ExpensyRoute(builder: (_) => item.screen));
          },
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: isDark ? 0.2 : 0.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(item.icon, color: item.color, size: 20),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: cs.onSurface.withValues(alpha: 0.3),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── class _Section ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _Section.
class _Section {
  final String title;
  final List<_Item> items;
  const _Section({required this.title, required this.items});
}

// ── class _Item ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _Item.
class _Item {
  final IconData icon;
  final String label, sub;
  final Color color;
  final Widget screen;
  final void Function(BuildContext)? beforeOpen;
  const _Item({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
    required this.screen,
    this.beforeOpen,
  });
}

