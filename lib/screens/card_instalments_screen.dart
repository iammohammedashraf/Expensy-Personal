// lib/screens/card_instalments_screen.dart
// note: All instalment purchases across credit cards in one place, with the
// remaining payments, the monthly commitment and a way to start a new plan.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../widgets/card_instalments_section.dart';
import '../widgets/fintech_components.dart';
import '../theme/ember.dart';
import '../widgets/shared_widgets.dart';
import '../theme/app_theme.dart';
import 'accounts_screen.dart';
import '../utils/numerals.dart';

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

    // What the screen is for: how many plans are running and what they cost
    // this month. Both figures come from the plans themselves.
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    var activePlans = 0;
    var monthTotal = 0.0;
    for (final card in cards) {
      final currency =
          card.currency.isEmpty ? app.settings.currency : card.currency;
      final plans = app.recurring.where((r) =>
          r.accountId == card.id &&
          r.recurringType == 'installment' &&
          r.paymentType == 'expense' &&
          !r.isInstallmentEnded);
      for (final plan in plans) {
        activePlans++;
        monthTotal += app.convertToMain(
            plan.amount * planDatesInMonth(plan, thisMonth).length, currency);
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            EmberHeader(
              title: l10n.card_instalments,
              onBack: () => Navigator.maybePop(context),
            ),
            // The screen's answer, as the headline: what this month costs him
            // across every plan, with how many plans that is under it. The
            // cards below are the breakdown, not a second answer.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.card_instalmentsDueLabel,
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Ember.muted),
                  ),
                  const SizedBox(height: 2),
                  EmberMoney(
                    formatAmount(monthTotal, app.settings.currency),
                    key: const Key('instScreenTotal'),
                    size: 30,
                    weight: FontWeight.w900,
                    color: Ember.accent,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.card_instalmentsPlansCount(
                        activePlans, Numerals.count(activePlans)),
                    style: const TextStyle(fontSize: 11.5, color: Ember.muted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: cards.isEmpty
                  ? EmberEmptyState(
                      icon: Icons.credit_score_outlined,
                      message: l10n.card_instalmentsNoCards,
                      action: FilledButton.icon(
                        onPressed: () =>
                            AccountsScreen.openSheet(context, isCard: true),
                        icon: const Icon(Icons.add_card_rounded, size: 18),
                        label: Text(l10n.card_instalmentsAddCard),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      itemCount: cards.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => FadeSlideIn(
                        index: i,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsetsDirectional.only(start: 4, bottom: 6),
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
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
