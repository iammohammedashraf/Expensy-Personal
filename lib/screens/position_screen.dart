// note: The Position screen, the app's fourth tab. This patch mounts the
// shell only: the header and the three band headings. The bands read from the
// provider in the patches that follow; nothing here computes a figure.
// lib/screens/position_screen.dart
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/ember.dart';
import '../utils/nav_metrics.dart';

class PositionScreen extends StatelessWidget {
  const PositionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Ember.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              20, 14, 20, NavMetrics.scrollBottomPadding(context)),
          children: [
            Text(
              l10n.position_title,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Ember.text,
                  letterSpacing: -0.4),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.position_subtitle,
              style: const TextStyle(fontSize: 12.5, color: Ember.muted),
            ),
            const SizedBox(height: 26),
            _BandHeading(title: l10n.position_bandNow),
            const SizedBox(height: 30),
            _BandHeading(title: l10n.position_bandNext),
            const SizedBox(height: 30),
            _BandHeading(title: l10n.position_bandPast),
          ],
        ),
      ),
    );
  }
}

/// One band's label. It carries the name only; the band's figures arrive with
/// the patch that reads them.
class _BandHeading extends StatelessWidget {
  final String title;
  const _BandHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    // Arabic joins its letters: the spacing that makes the Latin capitals read
    // as a label pulls an Arabic word apart, so it is for the capitals only.
    final isArabic =
        Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
    return Text(
      title,
      style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: isArabic ? 0 : 0.8,
          color: Ember.accent),
    );
  }
}
