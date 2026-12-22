import 'package:flutter/material.dart';
import '../utils/record_time.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import '../utils/notification_permissions.dart';
import 'loan_detail_screen.dart';
import '../widgets/payment_sheets.dart';
import '../utils/numerals.dart';

class LoansScreen extends StatefulWidget {
  final bool embedded;
  const LoansScreen({super.key, this.embedded = false});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  static void openSheet(BuildContext context, {Loan? existing}) {
    showModalBottomSheet(
 sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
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
                    child: _LoanFigure(
                      label: l10n.loans_outstandingDebt,
                      value: formatAmount(app.totalOutstandingLoanDebt, cur),
                      color: Ember.bad,
                    ),
                  ),
                  Container(width: 1, height: 30, color: Ember.lineStrong),
                  Expanded(
                    child: _LoanFigure(
                      label: l10n.loans_monthlyObligation,
                      value: formatAmount(app.totalMonthlyLoanObligation, cur),
                      color: Ember.accent,
                    ),
                  ),
                ]),
              ),
            ),
          
          Expanded(
            child: app.loans.isEmpty
                ? EmptyState(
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
        color: Theme.of(context).colorScheme.primary,
        onPressed: () => openSheet(context),
      ),
    );
  }
}

/// One of the two figures above the loans list.
class _LoanFigure extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _LoanFigure(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              fontSize: 10.5, fontWeight: FontWeight.w600, color: Ember.muted),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child:
              EmberMoney(value, size: 14, weight: FontWeight.w800, color: color),
        ),
      ],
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
                        Text(
                          '${df.format(loan.startDate)} - ${df.format(loan.endDate)}',
                          style: const TextStyle(
                              fontSize: 11, color: Ember.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      EmberMoney(
                        formatAmount(loan.monthlyPayment, cur),
                        size: 15,
                        color: Ember.text,
                        weight: FontWeight.w900,
                      ),
                      Text(
                        l10n.loans_monthlyPayment,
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
              if (!loan.isSettled) ...[
                const SizedBox(height: 10),
                const Divider(height: 1, thickness: 0.5),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (loan.reminderEnabled)
                      Row(
                        children: [
                          const Icon(Icons.notifications_active_outlined,
                              size: 12, color: Ember.accent),
                          const SizedBox(width: 4),
                          Text(
                            l10n.loans_dueDayTime(
                              Numerals.count(loan.reminderDay),
                              loan.reminderTime,
                            ),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Ember.accent,
                            ),
                          ),
                        ],
                      )
                    else
                      const SizedBox.shrink(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Btn(
                            icon: Icons.skip_next_outlined,
                            label: l10n.recurring_skipBtn,
                            color: const Color(0xFF785900),
                            onTap: () async {
                              final at = await showPaymentConfirmSheet(context,
                                  skip: true,
                                  initial: () {
                                    final n = app.loanPayments
                                        .where((p) => p.loanId == loan.id)
                                        .length;
                                    final m = loan.startDate.month - 1 + n;
                                    final y = loan.startDate.year + m ~/ 12;
                                    final mo = m % 12 + 1;
                                    final last = DateTime(y, mo + 1, 0).day;
                                    final d = loan.reminderDay.clamp(1, last);
                                    return DateTime(y, mo, d, 12);
                                  }(),
                                  summary:
                                      '${loan.name} · ${formatAmount(loan.paymentForMonth(app.loanPayments.where((p) => p.loanId == loan.id).length >= loan.durationMonths ? loan.durationMonths - 1 : app.loanPayments.where((p) => p.loanId == loan.id).length), cur)}');
                              if (at != null && context.mounted) {
                                await app.skipLoanInstallment(loan, date: at);
                                if (context.mounted) {
                                  showAppSnackbar(context, l10n.loans_skippedInstallment);
                                }
                              }
                            }),
                        const SizedBox(width: 6),
                        _Btn(
                            icon: Icons.check_circle_outline,
                            label: l10n.recurring_pay,
                            color: Ember.accent,
                            onTap: () async {
                              final paidCount = app.loanPayments
                                  .where((p) => p.loanId == loan.id)
                                  .length;
                              final nextIdx = paidCount >= loan.durationMonths
                                  ? loan.durationMonths - 1
                                  : paidCount;
                              final due = loan.paymentForMonth(nextIdx);
                              final choice = PayChoice(loan.accountId);
                              final at = await showPaymentConfirmSheet(
                                  context,
                                  skip: false,
                                  choice: choice,
                                  summary:
                                      '${loan.name} · ${formatAmount(due, cur)}');
                              if (at == null || !context.mounted) return;
                              try {
                                await app.payLoanInstallment(loan,
                                    date: at,
                                    accountId: choice.accountId,
                                    noTransaction: choice.noTx);
                              } on LoanOverpaymentException catch (e) {
                                if (context.mounted) {
                                  showAppSnackbar(context, e.message);
                                }
                                return;
                              }
                              if (context.mounted) {
                                showAppSnackbar(context, l10n.loans_loggedPayment(formatAmount(due, cur)));
                              }
                            }),
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Btn(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 3),
            Text(label,
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700, color: color)),
          ]),
        ),
      );
}

class LoanSheet extends StatefulWidget {
  final Loan? existing;
  const LoanSheet({super.key, this.existing});

  @override
  State<LoanSheet> createState() => _LoanSheetState();
}

class _LoanSheetState extends State<LoanSheet> {
  final _formKey = GlobalKey<FormState>();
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

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    final accountsList = app.spendableAccounts;

    return Form(
      key: _formKey,
      child: SheetShell(
        showHandle: true,
        title: widget.existing == null ? l10n.loans_addLoan : l10n.loans_editLoan,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // Loan Name
              TextFormField(
                initialValue: _name,
                decoration: InputDecoration(
                  labelText: l10n.loans_loanName,
                  prefixIcon: const Icon(Icons.label_outline),
                ),
                textInputAction: TextInputAction.next,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? l10n.error_required : null,
                onChanged: (val) => setState(() => _name = val),
              ),
              const SizedBox(height: 12),

              // Amount & Currency Row
              TextFormField(
                initialValue: _principal > 0 ? _principal.toString() : '',
                decoration: InputDecoration(
                  labelText: l10n.loans_amount,
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: const [ThousandsFormatter()],
                textInputAction: TextInputAction.next,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.error_required;
                  }
                  final num = parseAmountText(val);
                  if (num == null || num <= 0) return l10n.common_invalid;
                  return null;
                },
                onChanged: (val) => setState(() => _principal = parseAmountText(val) ?? 0.0),
              ),
              const SizedBox(height: 16),

              // Currency Picker
              Text(l10n.accounts_currency,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(letterSpacing: 1)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final picked =
                      await showCurrencyPicker(context, current: _currency);
                  if (picked != null) setState(() => _currency = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.5)),
                  ),
                  child: Row(children: [
                    Icon(Icons.monetization_on_outlined, size: 18, color: cs.primary),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(
                            '$_currency  ${currencyInfo(_currency).symbol}  —  ${currencyInfo(_currency).name}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                    const Icon(Icons.arrow_drop_down_rounded),
                  ]),
                ),
              ),
              const SizedBox(height: 16),

              // Duration Dates Row
              Row(
                children: [
                  Expanded(
                    child: InkWell(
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
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.loans_startDate,
                          prefixIcon: const Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(AppDate('MMM dd, yyyy').format(_startDate)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final res = await showDatePicker(
                          context: context,
                          initialDate: _endDate,
                          firstDate: _startDate,
                          lastDate: DateTime(2100),
                        );
                        if (res != null) {
                          setState(() => _endDate = res);
                        }
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.loans_endDate,
                          prefixIcon: const Icon(Icons.event_outlined),
                        ),
                        child: Text(AppDate('MMM dd, yyyy').format(_endDate)),
                      ),
                    ),
                  ),
                ],
              ),
              InkWell(
                key: const Key('loanStartTime'),
                onTap: () async {
                  final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_startDate));
                  if (t != null) {
                    setState(() => _startDate = withPickedTime(_startDate, t));
                  }
                },
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 8, start: 4),
                  child: Row(children: [
                    Icon(Icons.schedule_outlined,
                        size: 18, color: cs.onSurface.withValues(alpha: 0.6)),
                    const SizedBox(width: 8),
                    Text(
                        '${l10n.payConfirm_time}: ${recordedTimeLabel(_startDate) ?? 'Add time'}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 4, start: 4),
                child: Text(
                  '${l10n.loans_duration}: ${l10n.loans_durationMonths(_durationMonths)}',
                  style: TextStyle(fontSize: 11, color: cs.onSurface.withValues(alpha: 0.6)),
                ),
              ),
              const SizedBox(height: 12),

              if (_interestMode == 'percent') ...[
                // Interest Rate (Optional)
                TextFormField(
                  initialValue: _interestRate != null ? _interestRate.toString() : '',
                  decoration: InputDecoration(
                    labelText: l10n.loans_interestRateOptional,
                    prefixIcon: const Icon(Icons.percent_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: const [ThousandsFormatter()],
                  textInputAction: TextInputAction.next,
                  validator: (val) {
                    if (val != null && val.trim().isNotEmpty) {
                      final num = parseAmountText(val);
                      if (num == null || num < 0) return l10n.common_invalid;
                    }
                    return null;
                  },
                  onChanged: (val) {
                    setState(() => _interestRate = parseAmountText(val));
                  },
                ),
                const SizedBox(height: 12),
              ],

              // Interest mode: percentage of principal, or a fixed total.
              Row(children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text(l10n.loans_interestModePercent),
                    selected: _interestMode == 'percent',
                    onSelected: (_) =>
                        setState(() => _interestMode = 'percent'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Text(l10n.loans_interestModeFixed),
                    selected: _interestMode == 'fixed',
                    onSelected: (_) =>
                        setState(() => _interestMode = 'fixed'),
                  ),
                ),
              ]),
              if (_interestMode == 'fixed') ...[
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _interestFixed != null
                      ? _interestFixed.toString()
                      : '',
                  decoration: InputDecoration(
                    labelText: l10n.loans_interestFixedOptional,
                    prefixIcon:
                        const Icon(Icons.payments_outlined),
                    suffixText: _currency,
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: const [ThousandsFormatter()],
                  textInputAction: TextInputAction.next,
                  validator: (val) {
                    if (val != null && val.trim().isNotEmpty) {
                      final num = parseAmountText(val);
                      if (num == null || num < 0) return l10n.common_invalid;
                    }
                    return null;
                  },
                  onChanged: (val) {
                    setState(() => _interestFixed = parseAmountText(val));
                  },
                ),
              ],
              if (_hasInterest) ...[
                const SizedBox(height: 12),
                AppDropdownFormField<String>(
                  value: _interestTiming,
                  labelText: l10n.loans_interestTiming,
                  items: [
                    DropdownMenuItem(
                      value: 'amortized',
                      child: Text(l10n.loans_interestTimingAmortized),
                    ),
                    DropdownMenuItem(
                      value: 'upfront',
                      child: Text(l10n.loans_interestTimingUpfront),
                    ),
                    DropdownMenuItem(
                      value: 'deferred',
                      child: Text(l10n.loans_interestTimingDeferred),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _interestTiming = v);
                  },
                ),
              ],
              const SizedBox(height: 16),

              // Account Card Picker
              // Transfer Account Card Picker
              Text(
                l10n.loans_transferTo,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              AccountCardPicker(
                accounts: accountsList,
                selectedId: _transferAccountId,
                allowNone: true,
                onSelected: (id) => setState(() => _transferAccountId = id),
              ),
              const SizedBox(height: 16),

              // Installment Account Card Picker
              Text(
                l10n.loans_payFrom,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              AccountCardPicker(
                accounts: accountsList,
                selectedId: _accountId,
                allowNone: true,
                onSelected: (id) => setState(() => _accountId = id),
              ),
              const SizedBox(height: 16),

              // Live Monthly Preview Card
              if (_principal > 0)
                Card(
                  color: cs.primaryContainer.withValues(alpha: 0.3),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: cs.primary.withValues(alpha: 0.25)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(l10n.loans_monthlyPayment, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            EmberMoney(formatAmount(_monthlyPayment, _currency), size: 15, color: cs.primary, weight: FontWeight.w900),
                          ],
                        ),
                        if (_hasInterest) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(l10n.loans_totalPayable, style: const TextStyle(fontSize: 11)),
                              EmberMoney(formatAmount(_totalPayable, _currency), size: 12, color: cs.onSurface, weight: FontWeight.w700),
                            ],
                          ),
                          if (_interestTiming == 'upfront') ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.loans_firstPayment, style: const TextStyle(fontSize: 11)),
                                EmberMoney(formatAmount(_firstPayment, _currency), size: 12, color: cs.onSurface, weight: FontWeight.w700),
                              ],
                            ),
                          ],
                          if (_interestTiming == 'deferred') ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.loans_lastPayment, style: const TextStyle(fontSize: 11)),
                                EmberMoney(formatAmount(_lastPayment, _currency), size: 12, color: cs.onSurface, weight: FontWeight.w700),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),

              // Reminder Toggle
              FintechReminderToggle(
                value: _reminderEnabled,
                title: l10n.loans_paymentReminder,
                activeColor: const Color(0xFF4A148C),
                onChanged: (val) async {
                  if (val) {
                    final granted = await NotificationPermissions.ensure(context);
                    if (!granted) {
                      if (context.mounted) {
                        showAppSnackbar(context, l10n.loans_notificationsPermissionRequired);
                      }
                      return;
                    }
                  }
                  if (mounted) setState(() => _reminderEnabled = val);
                },
                expandedContent: Row(
                  children: [
                    Expanded(
                      child: AppDropdownFormField<int>(
                        value: _reminderDay,
                        labelText: l10n.loans_reminderDay,
                        prefixIcon: const Icon(Icons.today_rounded),
                        items: List.generate(31, (i) => i + 1)
                            .map((day) => DropdownMenuItem(value: day, child: Text(day.toString())))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _reminderDay = val);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final timeParts = _reminderTime.split(':');
                          final initialTime = TimeOfDay(
                            hour: int.tryParse(timeParts[0]) ?? 9,
                            minute: timeParts.length > 1 ? (int.tryParse(timeParts[1]) ?? 0) : 0,
                          );
                          final res = await showTimePicker(
                            context: context,
                            initialTime: initialTime,
                          );
                          if (res != null) {
                            setState(() {
                              _reminderTime = '${res.hour.toString().padLeft(2, '0')}:${res.minute.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.settings_reminderTime,
                            prefixIcon: const Icon(Icons.access_time),
                          ),
                          child: Text(_reminderTime),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Notes
              TextFormField(
                initialValue: _notes,
                decoration: InputDecoration(
                  labelText: l10n.loans_notes,
                  prefixIcon: const Icon(Icons.notes),
                ),
                textInputAction: TextInputAction.done,
                maxLines: 2,
                onChanged: (val) => setState(() => _notes = val),
              ),
              const SizedBox(height: 24),

              // Save Button
              FilledButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final loan = Loan(
                    id: widget.existing?.id ?? app.newId(),
                    name: _name,
                    principal: _principal,
                    currency: _currency,
                    startDate: _startDate,
                    endDate: _endDate,
                    interestRate:
                        _interestMode == 'percent' ? _interestRate : null,
                    interestMode: _interestMode,
                    interestFixed:
                        _interestMode == 'fixed' ? _interestFixed : null,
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
                    await app.addLoan(loan);
                  } else {
                    await app.updateLoan(loan);
                  }

                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                child: Text(l10n.loans_saveLoan),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens the loan sheet from anywhere (the Debts hub has one + for everything).
void openLoanSheet(BuildContext context, {Loan? existing}) {
  showModalBottomSheet(
 sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    builder: (_) => LoanSheet(existing: existing),
  );
}
