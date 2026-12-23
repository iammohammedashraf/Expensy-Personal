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
import 'card_instalments_screen.dart';
import 'gam3ya_screen.dart';
import 'analysis_screen.dart';
import 'budget_screen.dart';
import 'goals_screen.dart';

import 'debts_loans_screen.dart';
import 'settings_screen.dart';
import '../utils/numerals.dart';
import '../widgets/home/select_period_sheet.dart';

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
    final cardsLen = app.accounts.where((a) => a.isCard).length;
    final plansLen = app.recurring
        .where((r) =>
            r.recurringType == 'installment' && !r.isInstallmentEnded)
        .length;

    // One grid. The hub lists the tools he opens, and the three cards that
    // became rows in Settings (categories, export, backup) are gone from here.
    final sections = [
      _Section(
        title: l10n.more_sectionTools,
        items: [
          _Item(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.main_accounts,
            sub: _countSub(
                app.accounts.length,
                l10n.more_accountsSub(app.accounts.length,
                    Numerals.count(app.accounts.length))),
            color: const Color(0xFFF57C00),
            screen: const AccountsScreen(),
            beforeOpen: (ctx) =>
                ctx.read<AppProvider>().accountsTabNotifier.value = 0,
          ),
          _Item(
            icon: Icons.credit_card_outlined,
            label: l10n.more_cards,
            sub: _countSub(
                cardsLen,
                l10n.more_cardsSub(
                    cardsLen, Numerals.count(cardsLen))),
            color: const Color(0xFF00838F),
            screen: const AccountsScreen(),
            beforeOpen: (ctx) =>
                ctx.read<AppProvider>().accountsTabNotifier.value = 1,
          ),
          _Item(
            icon: Icons.repeat_rounded,
            label: l10n.main_recurring,
            sub: _countSub(
                app.recurring.length,
                l10n.more_recurringSub(app.recurring.length,
                    Numerals.count(app.recurring.length))),
            color: const Color(0xFF8E24AA),
            screen: const RecurringScreen(),
          ),
          _Item(
            icon: Icons.handshake_outlined,
            label: l10n.more_hubDebts,
            sub: _countSub(lendedLen + loansLen,
                l10n.more_activeCount(Numerals.count(lendedLen + loansLen))),
            color: const Color(0xFFE65140),
            screen: const DebtsLoansScreen(),
          ),
          _Item(
            icon: Icons.groups_2_outlined,
            label: l10n.gam3ya_title,
            sub: _countSub(
                app.gam3yas.length,
                l10n.more_circlesSub(
                    app.gam3yas.length, Numerals.count(app.gam3yas.length))),
            color: const Color(0xFF00695C),
            screen: const Gam3yaScreen(),
          ),
          _Item(
            icon: Icons.credit_score_outlined,
            label: l10n.more_hubInstalments,
            sub: _countSub(
                plansLen,
                l10n.more_plansSub(
                    plansLen, Numerals.count(plansLen))),
            color: const Color(0xFF7D5260),
            screen: const CardInstalmentsScreen(),
          ),
          _Item(
            icon: Icons.pie_chart_outline_rounded,
            label: l10n.budget_budgets,
            sub: _countSub(budgetsLen,
                l10n.more_budgetsSub(budgetsLen, Numerals.count(budgetsLen))),
            color: const Color(0xFFC2185B),
            screen: const BudgetScreen(),
          ),
          _Item(
            icon: Icons.savings_outlined,
            label: l10n.budget_goalsTab,
            sub: _countSub(goalsLen,
                l10n.more_goalsSub(goalsLen, Numerals.count(goalsLen))),
            color: const Color(0xFF2E7D32),
            screen: const GoalsScreen(),
          ),
          _Item(
            icon: Icons.analytics_outlined,
            label: l10n.analysis_title,
            sub: periodLabel(context, app),
            color: kAssetsColor,
            screen: const AnalysisScreen(),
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
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          // A fixed row height, not an aspect ratio: the row
                          // is half the height it was, and no card can grow a
                          // line and push its neighbour down.
                          mainAxisExtent: 58,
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

  /// One card: a small icon tile, the name and its detail beside it, and the
  /// entry arrow on the trailing edge. One line, fixed height, mirrored in
  /// Arabic by the ambient Directionality.
  Widget _buildCard(BuildContext context, _Item item, bool isDark) {
    final cs = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            AppHaptics.tap(context, HapticStrength.selection);
            item.beforeOpen?.call(context);
            Navigator.push(context, ExpensyRoute(builder: (_) => item.screen));
          },
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(9, 8, 8, 8),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, color: item.color, size: 17),
                ),
                const SizedBox(width: 9),
                // The text column takes what is left, so the arrow can never
                // be pushed off the card however long the count gets.
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          height: 1.15,
                        ),
                      ),
                      // The line is reserved even when it is empty, so a card
                      // without a detail sits on the same baseline as the one
                      // beside it instead of the grid going ragged.
                      SizedBox(
                        height: 14,
                        child: item.sub.isEmpty
                            ? null
                            : Text(
                                item.sub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  height: 1.1,
                                  color:
                                      cs.onSurface.withValues(alpha: 0.55),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: 16,
                  color: cs.onSurface.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A card's count line, or nothing when the count is zero.
///
/// A zero is not worth a line: the card already says what it is, and "0 plans"
/// reads like a typo rather than a fact. The row keeps its reserved height
/// either way, so a card with no count still sits on the same baseline as the
/// one beside it. In Arabic this also keeps the Arabic-Indic zero out of the
/// subtitle, where at 10.5px it draws as a dot and reads as stray punctuation.
String _countSub(int count, String text) => count == 0 ? '' : text;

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

