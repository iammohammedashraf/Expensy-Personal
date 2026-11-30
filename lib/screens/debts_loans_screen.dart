// lib/screens/debts_loans_screen.dart
// note: One Debts & Loans module with a Borrowed / Lent toggle (same pill
// pattern as Recurring). Borrowed is the Loans module, Lent is Lent Money.
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'lended_screen.dart';
import 'loans_screen.dart';
import 'recurring_screen.dart' show FilterCard;

class DebtsLoansScreen extends StatefulWidget {
  /// 0 = Borrowed (loans you owe), 1 = Lent (money owed to you).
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.home_debtsLoans,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: FilterCard(
                    key: const Key('debtsBorrowed'),
                    label: l10n.debts_borrowed,
                    icon: Icons.north_east_rounded,
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                    color: const Color(0xFF4A148C),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilterCard(
                    key: const Key('debtsLent'),
                    label: l10n.debts_lent,
                    icon: Icons.south_west_rounded,
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                    color: const Color(0xFFE65140),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _tab == 0
                  ? const LoansScreen(key: ValueKey('b'), embedded: true)
                  : const LendedScreen(key: ValueKey('l'), embedded: true),
            ),
          ),
        ],
      ),
    );
  }
}
