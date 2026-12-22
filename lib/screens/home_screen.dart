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
import '../utils/numerals.dart';
import '../theme/ember.dart';
import '../widgets/update_banner.dart';
import '../widgets/version_indicator.dart';
import '../widgets/home/home_dashboard.dart';

// ── class HomeScreen ──────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _editing = false;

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
    if (trimmed.isEmpty) return greeting;
    final name = trimmed.replaceAll(RegExp(r'\s+'), '\u00A0');
    final comma = l10n.localeName.startsWith('ar') ? '،' : ',';
    return '$greeting$comma \u2068$name\u2069';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final hideBalance = app.settings.hideBalance;
    final userName = app.settings.userName;

    return Scaffold(
      backgroundColor: Ember.bg,
      body: EmberPage(
      screenId: 'home',
        child: SafeArea(
          child: ListView(
          // The last widget must clear the floating + button rather than run
          // under it: the accounts rows were the ones it covered.
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            // Header: greeting + date + hide-balance toggle.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                  start: 20, end: 16, top: 14, bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greetingText(userName, l10n),
                          style: const TextStyle(
                            color: Ember.text,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.localeName.startsWith('en')
                              ? AppDate('EEEE, d MMMM', l10n.localeName)
                                  .format(DateTime.now())
                              : Numerals.digits(DateFormat.MMMMEEEEd(
                                      l10n.localeName).format(DateTime.now())),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Ember.muted,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const VersionIndicator(),
                      ],
                    ),
                  ),
                  // A newer build, when there is one: a small mark that opens
                  // the update card. Nothing at all otherwise.
                  const UpdateBanner(),
                  const SizedBox(width: 8),
                  Material(
                    color: _editing
                        ? Ember.tint(Ember.accent, 0.22)
                        : Ember.surfaceAlt,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Ember.line),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        AppHaptics.tap(context, HapticStrength.light);
                        setState(() => _editing = !_editing);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          _editing ? Icons.check_rounded : Icons.dashboard_customize_outlined,
                          size: 20,
                          color: _editing ? Ember.accent : Ember.muted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Ember.surfaceAlt,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Ember.line),
                    ),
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
                          color: _editing ? Ember.accent : Ember.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            HomeDashboard(editing: _editing),
            const SizedBox(height: 150),
          ],
          ),
        ),
      ),
    );
  }
}
