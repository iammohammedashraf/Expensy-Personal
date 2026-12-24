// lib/screens/debts_loans_screen.dart
// note: One Debts & Loans module. Four tabs - All, Owed to me, I owe, Loans -
// over the people list and the loans list, with one + that offers a person or
// a loan. Ember throughout: the header, the tab pills, the ground.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/nav_metrics.dart';
import '../widgets/shared_widgets.dart' show ExpandableFab, ExpandableFabItem;
import 'lended_screen.dart';
import 'loans_screen.dart';

class DebtsLoansScreen extends StatefulWidget {
  /// 0 = All, 1 = Owed to me, 2 = I owe, 3 = Loans.
  final int initialTab;
  const DebtsLoansScreen({super.key, this.initialTab = 0});

  @override
  State<DebtsLoansScreen> createState() => _DebtsLoansScreenState();
}

class _DebtsLoansScreenState extends State<DebtsLoansScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final currency = app.settings.currency;

    // The module's own figures, converted once in the engine, so the header
    // cannot disagree with Home or Position and a mixed-currency book is not
    // added up raw.
    final owedToMe = app.owedToMe;
    final iOwe = app.iOwe;
    // The overdue entries themselves, on both sides: not the whole balance of
    // anyone who happens to have one, and never dropped when it is money he
    // owes.
    final late = app.overdueOwedToMe;
    final lateOwed = app.overdueIOwe;

    // Two tabs, not four. "Owed to me" and "I owe" are answered by the two
    // figures above them, so a tab for each was a filter for something the
    // screen had already said out loud.
    const tabs = [(0, 'debtsTab0'), (1, 'debtsTab1')];
    final labels = [l10n.lended_lentMoney, l10n.loans_title];

    return Scaffold(
      floatingActionButtonLocation: NavAwareFabLocation(
        bottomOffset: NavMetrics.fabBottomOffset(context),
      ),
      floatingActionButton: ExpandableFab(
        key: const Key('debtsAdd'),
        label: l10n.home_add,
        color: Ember.accent,
        items: [
          ExpandableFabItem(
            label: l10n.lended_addPerson,
            icon: Icons.swap_horiz_rounded,
            color: Ember.transfer,
            onTap: () => LendedScreen.openPersonSheet(context),
          ),
          ExpandableFabItem(
            label: l10n.loans_addLoan,
            icon: Icons.account_balance_outlined,
            color: Ember.accent,
            onTap: () => openLoanSheet(context),
          ),
        ],
      ),
      body: EmberPage(
        screenId: 'debts',
        // The colour sits behind the content rather than washing over it: a
        // saturated band across the top made every figure on it fight.
        child: Column(
          children: [
            EmberHeader(
              title: l10n.home_debtsLoans,
              onBack: () => Navigator.maybePop(context),
            ),
            // The screen's first answer: where he stands with people as one
            // figure, with the two halves beside it. The names come after.
            if (app.lendedPeople.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                child: Row(children: [
                  Expanded(
                    child: EmberAmountTile(
                      key: const Key('debtsOwedTile'),
                      label: l10n.lended_theyOweMe,
                      amount: formatAmount(owedToMe, currency),
                      color: Ember.ok,
                      // The currency is already on the tile's figure, so the
                      // caption carries the number alone; with it, the label
                      // and the amount do not fit across a third of the row.
                      caption: late > 0
                          ? '${l10n.lended_overdue}: ${moneyFigure(late)}'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: EmberAmountTile(
                      key: const Key('debtsOweTile'),
                      label: l10n.lended_iOweThem,
                      amount: formatAmount(iOwe, currency),
                      color: Ember.bad,
                      caption: lateOwed > 0
                          ? '${l10n.lended_overdueIOwe}: ${moneyFigure(lateOwed)}'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: EmberAmountTile(
                      key: const Key('debtsNetTile'),
                      label: l10n.lended_net,
                      amount: formatAmount(owedToMe - iOwe, currency),
                      color: (owedToMe - iOwe) >= 0 ? Ember.ok : Ember.bad,
                      // One figure per tile: each side's overdue sits under
                      // the side it belongs to, and the net tile stays a net.
                      caption: null,
                    ),
                  ),
                ]),
              ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: EmberPill(
                        key: Key(tabs[i].$2),
                        label: labels[i],
                        plain: true,
                        selected: _tab == tabs[i].$1,
                        accent: Ember.accent,
                        onTap: () => setState(() => _tab = tabs[i].$1),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _tab == 1
                    ? const LoansScreen(key: ValueKey('loans'), embedded: true)
                    : const LendedScreen(
                        key: ValueKey('people'), embedded: true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
