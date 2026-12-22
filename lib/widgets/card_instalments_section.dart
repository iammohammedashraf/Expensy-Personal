// lib/widgets/card_instalments_section.dart
// note: Instalment purchases on a credit card are ordinary recurring instalment
// plans whose account is the card, so they already reach the forecast. This
// section surfaces them where the card lives and adds a one-step way to create
// one without leaving the card.
import 'package:flutter/material.dart';
import 'motion.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../screens/recurring_detail_screen.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import 'shared_widgets.dart' show CategoryChipPicker;
import '../utils/numerals.dart';

/// Instalment dates of [plan] that fall inside month [m] (first of month).
List<DateTime> planDatesInMonth(RecurringPayment plan, DateTime m) {
  final out = <DateTime>[];
  var d = plan.nextDate;
  final end = plan.endDate;
  for (var i = 0; i < 240; i++) {
    if (end != null && d.isAfter(DateTime(end.year, end.month, end.day, 23, 59))) {
      break;
    }
    if (d.year == m.year && d.month == m.month) out.add(d);
    if (d.year > m.year || (d.year == m.year && d.month > m.month)) break;
    d = plan.advanceDateFrom(d);
  }
  return out;
}

/// Default month: this month while any instalment is still pending in it,
/// otherwise the next month.
DateTime defaultInstalmentMonth(List<RecurringPayment> plans, DateTime now) {
  final cur = DateTime(now.year, now.month);
  final pending = plans.any((p) => planDatesInMonth(p, cur).isNotEmpty);
  return pending ? cur : DateTime(now.year, now.month + 1);
}

class CardInstalmentsSection extends StatefulWidget {
  final Account card;
  const CardInstalmentsSection({super.key, required this.card});

  @override
  State<CardInstalmentsSection> createState() => _CardInstalmentsSectionState();
}

class _CardInstalmentsSectionState extends State<CardInstalmentsSection> {
  DateTime? _month; // null = automatic (current while pending, else next)

  Account get card => widget.card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final currency =
        card.currency.isEmpty ? app.settings.currency : card.currency;
    String fmt(double v) => formatAmount(v, currency);

    final plans = app.recurring
        .where((r) =>
            r.accountId == card.id &&
            r.recurringType == 'installment' &&
            r.paymentType == 'expense' &&
            !r.isInstallmentEnded)
        .toList();

    final now = DateTime.now();
    final auto = defaultInstalmentMonth(plans, now);
    final month = _month ?? auto;
    final isAuto = _month == null;
    final curMonth = DateTime(now.year, now.month);
    final dueRows = <MapEntry<RecurringPayment, List<DateTime>>>[
      for (final p in plans)
        if (planDatesInMonth(p, month).isNotEmpty)
          MapEntry(p, planDatesInMonth(p, month))
    ];
    final monthTotal = dueRows.fold<double>(
        0, (a, e) => a + e.key.amount * e.value.length);
    final monthLabel = AppDate('MMMM yyyy').format(month);
    final caption = month == curMonth
        ? l10n.card_instalmentsThisMonth
        : (month == DateTime(now.year, now.month + 1) && isAuto
            ? l10n.card_instalmentsNextMonthPaid
            : (month.isBefore(curMonth)
                ? l10n.card_instalmentsPastMonth
                : l10n.card_instalmentsUpcomingMonth));

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Ember.lineStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The screen above already says "Instalment plans", so the block
          // carries only the action: the same fact is not printed twice.
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: EmberPill(
              key: const Key('instNewPlan'),
              label: l10n.card_instalmentNewShort,
              compact: true,
              accent: Ember.accent,
              onTap: () => showModalBottomSheet<void>(
                sheetAnimationStyle: kSheetMotion,
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => InstalmentPurchaseSheet(card: card),
              ),
            ),
          ),
          if (plans.isNotEmpty) ...[
            Row(children: [
              _MonthArrow(
                key: const Key('instMonthPrev'),
                icon: Icons.chevron_left_rounded,
                onTap: () => setState(
                    () => _month = DateTime(month.year, month.month - 1)),
              ),
              Expanded(
                child: Column(children: [
                  Text(monthLabel,
                      style: const TextStyle(
                          color: Ember.text,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(caption,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11, color: Ember.muted)),
                ]),
              ),
              _MonthArrow(
                key: const Key('instMonthNext'),
                icon: Icons.chevron_right_rounded,
                onTap: () => setState(
                    () => _month = DateTime(month.year, month.month + 1)),
              ),
            ]),
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Ember.tint(Ember.accent, 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Ember.tint(Ember.accent, 0.35)),
              ),
              child: Row(children: [
                Flexible(
                  child: Text(l10n.card_instalmentsDueInMonth(monthLabel),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, color: Ember.text)),
                ),
                const Spacer(),
                EmberMoney(
                fmt(monthTotal),
                key: const Key('instMonthTotal'),
                size: 14,
                weight: FontWeight.w800,
              ),
              ]),
            ),
            if (dueRows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(l10n.card_instalmentsNoneInMonth(monthLabel),
                    style: const TextStyle(fontSize: 12, color: Ember.muted)),
              ),
          ],
          if (plans.isEmpty)
            Text(
              l10n.card_instalmentsNone,
              style: const TextStyle(
                  fontSize: 12, height: 1.35, color: Ember.muted),
            )
          else
            for (final entry in dueRows)
              Builder(builder: (_) {
                final plan = entry.key;
                return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecurringDetailScreen(
                        recurring: plan,
                        fmt: fmt,
                      ),
                    ),
                  ),
                  child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Ember.text,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            plan.endDate == null
                                ? l10n.card_noEndDate
                                : l10n.card_instalmentLeft(
                                    Numerals.count(plan.remainingPayments ?? 0),
                                    Numerals.count(plan.totalPayments ?? 0),
                                  ),
                            style: const TextStyle(
                                fontSize: 11.5, color: Ember.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.card_instalmentMonthly(fmt(plan.amount)),
                          style: const TextStyle(
                            color: Ember.text,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // The day names its own month and says what it is,
                        // in the app's own words and formatter.
                        Text(
                          l10n.transactions_due(
                              AppDate('d MMM').format(entry.value.first)),
                          style: const TextStyle(
                              fontSize: 11, color: Ember.muted),
                        ),
                      ],
                    ),
                  ],
                  ),
                ),
              );
              }),
        ],
      ),
    );
  }
}

/// A month back or forward: a quiet round pill rather than a bare icon.
class _MonthArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MonthArrow({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Ember.surfaceAlt,
          shape: BoxShape.circle,
          border: Border.all(color: Ember.lineStrong),
        ),
        child: Icon(icon, size: 18, color: Ember.muted),
      ),
    );
  }
}

class InstalmentPurchaseSheet extends StatefulWidget {
  final Account card;
  const InstalmentPurchaseSheet({super.key, required this.card});

  @override
  State<InstalmentPurchaseSheet> createState() =>
      _InstalmentPurchaseSheetState();
}

class _InstalmentPurchaseSheetState extends State<InstalmentPurchaseSheet> {
  final _nameCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final _monthsCtrl = TextEditingController(text: '6');
  final _everyCtrl = TextEditingController(text: '1');
  final _interestCtrl = TextEditingController();
  final _downCtrl = TextEditingController();
  DateTime _first = DateTime.now();
  String? _categoryId;
  bool _reminderEnabled = false;
  bool _alignToStatement = false;
  bool _submitted = false;
  bool _feeFixed = false; // false = percent, true = fixed amount added once

  @override
  void dispose() {
    _nameCtrl.dispose();
    _totalCtrl.dispose();
    _monthsCtrl.dispose();
    _everyCtrl.dispose();
    _interestCtrl.dispose();
    _downCtrl.dispose();
    super.dispose();
  }

  double get _total =>
      parseAmountText(_totalCtrl.text.replaceAll(',', '').trim()) ?? 0;
  int get _months => int.tryParse(_monthsCtrl.text.trim()) ?? 0;
  int get _every {
    final v = int.tryParse(_everyCtrl.text.trim()) ?? 1;
    return v < 1 ? 1 : v;
  }

  double get _interestPct =>
      parseAmountText(_interestCtrl.text.replaceAll(',', '').trim()) ?? 0;
  double get _down =>
      parseAmountText(_downCtrl.text.replaceAll(',', '').trim()) ?? 0;

  /// Amount actually financed after the down payment, plus interest/fees.
  double get _financed {
    final principal = _total - _down.clamp(0, _total);
    return _feeFixed
        ? principal + _interestPct
        : principal * (1 + _interestPct / 100);
  }

  double get _monthly => _months <= 0 ? 0 : _financed / _months;

  /// First payment date actually used for the plan. When the user turns on
  /// statement-cycle billing, the plan posts on the card's statement day:
  /// the next statement day on or after the picked date. Day-clamped so a
  /// 31st statement day still lands inside short months.
  DateTime get _effectiveFirst {
    final sd = widget.card.statementDay;
    if (!_alignToStatement || sd == null) return _first;
    final picked = DateTime(_first.year, _first.month, _first.day);
    var month = DateTime(picked.year, picked.month, 1);
    var day = sd.clamp(1, DateTime(month.year, month.month + 1, 0).day);
    var candidate = DateTime(month.year, month.month, day);
    if (candidate.isBefore(picked)) {
      month = DateTime(month.year, month.month + 1, 1);
      day = sd.clamp(1, DateTime(month.year, month.month + 1, 0).day);
      candidate = DateTime(month.year, month.month, day);
    }
    return candidate;
  }

  /// Last payment date, stepping with day-clamped month math so e.g. a
  /// 31st-of-January start never overflows into the wrong month.
  DateTime get _lastPayment {
    final probe = RecurringPayment(
      id: '',
      name: '',
      accountId: '',
      categoryId: '',
      amount: 0,
      freqVal: _every,
      freqUnit: 'months',
      startDate: _effectiveFirst,
      nextDate: _effectiveFirst,
    );
    var last = _effectiveFirst;
    for (var i = 1; i < _months; i++) {
      last = probe.advanceDateFrom(last);
    }
    return last;
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || _total <= 0 || _months <= 0) return;
    final categoryId = _categoryId ??
        app.autoCategoryFor(source: 'instalment', title: name);
    final plan = RecurringPayment(
      id: app.newId(),
      name: name,
      accountId: widget.card.id,
      categoryId: categoryId,
      amount: _monthly,
      paymentType: 'expense',
      recurringType: 'installment',
      freqVal: _every,
      freqUnit: 'months',
      startDate: _effectiveFirst,
      nextDate: _effectiveFirst,
      endDate: _lastPayment,
      notes: '',
      reminderEnabled: _reminderEnabled,
    );
    await app.addRecurring(plan);

    // Record the down payment immediately as an expense on this card.
    if (_down > 0) {
      final currency = widget.card.currency.isEmpty
          ? app.settings.currency
          : widget.card.currency;
      await app.addTransaction(AppTransaction(
        id: app.newId(),
        type: 'expense',
        amount: _down,
        description: l10n.card_instalmentDownPaymentDesc(name),
        note: '[instalment:${plan.id}]',
        accountId: widget.card.id,
        categoryId: categoryId,
        date: DateTime.now(),
        currency: currency,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final currency =
        widget.card.currency.isEmpty ? app.settings.currency : widget.card.currency;
    final cats =
        app.userCategories.where((c) => c.type == 'expense').toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.card_instalmentNew,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.card_instalmentDesc,
                border: const OutlineInputBorder(),
                errorText: _submitted && _nameCtrl.text.trim().isEmpty
                    ? l10n.common_required
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _totalCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: const [ThousandsFormatter()],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.card_instalmentTotal,
                      suffixText: currency,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _monthsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.card_instalmentMonths,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _everyCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.card_instalmentEveryN,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _interestCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: const [ThousandsFormatter()],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.card_instalmentInterestPct,
                      suffixText: _feeFixed ? currency : '%',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              key: const ValueKey('feeModeToggle'),
              segments: [
                const ButtonSegment(value: false, label: Text('%')),
                ButtonSegment(value: true, label: Text(currency)),
              ],
              selected: {_feeFixed},
              onSelectionChanged: (v) => setState(() => _feeFixed = v.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _downCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: const [ThousandsFormatter()],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.card_instalmentDownPayment,
                suffixText: currency,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(
                l10n.card_instalmentFirst(
                  AppDate('d MMM yyyy').format(_effectiveFirst),
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _first,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2140),
                );
                if (picked != null) setState(() => _first = picked);
              },
            ),
            if (widget.card.statementDay != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.receipt_long_outlined),
                title: Text(
                  l10n.card_instalmentStatementCycle,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: Text(
                  l10n.card_instalmentStatementCycleSub(
                      Numerals.count(widget.card.statementDay!)),
                  style: const TextStyle(fontSize: 12),
                ),
                value: _alignToStatement,
                onChanged: (v) => setState(() => _alignToStatement = v),
              ),
            Text(l10n.card_instalmentCategory,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            CategoryChipPicker(
              categories: cats,
              selectedId: _categoryId,
              onSelected: (id) => setState(() => _categoryId = id),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.notifications_outlined),
              title: Text(l10n.recurring_reminder,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              subtitle: Text(
                _reminderEnabled
                    ? l10n.recurring_reminderEnabledSub
                    : l10n.recurring_reminderDisabledSub,
                style: const TextStyle(fontSize: 12),
              ),
              value: _reminderEnabled,
              onChanged: (v) => setState(() => _reminderEnabled = v),
            ),
            const SizedBox(height: 4),
            if (_monthly > 0)
              Text(
                l10n.card_instalmentPerMonth(formatAmount(_monthly, currency)),
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            if (_monthly > 0 && (_interestPct > 0 || _down > 0))
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  l10n.card_instalmentTotalCost(
                      formatAmount(_down + _financed, currency)),
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Text(
              l10n.card_instalmentHint,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(l10n.card_instalmentSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
