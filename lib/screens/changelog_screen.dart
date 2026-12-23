// note: Settings > Changelog: every release as a card, newest first, in the
// same visual language as the What's new sheet. The sheet itself shows only the
// version the app is running; this screen holds the full history.
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'whats_new_screen.dart';

class ChangelogScreen extends StatelessWidget {
  const ChangelogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;
    final cards = changelogCards();
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(l.settings_changelog,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        itemCount: cards.length + 1,
        itemBuilder: (_, i) {
          if (i < cards.length) {
            return ReleaseCard(notes: cards[i], active: true);
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 28),
            child: Column(children: [
              Text(kSignature,
                  key: const Key('changelogSignature'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w800,
                      color: cs.primary)),
              const SizedBox(height: 6),
              const Text('Based on Expensy by Mina Android, GPL-3.0',
                  style: TextStyle(fontSize: 11, color: Colors.white38)),
            ]),
          );
        },
      ),
    );
  }
}
