// lib/screens/card_instalments_screen.dart
// note: All instalment purchases across credit cards in one place, with the
// remaining payments, the monthly commitment and a way to start a new plan.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../widgets/card_instalments_section.dart';
import 'accounts_screen.dart';

class CardInstalmentsScreen extends StatelessWidget {
  const CardInstalmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    // Paylater accounts have instalments too (CardDetailScreen shows the
    // section for all credit-like accounts).
    final cards = app.accounts.where((a) => a.isCreditLike).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.card_instalments)),
      body: cards.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.card_instalmentsNoCards,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: cs.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () =>
                          AccountsScreen.openSheet(context, isCard: true),
                      icon: const Icon(Icons.add_card_rounded, size: 18),
                      label: Text(l10n.card_instalmentsAddCard),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: cards.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => FadeSlideIn(index: i, child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 6),
                    child: Text(
                      cards[i].name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                  CardInstalmentsSection(card: cards[i]),
                ],
              )),
            ),
    );
  }
}
