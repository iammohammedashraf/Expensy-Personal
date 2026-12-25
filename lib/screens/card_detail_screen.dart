// lib/screens/card_detail_screen.dart
// note: Drill-down view for a single card/paylater account: balance and
// credit summary, billing cycle info, active instalment plans and recent
// transactions, with edit access. Opened by tapping a card on the Cards tab.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../utils/account_names.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import 'account_detail_screen.dart';
import '../widgets/balance_changes_section.dart';
import '../widgets/card_instalments_section.dart';
import 'accounts_screen.dart';
import 'add_transaction_screen.dart';
import 'transactions_screen.dart';
import '../widgets/transactions/transaction_row.dart';
import '../utils/transfer_pairs.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';
import 'card_statement_screen.dart';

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
    // What the running plans will still take. It belongs in the sentence that
    // explains the available figure, not in a row of its own competing with it.
    final committed = app.cardCommitment(acc.id).stillToBeBilled;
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
    final hideBalance = app.settings.hideBalance;
    final feesByTx = feesByParentTx(app.transactions);

    return Scaffold(
      appBar: AppBar(
        title: Text(accountDisplayName(acc, app.accounts),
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
                // A light sweep, not a reading direction: physical in both languages.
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
                      accountDisplayName(acc, app.accounts),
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
                EmberMoney(
                
                  fmt(acc.balance),
                size: 26,
                weight: FontWeight.w800,
                color: Colors.white,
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
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── What this card owes ─────────────────────────────────────
          // The two questions a card page has to answer - what is due and
          // when, and how much room is left - were two rows among six others
          // in a settings list, at the same weight as the expiry date. They
          // are the panel now, in the same shape as the account page's: the
          // figure, the date that matters beside it, the rest on one line.
          if (statement != null) ...[
            Container(
              key: const ValueKey('cardOwedPanel'),
              padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
              decoration: BoxDecoration(
                color: Ember.surfaceAlt.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Ember.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // The figure is typed, not read: his statement comes by
                      // email. The label is the way in, so the way in is
                      // where the figure is.
                      Expanded(
                        child: InkWell(
                          key: const Key('statementEdit'),
                          borderRadius: BorderRadius.circular(8),
                          onTap: () async {
                            AppHaptics.tap(context, HapticStrength.selection);
                            await Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) =>
                                    CardStatementScreen(account: acc)));
                          },
                          child: Row(children: [
                            Flexible(
                              child: Text(
                                l10n.creditCard_statementBalance,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                  color: Ember.muted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(Icons.edit_outlined,
                                size: 12,
                                color: Ember.faint,
                                semanticLabel: l10n.bank_statementEditHint),
                          ]),
                        ),
                      ),
                      if (statement.dueDate != null)
                        _DuePill(statement: statement, l10n: l10n),
                    ],
                  ),
                  // Where the figure came from, beside the figure: the
                  // bank's own message, his typing, or the app's arithmetic.
                  // A number he did not type and the app did not work out
                  // must never look like one it did.
                  Text(
                    switch (statement.statementSource) {
                      StatementSource.bank => l10n.bank_statementSourceBank,
                      StatementSource.typed => l10n.bank_statementSourceTyped,
                      StatementSource.calculated =>
                        l10n.bank_statementSourceCalculated,
                    },
                    key: const Key('statementSource'),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: statement.statementSource == StatementSource.bank
                          ? Ember.text.withValues(alpha: 0.75)
                          : Ember.faint,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: hideBalance
                              ? const Text(
                                  '• • •',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: Ember.text,
                                  ),
                                )
                              : EmberMoney(
                                  fmt(statement.statementBalance),
                                  size: 25,
                                  color: statement.isOverdue
                                      ? kDangerColor
                                      : Ember.text,
                                  weight: FontWeight.w900,
                                ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // The room left on the card, next to what is owed,
                      // because the two are the same question from both ends.
                      // (The source of the statement figure is drawn under
                      // the label above, so the number never travels without
                      // the word saying where it came from.)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.creditCard_availableCredit,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Ember.faint,
                            ),
                          ),
                          const SizedBox(height: 2),
                          hideBalance
                              ? Text(
                                  '• • •',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Ember.muted,
                                  ),
                                )
                              : EmberMoney(
                                  // What he can actually still spend, not
                                  // the limit less the statement alone.
                                  fmt(app.cardSpendableCredit(acc, statement)),
                                  size: 14,
                                  color:
                                      app.cardSpendableCredit(acc, statement) <=
                                              0
                                          ? kDangerColor
                                          : Ember.text,
                                  weight: FontWeight.w800,
                                ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: Ember.muted,
                      ),
                      children: [
                        if (statement.statementDate != null)
                          TextSpan(
                            // While the card owes nothing the engine shows the
                            // next cycle's date, not a statement that has been
                            // issued, so the words say which one it is.
                            text: statement.isFullyPaid
                                ? l10n.cardDetail_nextStatement(
                                    AppDate('d MMM')
                                        .format(statement.statementDate!))
                                : '${l10n.cardDetail_statementDate} ${AppDate('d MMM').format(statement.statementDate!)}',
                          ),
                        if (statement.unbilledBalance > 0) ...[
                          const TextSpan(text: '   ·   '),
                          TextSpan(
                            text: hideBalance
                                ? l10n.creditCard_unbilledBalance
                                : '${l10n.creditCard_unbilledBalance} '
                                    '${fmt(statement.unbilledBalance)}',
                            style: const TextStyle(
                                color: Ember.text,
                                fontWeight: FontWeight.w800),
                          ),
                        ],
                        if (committed > 0) ...[
                          const TextSpan(text: '   ·   '),
                          TextSpan(
                            text: hideBalance
                                ? l10n.creditCard_stillToBeBilled
                                : '${fmt(committed)} '
                                    '${l10n.creditCard_stillToBeBilled}',
                            style: const TextStyle(
                                color: Ember.text,
                                fontWeight: FontWeight.w800),
                          ),
                        ],
                        if (statement.creditLimit > 0) ...[
                          const TextSpan(text: '   ·   '),
                          TextSpan(
                            text: hideBalance
                                ? l10n.creditCard_limit
                                : '${l10n.creditCard_limit} '
                                    '${fmt(statement.creditLimit)}',
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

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
                  PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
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
                  )),
                if (acc.cardExpiry != null && acc.cardExpiry!.isNotEmpty)
                  PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.date_range_rounded, size: 20),
                    title: Text(l10n.cardDetail_expiry,
                        style: const TextStyle(fontSize: 13)),
                    trailing: Text(Numerals.digits(acc.cardExpiry!),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                  )),
                Builder(builder: (ctx) {
                  final rp = app.accountReconcilePreview(acc);
                  final off = (rp.computed - rp.current).abs() >= 0.005;
                  return PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                    key: const Key('reconcileCard'),
                    dense: true,
                    leading: Icon(Icons.rule_rounded,
                        size: 20, color: off ? cs.error : null),
                    title: Text(l10n.cardDetail_reconcile,
                        style: const TextStyle(fontSize: 13)),
                    subtitle: Text(
                        off
                            // Two single-figure messages, not one with two
                            // placeholders: the generated method takes its
                            // arguments in its own order, and a swapped pair
                            // here reads as the stored balance being zero.
                            ? '${l10n.cardDetail_reconcileStored(fmt(rp.current))}'
                                '  ·  '
                                '${l10n.cardDetail_reconcileComputed(fmt(rp.computed))}'
                            : l10n.cardDetail_reconcileMatches,
                        style: const TextStyle(fontSize: 11.5)),
                    trailing: off ? const Icon(Icons.chevron_right_rounded) : null,
                    onTap: !off
                        ? null
                        : () async {
                            final delta = rp.computed - rp.current;
                            final ok = await showDialog<bool>(
                              context: ctx,
                              builder: (d) => AlertDialog(
                                title: Text(l10n.cardDetail_reconcile),
                                // One line per fact, each built from its own
                                // message: a sentence stitched from English
                                // words and Arabic figures reads as one run of
                                // nonsense on an Arabic screen.
                                content: Text([
                                  l10n.cardDetail_reconcileBodyStored(
                                      fmt(rp.current)),
                                  '${l10n.cardDetail_reconcileBodyFrom(Numerals.count(rp.txCount))}'
                                  '  ·  '
                                  '${l10n.cardDetail_reconcileComputed(fmt(rp.computed))}',
                                  l10n.cardDetail_reconcileBodyChange(
                                      signedAmount(delta.abs(), currency,
                                          delta >= 0 ? '+' : '-')),
                                  // What the tap actually does, in the same
                                  // shape whatever the numbers are: set the
                                  // balance to what the ledger says, and write
                                  // the difference down.
                                  l10n.cardDetail_reconcileWillSet(
                                      fmt(rp.computed)),
                                  l10n.card_reconcileRecorded(
                                      fmt(app.recordedManualEditsTotal(acc.id)),
                                      Numerals.count(
                                          app.recordedManualEditsCount(acc.id))),
                                ].join('\n') +
                                    '\n\n' +
                                    l10n.cardDetail_reconcileNote),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(d, false),
                                      child: Text(l10n.shared_widgets_cancel)),
                                  FilledButton(
                                      key: const Key('reconcileApply'),
                                      onPressed: () => Navigator.pop(d, true),
                                      child:
                                          Text(l10n.cardDetail_reconcileApply)),
                                ],
                              ),
                            );
                            if (ok == true) {
                              await app.reconcileAccountBalance(acc.id);
                            }
                          },
                  ));
                }),
              ]),
            ),
            const SizedBox(height: 16),
          ],

          // ── Instalment plans ─────────────────────────────────────────
          if (acc.isCreditLike) ...[
            CardInstalmentsSection(card: acc),
            const SizedBox(height: 16),
          ],

          // ── Balances moved by hand ───────────────────────────────────
          BalanceChangesSection(
            accountId: acc.id,
            currency: currency,
            hideAmount: app.settings.hideBalance,
          ),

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
                    visualDensity: VisualDensity.compact),
                // The label carries the theme's own text style: a bare
                // TextStyle in styleFrom drops the family, and a label with no
                // family is drawn in whatever the platform falls back to.
                child: Text(
                  l10n.home_seeAll,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontSize: 12),
                ),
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
              TransactionRow(
                data: transactionRowData(app, t,
                    fees: feesByTx[t.id] ?? const [], feeTag: AppLocalizations.of(context)!.transactions_feeTag),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddTransactionScreen(existing: t),
                  ),
                ),
                onLongPress: () => Navigator.push(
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

/// The date this card's statement falls due, with how close it is. Overdue
/// and due-soon carry the warning colour; the date is always written, so the
/// pill never says "soon" without saying when.
class _DuePill extends StatelessWidget {
  final CreditCardStatement statement;
  final AppLocalizations l10n;
  const _DuePill({required this.statement, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Nothing owed: a countdown to a payment that does not exist is worse
    // than no countdown. The statement row above still carries the date.
    if (statement.isFullyPaid) {
      return Container(
        key: const ValueKey('cardDuePill'),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: Ember.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Ember.line),
        ),
        child: Text(
          l10n.creditCard_nothingDueNow,
          maxLines: 1,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Ember.muted,
          ),
        ),
      );
    }
    final days = statement.daysUntilDue;
    final urgent = statement.isOverdue || statement.isDueSoon;
    final when = statement.isOverdue
        ? l10n.creditCard_overdueDays(l10n.creditCard_dayCount(
            -(days ?? 0), Numerals.count(-(days ?? 0))))
        : days == null
            ? null
            : days == 0
                ? l10n.recurring_dueToday
                : l10n.recurring_dueInDays(Numerals.count(days));
    final date = AppDate('d MMM', l10n.localeName)
        .format(statement.dueDate!);
    return Container(
      key: const ValueKey('cardDuePill'),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: urgent
            ? cs.error.withValues(alpha: 0.12)
            : Ember.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
            color: urgent ? cs.error.withValues(alpha: 0.35) : Ember.line),
      ),
      child: Text(
        when == null ? date : '$when · $date',
        maxLines: 1,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: urgent ? cs.error : Ember.muted,
        ),
      ),
    );
  }
}
