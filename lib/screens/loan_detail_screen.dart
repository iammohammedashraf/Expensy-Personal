import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import 'loans_screen.dart';
import '../utils/numerals.dart';

class LoanDetailScreen extends StatefulWidget {
  final Loan loan;
  const LoanDetailScreen({super.key, required this.loan});

  @override
  State<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends State<LoanDetailScreen> {
  late Loan _loan;

  @override
  void initState() {
    super.initState();
    _loan = widget.loan;
  }

  void _openLogPaymentSheet(BuildContext context, {LoanPayment? existing}) {
    showModalBottomSheet(
 sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      builder: (_) => _LogPaymentSheet(loan: _loan, existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    // Refresh local loan reference in case it was edited
    _loan = app.loans.firstWhere((l) => l.id == _loan.id, orElse: () => _loan);

    final payments = app.loanPaymentsFor(_loan.id);
    final totalPaid = app.loanTotalPaid(_loan);
    final remaining = app.loanRemaining(_loan);
    final progress = app.loanProgress(_loan);
    final cur = _loan.currency;

    final df = AppDate('MMM dd, yyyy');

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_loan.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              showModalBottomSheet(
 sheetAnimationStyle: kSheetMotion,
                context: context,
                isScrollControlled: true,
                builder: (_) => LoanSheet(existing: _loan),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  icon: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: cs.error.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.delete_outline_rounded,
                        color: cs.error, size: 26),
                  ),
                  title:
                      Text(l10n.loans_deleteLoan, textAlign: TextAlign.center),
                  content: Text(l10n.loans_confirmDeleteLoan,
                      textAlign: TextAlign.center),
                  actionsAlignment: MainAxisAlignment.center,
                  actions: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(46),
                              side: BorderSide(
                                  color: cs.outlineVariant
                                      .withValues(alpha: 0.6)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => Navigator.pop(c),
                            child: Text(l10n.shared_widgets_cancel),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: cs.error,
                              foregroundColor: cs.onError,
                              minimumSize: const Size.fromHeight(46),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () async {
                              Navigator.pop(c); // close dialog
                              Navigator.pop(context); // go back to loans screen
                              final undo =
                                  await app.deleteLoanWithUndo(_loan.id);
                              if (context.mounted) {
                                showAppSnackbar(
                                  context,
                                  l10n.common_itemDeleted(_loan.name),
                                  onUndo: undo,
                                );
                              }
                            },
                            child: Text(l10n.shared_widgets_delete_),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Summary Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.loans_remaining,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        if (_loan.isSettled)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: kSuccessColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              l10n.loans_settled.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: kSuccessColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatAmount(remaining, cur),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: remaining > 0 ? cs.primary : kSuccessColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${l10n.loans_paid}: ${formatAmount(totalPaid, cur)}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          Numerals.percent((progress * 100), decimals: 0),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressCard(
                      value: progress,
                      color: _loan.isSettled ? kSuccessColor : cs.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Loan Metadata Stats Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: DetailStatCell(l10n.loans_principal, formatAmount(_loan.principal, cur))),
                        Expanded(
                          child: DetailStatCell(
                            l10n.loans_interestRate,
                            _loan.interestRate != null && _loan.interestRate! > 0
                                ? Numerals.percent(_loan.interestRate!, decimals: 2)
                                : Numerals.percent(0),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(child: DetailStatCell(l10n.loans_duration, l10n.loans_durationMonths(_loan.durationMonths))),
                        Expanded(child: DetailStatCell(l10n.loans_totalPayable, formatAmount(_loan.totalPayable, cur))),
                      ],
                    ),
                    if (_loan.accountId != null) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        children: [
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_linkedAccount,
                              app.accountById(_loan.accountId!)?.name ?? l10n.recurring_deletedAccount,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_loan.notes.trim().isNotEmpty) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.loans_notes,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _loan.notes,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Payment History Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              children: [
                Text(
                  l10n.loans_paymentHistory,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface.withValues(alpha: 0.6),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Payment History List
          Expanded(
            child: payments.isEmpty
                ? Center(
                    child: Text(
                      l10n.loans_noPayments,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 110),
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final p = payments[index];
                      final acc = p.accountId != null ? app.accountById(p.accountId!) : null;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Dismissible(
                          key: Key(p.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: AlignmentDirectional.centerEnd,
                            padding: const EdgeInsetsDirectional.only(end: 20),
                            decoration: BoxDecoration(
                              color: kDangerColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (dir) async {
                            return await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                icon: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: cs.error.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.delete_outline_rounded,
                                      color: cs.error, size: 26),
                                ),
                                title: Text(l10n.loans_deletePayment,
                                    textAlign: TextAlign.center),
                                content: Text(l10n.loans_confirmDeletePayment,
                                    textAlign: TextAlign.center),
                                actionsAlignment: MainAxisAlignment.center,
                                actions: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize:
                                                const Size.fromHeight(46),
                                            side: BorderSide(
                                                color: cs.outlineVariant
                                                    .withValues(alpha: 0.6)),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14)),
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(c, false),
                                          child:
                                              Text(l10n.shared_widgets_cancel),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: cs.error,
                                            foregroundColor: cs.onError,
                                            minimumSize:
                                                const Size.fromHeight(46),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14)),
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(c, true),
                                          child:
                                              Text(l10n.shared_widgets_delete_),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (dir) async {
                            final undo = await app.deleteLoanPaymentWithUndo(p.id);
                            if (context.mounted) {
                              showAppSnackbar(
                                context,
                                l10n.loans_paymentDeleted,
                                onUndo: undo,
                              );
                            }
                          },
                          child: ListTile(
                            onTap: () => _openLogPaymentSheet(context, existing: p),
                            leading: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: (p.isSkipped ? const Color(0xFF785900) : cs.primary).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(p.isSkipped ? Icons.skip_next_rounded : Icons.payment,
                                  color: p.isSkipped ? const Color(0xFF785900) : cs.primary, size: 18),
                            ),
                            title: Text(
                              p.isSkipped
                                  ? l10n.recurring_paymentSkipped
                                  : formatAmount(p.amount, p.currency),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: p.isSkipped ? const Color(0xFF785900) : null),
                            ),
                            subtitle: Text(
                              [
                                df.format(p.date),
                                if (acc != null) acc.name,
                                if (p.notes.trim().isNotEmpty) p.notes
                              ].join('  ·  '),
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: !_loan.isSettled
          ? FintechExtendedFab(
              onPressed: () => _openLogPaymentSheet(context),
              icon: Icons.add_rounded,
              label: l10n.loans_logPayment,
            )
          : null,
    );
  }
}

class _LogPaymentSheet extends StatefulWidget {
  final Loan loan;
  final LoanPayment? existing;
  const _LogPaymentSheet({required this.loan, this.existing});

  @override
  State<_LogPaymentSheet> createState() => _LogPaymentSheetState();
}

class _LogPaymentSheetState extends State<_LogPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  late double _amount;
  String? _accountId;
  bool _noTx = false;
  String _notes = '';
  late DateTime _date;
  bool _skipped = false;
  late double _due;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _amount = e.amount;
      _accountId = e.accountId;
      _noTx = e.accountId == null && e.amount > 0;
      _notes = e.notes;
      _date = e.date;
      _skipped = e.isSkipped;
      final app0 = context.read<AppProvider>();
      final all = app0.loanPayments.where((x) => x.loanId == widget.loan.id).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      final idx = all.indexWhere((x) => x.id == e.id).clamp(0, widget.loan.durationMonths - 1);
      _due = widget.loan.paymentForMonth(idx);
      if (_skipped) _amount = _due;
      return;
    }
    final app = context.read<AppProvider>();
    final paidCount = app.loanPayments
        .where((p) => p.loanId == widget.loan.id)
        .length;
    final months = widget.loan.durationMonths;
    _amount = widget.loan
        .paymentForMonth(paidCount >= months ? months - 1 : paidCount);
    _due = _amount;
    _accountId = widget.loan.accountId;
    _date = DateTime.now();
  }

  /// Asks first and spells out what the payment will change before applying.
  Future<bool> _confirm(AppProvider app, AppLocalizations l10n) async {
    final currency = widget.loan.currency;
    final acc = _accountId != null ? app.accountById(_accountId!) : null;
    final paidSoFar = app.loanTotalPaid(widget.loan) -
        (_isEdit ? widget.existing!.amount : 0);
    var remaining = widget.loan.totalPayable - (paidSoFar + _amount);
    if (remaining < 0) remaining = 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          _isEdit
              ? l10n.loans_confirmEditPaymentTitle
              : l10n.loans_confirmPaymentTitle,
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              acc != null
                  ? l10n.loans_confirmPaymentCharge(
                      formatAmount(_amount, currency), acc.name)
                  : l10n.loans_confirmPaymentNoCharge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.loans_confirmPaymentRemaining(
                  formatAmount(remaining, currency)),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: Text(l10n.shared_widgets_cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(l10n.loans_logPayment),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;

    final accountsList = app.spendableAccounts;

    return Form(
      key: _formKey,
      child: SheetShell(
        showHandle: true,
        title: _isEdit ? l10n.loans_editPayment : l10n.loans_logPayment,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              SegmentedButton<bool>(
                key: const Key('loanPayStatus'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: Text(l10n.recurring_pay)),
                  ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.skip_next_rounded, size: 16),
                      label: Text(l10n.recurring_skip)),
                ],
                selected: {_skipped},
                onSelectionChanged: (v) => setState(() {
                  _skipped = v.first;
                  if (!_skipped && _amount <= 0) _amount = _due;
                }),
              ),
              const SizedBox(height: 16),

              // Amount Form Field
              if (!_skipped) ...[
              TextFormField(
                key: ValueKey('amt$_skipped'),
                initialValue: _amount.toStringAsFixed(2),
                decoration: InputDecoration(
                  labelText: l10n.loans_amount,
                  suffixText: widget.loan.currency,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: const [ThousandsFormatter()],
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.error_required;
                  }
                  final num = parseAmountText(val);
                  if (num == null || num <= 0) return l10n.common_invalid;
                  return null;
                },
                onChanged: (val) => setState(() => _amount = parseAmountText(val) ?? 0.0),
              ),
              const SizedBox(height: 16),

              // Account + no-transaction toggle
              PaymentAccountSelector(
                accounts: accountsList,
                selectedId: _accountId,
                noTransaction: _noTx,
                label: l10n.loans_account,
                onAccount: (id) => setState(() => _accountId = id),
                onNoTransaction: (v) => setState(() => _noTx = v),
              ),
              const SizedBox(height: 16),
              ],

              // Date & time (backdating allowed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(
                  AppDate('EEEE, d MMM yyyy').format(_date),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                trailing: TextButton.icon(
                  icon: const Icon(Icons.schedule_outlined, size: 18),
                  label: Text(AppDate('h:mm a').format(_date)),
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_date),
                    );
                    if (t != null) {
                      setState(() => _date = DateTime(_date.year, _date.month,
                          _date.day, t.hour, t.minute));
                    }
                  },
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _date = DateTime(picked.year, picked.month,
                        picked.day, _date.hour, _date.minute));
                  }
                },
              ),
              const SizedBox(height: 8),

              // Notes
              TextFormField(
                initialValue: _notes,
                decoration: InputDecoration(
                  labelText: l10n.loans_notes,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                maxLines: 2,
                onChanged: (val) => setState(() => _notes = val),
              ),
              const SizedBox(height: 20),

              // Log Button
              FilledButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  if (!_skipped && !await _confirm(app, l10n)) return;
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);

                  if (_isEdit) {
                    final e = widget.existing!;
                    try {
                      await app.updateLoanPayment(LoanPayment(
                        id: e.id,
                        loanId: e.loanId,
                        date: _date,
                        amount: _skipped ? 0.0 : _amount,
                        currency: widget.loan.currency,
                        accountId: (_skipped || _noTx) ? null : _accountId,
                        notes: _notes,
                      ));
                    } on LoanOverpaymentException catch (err) {
                      messenger.showSnackBar(
                          SnackBar(content: Text(err.message)));
                      return;
                    }
                    if (mounted) {
                      nav.pop();
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.loans_paymentUpdated)),
                      );
                    }
                  } else if (_skipped) {
                    await app.skipLoanInstallment(widget.loan,
                        date: _date,
                        notes: _notes.trim().isEmpty ? 'Skipped' : _notes);
                    if (mounted) {
                      nav.pop();
                      messenger.showSnackBar(SnackBar(
                          content: Text(l10n.loans_skippedInstallment)));
                    }
                  } else {
                    final msg = l10n.loans_loggedPayment(
                        formatAmount(_amount, widget.loan.currency));
                    try {
                      await app.payLoanInstallment(
                        widget.loan,
                        amount: _amount,
                        accountId: _accountId,
                        noTransaction: _noTx,
                        notes: _notes,
                        date: _date,
                      );
                    } on LoanOverpaymentException catch (err) {
                      messenger.showSnackBar(
                          SnackBar(content: Text(err.message)));
                      return;
                    }
                    if (mounted) {
                      nav.pop();
                      messenger.showSnackBar(
                        SnackBar(content: Text(msg)),
                      );
                    }
                  }
                },
                child: Text(_isEdit
                    ? l10n.loans_editPayment
                    : (_skipped ? l10n.recurring_skip : l10n.loans_logPayment)),
              ),
              if (_isEdit) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const Key('loanPayDelete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kDangerColor,
                    side: BorderSide(color: kDangerColor.withValues(alpha: 0.5)),
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.payEdit_delete),
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    await app.deleteLoanPayment(widget.existing!.id);
                    nav.pop();
                    messenger.showSnackBar(
                        SnackBar(content: Text(l10n.payEdit_deleted)));
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
