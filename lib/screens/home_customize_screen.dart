// lib/screens/home_customize_screen.dart
// Reorder the home dashboard sections and hide the ones the user does not
// want. Order and visibility persist in settings.homeSections.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';

class HomeCustomizeScreen extends StatelessWidget {
  const HomeCustomizeScreen({super.key});

  static String _labelFor(String id, AppLocalizations l10n) {
    switch (id) {
      case 'quickActions':
        return l10n.homeSection_quickActions;
      case 'cashFlow':
        return l10n.homeSection_cashFlow;
      case 'safeToSpend':
        return l10n.homeSection_safeToSpend;
      case 'accounts':
        return l10n.main_accounts;
      case 'cards':
        return l10n.homeSection_cards;
      case 'presets':
        return l10n.homeSection_presets;
      case 'recentTx':
        return l10n.homeSection_recentTx;
      default:
        return id;
    }
  }

  static IconData _iconFor(String id) {
    switch (id) {
      case 'quickActions':
        return Icons.bolt_outlined;
      case 'cashFlow':
        return Icons.swap_vert_rounded;
      case 'safeToSpend':
        return Icons.shield_outlined;
      case 'accounts':
        return Icons.account_balance_wallet_outlined;
      case 'cards':
        return Icons.credit_card_outlined;
      case 'presets':
        return Icons.star_outline_rounded;
      case 'recentTx':
        return Icons.receipt_long_outlined;
      default:
        return Icons.widgets_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final shown = app.settings.homeSections;
    final hidden = AppProvider.kAllHomeSectionIds
        .where((id) => !shown.contains(id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.home_customizeSections),
        actions: [
          TextButton(
            onPressed: () {
              AppHaptics.tap(context, HapticStrength.light);
              app.updateSetting('homeSections',
                  List<String>.of(AppProvider.kAllHomeSectionIds));
            },
            child: Text(l10n.nav_resetTabs),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            l10n.home_customizeSectionsSubtitle,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 16),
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
                final next = List<String>.from(shown);
                final item = next.removeAt(oldIndex);
                next.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, item);
                AppHaptics.tap(context, HapticStrength.selection);
                app.updateSetting('homeSections', next);
              },
              itemBuilder: (ctx, i) {
                final id = shown[i];
                return ListTile(
                  key: ValueKey(id),
                  dense: true,
                  leading: Icon(_iconFor(id), size: 21),
                  title: Text(
                    _labelFor(id, l10n),
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w500),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.remove_circle_outline,
                            size: 19,
                            color: cs.error.withValues(alpha: 0.75)),
                        onPressed: shown.length <= 1
                            ? null
                            : () {
                                AppHaptics.tap(context, HapticStrength.light);
                                final next = List<String>.from(shown)
                                  ..remove(id);
                                app.updateSetting('homeSections', next);
                              },
                      ),
                      ReorderableDragStartListener(
                        index: i,
                        child: Icon(
                          Icons.drag_handle_rounded,
                          color: cs.onSurface.withValues(alpha: 0.5),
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
                      leading: Icon(_iconFor(id), size: 21),
                      title: Text(
                        _labelFor(id, l10n),
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w500),
                      ),
                      trailing: IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.add_circle_outline,
                            size: 19, color: cs.primary),
                        onPressed: () {
                          AppHaptics.tap(context, HapticStrength.light);
                          final next = List<String>.from(shown)..add(id);
                          app.updateSetting('homeSections', next);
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
