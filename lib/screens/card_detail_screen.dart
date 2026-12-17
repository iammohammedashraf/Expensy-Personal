// lib/screens/card_detail_screen.dart
// note: Drill-down view for a single card/paylater account: balance and
// credit summary, billing cycle info, active instalment plans and recent
// transactions, with edit access. Opened by tapping a card on the Cards tab.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'account_detail_screen.dart';
import '../widgets/card_instalments_section.dart';
import 'accounts_screen.dart';
import 'add_transaction_screen.dart';
import 'transactions_screen.dart';

class CardDetailScreen extends StatelessWidget {
  final Account account;
  const CardDetailScreen({super.key, required this.account});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();

    // Always show the freshest copy of this account.
    final acc = app.accounts
        .firstWhere((a) => a.id == account.id, orElse: () => account);
    final color = Color(acc.colorValue);
    final currency =
        acc.currency.isEmpty ? app.settings.currency : acc.currency;
    String fmt(double v) => formatAmount(v, currency);

    final statement = acc.isCreditLike ? app.getCreditCardStatement(acc) : null;
    final linked = acc.linkedAccountId != null
        ? app.accountById(acc.linkedAccountId!)
        : null;

    // Card purchases can also be paid from several accounts at once, so a
    // split share counts as activity on this card too.
    final txs = app.transactions
        .where((t) =>
            t.accountId == acc.id ||
            t.paidViaAccountId == acc.id ||
            app.getAccountSplits(t.id).any((sp) => sp.accountId == acc.id))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final planCount = app.recurring
        .where((r) =>
            r.accountId == acc.id &&
            r.recurringType == 'installment' &&
            r.paymentType == 'expense' &&
            !r.isInstallmentEnded)
        .length;
    final recent = txs.take(8).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(acc.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.accounts_editAccount,
            onPressed: () => AccountsScreen.openSheet(
              context,
              existing: acc,
              isCard: acc.isCard,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: staggerChildren([
          // ── Card visual ──────────────────────────────────────────────
          Container(
            height: 170,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.9),
                  color.withValues(alpha: 0.6),
                ],
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(
                      acc.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (acc.cardNumberLast4 != null &&
                      acc.cardNumberLast4!.isNotEmpty)
                    Text(
                      '•• ${acc.cardNumberLast4}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                        letterSpacing: 1.5,
                      ),
                    ),
                ]),
                const Spacer(),
                Text(
                  fmt(acc.balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (statement != null && statement.creditLimit > 0) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (statement.utilizationPercent / 100)
                          .clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${l10n.creditCard_availableCredit}: ${fmt(statement.availableCredit)}  ·  '
                    '${l10n.creditCard_limit}: ${fmt(statement.creditLimit)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Billing info ─────────────────────────────────────────────
          if (statement != null ||
              linked != null ||
              acc.cardExpiry != null) ...[
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(children: [
                if (linked != null)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.link_rounded, size: 20),
                    title: Text(l10n.cardDetail_linkedAccount,
                        style: const TextStyle(fontSize: 13)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                      const SizedBox(width: 6),
                      Text(linked.name,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => AccountDetailScreen(accountId: linked.id))),
                  ),
                if (acc.cardExpiry != null && acc.cardExpiry!.isNotEmpty)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.date_range_rounded, size: 20),
                    title: Text(l10n.cardDetail_expiry,
                        style: const TextStyle(fontSize: 13)),
                    trailing: Text(acc.cardExpiry!,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                if (statement?.statementDate != null)
                  ListTile(
                    dense: true,
                    leading:
                        const Icon(Icons.receipt_long_outlined, size: 20),
                    title: Text(
                        statement!.isFullyPaid
                            ? 'Next statement date'
                            : l10n.cardDetail_statementDate,
                        style: const TextStyle(fontSize: 13)),
                    trailing: Text(
                      DateFormat('d MMM yyyy')
                          .format(statement.statementDate!),
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                if (statement?.dueDate != null)
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.event_outlined,
                        size: 20,
                        color: statement!.isOverdue
                            ? cs.error
                            : (statement.isDueSoon ? cs.primary : null)),
                    title: Text(
                        statement.isFullyPaid
                            ? 'Next due date'
                            : l10n.cardDetail_dueDate,
                        style: const TextStyle(fontSize: 13)),
                    trailing: Text(
                      DateFormat('d MMM yyyy').format(statement.dueDate!),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: statement.isOverdue ? cs.error : null,
                      ),
                    ),
                  ),
                Builder(builder: (ctx) {
                  final committed = app.recurring
                      .where((r) =>
                          r.accountId == acc.id &&
                          r.recurringType == 'installment' &&
                          r.paymentType == 'expense' &&
                          !r.isInstallmentEnded)
                      .fold<double>(0, (a, r) => a + r.remainingAmount);
                  if (committed <= 0 || statement == null) {
                    return const SizedBox.shrink();
                  }
                  return Column(children: [
                    ListTile(
                      key: const Key('instalmentCommitted'),
                      dense: true,
                      leading: const Icon(Icons.event_repeat_rounded, size: 20),
                      title: const Text('Still to be billed (instalments)',
                          style: TextStyle(fontSize: 13)),
                      trailing: Text(fmt(committed),
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                    if (statement.creditLimit > 0)
                      ListTile(
                        key: const Key('availableAfterInstalments'),
                        dense: true,
                        leading: const Icon(Icons.savings_outlined, size: 20),
                        title: const Text('Available after instalments',
                            style: TextStyle(fontSize: 13)),
                        trailing: Text(
                            fmt(statement.availableCredit - committed),
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                  ]);
                }),
                Builder(builder: (ctx) {
                  final rp = app.accountReconcilePreview(acc);
                  final off = (rp.computed - rp.current).abs() >= 0.005;
                  return ListTile(
                    key: const Key('reconcileCard'),
                    dense: true,
                    leading: Icon(Icons.rule_rounded,
                        size: 20, color: off ? cs.error : null),
                    title: const Text('Reconcile balance',
                        style: TextStyle(fontSize: 13)),
                    subtitle: Text(
                        off
                            ? 'Stored ${fmt(rp.current)}, transactions say ${fmt(rp.computed)}'
                            : 'Matches its transactions',
                        style: const TextStyle(fontSize: 11.5)),
                    trailing: off ? const Icon(Icons.chevron_right_rounded) : null,
                    onTap: !off
                        ? null
                        : () async {
                            final ok = await showDialog<bool>(
                              context: ctx,
                              builder: (d) => AlertDialog(
                                title: const Text('Reconcile balance'),
                                content: Text(
                                    'Stored balance: ${fmt(rp.current)}\n'
                                    'From ${rp.txCount} transaction(s): ${fmt(rp.computed)}\n'
                                    'Change: ${(rp.computed - rp.current) >= 0 ? '+' : ''}${fmt(rp.computed - rp.current)}\n\n'
                                    'Only the card balance changes. No transaction is added or removed. If you entered an opening balance when creating this card, it will be removed too.'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(d, false),
                                      child: const Text('Cancel')),
                                  FilledButton(
                                      key: const Key('reconcileApply'),
                                      onPressed: () => Navigator.pop(d, true),
                                      child: const Text('Apply')),
                                ],
                              ),
                            );
                            if (ok == true) {
                              await app.reconcileAccountBalance(acc.id);
                            }
                          },
                  );
                }),
                if (statement != null && statement.totalOutstandingDebt > 0)
                  ListTile(
                    dense: true,
                    leading:
                        const Icon(Icons.account_balance_outlined, size: 20),
                    title: Text(l10n.creditCard_statementBalance,
                        style: const TextStyle(fontSize: 13)),
                    trailing: Text(
                      fmt(statement.statementBalance),
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 16),
          ],

          // ── Instalment plans ─────────────────────────────────────────
          if (acc.isCreditLike) ...[
            CardInstalmentsSection(card: acc),
            const SizedBox(height: 16),
          ],

          // ── Recent transactions ──────────────────────────────────────
          Row(children: [
            Expanded(
              child: Text(
                l10n.cardDetail_recentTransactions,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3),
              ),
            ),
            if (txs.isNotEmpty)
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TransactionsScreen(initialAccountId: acc.id),
                  ),
                ),
                style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    textStyle: const TextStyle(fontSize: 12)),
                child: Text(l10n.home_seeAll),
              ),
          ]),
          const SizedBox(height: 6),
          if (recent.isEmpty && planCount == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l10n.cardDetail_noTransactions,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
            )
          else if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No card purchases yet. $planCount instalment '
                '${planCount == 1 ? 'plan is' : 'plans are'} billed above.',
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
            )
          else
            for (final t in recent)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  t.type == 'income'
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  size: 18,
                  color: t.type == 'income' ? kSuccessColor : cs.error,
                ),
                title: Text(
                  t.description.isNotEmpty
                      ? t.description
                      : app.categoryDisplayName(t.categoryId,
                          fallback: '-'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
                subtitle: Text(
                  DateFormat('d MMM yyyy').format(t.date),
                  style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.55)),
                ),
                trailing: Text(
                  fmt(t.amount),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: t.type == 'income' ? kSuccessColor : null,
                  ),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddTransactionScreen(existing: t),
                  ),
                ),
              ),
        ]),
      ),
    );
  }
}
