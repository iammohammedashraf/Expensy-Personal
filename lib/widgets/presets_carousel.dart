// lib/widgets/presets_carousel.dart
// The templates strip on Home. A template is a saved starting point for a
// transaction: a fixed one logs on tap, an asking one opens the entry screen
// with everything but the amount filled in. The strip shows six and sends the
// rest to the manager, because a long row of tiny chips is unreadable on a
// phone.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../screens/add_transaction_screen.dart';
import '../screens/presets_screen.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';
import '../utils/snackbar.dart';
import 'preset_empty_state.dart';
import 'preset_sheet.dart';

/// How many templates the strip shows before the rest go behind "See all".
const int kPresetStripCap = 6;

class PresetsCarousel extends StatelessWidget {
  final ValueChanged<TransactionPreset>? onPresetSelected;
  final List<String>? allowedTypes;
  final String? defaultNewType;

  const PresetsCarousel({
    super.key,
    this.onPresetSelected,
    this.allowedTypes,
    this.defaultNewType,
  });

  /// The entry screen an asking template opens: type, account, title,
  /// category and note filled in, the amount the only thing left to type.
  void _openAsking(BuildContext context, TransactionPreset preset) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          initialType: preset.type,
          initialAccountId: preset.accountId,
          initialTitle: preset.title,
          initialCategoryId:
              preset.isTransfer ? null : preset.categoryId,
          initialNote: preset.note,
        ),
      ),
    );
  }

  Future<void> _log(
      BuildContext context, TransactionPreset preset, String currency) async {
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    try {
      final tx = await app.logPreset(preset);
      if (context.mounted) {
        showAppSnackbar(
          context,
          l10n.presets_loggedPreset(
              preset.title, formatAmount(preset.amount, currency)),
          onUndo: () => app.deleteTransaction(tx.id),
        );
      }
    } on RatesUnavailableException catch (e) {
      if (context.mounted) showAppSnackbar(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final presets = allowedTypes == null
        ? app.presets
        : app.presets.where((p) => allowedTypes!.contains(p.type)).toList();
    final shown = presets.take(kPresetStripCap).toList();
    final hasMore = presets.length > kPresetStripCap;

    return Padding(
      // The dashboard hands a single-size widget the full width, so this
      // section insets itself to the page's 16 like every other card.
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 2, 0, 10),
          child: Row(
            children: [
              const Icon(Icons.bolt_rounded, size: 16, color: Ember.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.presets_title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Ember.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              // The create action is there from the start: waiting until a
              // template exists hides the only way to make one.
              EmberPill(
                  label: l10n.presets_new,
                  icon: Icons.add_rounded,
                  compact: true,
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    PresetSheet.show(context, initialType: defaultNewType);
                  },
                ),
            ],
          ),
        ),
        if (presets.isEmpty)
          EmberCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: PresetEmptyState(
              padding: EdgeInsets.zero,
              onCreated: (preset) {
                PresetSheet.show(context, existing: preset);
              },
            ),
          )
        else
          // The strip is a card on the Ember ground like every other block on
          // Home, rather than the last Material row left on the page.
          EmberCard(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: SizedBox(
            height: 62,
            child: ListView.builder(
              key: const Key('presetStrip'),
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: shown.length + (hasMore ? 1 : 0),
              itemBuilder: (context, i) {
                if (i >= shown.length) {
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: _Chip(
                      title: l10n.presets_seeAll,
                      figure: Numerals.count(presets.length),
                      color: Ember.muted,
                      icon: Icons.grid_view_rounded,
                      onTap: () {
                        AppHaptics.tap(context, HapticStrength.light);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const PresetsScreen()),
                        );
                      },
                    ),
                  );
                }
                final preset = shown[i];
                final isTransfer = preset.isTransfer;
                final color = isTransfer
                    ? Ember.accent
                    : (preset.type == 'income'
                        ? kSuccessColor
                        : Color(preset.colorValue));
                final acc = app.accountById(preset.accountId);
                final currency = preset.currency.isNotEmpty
                    ? preset.currency
                    : (acc?.currency ?? app.settings.currency);
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: _Chip(
                    title: preset.title,
                    figure: preset.asksAmount
                        ? l10n.recurring_amountVaries
                        : formatAmount(preset.amount, currency),
                    color: color,
                    icon: isTransfer
                        ? Icons.swap_horiz_rounded
                        : Icons.bolt_rounded,
                    onTap: () {
                      AppHaptics.tap(context, HapticStrength.medium);
                      if (onPresetSelected != null) {
                        onPresetSelected!(preset);
                        return;
                      }
                      if (preset.asksAmount) {
                        _openAsking(context, preset);
                      } else {
                        _log(context, preset, currency);
                      }
                    },
                    onLongPress: () {
                      AppHaptics.tap(context, HapticStrength.heavy);
                      PresetSheet.show(context, existing: preset);
                    },
                  ),
                );
              },
            ),
          ),
          ),
      ],
    ),
    );
  }
}

/// One chip: the template's name over its figure, its type colour on the dot
/// and the border. The figure is the plain one - a chip is not a hero, so the
/// decimals are written whole.
class _Chip extends StatelessWidget {
  final String title;
  final String figure;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _Chip({
    required this.title,
    required this.figure,
    required this.color,
    required this.icon,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Ember.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Ember.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  EmberMoney(figure, size: 11, color: color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
