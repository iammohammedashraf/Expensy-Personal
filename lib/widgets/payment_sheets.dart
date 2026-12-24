// lib/widgets/payment_sheets.dart
// note: Shared bottom sheets for instalment style payments (loans, plans,
// Paylater/Valu): a Pay/Skip confirmation with editable date and time, and
// an edit sheet for history rows with a Paid/Skipped switch and Delete.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import 'entry_card.dart';
import 'entry_fee_sheet.dart';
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
    // The two fields carry the interface language, like every other date and
    // time on a card: a bare formatter gave "Dec 2026 20" and "AM 9:30" on an
    // Arabic screen.
    final localeName = Localizations.localeOf(context).languageCode;
    final material = MaterialLocalizations.of(context);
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
        text: AppDate('d MMM yyyy', localeName).format(value),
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
        text: material.formatTimeOfDay(TimeOfDay.fromDateTime(value),
            alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context)),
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

Future<PaymentConfirmResult?> showPaymentConfirmSheet(
  BuildContext context, {
  required bool skip,
  required String summary,
  DateTime? initial,
  PayChoice? choice,
}) {
  return showGlassSheet<PaymentConfirmResult>(
    context,
    builder: (_) => _PaymentConfirmSheet(
        skip: skip,
        summary: summary,
        initial: initial ?? DateTime.now(),
        choice: choice),
  );
}

class PaymentConfirmResult {
  final DateTime at;
  final double? amount;

  /// The extra fee as typed, and the account that pays it. Both travel with
  /// the confirmation: a fee the sheet showed and the write then ignored is
  /// exactly the silent drop this type exists to stop.
  final double feeAmount;
  final String? feeAccountId;

  const PaymentConfirmResult(this.at, this.amount,
      {this.feeAmount = 0, this.feeAccountId});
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
  return showGlassSheet<PaymentConfirmResult>(
    context,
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

  /// The fee as the sheet keeps it, and where it is charged. Empty means none.
  String _feeText = '';
  String _feeTarget = 'same';
  String? _feeOtherId;
  late final TextEditingController _amtCtrl = TextEditingController(
      text: widget.amount > 0 ? widget.amount.toStringAsFixed(2) : '');

  @override
  void dispose() {
    _amtCtrl.dispose();
    super.dispose();
  }

  Future<void> _openFeeSheet(BuildContext context, String currencyLabel) async {
    final app = context.read<AppProvider>();
    final chosen = widget.choice?.accountId;
    final feeDefault = feeAccountDefault(
      accounts: app.spendableAccounts,
      currencyCode: widget.currency.isEmpty
          ? app.settings.currency
          : widget.currency,
      sameAccountCurrency:
          app.accountById(app.balanceAccountIdFor(chosen ?? ''))?.currency,
    );
    final res = await showEntryFeeSheet(
      context,
      amountText: _feeText,
      target: _feeTarget == 'same' && feeDefault.target == 'other'
          ? 'other'
          : _feeTarget,
      otherId: _feeOtherId ?? feeDefault.otherId,
      currency: currencyLabel,
      currencyCode:
          widget.currency.isEmpty ? app.settings.currency : widget.currency,
      sameAccountName: chosen == null
          ? currencyLabel
          : (app.accountById(chosen)?.name ?? currencyLabel),
      accounts: app.spendableAccounts,
    );
    if (res == null) return;
    setState(() {
      _feeText = res.amountText;
      _feeTarget = res.target;
      _feeOtherId = res.otherId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = widget.skip ? Ember.warn : Ember.accent;
    // The line the caller built is "what · how much". The amount is this
    // sheet's answer, so it leads as a figure and the name sits under it.
    final parts = widget.summary.split(' · ');
    final subject = parts.first;
    // On an Arabic screen the currency is جنيه مصري, never the code: the
    // caller built the line with the code, so it is swapped here.
    final currencyLabel = emberCurrencyLabel(
        widget.currency, Localizations.localeOf(context).languageCode);
    final figure = parts.length > 1
        ? parts.sublist(1).join(' · ').replaceAll(widget.currency, currencyLabel)
        : null;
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
                  suffixText: currencyLabel,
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
                onNoTransaction: (v) => setState(() {
                  widget.choice!.noTx = v;
                  // A payment that posts nothing has no account to charge, so
                  // the fee is cleared with it rather than kept and dropped.
                  if (v) {
                    _feeText = '';
                    _feeTarget = 'same';
                    _feeOtherId = null;
                  }
                }),
              ),
            ],
            if (!widget.skip &&
                (widget.choice == null || !widget.choice!.noTx)) ...[
              const SizedBox(height: 10),
              Builder(builder: (ctx) {
                final code = widget.currency.isEmpty
                    ? context.read<AppProvider>().settings.currency
                    : widget.currency;
                final feeDefault = feeAccountDefault(
                  accounts: context.read<AppProvider>().spendableAccounts,
                  currencyCode: code,
                  sameAccountCurrency: context
                      .read<AppProvider>()
                      .accountById(context.read<AppProvider>().balanceAccountIdFor(
                          widget.choice?.accountId ?? ''))
                      ?.currency,
                );
                return EntryFeeChip(
                  key: const Key('payConfirmFee'),
                  amountText: _feeText,
                  currency: currencyLabel,
                  accent: color,
                  available: feeDefault.available,
                  onUnavailable: () => showAppSnackbar(
                      ctx, l10n.entry_fee_noSameCurrencyAccount),
                  onTap: () => _openFeeSheet(context, currencyLabel),
                );
              }),
            ],
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      // The same height as the action beside it: 46 next to 56
                      // left Cancel five points short at top and bottom.
                      minimumSize: const Size.fromHeight(56)),
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.recurring_cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                // The same action as every other form: solid dark, the
                // record's colour on its edge, a light label. It used to be a
                // slab of the payment's own colour.
                child: EmberSaveButton(
                  key: const Key('payConfirmBtn'),
                  color: color,
                  onPressed: widget.askAmount &&
                          (parseAmountText(_amtCtrl.text) ?? 0) <= 0
                      ? null
                      : () => Navigator.pop(
                          context,
                          PaymentConfirmResult(
                              _at,
                              widget.askAmount
                                  ? parseAmountText(_amtCtrl.text)
                                  : null,
                              // The amount is the amount whichever account
                              // pays it; the target only decides which one.
                              feeAmount: parseAmountText(_feeText) ?? 0,
                              feeAccountId: _feeTarget == 'other'
                                  ? _feeOtherId
                                  : widget.choice?.accountId)),
                  label: widget.skip
                      ? l10n.recurring_skip
                      : l10n.recurring_pay,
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
  return showGlassSheet<void>(
    context,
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

  /// The fee on a row being turned from skipped into paid. That is the only
  /// case this editor creates a transaction, so it is the only case a fee can
  /// be carried: a row that was already paid has nothing here to attach it to.
  String _feeText = '';
  String _feeTarget = 'same';
  String? _feeOtherId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    final e = widget.entry;
    final wasPaid = e.action == 'paid';
    final color = _paid ? Ember.ok : Ember.warn;
    final localeName = Localizations.localeOf(context).languageCode;

    return EntryCard(
      title: l10n.payEdit_title,
      titleAction: IconButton(
        key: const Key('historyDelete'),
        icon: const Icon(Icons.delete_outline, color: Ember.danger),
        onPressed: () async {
          final nav = Navigator.of(context);
          final messenger = ScaffoldMessenger.of(context);
          await app.deleteRecurringHistoryEntry(e,
              removeTransaction: wasPaid && _removeExpense);
          nav.pop();
          messenger.showSnackBar(SnackBar(content: Text(l10n.payEdit_deleted)));
        },
      ),
      hero: EntryAmountHero(
        // The figure only. The hero prints the currency as its badge, and a
        // formatted amount here read "500.00 EGP EGP" - the code in the text
        // and again in the badge.
        controller: TextEditingController(
            text: e.amount.toStringAsFixed(2)),
        currencyLabel: emberCurrencyLabel(e.currency, localeName),
        eyebrow: l10n.payConfirm_amount,
        accent: color,
        dotColor: color,
        onTapAmount: () {},
      ),
      underHero: [
        EntryPills(
          label: null,
          accent: color,
          options: [
            EntryPillOption(
              label: l10n.recurring_pay,
              icon: Icons.check_rounded,
              selected: _paid,
              color: Ember.ok,
              onTap: () => setState(() => _paid = true),
            ),
            EntryPillOption(
              label: l10n.recurring_skip,
              icon: Icons.skip_next_rounded,
              selected: !_paid,
              color: Ember.warn,
              onTap: () => setState(() => _paid = false),
            ),
          ],
        ),
      ],
      rows: [
        if (wasPaid)
          EmberRow(
            icon: Icons.receipt_long_outlined,
            label: l10n.payEdit_alsoRemoveExpense,
            labelMaxLines: 2,
            accent: color,
            trailing: Switch(
              value: _removeExpense,
              activeThumbColor: color,
              onChanged: (v) => setState(() => _removeExpense = v),
            ),
            onTap: () => setState(() => _removeExpense = !_removeExpense),
          ),
      ],
      extras: [
        DateTimeFields(
            value: _at, onChanged: (v) => setState(() => _at = v)),
        if (!wasPaid && _paid) ...[
          const SizedBox(height: 12),
          EntryFeeChip(
            key: const Key('historyFee'),
            amountText: _feeText,
            currency: emberCurrencyLabel(
                e.currency, Localizations.localeOf(context).languageCode),
            accent: color,
            onTap: () async {
              final rec =
                  app.recurring.where((x) => x.id == e.recurringId).firstOrNull;
              final account =
                  rec == null ? null : app.accountById(rec.accountId);
              final res = await showEntryFeeSheet(
                context,
                amountText: _feeText,
                target: _feeTarget,
                otherId: _feeOtherId,
                currency: emberCurrencyLabel(
                    e.currency, Localizations.localeOf(context).languageCode),
                currencyCode: e.currency,
                sameAccountName: account?.name ?? '',
                accounts: app.spendableAccounts,
              );
              if (res == null) return;
              setState(() {
                _feeText = res.amountText;
                _feeTarget = res.target;
                _feeOtherId = res.otherId;
              });
            },
          ),
        ],
      ],
      saveLabel: l10n.payEdit_save,
      saveKey: const Key('historySave'),
      saveColor: color,
      saveLabelColor: Colors.white,
      onSave: () async {
        final nav = Navigator.of(context);
        try {
          await app.editRecurringHistory(e,
              paid: _paid,
              date: _at,
              feeAmount: parseAmountText(_feeText) ?? 0,
              feeAccountId: _feeTarget == 'other' ? _feeOtherId : null);
        } on FeeCurrencyMismatchException catch (err) {
          if (context.mounted) showAppSnackbar(context, err.message);
          return;
        }
        nav.pop();
      },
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
  double fee = 0;
  String? feeAccountId;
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
    final res = await showPaymentConfirmSheet(context,
        skip: false, summary: summary, choice: choice);
    at = res?.at;
    fee = res?.feeAmount ?? 0;
    feeAccountId = res?.feeAccountId;
  }
  if (at == null || !context.mounted) return false;
  try {
    await app.markRecurringPaid(r,
        paidAt: at,
        amount: amount,
        accountId: choice?.accountId,
        noTransaction: choice?.noTx ?? false,
        feeAmount: fee,
        feeAccountId: feeAccountId);
    return true;
  } on RatesUnavailableException catch (e) {
    if (context.mounted) showAppSnackbar(context, e.message);
    return false;
  } on FeeWithoutTransactionException catch (e) {
    if (context.mounted) showAppSnackbar(context, e.message);
    return false;
  } on FeeCurrencyMismatchException catch (e) {
    if (context.mounted) showAppSnackbar(context, e.message);
    return false;
  }
}
