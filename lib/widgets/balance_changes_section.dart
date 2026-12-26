// lib/widgets/balance_changes_section.dart
// The log of hand edits: old, new, the difference, the date and why. Drawn on
// the account page (and on a card's page) so a balance that changed without a
// transaction is explained where he looks for it.
//
// It is a log, all time, gold repricings included, so it is not the period's
// Balance changes figure above it: that one is the period's corrections plus
// the movements that are not rows. Two things, two names - adding this section
// up is not meant to give that figure.
//
// A hand edit and a reconcile now write a balance correction of their own, so
// a row opens that entry and can be undone by deleting it. A gold repricing
// writes none, and neither does an edit logged before build 123: those rows
// have no entry to open and no tap target. Either way the list never touches
// spending, budgets or Analysis.
import 'package:flutter/material.dart';
// Only the formatters: intl also exports a TextDirection that would shadow
// Flutter's, and these rows need Flutter's.
import 'package:intl/intl.dart' show NumberFormat;
import 'package:provider/provider.dart';
import '../utils/hidden_text.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../screens/add_transaction_screen.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/numerals.dart';

class BalanceChangesSection extends StatelessWidget {
  final String accountId;
  final String currency;
  final bool hideAmount;

  const BalanceChangesSection({
    super.key,
    required this.accountId,
    required this.currency,
    this.hideAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final edits = app.balanceEditsFor(accountId);
    if (edits.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        Row(
          children: [
            Text(
              l10n.balanceChanges_handEditsTitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: cs.onSurface.withValues(alpha: 0.55),
              ),
            ),
            const Spacer(),
            Text(
              l10n.balanceChanges_notSpending,
              style: TextStyle(
                fontSize: 10.5,
                color: cs.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final e in edits)
          _BalanceEditRow(
            edit: e,
            currency: currency,
            hideAmount: hideAmount,
            l10n: l10n,
            // The entry this edit wrote, when it wrote one. Only a unique
            // match was ever linked, so an unlinked row opens nothing rather
            // than the wrong entry.
            onTap: e.transactionId == null
                ? null
                : () {
                    final t = app.transactions
                        .where((t) => t.id == e.transactionId)
                        .firstOrNull;
                    if (t == null) return;
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => AddTransactionScreen(existing: t)));
                  },
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// The amount as a number, keeping a minus for a credit balance.
String _plain(double v) {
  final body = NumberFormat('#,##0.00', 'en_US').format(v.abs());
  return v < 0 ? '-$body' : body;
}

class _BalanceEditRow extends StatelessWidget {
  final BalanceEdit edit;
  final String currency;
  final bool hideAmount;
  final AppLocalizations l10n;
  final VoidCallback? onTap;

  const _BalanceEditRow({
    required this.edit,
    required this.currency,
    required this.hideAmount,
    required this.l10n,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isIncome = edit.delta > 0;
    final color = switch (edit.source) {
      BalanceEditSource.gold => kGoldColor,
      BalanceEditSource.reconcile => cs.primary,
      BalanceEditSource.edit => isIncome ? kSuccessColor : kWarningColor,
    };
    final icon = switch (edit.source) {
      BalanceEditSource.gold => Icons.workspace_premium_outlined,
      BalanceEditSource.reconcile => Icons.rule_rounded,
      BalanceEditSource.edit => Icons.edit_outlined,
    };
    final sourceLabel = switch (edit.source) {
      BalanceEditSource.gold => l10n.balanceChanges_sourceGold,
      BalanceEditSource.reconcile => l10n.balanceChanges_sourceReconcile,
      BalanceEditSource.edit => l10n.balanceChanges_sourceEdit,
    };
    // Numbers only: the page and the delta beside them already carry the
    // currency, and the full "1,000.00 EGP" twice pushed the date off the row.
    final range = l10n.balanceChanges_range(
      hideAmount ? kHiddenAmount : _plain(edit.oldBalance),
      hideAmount ? kHiddenAmount : _plain(edit.newBalance),
    );
    final row = Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sourceLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                Row(children: [
                  // Old and new are one left-to-right token: read right-to-left
                  // they would reverse, and a row would say the balance went
                  // the other way.
                  Flexible(
                    child: Text(
                      range,
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                  Text(' · ',
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.45),
                      )),
                  // The date reads the way every other date on this screen
                  // reads. It was the database string, so one row said
                  // 2026-12-23 while the rows beside it said 23 Dec.
                  Text(
                    AppDate('d MMM').format(edit.createdAt),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.45),
                    ),
                  ),
                ]),
              ],
            ),
          ),
          Text(
            hideAmount
                ? kHiddenAmount
                // The sign is part of the amount, not glued in front of it:
                // outside the isolate it drifts away from its figure in an
                // Arabic line, and an ASCII hyphen is not the app's minus.
                : signedAmount(edit.absDelta, currency,
                    isIncome ? '+' : '-'),
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isIncome ? kSuccessColor : kDangerColor,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded,
                size: 16, color: cs.onSurface.withValues(alpha: 0.3)),
          ],
        ],
    );
    return Padding(
      key: ValueKey('balanceEdit_${edit.id}'),
      padding: const EdgeInsets.only(bottom: 8),
      child: onTap == null
          ? row
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: row,
            ),
    );
  }
}
