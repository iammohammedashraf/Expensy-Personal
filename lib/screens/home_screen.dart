// note: Glanceable dashboard: Net Worth card with shared period filter, accounts as
// balance-sized overlapping circles, and mini-cards for Debts & Loans, Instalments,
// Gam3ya, Cards and Recurring. Sections live as small widgets in lib/widgets/home/
// so follow-up tweaks stay one-file changes.
// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../utils/haptics.dart';
import '../widgets/home/account_circles.dart';
import '../widgets/home/net_worth_card.dart';
import '../widgets/home/safe_to_spend_card.dart';
import '../widgets/home/widget_cards.dart';
import '../widgets/presets_carousel.dart';

// ── class HomeScreen ──────────────────────────────────────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greetingText(String userName, AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    final String greeting;
    if (hour >= 5 && hour < 12) {
      greeting = l10n.home_goodMorning;
    } else if (hour >= 12 && hour < 17) {
      greeting = l10n.home_goodAfternoon;
    } else {
      greeting = l10n.home_goodEvening;
    }
    final trimmed = userName.trim();
    return trimmed.isNotEmpty ? '$greeting, $trimmed' : greeting;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final hideBalance = app.settings.hideBalance;
    final userName = app.settings.userName;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            // Header: greeting + date + hide-balance toggle.
            Padding(
              padding: const EdgeInsets.only(
                  left: 20, right: 16, top: 14, bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greetingText(userName, l10n),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          DateFormat.MMMMEEEEd(
                                  Localizations.localeOf(context).toString())
                              .format(DateTime.now()),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        AppHaptics.tap(context, HapticStrength.light);
                        app.updateSetting('hideBalance', !hideBalance);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          hideBalance
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                          color: cs.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const NetWorthCard(),
            const SafeToSpendCard(),
            const AccountCircles(),
            const HomeWidgetCards(),
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: PresetsCarousel(),
            ),
            const SizedBox(height: 150),
          ],
        ),
      ),
    );
  }
}
