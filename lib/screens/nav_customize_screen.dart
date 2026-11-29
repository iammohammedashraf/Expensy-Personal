// lib/screens/nav_customize_screen.dart
// Reorder the bottom-nav tabs and choose which modules are pinned there.
// 'More' is always pinned - it is the only route back to hidden modules.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';

class NavCustomizeScreen extends StatelessWidget {
  const NavCustomizeScreen({super.key});

  static const _labels = <String, String Function(AppLocalizations)>{
    'home': _home,
    'transactions': _tx,
    'recurring': _rec,
    'accounts': _acc,
    'budgets': _bud,
    'loans': _loans,
    'instalments': _inst,
    'gam3ya': _gam,
    'debts': _debts,
    'more': _more,
  };
  static String _home(AppLocalizations l) => l.main_home;
  static String _tx(AppLocalizations l) => l.main_transactions;
  static String _rec(AppLocalizations l) => l.main_recurring;
  static String _acc(AppLocalizations l) => l.main_accounts;
  static String _bud(AppLocalizations l) => l.main_budgets;
  static String _loans(AppLocalizations l) => l.loans_title;
  static String _inst(AppLocalizations l) => l.card_instalments;
  static String _gam(AppLocalizations l) => l.gam3ya_title;
  static String _debts(AppLocalizations l) => l.nav_debts;
  static String _more(AppLocalizations l) => l.main_more;

  static const _icons = <String, IconData>{
    'home': Icons.home_outlined,
    'transactions': Icons.receipt_long_outlined,
    'recurring': Icons.repeat_rounded,
    'accounts': Icons.account_balance_wallet_outlined,
    'budgets': Icons.pie_chart_outline_rounded,
    'loans': Icons.handshake_outlined,
    'instalments': Icons.credit_card_outlined,
    'gam3ya': Icons.groups_2_outlined,
    'debts': Icons.people_alt_outlined,
    'more': Icons.more_horiz_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final shown = app.settings.navTabs;
    final hidden = AppProvider.kAllNavTabIds
        .where((id) => !shown.contains(id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.nav_customizeTabs),
        actions: [
          TextButton(
            onPressed: () {
              AppHaptics.tap(context, HapticStrength.light);
              app.updateSetting('navTabs', <String>[
                'home',
                'transactions',
                'recurring',
                'accounts',
                'budgets',
                'more',
              ]);
            },
            child: Text(l10n.nav_resetTabs),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            l10n.nav_customizeTabsSubtitle,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.nav_tabShown,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: hairlineBorderColor(cs)),
            ),
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: shown.length,
              onReorder: (oldIndex, newIndex) {
                if (shown[oldIndex] == 'more') {
                  // 'more' stays pinned in place.
                  return;
                }
                final next = List<String>.from(shown);
                final item = next.removeAt(oldIndex);
                next.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, item);
                AppHaptics.tap(context, HapticStrength.selection);
                app.updateSetting('navTabs', next);
              },
              itemBuilder: (ctx, i) {
                final id = shown[i];
                final isMore = id == 'more';
                return ListTile(
                  key: ValueKey(id),
                  dense: true,
                  leading: Icon(_icons[id], size: 21),
                  title: Text(
                    _labels[id]!(l10n),
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w500),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isMore)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(Icons.remove_circle_outline,
                              size: 19,
                              color: cs.error.withValues(alpha: 0.75)),
                          onPressed: shown.length <= 2
                              ? null
                              : () {
                                  AppHaptics.tap(
                                      context, HapticStrength.light);
                                  final next = List<String>.from(shown)
                                    ..remove(id);
                                  app.updateSetting('navTabs', next);
                                },
                        ),
                      ReorderableDragStartListener(
                        index: i,
                        enabled: !isMore,
                        child: Icon(
                          Icons.drag_handle_rounded,
                          color: isMore
                              ? cs.onSurface.withValues(alpha: 0.2)
                              : cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (hidden.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              l10n.nav_tabHidden,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: hairlineBorderColor(cs)),
              ),
              child: Column(
                children: [
                  for (final id in hidden)
                    ListTile(
                      dense: true,
                      leading: Icon(_icons[id], size: 21),
                      title: Text(
                        _labels[id]!(l10n),
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w500),
                      ),
                      trailing: IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.add_circle_outline,
                            size: 19, color: cs.primary),
                        onPressed: () {
                          AppHaptics.tap(context, HapticStrength.light);
                          // Insert before 'more', which stays last-ish.
                          final next = List<String>.from(shown);
                          final moreIdx = next.indexOf('more');
                          next.insert(moreIdx < 0 ? next.length : moreIdx, id);
                          app.updateSetting('navTabs', next);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
