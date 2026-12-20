// lib/widgets/balance_changes_section.dart
// The record of balances moved by hand: old, new, the difference, the date
// and why. Drawn on the account page (and on a card's page) so a balance that
// changed without a transaction is explained where he looks for it.
//
// Nothing here is a transaction: no category, no income, no expense, so the
// list never touches spending, budgets or Analysis.
import 'package:flutter/material.dart';
// Only the formatters: intl also exports a TextDirection that would shadow
// Flutter's, and these rows need Flutter's.
import 'package:intl/intl.dart' show NumberFormat;
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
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
              l10n.balanceChanges_title,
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

  const _BalanceEditRow({
    required this.edit,
    required this.currency,
    required this.hideAmount,
    required this.l10n,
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
      hideAmount ? '• • •' : _plain(edit.oldBalance),
      hideAmount ? '• • •' : _plain(edit.newBalance),
    );
    return Padding(
      key: ValueKey('balanceEdit_${edit.id}'),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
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
                // Old, new and the date are one left-to-right token. Read
                // right-to-left they would reverse, and a row would say the
                // balance went the other way.
                Text(
                  '$range · ${AppDate('yyyy-MM-dd').format(edit.createdAt)}',
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurface.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
          Text(
            hideAmount
                ? '• • •'
                : '${isIncome ? '+' : '-'}'
                    '${formatAmount(edit.absDelta, currency)}',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isIncome ? kSuccessColor : kDangerColor,
            ),
          ),
        ],
      ),
    );
  }
}
