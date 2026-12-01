// lib/screens/debts_loans_screen.dart
// note: One Debts & Loans module with a Borrowed / Lent toggle (same pill
// pattern as Recurring). Borrowed is the Loans module, Lent is Lent Money.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import '../l10n/app_localizations.dart';
import 'lended_screen.dart';
import 'loans_screen.dart';
import '../widgets/fintech_components.dart' show FintechFab;

class DebtsLoansScreen extends StatefulWidget {
  /// 0 = All, 1 = Owed to me, 2 = I owe, 3 = Loans & instalments.
  final int initialTab;
  const DebtsLoansScreen({super.key, this.initialTab = 0});

  @override
  State<DebtsLoansScreen> createState() => _DebtsLoansScreenState();
}

class _DebtsLoansScreenState extends State<DebtsLoansScreen> {
  late int _tab = widget.initialTab;

  /// One + for everything: lent, borrowed, or a loan / instalment.
  void _chooseAdd(BuildContext context) {
    showModalBottomSheet<void>(
 sheetAnimationStyle: kSheetMotion,
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            key: const Key('addPerson'),
            leading: const Icon(Icons.swap_horiz_rounded),
            title: const Text('Lent or borrowed'),
            subtitle: const Text('Add a person, then record what you lent or borrowed'),
            onTap: () {
              Navigator.pop(sheetCtx);
              LendedScreen.openPersonSheet(context);
            },
          ),
          ListTile(
            key: const Key('addLoan'),
            leading: const Icon(Icons.account_balance_outlined),
            title: const Text('A loan or instalment'),
            subtitle: const Text('Bank, card or paylater plan'),
            onTap: () {
              Navigator.pop(sheetCtx);
              openLoanSheet(context);
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      floatingActionButton: FintechFab(
        key: const Key('debtsAdd'),
        tooltip: 'Add',
        color: Theme.of(context).colorScheme.primary,
        onPressed: () => _chooseAdd(context),
      ),
      appBar: AppBar(
        title: Text(l10n.home_debtsLoans,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              children: [
                for (final e in const [
                  (0, 'All'),
                  (1, 'Owed to me'),
                  (2, 'I owe'),
                  (3, 'Loans & instalments'),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      key: Key('debtsTab${e.$1}'),
                      label: Text(e.$2),
                      selected: _tab == e.$1,
                      onSelected: (_) => setState(() => _tab = e.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _tab == 3
                  ? const LoansScreen(key: ValueKey('loans'), embedded: true)
                  : LendedScreen(
                      key: ValueKey('people$_tab'),
                      embedded: true,
                      filter: _tab),
            ),
          ),
        ],
      ),
    );
  }
}
