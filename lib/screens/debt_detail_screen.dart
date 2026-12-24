// note: A debt opens as a full screen, not a sheet: what the debt is, what is
// still open and its notes at the top, and underneath every payment recorded
// against it, drawn with the app's one transaction row.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/record_time.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/transactions/transaction_row.dart';
import 'lended_person_screen.dart';
import '../utils/numerals.dart';

class DebtDetailScreen extends StatelessWidget {
  final LendedMoney entry;
  const DebtDetailScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final live = app.lended.firstWhere((x) => x.id == entry.id,
        orElse: () => entry);
    final person = app.personById(live.personId);
    final isLent = live.type == 'lent';
    final color = isLent ? kSuccessColor : kDangerColor;
    final currency = app.lendedCurrency(live);
    String fmt(double v) => formatAmount(v, currency);
    final payments = app.paymentsFor(live.id);

    return Scaffold(
      body: EmberPage(
        screenId: 'debts',
        child: Column(children: [
          EmberHeader(
            title: person?.name ??
                (isLent ? l10n.lended_person_lent : l10n.lended_person_borrowed),
            onBack: () => Navigator.maybePop(context),
            trailing: person == null
                ? null
                : IconButton(
                    tooltip: l10n.recurring_edit,
                    icon: const Icon(Icons.edit_outlined, color: Ember.text),
                    // The record on screen, not the person it belongs to:
                    // inside a folder this opened the folder's editor.
                    onPressed: () => LendedPersonScreen.openEntrySheet(
                        context, person,
                        existing: live),
                  ),
          ),
          Expanded(
            child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // ── The debt itself ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              // The colour sits behind the figure and fades into the page's
              // own surface, instead of filling the block as a saturated slab.
              gradient: RadialGradient(
                center: const Alignment(-0.7, -1.0),
                radius: 1.5,
                colors: [color.withValues(alpha: 0.32), Ember.surface],
              ),
              border: Border.all(color: Ember.lineStrong),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(
                      isLent
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: color,
                      size: 20),
                  const SizedBox(width: 8),
                  Text(
                    (isLent ? l10n.lended_person_lent : l10n.lended_person_borrowed)
                        .toUpperCase(),
                    style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                        color: color),
                  ),
                  const Spacer(),
                  Text(dateWithOptionalTime(live.date),
                      style: const TextStyle(
                          fontSize: 11, color: Ember.muted)),
                ]),
                const SizedBox(height: 12),
                EmberMoney(
                fmt(live.amount),
                size: 28,
                weight: FontWeight.w900,
                color: Ember.text,
              ),
                const SizedBox(height: 12),
                Row(children: [
                  _Figure(
                      label: l10n.loans_paid, value: fmt(live.paidAmount)),
                  const SizedBox(width: 24),
                  _Figure(
                      label: l10n.insights_outstanding,
                      value: fmt(live.outstanding)),
                  if (live.dueDate != null) ...[
                    const SizedBox(width: 24),
                    _Figure(
                        label: l10n.debt_due,
                        value: AppDate('d MMM').format(live.dueDate!)),
                  ],
                ]),
              ],
            ),
          ),

          if (live.notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionLabel(text: l10n.recurring_notes),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Ember.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Ember.line),
              ),
              child: Text(live.notes,
                  style: const TextStyle(
                      fontSize: 13, height: 1.4, color: Ember.text)),
            ),
          ],

          const SizedBox(height: 16),
          Row(children: [
            _SectionLabel(
                text:
                    '${l10n.recurring_payments} (${Numerals.count(payments.length)})'),
            const Spacer(),
            if (person != null)
              TextButton.icon(
                key: const Key('debtRecordPayment'),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.lended_payment_record),
                onPressed: () => openDebtPaymentSheet(context, live),
              ),
          ]),

          // ── The payments, in the app's one transaction row ────────────
          if (payments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(l10n.loans_noPayments,
                  style: const TextStyle(
                      fontSize: 12.5, color: Ember.faint)),
            )
          else
            for (final p in payments)
              TransactionRow(
                key: Key('debtPayment_${p.id}'),
                data: TransactionRowData(
                  title: p.notes.isNotEmpty
                      ? p.notes
                      : l10n.debt_payment,
                  timeText: AppDate('d MMM · h:mm a').format(p.date),
                  amountText: fmt(p.amount),
                  isIncome: false,
                  isExpense: true,
                  accountLabel:
                      app.accountById(p.accountId ?? live.accountId ?? '')?.name ??
                          '',
                  chips: [
                    if (app.accountById(p.accountId ?? live.accountId ?? '') !=
                        null)
                      TintedPill(
                        label: app
                            .accountById(p.accountId ?? live.accountId!)!
                            .name,
                        color: Color(app
                            .accountById(p.accountId ?? live.accountId!)!
                            .colorValue),
                      )
                    else
                      TintedPill(
                          label: l10n.gam3ya_noAccount, color: cs.outline),
                    if (p.noTransaction)
                      FeeTab(label: l10n.debt_noTransaction),
                  ],
                  hasNote: p.notes.isNotEmpty,
                ),
                onTap: () => _showPayment(context, app, live, p, fmt),
                onLongPress: () => _showPayment(context, app, live, p, fmt),
              ),

          const SizedBox(height: 20),
          TextButton.icon(
            key: const Key('debtOpenPerson'),
            icon: const Icon(Icons.person_outline_rounded, size: 18),
            label: Text(person == null
                ? l10n.lended_addPerson
                : l10n.debt_allWith(person.name)),
            onPressed: person == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => LendedPersonScreen(person: person))),
          ),
            ],
          ),
        ),
        ],
        ),
      ),
    );
  }

  /// One payment, in full, on the same glass sheet as every other window in
  /// this family: the facts are rows with their icons, the sheet clears the
  /// gesture bar, and the action is the one dark button.
  ///
  /// The edit control is not here in this pass. It used to open the *debt's*
  /// editor - the record under the payment, not the payment - so a save wrote
  /// to the wrong record. Editing a payment moves a debt's paid amount and can
  /// move an account, so it needs its own editor rather than a retarget of
  /// this one; until that lands the sheet shows the payment and nothing it
  /// cannot change.
  void _showPayment(BuildContext context, AppProvider app, LendedMoney live,
      LendedPayment p, String Function(double) fmt) {
    showGlassSheet<void>(
      context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        final acc = app.accountById(p.accountId ?? live.accountId ?? '');
        return SheetShell(
          showHandle: true,
          title: l10n.debt_payment,
          maxHeightFactor: 0.6,
          children: [
            EmberGroup(children: [
              EmberRow(
                icon: Icons.payments_outlined,
                label: l10n.lended_payment_amount,
                value: fmt(p.amount),
                accent: Ember.accent,
              ),
              EmberRow(
                icon: Icons.event_outlined,
                label: l10n.lended_payment_date,
                value: dateWithOptionalTime(p.date, datePattern: 'd MMM yyyy'),
                accent: Ember.accent,
              ),
              EmberRow(
                icon: Icons.account_balance_wallet_outlined,
                label: l10n.bulkEdit_account,
                value: acc?.name ?? l10n.common_none,
                accent: Ember.accent,
              ),
              EmberRow(
                icon: Icons.swap_horiz_rounded,
                label: l10n.debt_movedMoney,
                value: p.noTransaction
                    ? l10n.common_none
                    : (acc?.name ?? l10n.common_none),
                accent: Ember.accent,
              ),
              if (p.notes.isNotEmpty)
                EmberRow(
                  icon: Icons.sticky_note_2_outlined,
                  label: l10n.recurring_notes,
                  value: p.notes,
                  accent: Ember.accent,
                ),
            ]),
            const SizedBox(height: 16),
            EmberSaveButton(
              key: const Key('debtPaymentClose'),
              // A sheet that changes nothing closes; it does not save, and it
              // does not wear the record's coral edge.
              label: l10n.common_close,
              color: Ember.muted,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final String value;
  const _Figure({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Ember.muted)),
      Text(value,
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w800, color: Ember.text)),
    ]);
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8, start: 2),
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
    );
  }
}
