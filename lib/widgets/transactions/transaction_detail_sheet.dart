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
import '../../utils/snackbar.dart';
import '../shared_widgets.dart';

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
    // A transfer is one movement stored as two linked rows. The card reads it
    // as the movement - where it left, where it arrived, the fee it carried -
    // and its delete removes the pair (the provider does that for a transfer),
    // so the card never has to name a single leg.
    final pair = t.isTransfer && (t.transferGroupId?.isNotEmpty ?? false)
        ? pairTransfers(app.transactions)[t.transferGroupId!]
        : null;
    final toAcc = pair == null
        ? null
        : app.accountById(pair.inn.paidViaAccountId ?? pair.inn.accountId);
    final transferFee = pair?.feeAmount ?? 0.0;
    final currency = t.currency.isNotEmpty
        ? t.currency
        : (acc?.currency ?? app.settings.currency);
    final cat = app.categoryById(t.categoryId);
    final mainCat = (cat != null && cat.isSubcategory)
        ? (app.categoryById(cat.parentId!) ?? cat)
        : cat;
    final isIncome = t.type == 'income';
    final isSplit = app.isTransactionSplit(t.id);
    // The card is called what the row is called. He ruled that an entry is
    // named by the category he filed it under, not by a description, a payee
    // or a note - and the row and the card that opens from it cannot disagree
    // about the name of the thing.
    final cardTitle = t.isCorrection
        ? l10n.correction_title
        : t.isTransfer
            ? l10n.transfer_transfer
            : isSplit
                ? l10n.chip_split
                : mainCat != null
                    ? app.categoryDisplayName(mainCat.id,
                        fallback: mainCat.name)
                    : (isIncome
                        ? l10n.transactions_income
                        : l10n.add_transaction_expense);
    // What the entry said in its own words. It is not the title any more, but
    // it is still the entry's content, so the card keeps it: the payee an
    // import brought in, the merchant he typed before the form stopped asking.
    // A transfer's "Transfer out" and a certificate's principal line are the
    // app's own words, not his, and the card already says both.
    final ownWords = t.description.trim();
    final showOwnWords = ownWords.isNotEmpty &&
        !t.isTransfer &&
        !t.isCorrection &&
        ownWords != cardTitle &&
        !ownWords.startsWith('Certificate Principal:');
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
                        // A correction is not an entry he wrote: it has no
                        // description of its own, and its system category is
                        // an internal name. The card names it the same way the
                        // row does.
                        cardTitle,
                        style: const TextStyle(
                            color: Ember.text,
                            fontSize: 17,
                            fontWeight: FontWeight.w800),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // His own words about the entry, under its name: inside
                      // the transaction, where he asked them to stay.
                      if (showOwnWords)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            ownWords,
                            style: const TextStyle(
                                color: Ember.muted, fontSize: 12.5),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        // A correction carries no sign, here or on its row:
                        // the figure is a size and the direction is a word.
                        t.isCorrection
                            ? formatAmount(t.amount, currency)
                            : signedAmount(
                                t.amount, currency, isIncome ? '+' : '-'),
                        style: TextStyle(
                            color: t.isCorrection
                                ? Ember.muted
                                : (t.isTransfer
                                    ? Ember.transfer
                                    : (isIncome ? Ember.income : Ember.text)),
                            fontSize: 22,
                            fontWeight: FontWeight.w800),
                      ),
                      // A transfer's two ends, in one faded tab blended from
                      // both accounts' colours with the arrow pointing at the
                      // one the money reached: the same tab its row draws, so
                      // the card and the row cannot disagree about the pair.
                      if (acc != null && toAcc != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: AccountBlendPill(
                            arrow: true,
                            accounts: [
                              BlendedAccount(acc.name,
                                  Color(acc.colorValue)),
                              BlendedAccount(toAcc.name,
                                  Color(toAcc.colorValue)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                // Delete sits alone at the top right: a quiet icon, an act
                // that is not quiet at all - it still names the entry and
                // still asks before it removes anything.
                IconButton(
                  key: const Key('transactionDetailDelete'),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 19, color: Ember.faint),
                  onPressed: () async {
                    // A transfer is named by its two ends, not by the leg the
                    // card was opened from.
                    if (!await showDeleteConfirm(
                      context,
                      cardTitle,
                      detail: (acc != null && toAcc != null)
                          ? AccountBlendPill(arrow: true, accounts: [
                              BlendedAccount(acc.name, Color(acc.colorValue)),
                              BlendedAccount(
                                  toAcc.name, Color(toAcc.colorValue)),
                            ])
                          : null,
                    )) {
                      return;
                    }
                    await app.deleteTransaction(t.id);
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
              ]),
            ),
            const SizedBox(height: 4),
            // What the entry says, one row per fact.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: EmberGroup(children: [
                // A transfer's account row would only repeat the tab under
                // the title, so the card drops it and keeps the tab.
                if (acc != null && toAcc == null)
                  EmberRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: l10n.detail_account,
                    value: acc.name,
                    accent: Ember.accent,
                  ),
                // The card's own name IS the category, so a category row
                // here would print it twice. It stays only where it adds
                // something the name does not: the transfer's locked category
                // (which the app owns and he cannot change) and a correction's
                // direction word.
                if (mainCat != null && (t.isTransfer || t.isCorrection))
                  EmberRow(
                    // The transfer category is the app's own and cannot be
                    // swapped for another, so the card says so with the same
                    // lock the entry form shows.
                    icon: t.isTransfer
                        ? Icons.lock_outline_rounded
                        : Icons.sell_outlined,
                    label: l10n.detail_category,
                    // The direction is the only thing a correction was filed
                    // under, and it is a word in his language, not the
                    // system category's internal name.
                    value: t.isCorrection
                        ? (t.isCorrectionDeposit
                            ? l10n.correction_deposit
                            : l10n.correction_withdrawal)
                        : app.categoryDisplayName(mainCat.id,
                            fallback: mainCat.name),
                    // The transfer category is named in full, on two lines if
                    // it needs them: a locked category whose name is cut to
                    // "Transfers between a..." tells him nothing.
                    valueMaxLines: t.isTransfer ? 2 : 1,
                    accent: Ember.accent,
                  ),
                EmberRow(
                  icon: Icons.event_outlined,
                  label: l10n.detail_date,
                  // One date shape across the build: the same short day and
                  // month the card and the ledger rows use.
                  value: hasRecordedTime(t.date)
                      ? emberDateTimeShort(t.date,
                          Localizations.localeOf(context).languageCode)
                      : emberDateOnlyShort(t.date,
                          Localizations.localeOf(context).languageCode),
                  accent: Ember.accent,
                ),
                if (fees.isNotEmpty || transferFee > 0)
                  EmberRow(
                    icon: Icons.receipt_long_outlined,
                    label: l10n.detail_fee,
                    value: formatAmount(
                        fees.isNotEmpty ? feeTotal(fees) : transferFee,
                        fees.isEmpty || fees.first.currency.isEmpty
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
                            EmberMoney(formatAmount(s.amount, currency),
                                color: s.isPaid ? Ember.income : Ember.accent,
                                size: 13,
                                weight: FontWeight.w800),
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
                        EmberMoney(formatAmount(ownShare ?? t.amount, currency),
                            key: const Key('transactionDetailOwnShare'),
                            color: Ember.text,
                            size: 14,
                            weight: FontWeight.w800),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            // The card's actions. The things he does to an entry sit
            // together here; the one that destroys it sits apart, below a
            // line, and asks first.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!t.settled)
                    EmberPill(
                      key: const Key('transactionDetailPay'),
                      label: isIncome ? l10n.upcoming_deposit : l10n.upcoming_pay,
                      icon: isIncome
                          ? Icons.south_west_rounded
                          : Icons.check_circle_outline_rounded,
                      accent: isIncome ? Ember.income : Ember.accent,
                      onTap: () async {
                        // Paying moves the date and settles the entry; the
                        // charges under it are not part of that, so they are
                        // handed back untouched rather than deleted and
                        // rebuilt from the nothing this call has to give.
                        await app.updateTransaction(
                            t.copyWith(date: DateTime.now(), settled: true), t,
                            keepCharges: true);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  // A correction is read-only. Editing its amount would have to
                  // move the balance again, and editing its category could turn
                  // it into the income or expense row it must never be. To
                  // change it he makes another balance edit, which posts its
                  // own correction and leaves the history honest.
                  if (!t.isCorrection)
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
                  if (!t.isTransfer && !t.isCorrection)
                    EmberPill(
                      key: const Key('transactionDetailSaveTemplate'),
                      label: l10n.presets_saveAsTemplate,
                      icon: Icons.bolt_rounded,
                      accent: Ember.accent,
                      plain: true,
                      onTap: () async {
                        await app.addPresetFromTransaction(t);
                        if (context.mounted) {
                          showAppSnackbar(context, l10n.presets_presetAdded);
                        }
                      },
                    ),
                  if (!t.isTransfer && !t.isCorrection)
                    EmberPill(
                      key: const Key('transactionDetailDuplicate'),
                      label: l10n.detail_duplicate,
                      icon: Icons.copy_rounded,
                      accent: Ember.accent,
                      plain: true,
                      onTap: () async {
                        // A copy carries everything the entry holds, because
                        // a copy that lost the split or the bill would
                        // misstate money. The two it does not carry: the
                        // repeat rule (a second series is not what a copy
                        // means) and a settled link on a bill line (that
                        // money is already someone's record, not the copy's).
                        final copyId = app.newId();
                        final copy = AppTransaction(
                          id: copyId,
                          type: t.type,
                          amount: t.amount,
                          description: t.description,
                          accountId: t.accountId,
                          categoryId: t.categoryId,
                          date: t.date,
                          note: t.note,
                          currency: t.currency,
                          settled: t.settled,
                        );
                        final splits = app.getSplits(t.id);
                        final lines = app.billSharesFor(t.id);
                        await app.addTransaction(
                          copy,
                          splits: splits.isEmpty
                              ? null
                              : splits
                                  .map((sp) => TransactionSplit(
                                        id: app.newId(),
                                        transactionId: copyId,
                                        categoryId: sp.categoryId,
                                        amount: sp.amount,
                                        note: sp.note,
                                      ))
                                  .toList(),
                          shares: lines.isEmpty
                              ? null
                              : lines
                                  .map((b) => BillShare(
                                        id: app.newId(),
                                        transactionId: copyId,
                                        personId: b.personId,
                                        name: b.name,
                                        amount: b.amount,
                                        kind: b.kind,
                                        accountId: b.accountId,
                                        dueDate: b.dueDate,
                                        createdAt:
                                            DateTime.now().toIso8601String(),
                                      ))
                                  .toList(),
                        );
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ]),
        ),
      ),
    );
  }
}
