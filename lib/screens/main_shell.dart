// note: Root scaffold shell managing bottom navigation tabs, global quick-add FAB, and Android predictive back handling.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// lib/screens/main_shell.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/auto_backup_service.dart';
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'transactions_screen.dart';
import 'recurring_screen.dart';
import 'accounts_screen.dart';
import 'budget_screen.dart';
import 'more_screen.dart';
import 'loans_screen.dart';
import 'card_instalments_screen.dart';
import 'gam3ya_screen.dart';
import 'lended_screen.dart';
import '../utils/haptics.dart';
import '../widgets/rounded_square_border.dart';
import '../utils/nav_metrics.dart';

// ── class MainShell ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for MainShell.
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

// ── class _MainShellState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _MainShellState.
class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _index = 0;

  static Widget _screenFor(String id) {
    switch (id) {
      case 'transactions':
        return const TransactionsScreen();
      case 'recurring':
        return const RecurringScreen();
      case 'accounts':
        return const AccountsScreen();
      case 'budgets':
        return const BudgetScreen();
      case 'loans':
        return const LoansScreen();
      case 'instalments':
        return const CardInstalmentsScreen();
      case 'gam3ya':
        return const Gam3yaScreen();
      case 'debts':
        return const LendedScreen();
      case 'more':
        return const MoreScreen();
      case 'home':
      default:
        return const HomeScreen();
    }
  }

  NavigationDestination _destinationFor(
      String id, AppLocalizations l10n, bool isDark) {
    final IconData icon;
    final IconData selectedIcon;
    final String label;
    switch (id) {
      case 'transactions':
        icon = Icons.receipt_long_outlined;
        selectedIcon = Icons.receipt_long;
        label = l10n.main_transactions;
      case 'recurring':
        icon = Icons.repeat_rounded;
        selectedIcon = Icons.repeat_rounded;
        label = l10n.main_recurring;
      case 'accounts':
        icon = Icons.account_balance_wallet_outlined;
        selectedIcon = Icons.account_balance_wallet;
        label = l10n.main_accounts;
      case 'budgets':
        icon = Icons.pie_chart_outline_rounded;
        selectedIcon = Icons.pie_chart_rounded;
        label = l10n.main_budgets;
      case 'loans':
        icon = Icons.handshake_outlined;
        selectedIcon = Icons.handshake;
        label = l10n.loans_title;
      case 'instalments':
        icon = Icons.credit_card_outlined;
        selectedIcon = Icons.credit_card;
        label = l10n.card_instalments;
      case 'gam3ya':
        icon = Icons.groups_2_outlined;
        selectedIcon = Icons.groups_2;
        label = l10n.gam3ya_title;
      case 'debts':
        icon = Icons.people_alt_outlined;
        selectedIcon = Icons.people_alt;
        label = l10n.nav_debts;
      case 'more':
        icon = Icons.more_horiz_outlined;
        selectedIcon = Icons.more_horiz;
        label = l10n.main_more;
      case 'home':
      default:
        icon = Icons.home_outlined;
        selectedIcon = Icons.home;
        label = l10n.main_home;
    }
    return NavigationDestination(
      icon: Icon(icon, color: _getTabColor(id, isDark).withValues(alpha: 0.6)),
      selectedIcon: Icon(selectedIcon, color: _getTabColor(id, isDark)),
      label: label,
    );
  }

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  // Helper method `didChangeAppLifecycleState`: handles user action or computes derived UI state.
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final app = context.read<AppProvider>();
    if (state == AppLifecycleState.resumed) {
      app.startAutoPayTimer();
      app.checkAndProcessAutoPay();
      AutoBackupService.runCatchUpIfNeeded();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      app.pauseAutoPayTimer();
    }
  }

  @override
  // Helper method `didChangeDependencies`: handles user action or computes derived UI state.
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.read<AppProvider>();
    app.tabIndexNotifier.removeListener(_onTabChange);
    app.tabIndexNotifier.addListener(_onTabChange);
    if (_index != app.tabIndexNotifier.value) {
      _index = app.tabIndexNotifier.value;
    }
  }

  // Helper method `_onTabChange`: handles user action or computes derived UI state.
  void _onTabChange() {
    final app = context.read<AppProvider>();
    if (_index != app.tabIndexNotifier.value && mounted) {
      setState(() {
        _index = app.tabIndexNotifier.value;
      });
    }
  }

  // Helper method `_getTabColor`: handles user action or computes derived UI state.
  static Color _getTabColor(String id, bool isDark) {
    switch (id) {
      case 'home':
        return isDark ? const Color(0xFF64B5F6) : const Color(0xFF1972E8);
      case 'transactions':
        return isDark ? const Color(0xFF81C784) : kSuccessColor;
      case 'recurring':
        return isDark ? const Color(0xFFBA68C8) : const Color(0xFF8E24AA);
      case 'accounts':
        return isDark ? const Color(0xFFFFB74D) : const Color(0xFFF57C00);
      case 'budgets':
        return isDark ? const Color(0xFFF06292) : const Color(0xFFD81B60);
      case 'loans':
        return isDark ? const Color(0xFF7986CB) : const Color(0xFF3F51B5);
      case 'instalments':
        return isDark ? const Color(0xFF4DD0E1) : const Color(0xFF00838F);
      case 'gam3ya':
        return isDark ? const Color(0xFFFFD54F) : const Color(0xFFF9A825);
      case 'debts':
        return isDark ? const Color(0xFFE57373) : const Color(0xFFD32F2F);
      case 'more':
        return isDark ? const Color(0xFF4DB6AC) : kCertificateColor;
      default:
        return isDark ? const Color(0xFF64B5F6) : const Color(0xFF1972E8);
    }
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = context.watch<AppProvider>().settings.navTabs;
    if (_index >= tabs.length) _index = 0;

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: PopScope(
        canPop: _index == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          final app = context.read<AppProvider>();
          if (app.isTransactionSelectionMode) return;
          setState(() {
            _index = 0;
            app.tabIndexNotifier.value = 0;
          });
        },
        child: Scaffold(
          extendBody: true,
          body: FadeIndexedStack(
          index: _index,
          children: [for (final id in tabs) _screenFor(id)],
        ),
        bottomNavigationBar: NavBarFrame(
          child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.08),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                elevation: 0,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                color: Colors.transparent,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      splashFactory: NoSplash.splashFactory,
                      highlightColor: Colors.transparent,
                      splashColor: Colors.transparent,
                    ),
                    child: NavigationBarTheme(
                      data: NavigationBarThemeData(
                        height: 64,
                        indicatorColor: _getTabColor(tabs[_index], isDark)
                            .withValues(alpha: isDark ? 0.22 : 0.16),
                        indicatorShape: const RoundedSquareBorder(
                          borderRadius: 14,
                          size: 40,
                        ),
                        overlayColor: WidgetStateProperty.all(Colors.transparent),
                        iconTheme: WidgetStateProperty.resolveWith((states) {
                          return const IconThemeData(size: 24);
                        }),
                      ),
                      child: NavigationBar(
                    labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
                    selectedIndex: _index,
                    animationDuration: const Duration(milliseconds: 120),
                    onDestinationSelected: (i) {
                      AppHaptics.tap(context, HapticStrength.selection);
                      final app = context.read<AppProvider>();
                      setState(() {
                        _index = i;
                        app.tabIndexNotifier.value = i;
                      });
                    },
                    destinations: [
                      for (final id in tabs)
                        _destinationFor(id, l10n, isDark),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
      ),
    );
  }
}

// ── class FadeIndexedStack ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for FadeIndexedStack.
class FadeIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const FadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 250),
  });

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

// ── class _FadeIndexedStackState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _FadeIndexedStackState.
class _FadeIndexedStackState extends State<FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _controller.forward();
  }

  @override
  // Helper method `didUpdateWidget`: handles user action or computes derived UI state.
  void didUpdateWidget(FadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: IndexedStack(
        index: widget.index,
        children: widget.children,
      ),
    );
  }
}
