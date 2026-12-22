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
                    onPressed: () =>
                        LendedPersonScreen.editEntry(context, person),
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
              gradient: LinearGradient(
                // A light sweep, not a reading direction: physical in both languages.
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color.withValues(alpha: 0.85), color],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(
                      isLent
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: Colors.white,
                      size: 20),
                  const SizedBox(width: 8),
                  Text(
                    (isLent ? l10n.lended_person_lent : l10n.lended_person_borrowed)
                        .toUpperCase(),
                    style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.85)),
                  ),
                  const Spacer(),
                  Text(dateWithOptionalTime(live.date),
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.8))),
                ]),
                const SizedBox(height: 12),
                EmberMoney(
                fmt(live.amount),
                size: 28,
                weight: FontWeight.w900,
                color: Colors.white,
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
                color: cs.surfaceContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
              ),
              child: Text(live.notes,
                  style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: cs.onSurface.withValues(alpha: 0.8))),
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
                  style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onSurface.withValues(alpha: 0.5))),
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

  /// One payment, in full. Editing a payment changes a debt's paid amount and
  /// can move an account, so it goes through the entry sheet rather than being
  /// edited in place here.
  void _showPayment(BuildContext context, AppProvider app, LendedMoney live,
      LendedPayment p, String Function(double) fmt) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final l10n = AppLocalizations.of(ctx)!;
        final acc = app.accountById(p.accountId ?? live.accountId ?? '');
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.debt_payment,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                _DetailLine(
                    label: l10n.lended_payment_amount, value: fmt(p.amount)),
                _DetailLine(
                    label: l10n.lended_payment_date,
                    value: dateWithOptionalTime(p.date,
                        datePattern: 'd MMM yyyy')),
                _DetailLine(
                    label: l10n.bulkEdit_account,
                    value: acc?.name ?? l10n.common_none),
                _DetailLine(
                    label: l10n.debt_movedMoney,
                    value: p.noTransaction
                        ? l10n.common_none
                        : (acc?.name ?? l10n.common_none)),
                if (p.notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(p.notes,
                      style: TextStyle(
                          fontSize: 12.5,
                          color: cs.onSurface.withValues(alpha: 0.75))),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('debtPaymentEdit'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      final p = app.personById(live.personId);
                      if (p != null) {
                        LendedPersonScreen.openEntrySheet(context, p,
                            existing: live);
                      }
                    },
                    child: Text(l10n.lended_person_editRecord),
                  ),
                ),
              ],
            ),
          ),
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
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.75))),
      Text(value,
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
    ]);
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  const _DetailLine({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(
          child: Text(label,
              style: TextStyle(
                  fontSize: 13, color: cs.onSurface.withValues(alpha: 0.6))),
        ),
        Text(value,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
      ]),
    );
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
