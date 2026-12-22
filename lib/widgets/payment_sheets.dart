// lib/widgets/payment_sheets.dart
// note: Shared bottom sheets for instalment style payments (loans, plans,
// Paylater/Valu): a Pay/Skip confirmation with editable date and time, and
// an edit sheet for history rows with a Paid/Skipped switch and Delete.
import 'package:flutter/material.dart';
import 'motion.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/snackbar.dart';
import 'shared_widgets.dart';
import '../utils/numerals.dart';


/// Date and time pickers on one row pair. Calls [onChanged] with the result.
class DateTimeFields extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  const DateTimeFields({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget field(
        {required Key key,
        required IconData icon,
        required String label,
        required String text,
        required VoidCallback onTap}) {
      return Expanded(
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Ember.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Ember.lineStrong),
            ),
            child: Row(children: [
              Icon(icon, size: 18, color: Ember.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 10, color: Ember.muted)),
                    Text(text,
                        style: const TextStyle(
                            color: Ember.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );
    }

    return Row(children: [
      field(
        key: const Key('payDate'),
        icon: Icons.calendar_today_outlined,
        label: l10n.payConfirm_date,
        text: AppDate('d MMM yyyy').format(value),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (d != null) {
            onChanged(DateTime(d.year, d.month, d.day, value.hour, value.minute));
          }
        },
      ),
      const SizedBox(width: 10),
      field(
        key: const Key('payTime'),
        icon: Icons.schedule_outlined,
        label: l10n.payConfirm_time,
        text: AppDate('h:mm a').format(value),
        onTap: () async {
          final t = await showTimePicker(
              context: context, initialTime: TimeOfDay.fromDateTime(value));
          if (t != null) {
            onChanged(DateTime(
                value.year, value.month, value.day, t.hour, t.minute));
          }
        },
      ),
    ]);
  }
}

/// Asks the user to confirm a Pay or Skip, with an editable date and time.
/// Returns the chosen moment, or null when cancelled.
/// The one line a pay/skip sheet shows above its fields: what is being paid
/// and how much. Built here, once, so the sheets cannot drift apart as call
/// sites change; a variable-amount plan says so instead of showing 0.00.
String paymentSummaryLine(
  String name,
  double amount,
  String currency,
  String variesLabel,
) =>
    amount <= 0
        ? '$name · $variesLabel'
        : '$name · ${formatAmount(amount, currency)}';

/// Mutable account / "no transaction" choice a pay sheet fills in.
class PayChoice {
  String? accountId;
  bool noTx = false;
  PayChoice(this.accountId);
}

Future<DateTime?> showPaymentConfirmSheet(
  BuildContext context, {
  required bool skip,
  required String summary,
  DateTime? initial,
  PayChoice? choice,
}) async {
  final r = await showModalBottomSheet<PaymentConfirmResult>(
 sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PaymentConfirmSheet(
        skip: skip,
        summary: summary,
        initial: initial ?? DateTime.now(),
        choice: choice),
  );
  return r?.at;
}

class PaymentConfirmResult {
  final DateTime at;
  final double? amount;
  const PaymentConfirmResult(this.at, this.amount);
}

/// Confirm sheet with an editable amount, for variable-amount recurring items
/// and income deposits. [amount] 0 means "type it now" (required).
Future<PaymentConfirmResult?> showAmountConfirmSheet(
  BuildContext context, {
  required String summary,
  required double amount,
  required String currency,
  bool deposit = false,
  DateTime? initial,
  PayChoice? choice,
}) {
  return showModalBottomSheet<PaymentConfirmResult>(
 sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PaymentConfirmSheet(
        skip: false,
        summary: summary,
        initial: initial ?? DateTime.now(),
        askAmount: true,
        amount: amount,
        currency: currency,
        deposit: deposit,
        choice: choice),
  );
}

class _PaymentConfirmSheet extends StatefulWidget {
  final bool skip;
  final String summary;
  final DateTime initial;
  final bool askAmount;
  final double amount;
  final String currency;
  final bool deposit;
  final PayChoice? choice;
  const _PaymentConfirmSheet(
      {required this.skip,
      required this.summary,
      required this.initial,
      this.askAmount = false,
      this.amount = 0,
      this.currency = '',
      this.deposit = false,
      this.choice});

  @override
  State<_PaymentConfirmSheet> createState() => _PaymentConfirmSheetState();
}

class _PaymentConfirmSheetState extends State<_PaymentConfirmSheet> {
  late DateTime _at = widget.initial;
  late final TextEditingController _amtCtrl = TextEditingController(
      text: widget.amount > 0 ? widget.amount.toStringAsFixed(2) : '');

  @override
  void dispose() {
    _amtCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.skip ? Ember.warn : Ember.accent;
    // The line the caller built is "what · how much". The amount is this
    // sheet's answer, so it leads as a figure and the name sits under it.
    final parts = widget.summary.split(' · ');
    final subject = parts.first;
    final figure = parts.length > 1 ? parts.sublist(1).join(' · ') : null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.skip
                  ? l10n.payConfirm_skipTitle
                  : (widget.deposit
                      ? l10n.payConfirm_confirmDeposit
                      : l10n.payConfirm_payTitle),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: Ember.muted),
            ),
            if (figure != null) ...[
              const SizedBox(height: 8),
              Center(
                child: EmberMoney(
                  figure,
                  key: const Key('payConfirmFigure'),
                  size: 28,
                  weight: FontWeight.w900,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(subject,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12.5, color: Ember.muted)),
            ] else ...[
              const SizedBox(height: 8),
              Text(widget.summary,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: Ember.text)),
            ],
            if (widget.skip) ...[
              const SizedBox(height: 4),
              Text(l10n.payConfirm_skipNote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Ember.faint)),
            ],
            const SizedBox(height: 16),
            if (widget.askAmount) ...[
              TextField(
                key: const Key('confirmAmount'),
                controller: _amtCtrl,
                autofocus: widget.amount <= 0,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: const [ThousandsFormatter()],
                decoration: InputDecoration(
                  labelText: widget.deposit
                      ? l10n.payConfirm_amountReceived
                      : l10n.payConfirm_amount,
                  suffixText: widget.currency,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
            ],
            if (!widget.skip)
              DateTimeFields(
                  value: _at, onChanged: (v) => setState(() => _at = v)),
            if (!widget.skip && widget.choice != null) ...[
              const SizedBox(height: 10),
              PaymentAccountSelector(
                accounts: context.read<AppProvider>().spendableAccounts,
                selectedId: widget.choice!.accountId,
                noTransaction: widget.choice!.noTx,
                onAccount: (id) =>
                    setState(() => widget.choice!.accountId = id),
                onNoTransaction: (v) =>
                    setState(() => widget.choice!.noTx = v),
              ),
            ],
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46)),
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.recurring_cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const Key('payConfirmBtn'),
                  style: FilledButton.styleFrom(
                      backgroundColor: color,
                      minimumSize: const Size.fromHeight(46)),
                  onPressed: widget.askAmount &&
                          (parseAmountText(_amtCtrl.text) ?? 0) <= 0
                      ? null
                      : () => Navigator.pop(
                          context,
                          PaymentConfirmResult(
                              _at,
                              widget.askAmount
                                  ? parseAmountText(_amtCtrl.text)
                                  : null)),
                  child: Text(widget.skip ? l10n.recurring_skip : l10n.recurring_pay),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Edit sheet for a recurring/instalment history row (paid or skipped).
Future<void> showRecurringHistoryEditSheet(
    BuildContext context, RecurringHistoryEntry entry) {
  return showModalBottomSheet<void>(
 sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _HistoryEditSheet(entry: entry),
  );
}

class _HistoryEditSheet extends StatefulWidget {
  final RecurringHistoryEntry entry;
  const _HistoryEditSheet({required this.entry});

  @override
  State<_HistoryEditSheet> createState() => _HistoryEditSheetState();
}

class _HistoryEditSheetState extends State<_HistoryEditSheet> {
  late bool _paid = widget.entry.action == 'paid';
  late DateTime _at = widget.entry.date;
  bool _removeExpense = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.read<AppProvider>();
    final e = widget.entry;
    final wasPaid = e.action == 'paid';
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.payEdit_title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            EmberMoney(formatAmount(e.amount, e.currency),
                textAlign: TextAlign.center,
                size: 13,
                color: cs.onSurface.withValues(alpha: 0.65)),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              key: const Key('historyStatus'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: Text(l10n.recurring_pay)),
                ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.skip_next_rounded, size: 16),
                    label: Text(l10n.recurring_skip)),
              ],
              selected: {_paid},
              onSelectionChanged: (s) => setState(() => _paid = s.first),
            ),
            const SizedBox(height: 14),
            DateTimeFields(value: _at, onChanged: (v) => setState(() => _at = v)),
            const SizedBox(height: 18),
            FilledButton(
              key: const Key('historySave'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              onPressed: () async {
                final nav = Navigator.of(context);
                await app.editRecurringHistory(e, paid: _paid, date: _at);
                nav.pop();
              },
              child: Text(l10n.payEdit_save),
            ),
            const SizedBox(height: 10),
            if (wasPaid)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _removeExpense,
                onChanged: (v) => setState(() => _removeExpense = v ?? true),
                title: Text(l10n.payEdit_alsoRemoveExpense,
                    style: const TextStyle(fontSize: 12)),
              ),
            OutlinedButton.icon(
              key: const Key('historyDelete'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kDangerColor,
                minimumSize: const Size.fromHeight(46),
                side: BorderSide(color: kDangerColor.withValues(alpha: 0.5)),
              ),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(l10n.payEdit_delete),
              onPressed: () async {
                final nav = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                await app.deleteRecurringHistoryEntry(e,
                    removeTransaction: wasPaid && _removeExpense);
                nav.pop();
                messenger.showSnackBar(
                    SnackBar(content: Text(l10n.payEdit_deleted)));
              },
            ),
          ],
        ),
      ),
    );
  }
}


/// Pay flow for one recurring item. Variable-amount items (amount 0) and
/// income items (deposits) ask for the real amount first; everything else
/// keeps the date/time confirmation. Returns true when a payment was made.
Future<bool> payRecurringWithConfirm(
    BuildContext context, AppProvider app, RecurringPayment r) async {
  final cur = app.accountById(r.accountId)?.currency ?? app.settings.currency;
  final summary = '${r.name} · ${formatAmount(r.amount, cur)}';
  DateTime? at;
  double? amount;
  final choice = r.isTransfer || r.paymentType == 'income'
      ? null
      : PayChoice(r.accountId);
  if (r.amount <= 0 || r.paymentType == 'income') {
    final res = await showAmountConfirmSheet(context,
        summary: r.amount <= 0 ? r.name : summary,
        amount: r.amount,
        currency: cur,
        deposit: r.paymentType == 'income',
        choice: choice);
    at = res?.at;
    amount = res?.amount;
  } else {
    at = await showPaymentConfirmSheet(context,
        skip: false, summary: summary, choice: choice);
  }
  if (at == null || !context.mounted) return false;
  try {
    await app.markRecurringPaid(r,
        paidAt: at,
        amount: amount,
        accountId: choice?.accountId,
        noTransaction: choice?.noTx ?? false);
    return true;
  } on RatesUnavailableException catch (e) {
    if (context.mounted) showAppSnackbar(context, e.message);
    return false;
  }
}
