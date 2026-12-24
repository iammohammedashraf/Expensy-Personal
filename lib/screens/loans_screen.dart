import 'package:flutter/material.dart';
import '../utils/record_time.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/entry_card.dart';
import '../utils/haptics.dart';
import '../widgets/app_numeric_keypad.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import '../utils/notification_permissions.dart';
import 'loan_detail_screen.dart';
import '../utils/numerals.dart';

class LoansScreen extends StatefulWidget {
  final bool embedded;
  const LoansScreen({super.key, this.embedded = false});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  static void openSheet(BuildContext context, {Loan? existing}) {
    showGlassSheet(
      context,
      builder: (_) => LoanSheet(existing: existing),
    );
  }

  Color _barColor(double pct) {
    if (pct >= 0.8) return Ember.ok;
    if (pct >= 0.4) return Ember.warn;
    return Ember.bad;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cur = app.settings.currency;

    final activeLoans = app.loans.where((l) => !l.isSettled).toList();
    final settledLoans = app.loans.where((l) => l.isSettled).toList();

    return Scaffold(
      backgroundColor: widget.embedded ? Colors.transparent : null,
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(l10n.loans_title, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
      body: Column(
        children: [
          // Summary row
          if (app.loans.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
              child: EmberCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(children: [
                  Expanded(
                    child: EmberAmountTile(
                      label: l10n.loans_outstandingDebt,
                      amount: formatAmount(app.totalOutstandingLoanDebt, cur),
                      color: Ember.bad,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: EmberAmountTile(
                      label: l10n.loans_monthlyObligation,
                      amount: formatAmount(app.totalMonthlyLoanObligation, cur),
                      color: Ember.accent,
                    ),
                  ),
                ]),
              ),
            ),
          
          Expanded(
            child: app.loans.isEmpty
                ? EmberEmptyState(
                    icon: Icons.account_balance_outlined,
                    message: l10n.loans_noLoans,
                    subMessage: l10n.loans_noLoansSub,
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 110),
                    children: [
                      if (activeLoans.isNotEmpty) ...[
                        ...activeLoans.map((l) => _LoanCard(
                              loan: l,
                              app: app,
                              barColor: _barColor(app.loanProgress(l)),
                              onTap: () => Navigator.push(
                                context,
                                ExpensyRoute(builder: (_) => LoanDetailScreen(loan: l)),
                              ),
                              onLongPress: () => openSheet(context, existing: l),
                            )),
                      ],
                      if (settledLoans.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                          child: Text(
                            l10n.loans_settled,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Ember.faint,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        ...settledLoans.map((l) => Opacity(
                              opacity: 0.6,
                              child: _LoanCard(
                                loan: l,
                                app: app,
                                barColor: Ember.ok,
                                onTap: () => Navigator.push(
                                  context,
                                  ExpensyRoute(builder: (_) => LoanDetailScreen(loan: l)),
                                ),
                                onLongPress: () => openSheet(context, existing: l),
                              ),
                            )),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: widget.embedded
          ? null
          : FintechFab(
        tooltip: l10n.loans_addLoan,
        color: Ember.accent,
        onPressed: () => openSheet(context),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final Loan loan;
  final AppProvider app;
  final Color barColor;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _LoanCard({
    required this.loan,
    required this.app,
    required this.barColor,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final cur = loan.currency;
    final l10n = AppLocalizations.of(context)!;
    final progress = app.loanProgress(loan);
    final remaining = app.loanRemaining(loan);

    // The app's own date spelling, not a fixed English month order.
    final df = AppDate('d MMM yyyy');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Ember.lineStrong),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loan.name,
                          style: const TextStyle(
                              color: Ember.text,
                              fontWeight: FontWeight.w800,
                              fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        // While anything is overdue the card must not claim a
                        // forward date: ten instalments behind and "next due
                        // in January" cannot both be true. The overdue line
                        // takes the date's place and names the one he missed
                        // first; the next date comes back once he is current.
                        // One figure and one date, describing the same
                        // instalment: the earliest one still unsettled. When
                        // it is already past, the card says so instead of
                        // dressing it with a future date.
                        if (app.loanNextDue(loan) != null)
                          Builder(builder: (_) {
                            final late = app.loanOverdueAmount(loan) > 0;
                            final when = late
                                ? (app.loanEarliestUnsettledDay(loan) ??
                                    app.loanNextDue(loan)!)
                                : app.loanNextDue(loan)!;
                            return Text(
                              // Behind: the date names the instalment he
                              // missed first and the amount beside it is that
                              // instalment's, sitting under the total on the
                              // right. Current: the next date and its amount
                              // are the pair on the right.
                              late
                                  ? '${l10n.loans_firstMissed(df.format(when))}'
                                      ' · ${formatAmount(app.loanNextInstalmentAmount(loan), cur)}'
                                  : l10n.recurring_nextDue(df.format(when)),
                              key: late ? const Key('loanOverdueMark') : null,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight:
                                      late ? FontWeight.w700 : FontWeight.w400,
                                  color: late ? Ember.danger : Ember.muted),
                            );
                          }),

                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Two states, two figures, each named for what it is.
                      // Behind: the total he owes, with the date line above
                      // naming the instalment he missed first. Current: the
                      // instalment he is asked for next, from the loan's own
                      // schedule - the same figure the payment sheet
                      // pre-fills.
                      EmberMoney(
                        formatAmount(
                            app.loanOverdueAmount(loan) > 0
                                ? app.loanOverdueAmount(loan)
                                : app.loanNextInstalmentAmount(loan),
                            cur),
                        size: 15,
                        color: Ember.text,
                        weight: FontWeight.w900,
                      ),
                      Text(
                        app.loanOverdueAmount(loan) > 0
                            ? l10n.loans_overdueTotal
                            : l10n.loans_nextInstalment,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Ember.muted),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressCard(value: progress, color: barColor),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.recurring_paidPayments(
                        Numerals.count(app.loanPaidCount(loan)),
                        Numerals.count(loan.durationMonths)),
                    style: const TextStyle(fontSize: 11, color: Ember.muted),
                  ),
                  Text(
                    '${l10n.loans_remaining}: ${formatAmount(remaining, cur)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: remaining > 0 ? Ember.accent : Ember.ok,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class LoanSheet extends StatefulWidget {
  final Loan? existing;
  const LoanSheet({super.key, this.existing});

  @override
  State<LoanSheet> createState() => _LoanSheetState();
}

class _LoanSheetState extends State<LoanSheet> {
  late String _name;
  late double _principal;
  late String _currency;
  late DateTime _startDate;
  late DateTime _endDate;
  double? _interestRate;
  String _interestMode = 'percent'; // 'percent' | 'fixed'
  double? _interestFixed;
  String _interestTiming = 'amortized'; // 'amortized' | 'upfront' | 'deferred'
  String? _accountId;
  String? _transferAccountId;
  late bool _reminderEnabled;
  late int _reminderDay;
  /// How many instalments he had already paid before the loan reached the
  /// app. Only asked when adding: the rows are written once, at save.
  int _alreadyPaid = 0;
  late String _reminderTime;
  late String _notes;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final ex = widget.existing;

    _name = ex?.name ?? '';
    _principal = ex?.principal ?? 0.0;
    _currency = ex?.currency ?? app.settings.currency;
    _startDate = ex?.startDate ?? DateTime.now();
    _endDate = ex?.endDate ?? DateTime.now().add(const Duration(days: 365));
    _interestRate = ex?.interestRate;
    _interestMode = ex?.interestMode ?? 'percent';
    _interestFixed = ex?.interestFixed;
    _interestTiming = ex?.interestTiming ?? 'amortized';
    _accountId = ex?.accountId;
    _transferAccountId = ex?.transferAccountId;
    _reminderEnabled = ex?.reminderEnabled ?? false;
    _reminderDay = ex?.reminderDay ?? 1;
    _reminderTime = ex?.reminderTime ?? '09:00';
    _notes = ex?.notes ?? '';
    _initControllers();
  }

  int get _durationMonths {
    final months = (_endDate.year - _startDate.year) * 12 + (_endDate.month - _startDate.month);
    return months < 1 ? 1 : months;
  }

  double get _totalInterest {
    if (_interestMode == 'fixed') {
      final f = _interestFixed ?? 0;
      return f > 0 ? f : 0;
    }
    if (_interestRate == null || _interestRate == 0) return 0;
    final years = _durationMonths / 12.0;
    return _principal * (_interestRate! / 100) * years;
  }

  double get _totalPayable => _principal + _totalInterest;

  double get _monthlyPayment => _totalPayable / _durationMonths;

  bool get _hasInterest => _totalInterest > 0;

  /// Preview amounts for the timing selector: first payment and the
  /// regular (interest-free) monthly principal share.
  double get _firstPayment => _interestTiming == 'upfront'
      ? _principal / _durationMonths + _totalInterest
      : _monthlyPayment;

  double get _lastPayment => _interestTiming == 'deferred'
      ? _principal / _durationMonths + _totalInterest
      : _monthlyPayment;

  bool _submitted = false;
  bool _showKeypad = true;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _principalCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _fixedCtrl;
  late final TextEditingController _notesCtrl;

  void _initControllers() {
    _nameCtrl = TextEditingController(text: _name);
    _principalCtrl = TextEditingController(
        text: _principal > 0 ? _principal.toStringAsFixed(2) : '');
    _rateCtrl =
        TextEditingController(text: _interestRate?.toString() ?? '');
    _fixedCtrl =
        TextEditingController(text: _interestFixed?.toString() ?? '');
    _notesCtrl = TextEditingController(text: _notes);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _principalCtrl.dispose();
    _rateCtrl.dispose();
    _fixedCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  /// The rules the form's validators carried, one for one: a name, a principal
  /// above zero, and - only when the field has something in it - an interest
  /// rate or a fixed interest that is a number and not negative.
  bool _validate() {
    final principal = parseAmountText(_principalCtrl.text);
    final rate = _rateCtrl.text.trim().isEmpty
        ? 0.0
        : parseAmountText(_rateCtrl.text);
    final fixed = _fixedCtrl.text.trim().isEmpty
        ? 0.0
        : parseAmountText(_fixedCtrl.text);
    setState(() => _submitted = true);
    return _nameCtrl.text.trim().isNotEmpty &&
        principal != null &&
        principal > 0 &&
        rate != null &&
        rate >= 0 &&
        fixed != null &&
        fixed >= 0;
  }

  /// What the form's onChanged handlers kept in state, read back from the rows
  /// at the moment of saving.
  void _syncState() {
    _name = _nameCtrl.text.trim();
    _principal = parseAmountText(_principalCtrl.text) ?? 0;
    _interestRate =
        _rateCtrl.text.trim().isEmpty ? null : parseAmountText(_rateCtrl.text);
    _interestFixed = _fixedCtrl.text.trim().isEmpty
        ? null
        : parseAmountText(_fixedCtrl.text);
    _notes = _notesCtrl.text.trim();
  }

  Future<void> _save() async {
    if (!_validate()) return;
    _syncState();
    final app = context.read<AppProvider>();

    final loan = Loan(
      id: widget.existing?.id ?? app.newId(),
      name: _name,
      principal: _principal,
      currency: _currency,
      startDate: _startDate,
      endDate: _endDate,
      interestRate: _interestMode == 'percent' ? _interestRate : null,
      interestMode: _interestMode,
      interestFixed: _interestMode == 'fixed' ? _interestFixed : null,
      interestTiming: _interestTiming,
      accountId: _accountId,
      transferAccountId: _transferAccountId,
      reminderEnabled: _reminderEnabled,
      reminderDay: _reminderDay,
      reminderTime: _reminderTime,
      isSettled: widget.existing?.isSettled ?? false,
      notes: _notes,
      createdAt: widget.existing?.createdAt,
    );

    if (widget.existing == null) {
      await app.addLoan(loan, alreadyPaid: _alreadyPaid);
    } else {
      final result = await app.updateLoan(loan);
      if (!result.applied) {
        // A term edit that would leave months he has already settled outside
        // the new schedule is refused, not applied with a warning: those
        // months would stop answering for anything on the loan. The message
        // names them, because a refusal he cannot check is worse than none.
        if (mounted) {
          final locale = Localizations.localeOf(context).languageCode;
          final months = result.strandedMonths
              .map((m) => AppDate('MMM yyyy', locale).format(m))
              .join(locale == 'ar' ? '، ' : ', ');
          showAppSnackbar(context,
              AppLocalizations.of(context)!.loans_termEditStranded(months));
        }
        return;
      }
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final accountsList = app.spendableAccounts;
    final kbOpen = MediaQuery.viewInsetsOf(context).bottom > 100;
    final showPad = _showKeypad && !kbOpen;
    final principal = parseAmountText(_principalCtrl.text) ?? 0;
    final principalBad = _submitted && principal <= 0;
    final fromAcc = _accountId == null ? null : app.accountById(_accountId!);
    final toAcc = _transferAccountId == null
        ? null
        : app.accountById(_transferAccountId!);

    return EntryCard(
      title: widget.existing == null ? l10n.loans_addLoan : l10n.loans_editLoan,
      hero: EntryAmountHero(
        controller: _principalCtrl,
        currencyLabel: emberCurrencyLabel(_currency, localeName),
        eyebrow: l10n.loans_amount,
        meta: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
        accent: Ember.transfer,
        dotColor: Ember.transfer,
        onTapAmount: () {
          FocusScope.of(context).unfocus();
          setState(() => _showKeypad = true);
        },
        onTapCurrency: () async {
          final picked = await showCurrencyPicker(context, current: _currency);
          if (picked != null && mounted) setState(() => _currency = picked);
        },
        errorText: principalBad ? l10n.error_required : null,
      ),
      underHero: [
        // How the interest is stated, under the principal it applies to.
        EntryPills(
          label: null,
          accent: Ember.transfer,
          options: [
            EntryPillOption(
              label: l10n.loans_interestModePercent,
              selected: _interestMode == 'percent',
              color: Ember.transfer,
              onTap: () => setState(() => _interestMode = 'percent'),
            ),
            EntryPillOption(
              label: l10n.loans_interestModeFixed,
              selected: _interestMode == 'fixed',
              color: Ember.transfer,
              onTap: () => setState(() => _interestMode = 'fixed'),
            ),
          ],
        ),
      ],
      rows: [
        EntryTextRow(
          icon: Icons.label_outline,
          label: l10n.loans_loanName,
          controller: _nameCtrl,
          hint: l10n.loans_loanName,
          accent: Ember.transfer,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        EntryChoiceRow(
          icon: Icons.calendar_today_outlined,
          label: l10n.loans_startDate,
          value: AppDate('d MMM yyyy', localeName).format(_startDate),
          placeholder: l10n.savings_selectDate,
          accent: Ember.transfer,
          onTap: () async {
            final res = await showDatePicker(
              context: context,
              initialDate: _startDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (res != null) {
              setState(() {
                _startDate = keepTimeOfDay(res, _startDate);
                if (_endDate.isBefore(_startDate)) {
                  _endDate = _startDate.add(const Duration(days: 30));
                }
              });
            }
          },
          trailing: EmberPill(
            key: const Key('loanStartTime'),
            label: recordedTimeLabel(_startDate, locale: localeName) ??
                'Add time',
            icon: Icons.schedule_outlined,
            accent: Ember.transfer,
            compact: true,
            plain: true,
            onTap: () async {
              final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_startDate));
              if (t != null) {
                setState(() => _startDate = withPickedTime(_startDate, t));
              }
            },
          ),
        ),
        EntryChoiceRow(
          icon: Icons.event_outlined,
          label: l10n.loans_endDate,
          value: AppDate('d MMM yyyy', localeName).format(_endDate),
          placeholder: l10n.savings_selectDate,
          accent: Ember.transfer,
          onTap: () async {
            final res = await showDatePicker(
              context: context,
              initialDate: _endDate,
              firstDate: _startDate,
              lastDate: DateTime(2100),
            );
            if (res != null) setState(() => _endDate = res);
          },
        ),
        if (_interestMode == 'percent')
          EntryTextRow(
            icon: Icons.percent_outlined,
            label: l10n.loans_interestRateOptional,
            controller: _rateCtrl,
            hint: l10n.loans_interestRateOptional,
            accent: Ember.transfer,
            onChanged: (_) => setState(() {}),
          )
        else
          EntryTextRow(
            icon: Icons.payments_outlined,
            label: l10n.loans_interestFixedOptional,
            controller: _fixedCtrl,
            hint: l10n.loans_interestFixedOptional,
            accent: Ember.transfer,
            onChanged: (_) => setState(() {}),
          ),
        if (_hasInterest)
          EntryChoiceRow(
            icon: Icons.schedule_outlined,
            label: l10n.loans_interestTiming,
            value: switch (_interestTiming) {
              'upfront' => l10n.loans_interestTimingUpfront,
              'deferred' => l10n.loans_interestTimingDeferred,
              _ => l10n.loans_interestTimingAmortized,
            },
            placeholder: l10n.loans_interestTiming,
            accent: Ember.transfer,
            onTap: () async {
              final picked = await showEmberOptionSheet<String>(
                context,
                title: l10n.loans_interestTiming,
                options: [
                  (l10n.loans_interestTimingAmortized, 'amortized'),
                  (l10n.loans_interestTimingUpfront, 'upfront'),
                  (l10n.loans_interestTimingDeferred, 'deferred'),
                ],
                selected: _interestTiming,
              );
              if (picked != null) setState(() => _interestTiming = picked);
            },
          ),
        EntryChoiceRow(
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.loans_payFrom,
          value: fromAcc?.name,
          placeholder: '',
          accent: Ember.transfer,
          onTap: () async {
            final picked = await showEmberAccountSheet(
              context,
              accounts: accountsList,
              selectedId: _accountId,
              title: l10n.loans_payFrom,
              splitFormat: (v) => formatAmount(v, _currency),
            );
            if (picked?.id != null) setState(() => _accountId = picked!.id);
          },
        ),
        EntryChoiceRow(
          icon: Icons.move_down_rounded,
          label: l10n.loans_transferTo,
          value: toAcc?.name,
          placeholder: '',
          accent: Ember.transfer,
          onTap: () async {
            final picked = await showEmberAccountSheet(
              context,
              accounts: accountsList,
              selectedId: _transferAccountId,
              title: l10n.loans_transferTo,
              splitFormat: (v) => formatAmount(v, _currency),
            );
            if (picked?.id != null) {
              setState(() => _transferAccountId = picked!.id);
            }
          },
        ),
        // Instalments he paid before the loan reached the app. Without this
        // the schedule starts from zero and a loan that began last year
        // reports every month since as overdue the moment it is saved.
        if (widget.existing == null)
          EntryChoiceRow(
            icon: Icons.history_rounded,
            label: l10n.loans_alreadyPaid,
            value: '$_alreadyPaid',
            placeholder: '0',
            accent: Ember.transfer,
            onTap: () async {
              final picked = await showEmberOptionSheet<int>(
                context,
                title: l10n.loans_alreadyPaid,
                options: [
                  for (var n = 0; n <= _durationMonths; n++) ('$n', n),
                ],
                selected: _alreadyPaid,
              );
              if (picked != null) setState(() => _alreadyPaid = picked);
            },
          ),
        EntryTextRow(
          icon: Icons.notes_rounded,
          label: l10n.loans_notes,
          controller: _notesCtrl,
          hint: l10n.loans_notes,
          maxLines: 2,
          accent: Ember.transfer,
          onChanged: (_) => setState(() {}),
        ),
      ],
      extras: [
        // What the loan costs each month, read back before it is saved.
        if (principal > 0) ...[
          Container(
            key: const Key('loanPreview'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Ember.tint(Ember.transfer, 0.10),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Ember.tint(Ember.transfer, 0.3)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.loans_monthlyPayment,
                        style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    EmberMoney(formatAmount(_monthlyPayment, _currency),
                        size: 15,
                        color: Ember.transfer,
                        weight: FontWeight.w900),
                  ],
                ),
                if (_hasInterest) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.loans_totalPayable,
                          style: const TextStyle(
                              color: Ember.muted, fontSize: 11)),
                      EmberMoney(formatAmount(_totalPayable, _currency),
                          size: 12,
                          color: Ember.text,
                          weight: FontWeight.w700),
                    ],
                  ),
                ],
                if (_interestTiming == 'upfront') ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.loans_firstPayment,
                          style: const TextStyle(
                              color: Ember.muted, fontSize: 11)),
                      EmberMoney(formatAmount(_firstPayment, _currency),
                          size: 12,
                          color: Ember.text,
                          weight: FontWeight.w700),
                    ],
                  ),
                ],
                if (_interestTiming == 'deferred') ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.loans_lastPayment,
                          style: const TextStyle(
                              color: Ember.muted, fontSize: 11)),
                      EmberMoney(formatAmount(_lastPayment, _currency),
                          size: 12,
                          color: Ember.text,
                          weight: FontWeight.w700),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.loans_duration,
                        style: const TextStyle(
                            color: Ember.faint, fontSize: 11)),
                    Text(
                        l10n.loans_durationMonths(_durationMonths),
                        style: const TextStyle(
                            color: Ember.muted, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        FintechReminderToggle(
          value: _reminderEnabled,
          title: l10n.loans_paymentReminder,
          activeColor: Ember.transfer,
          onChanged: (val) async {
            if (val) {
              final granted = await NotificationPermissions.ensure(context);
              if (!granted) {
                if (context.mounted) {
                  showAppSnackbar(
                      context, l10n.loans_notificationsPermissionRequired);
                }
                return;
              }
            }
            if (mounted) setState(() => _reminderEnabled = val);
          },
          expandedContent: Row(
            children: [
              Expanded(
                child: EmberRow(
                  icon: Icons.today_rounded,
                  label: l10n.loans_reminderDay,
                  value: '$_reminderDay',
                  accent: Ember.transfer,
                  onTap: () async {
                    final picked = await showEmberOptionSheet<int>(
                      context,
                      title: l10n.loans_reminderDay,
                      options: [
                        for (var d = 1; d <= 31; d++) ('$d', d),
                      ],
                      selected: _reminderDay,
                    );
                    if (picked != null) setState(() => _reminderDay = picked);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EmberRow(
                  icon: Icons.access_time,
                  label: l10n.settings_reminderTime,
                  value: _reminderTime,
                  accent: Ember.transfer,
                  onTap: () async {
                    final parts = _reminderTime.split(':');
                    final initialTime = TimeOfDay(
                      hour: int.tryParse(parts[0]) ?? 9,
                      minute:
                          parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
                    );
                    final res = await showTimePicker(
                        context: context, initialTime: initialTime);
                    if (res != null) {
                      setState(() {
                        _reminderTime =
                            '${res.hour.toString().padLeft(2, '0')}:${res.minute.toString().padLeft(2, '0')}';
                      });
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
      keypad: showPad
          ? AppNumericKeypad(
              ember: true,
              compact: true,
              controller: _principalCtrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      saveLabel: l10n.loans_saveLoan,
      saveKey: const Key('loanSave'),
      saveColor: Ember.saveTransfer,
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _save();
      },
    );
  }
}


void openLoanSheet(BuildContext context, {Loan? existing}) {
  showGlassSheet(
      context,
    builder: (_) => LoanSheet(existing: existing),
  );
}
