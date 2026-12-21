// The card a row opens. It shows the entry rather than editing it: what it
// was, where the money moved, and - for a bill - the people who were in it.
// Edit sits at the top of the card and is the only way into the form, so
// tapping a row to look at it can never change it by accident.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../screens/add_transaction_screen.dart';
import '../../theme/app_theme.dart';
import '../../theme/ember.dart';
import '../../theme/glass.dart';
import '../../utils/record_time.dart';
import '../../utils/transfer_pairs.dart';
import '../../utils/numerals.dart';

/// Opens the card for [transaction]. Returns when it closes; the Edit button
/// replaces it with the entry form.
Future<void> showTransactionDetailSheet(
  BuildContext context, {
  required AppTransaction transaction,
  List<AppTransaction> fees = const [],
}) {
  return showGlassSheet<void>(
    context,
    builder: (ctx) => _TransactionDetailCard(
      transaction: transaction,
      fees: fees,
    ),
  );
}

class _TransactionDetailCard extends StatelessWidget {
  final AppTransaction transaction;
  final List<AppTransaction> fees;

  const _TransactionDetailCard({
    required this.transaction,
    this.fees = const [],
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final t = transaction;
    final acc = app.accountById(t.paidViaAccountId ?? t.accountId);
    final currency = t.currency.isNotEmpty
        ? t.currency
        : (acc?.currency ?? app.settings.currency);
    final cat = app.categoryById(t.categoryId);
    final mainCat = (cat != null && cat.isSubcategory)
        ? (app.categoryById(cat.parentId!) ?? cat)
        : cat;
    final isIncome = t.type == 'income';
    final lines = app.billSharesFor(t.id);
    final ownShare = lines.isEmpty ? null : app.ownShareOf(t);

    return EmberPage(
      ground: false,
      glow: false,
      child: Container(
        key: const Key('transactionDetailCard'),
        decoration: glassDecoration(base: Ember.surfaceSunken),
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 10),
            // The card's own header: what it was, what it came to, and the
            // one action that opens the form.
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 12, 10),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.description.isEmpty
                            ? (mainCat != null
                                ? app.categoryDisplayName(mainCat.id,
                                    fallback: mainCat.name)
                                : t.type)
                            : t.description,
                        style: const TextStyle(
                            color: Ember.text,
                            fontSize: 17,
                            fontWeight: FontWeight.w800),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        signedAmount(t.amount, currency, isIncome ? '+' : '-'),
                        style: TextStyle(
                            color: isIncome ? Ember.income : Ember.text,
                            fontSize: 22,
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                EmberPill(
                  key: const Key('transactionDetailEdit'),
                  label: l10n.detail_edit,
                  icon: Icons.edit_outlined,
                  accent: Ember.accent,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(ExpensySlideUpRoute(
                        builder: (_) => AddTransactionScreen(existing: t)));
                  },
                ),
              ]),
            ),
            const SizedBox(height: 4),
            // What the entry says, one row per fact.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: EmberGroup(children: [
                if (acc != null)
                  EmberRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: l10n.detail_account,
                    value: acc.name,
                    accent: Ember.accent,
                  ),
                if (mainCat != null)
                  EmberRow(
                    icon: Icons.sell_outlined,
                    label: l10n.detail_category,
                    value: app.categoryDisplayName(mainCat.id,
                        fallback: mainCat.name),
                    accent: Ember.accent,
                  ),
                EmberRow(
                  icon: Icons.event_outlined,
                  label: l10n.detail_date,
                  // The value column is narrow: the short month keeps the day
                  // and the time on one line, as the ledger row does.
                  value: AppDate(hasRecordedTime(t.date)
                          ? 'd MMM yyyy · h:mm a'
                          : 'd MMM yyyy')
                      .format(t.date),
                  accent: Ember.accent,
                ),
                if (fees.isNotEmpty)
                  EmberRow(
                    icon: Icons.receipt_long_outlined,
                    label: l10n.detail_fee,
                    value: formatAmount(
                        feeTotal(fees),
                        fees.first.currency.isEmpty
                            ? currency
                            : fees.first.currency),
                    accent: Ember.accent,
                  ),
                if (t.note.trim().isNotEmpty)
                  EmberRow(
                    icon: Icons.sticky_note_2_outlined,
                    label: l10n.detail_note,
                    value: t.note.trim().replaceAll('\n', ' '),
                    accent: Ember.accent,
                  ),
              ]),
            ),
            // A bill's people read here, not only in the form: the card is
            // where he looks at the entry, so it is where their parts belong.
            if (lines.isNotEmpty) ...[
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  key: const Key('transactionDetailBill'),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    color: Ember.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Ember.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.bill_shares,
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      for (final s in lines)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [
                            Expanded(
                              child: Text(s.name,
                                  style: const TextStyle(
                                      color: Ember.text,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700)),
                            ),
                            Text(
                              s.isPaid
                                  ? l10n.bill_paid
                                  : (s.isOwed ? l10n.bill_owed : l10n.bill_loan),
                              style: const TextStyle(
                                  color: Ember.muted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 10),
                            Text(formatAmount(s.amount, currency),
                                style: TextStyle(
                                    color: s.isPaid ? Ember.income : Ember.accent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800)),
                          ]),
                        ),
                      Container(height: 1, color: Ember.line),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: Text(l10n.bill_yourShare,
                              style: const TextStyle(
                                  color: Ember.muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                        ),
                        Text(formatAmount(ownShare ?? t.amount, currency),
                            key: const Key('transactionDetailOwnShare'),
                            style: const TextStyle(
                                color: Ember.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w800)),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
          ]),
        ),
      ),
    );
  }
}
