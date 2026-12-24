import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/flash_on_target.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/shared_widgets.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import 'loans_screen.dart';
import '../utils/numerals.dart';
import '../widgets/motion.dart';
import '../widgets/entry_card.dart';
import '../widgets/app_numeric_keypad.dart';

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
    showGlassSheet(
      context,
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

    final df = AppDate('d MMM yyyy');

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: ColoredBox(
          color: Ember.bg,
          child: EmberHeader(
            title: _loan.name,
            onBack: () => Navigator.maybePop(context),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [

          IconButton(
            color: Ember.text,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              showGlassSheet(
      context,
                builder: (_) => LoanSheet(existing: _loan),
              );
            },
          ),
          IconButton(
            color: Ember.text,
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
            ]),
          ),
        ),
      ),
      body: EmberPage(
        screenId: 'debts',
        child: Column(
        children: [
          // A tap from the activity log names this loan by id, and the
          // summary card says "I am here" once.
          FlashOnTarget(
            kind: 'loan',
            id: widget.loan.id,
            radius: 20,
            child: // Header Summary Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Ember.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Ember.lineStrong),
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
                            color: Ember.muted,
                          ),
                        ),
                        if (_loan.isSettled)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Ember.tint(Ember.ok, 0.18),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              l10n.loans_settled.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Ember.ok,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    EmberMoney(
                      formatAmount(remaining, cur),
                      size: 26,
                      weight: FontWeight.w900,
                      color: remaining > 0 ? Ember.accent : Ember.ok,
                    ),
                    const SizedBox(height: 3),
                    // When the next one is, and what it costs: the two things
                    // he opens this page to find, and the same pair the card
                    // shows. While anything is late the pair describes the
                    // earliest unsettled instalment and says it is late,
                    // rather than dressing it with a future date.
                    Builder(builder: (context) {
                      final late = app.loanOverdueAmount(_loan) > 0;
                      final when = late
                          ? (app.loanEarliestUnsettledDay(_loan) ??
                              app.loanNextDue(_loan))
                          : app.loanNextDue(_loan);
                      if (when == null) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${late ? l10n.loans_overdueSince(df.format(when)) : l10n.recurring_nextDue(df.format(when))}'
                            ' · ${formatAmount(app.loanNextInstalmentAmount(_loan), cur)}',
                            key: const Key('loanDetailNextLine'),
                            style: TextStyle(
                                fontSize: 11.5,
                                color: late ? Ember.danger : Ember.muted,
                                fontWeight:
                                    late ? FontWeight.w700 : FontWeight.w400),
                          ),
                          // The one instalment above is what is asked for
                          // next; the total is how far behind he is. Two
                          // different questions, so two lines - and the card
                          // carries the same pair.
                          if (late)
                            Text(
                              '${l10n.loans_overdueTotal}: '
                              '${formatAmount(app.loanOverdueAmount(_loan), cur)}',
                              key: const Key('loanDetailOverdueTotal'),
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Ember.danger,
                                  fontWeight: FontWeight.w800),
                            ),
                        ],
                      );
                    }),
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
                      color: _loan.isSettled ? Ember.ok : Ember.accent,
                    ),
                  ],
                ),
              ),
            ),
            ),
          ),

          // The facts that are not on the figure itself, on one line instead
          // of a grid that handed the form back to him.
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 6),
            child: Text(
              [
                formatAmount(_loan.principal, cur),
                l10n.loans_durationMonths(_loan.durationMonths),
                if ((_loan.interestRate ?? 0) > 0)
                  Numerals.percent(_loan.interestRate!, decimals: 1),
                if (_loan.accountId != null)
                  app.accountById(_loan.accountId!)?.name ??
                      l10n.recurring_deletedAccount,
              ].join(' · '),
              style: const TextStyle(fontSize: 11.5, color: Ember.muted),
            ),
          ),


          // Payment History Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              children: [
                Text(
                  l10n.loans_paymentHistory,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Ember.faint,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Payment History List
          Expanded(
            child: payments.isEmpty
                ? Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: EmberEmptyState(
                        compact: true,
                        icon: Icons.receipt_long_outlined,
                        message: l10n.loans_noPayments,
                        // With nothing logged, the way to log the first one
                        // belongs here, not at the end of an empty page.
                        action: _loan.isSettled
                            ? null
                            : FilledButton.icon(
                                key: const Key('loanEmptyLogPayment'),
                                style: FilledButton.styleFrom(
                                    backgroundColor: Ember.accent),
                                onPressed: () =>
                                    _openLogPaymentSheet(context),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: Text(l10n.loans_logPayment),
                              ),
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
                          color: Ember.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Ember.line),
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
                          child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        // A Material of its own: the card behind it is a decorated box, and a
        // ListTile inside one paints its ink on nothing.
        child: Material(
          type: MaterialType.transparency,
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
                                // A row the add form wrote for an instalment he
                                // paid before the loan reached the app. The log
                                // says so, so it never reads as something he
                                // logged himself.
                                if (p.origin == 'seeded') l10n.loans_seededRow,
                                df.format(p.date),
                                if (acc != null) acc.name,
                                if (p.notes.trim().isNotEmpty) p.notes
                              ].join('  ·  '),
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ))),
                        ),
                        ),
                      );
                    },
                  ),
          ),
        ],
        ),
      ),
      // One action, in one place: with nothing logged the empty state carries
      // the button, so the floating one would only repeat it.
      floatingActionButton: !_loan.isSettled && payments.isNotEmpty
          ? ExpandableFab(
              label: l10n.loans_logPayment,
              color: Ember.accent,
              items: [
                ExpandableFabItem(
                  label: l10n.loans_logPayment,
                  icon: Icons.add_rounded,
                  color: Ember.accent,
                  onTap: () => _openLogPaymentSheet(context),
                ),
              ],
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
  late double _amount;
  String? _accountId;
  bool _noTx = false;
  String _notes = '';
  late DateTime _date;
  bool _skipped = false;
  late double _due;
  /// One controller for the notes field. Building a fresh one in build() made
  /// a new controller on every rebuild, which moved the cursor to the end
  /// while he was typing in the middle of a note.
  late final TextEditingController _notesCtrl;
  late final TextEditingController _amtCtrl;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _notesCtrl = TextEditingController();
    final e = widget.existing;
    if (e != null) {
      _amount = e.amount;
      _accountId = e.accountId;
      _noTx = e.accountId == null && e.amount > 0;
      _notes = e.notes;
      _notesCtrl.text = e.notes;
      _date = e.date;
      _skipped = e.isSkipped;
      final app0 = context.read<AppProvider>();
      final all = app0.loanPayments.where((x) => x.loanId == widget.loan.id).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      final idx = all.indexWhere((x) => x.id == e.id).clamp(0, widget.loan.durationMonths - 1);
      _due = widget.loan.paymentForMonth(idx);
      if (_skipped) _amount = _due;
      _amtCtrl = TextEditingController(text: emberAmountText(_amount));
      return;
    }
    final app = context.read<AppProvider>();
    // The instalment the loan is actually asking for next, which is what the
    // card prints and what the forecast reserves. Counting the rows and
    // indexing the schedule read the same number only while every month is
    // answered in order; one gap and the sheet pre-filled a different
    // instalment from the one the card named.
    final next = app.loanNextInstalmentAmount(widget.loan);
    final months = widget.loan.durationMonths;
    _amount = next > 0 ? next : widget.loan.paymentForMonth(months - 1);
    _due = _amount;
    _accountId = widget.loan.accountId;
    _date = DateTime.now();
    _amtCtrl = TextEditingController(text: emberAmountText(_amount));
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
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

  Future<void> _save(AppProvider app, AppLocalizations l10n) async {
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
        messenger.showSnackBar(SnackBar(content: Text(err.message)));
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
          date: _date, notes: _notes.trim().isEmpty ? 'Skipped' : _notes);
      if (mounted) {
        nav.pop();
        messenger.showSnackBar(
            SnackBar(content: Text(l10n.loans_skippedInstallment)));
      }
    } else {
      final msg =
          l10n.loans_loggedPayment(formatAmount(_amount, widget.loan.currency));
      try {
        await app.payLoanInstallment(
          widget.loan,
          amount: _amount,
          accountId: _accountId,
          noTransaction: _noTx,
          notes: _notes,
          date: _date,
          // The instalment the sheet named, so a payment made out of order
          // settles the month it was shown for.
          instalmentIndex: app.loanNextInstalmentIndex(widget.loan),
        );
      } on LoanOverpaymentException catch (err) {
        messenger.showSnackBar(SnackBar(content: Text(err.message)));
        return;
      }
      if (mounted) {
        nav.pop();
        messenger.showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final accountsList = app.spendableAccounts;
    final accent = Ember.accent;

    return EntryCard(
      title: _isEdit ? l10n.loans_editPayment : l10n.loans_logPayment,
      titleAction: _isEdit
          ? IconButton(
              key: const Key('loanPayDelete'),
              icon: const Icon(Icons.delete_outline, color: kDangerColor),
              onPressed: () async {
                final nav = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                await app.deleteLoanPayment(widget.existing!.id);
                nav.pop();
                messenger.showSnackBar(
                    SnackBar(content: Text(l10n.payEdit_deleted)));
              },
            )
          : null,
      hero: EntryAmountHero(
        controller: _amtCtrl,
        currencyLabel: emberCurrencyLabel(widget.loan.currency, localeName),
        eyebrow: _skipped ? l10n.recurring_skip : l10n.loans_amount,
        meta: widget.loan.name,
        accent: accent,
        onTapAmount: () => setState(() {}),
      ),
      underHero: [
        // Pay or skip this instalment: the same pair of pills every other
        // entry card puts under its figure.
        EntryPills(
          label: null,
          accent: accent,
          options: [
            EntryPillOption(
              label: l10n.recurring_pay,
              selected: !_skipped,
              color: Ember.income,
              onTap: () => setState(() {
                _skipped = false;
                if (_amount <= 0) _amount = _due;
                _amtCtrl.text = emberAmountText(_amount);
              }),
            ),
            EntryPillOption(
              label: l10n.recurring_skip,
              selected: _skipped,
              color: Ember.warn,
              onTap: () => setState(() => _skipped = true),
            ),
          ],
        ),
      ],
      rows: [
        EntryChoiceRow(
          icon: Icons.calendar_today_outlined,
          label: l10n.lended_payment_date,
          // The weekday does not fit beside the time pill without breaking
          // the label in half ("Dat / e"), and a row that has to choose keeps
          // the date the person reads back and drops the weekday.
          value: AppDate('d MMM yyyy', localeName).format(_date),
          placeholder: '',
          accent: accent,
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
          trailing: EmberPill(
            key: const Key('loanPayTime'),
            label: AppDate('h:mm a', localeName).format(_date),
            icon: Icons.schedule_outlined,
            accent: accent,
            compact: true,
            plain: true,
            onTap: () async {
              final t = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_date),
              );
              if (t != null) {
                setState(() => _date = DateTime(
                    _date.year, _date.month, _date.day, t.hour, t.minute));
              }
            },
          ),
        ),
        if (!_skipped)
          // The account the instalment is paid from, as a row like every other
          // field: it opens the app's own account sheet. The grouped chip wall
          // under this form was the last one in the app.
          EntryChoiceRow(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.loans_account,
            value: _noTx
                ? null
                : app.accountById(_accountId ?? '')?.name,
            placeholder: l10n.common_none,
            accent: accent,
            onTap: () async {
              final picked = await showEmberAccountSheet(
                context,
                accounts: accountsList,
                selectedId: _accountId,
                title: l10n.loans_account,
                splitFormat: (v) => formatAmount(v, widget.loan.currency),
              );
              if (picked?.id != null) {
                setState(() {
                  _accountId = picked!.id;
                  _noTx = false;
                });
              }
            },
          ),
        if (!_skipped)
          // Paid from money he has outside the app: no transaction is written.
          EmberRow(
            icon: Icons.block,
            label: l10n.payment_noTransactionTitle,
            accent: accent,
            trailing: Switch(
              key: const Key('noTxToggle'),
              value: _noTx,
              activeThumbColor: accent,
              onChanged: (v) => setState(() => _noTx = v),
            ),
            onTap: () => setState(() => _noTx = !_noTx),
          ),
        EntryTextRow(
          icon: Icons.notes_rounded,
          label: l10n.loans_notes,
          controller: _notesCtrl,
          hint: l10n.loans_notes,
          maxLines: 2,
          accent: accent,
          onChanged: (v) => _notes = v,
        ),
      ],
      extras: const [],
      keypad: _skipped
          ? null
          : AppNumericKeypad(
              ember: true,
              compact: true,
              controller: _amtCtrl,
              onChanged: (v) =>
                  setState(() => _amount = parseAmountText(v) ?? 0),
            ),
      saveLabel: _isEdit
          ? l10n.loans_editPayment
          : (_skipped ? l10n.recurring_skip : l10n.loans_logPayment),
      saveKey: const Key('loanPaySave'),
      onSave: () => _save(app, l10n),
    );
  }
}
