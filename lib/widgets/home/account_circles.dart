// lib/widgets/home/account_circles.dart
// Accounts as a row of overlapping circles, each sized by its balance (bigger
// balance, bigger circle). Shows the account name, balance and transaction
// count for the current period; tapping opens the account.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../screens/accounts_screen.dart';
import '../../theme/app_theme.dart';
import '../../utils/haptics.dart';

class AccountCircles extends StatelessWidget {
  const AccountCircles({super.key});

  static const double _minD = 96;
  static const double _maxD = 150;

  double _balanceOf(AppProvider app, Account a) =>
      a.type == 'bank' ? app.getBankTotalBalance(a.id) : a.balance;

  int _txCount(AppProvider app, Account a) {
    final range = app.periodRange;
    final from = range.from;
    final to = range.to?.add(const Duration(days: 1));
    var n = 0;
    for (final t in app.transactions) {
      if ((t.paidViaAccountId ?? t.accountId) != a.id) continue;
      if (from != null && t.date.isBefore(from)) continue;
      if (to != null && !t.date.isBefore(to)) continue;
      n++;
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final hideBalance = app.settings.hideBalance;

    final accounts =
        app.accounts.where((a) => !a.isCard && !a.isPaylater).toList();
    if (accounts.isEmpty) return const SizedBox.shrink();

    final balances = accounts.map((a) => _balanceOf(app, a).abs()).toList();
    final maxBal = balances.fold<double>(0, math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Text(
            l10n.home_accounts,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        SizedBox(
          height: _maxD + 26,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            itemCount: accounts.length,
            itemBuilder: (_, i) {
              final acc = accounts[i];
              final bal = _balanceOf(app, acc);
              final t = maxBal <= 0 ? 0.0 : (balances[i] / maxBal);
              // sqrt softens the size gap so small accounts stay readable.
              final d = _minD + (_maxD - _minD) * math.sqrt(t);
              final color = Color(acc.colorValue);
              final count = _txCount(app, acc);

              // Each item reserves (d - overlap) of layout width while the
              // circle itself paints d wide, so circles overlap by [overlap].
              const overlap = 18.0;
              final isLast = i == accounts.length - 1;
              return GestureDetector(
                onTap: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  AccountsScreen.openSheet(context,
                      existing: acc, isCard: false);
                },
                child: SizedBox(
                  width: isLast ? d : d - overlap,
                  height: d,
                  child: OverflowBox(
                    alignment: AlignmentDirectional.centerStart,
                    minWidth: d,
                    maxWidth: d,
                    minHeight: d,
                    maxHeight: d,
                    child: Container(
                  width: d,
                  height: d,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [color.withValues(alpha: 0.85), color],
                    ),
                    border: Border.all(color: cs.surface, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(d * 0.12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          acc.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hideBalance
                              ? '• • •'
                              : formatAmount(bal, acc.currency),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: d > 120 ? 15 : 12.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          l10n.home_transactionsCount(count),
                          maxLines: 1,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
