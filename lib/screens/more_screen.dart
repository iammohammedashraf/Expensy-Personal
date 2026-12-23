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
    final loansLen = app.loans.where((l) => !l.isSettled).length;

    // One grid. The hub lists the tools he opens, and the three cards that
    // became rows in Settings (categories, export, backup) are gone from here.
    final sections = [
      _Section(
        title: l10n.more_sectionTools,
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
          // The Position round removes the three cards below (outlook,
          // net worth, calendar): their doors move into the المركز tab.
          // They stay here until that tab is more than a stub, so nothing
          // goes dark before its replacement exists.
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
    ];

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
              padding: const EdgeInsetsDirectional.only(
                top: 8,
                start: 20,
                end: 16,
                bottom: 8,
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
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
                  // The settings rows themselves. This is the only door to
                  // them now: the gear and the Settings card are gone.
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

