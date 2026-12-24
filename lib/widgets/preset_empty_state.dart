// The one empty state for templates. The strip on Home and the manager screen
// both draw it, so "nothing yet" reads the same in both places: one line on
// what a template is, and the starter set under it. Nothing is written to the
// table until a starter is tapped.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';

/// One ready-made template offered where there is nothing yet.
class PresetStarter {
  final String label;
  final List<String> hints;
  final IconData icon;
  final int colorValue;

  const PresetStarter(this.label, this.hints, this.icon, this.colorValue);
}

class PresetEmptyState extends StatelessWidget {
  /// What happens to the template a starter creates. The strip opens the sheet
  /// on it; the manager does the same. Null leaves it created and listed.
  final void Function(TransactionPreset preset)? onCreated;

  /// The strip draws it tight under its own header; the manager gives it room.
  final EdgeInsetsGeometry padding;

  const PresetEmptyState({
    super.key,
    this.onCreated,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 8),
  });

  List<PresetStarter> _starters(AppLocalizations l10n) => [
        PresetStarter(l10n.presets_starterCoffee,
            const ['coffee', 'cafe', 'قهوة'], Icons.coffee_rounded, 0xFFB08968),
        PresetStarter(l10n.presets_starterTransport,
            const ['transport', 'مواصلات'], Icons.directions_bus_rounded, 0xFF4C8DFF),
        PresetStarter(l10n.presets_starterGroceries,
            const ['grocer', 'بقالة'], Icons.shopping_basket_rounded, 0xFF4CAF50),
        PresetStarter(l10n.presets_starterInternet,
            const ['internet', 'إنترنت'], Icons.wifi_rounded, 0xFF7C5CFF),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.presets_emptyWhat,
            style: const TextStyle(
                color: Ember.muted, fontSize: 12.5, height: 1.4),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final starter in _starters(l10n))
                EmberPill(
                  label: starter.label,
                  icon: starter.icon,
                  compact: true,
                  onTap: () async {
                    AppHaptics.tap(context, HapticStrength.light);
                    final app = context.read<AppProvider>();
                    final preset = await app.addStarterPreset(
                      title: starter.label,
                      nameHints: starter.hints,
                      colorValue: starter.colorValue,
                    );
                    if (preset != null) onCreated?.call(preset);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
