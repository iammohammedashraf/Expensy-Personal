// lib/widgets/card_instalments_section.dart
// note: Instalment purchases on a credit card are ordinary recurring instalment
// plans whose account is the card, so they already reach the forecast. This
// section surfaces them where the card lives and adds a one-step way to create
// one without leaving the card.
import 'package:flutter/material.dart';
import 'motion.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../screens/recurring_detail_screen.dart';
import '../theme/app_theme.dart';
import 'shared_widgets.dart' show CategoryChipPicker;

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
    final cs = Theme.of(context).colorScheme;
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
    final monthLabel = DateFormat('MMMM yyyy').format(month);
    final caption = month == curMonth
        ? 'This month, with pending instalments'
        : (month == DateTime(now.year, now.month + 1) && isAuto
            ? 'Next month, all of this month is paid'
            : (month.isBefore(curMonth) ? 'Past month' : 'Upcoming month'));

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // The title yields to the button instead of pushing it off a
              // phone's edge.
              Expanded(
                child: Text(
                  l10n.card_instalments,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Flexible(
                child: TextButton.icon(
                  onPressed: () => showModalBottomSheet<void>(
 sheetAnimationStyle: kSheetMotion,
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (_) => InstalmentPurchaseSheet(card: card),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  // The size lives on the Text, not on a ButtonStyle: a
                  // textStyle there replaces the theme's, and the label then
                  // loses the app's font.
                  label: Text(l10n.card_instalmentNew,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ),
            ],
          ),
          if (plans.isNotEmpty) ...[
            Row(children: [
              IconButton(
                key: const Key('instMonthPrev'),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => setState(
                    () => _month = DateTime(month.year, month.month - 1)),
              ),
              Expanded(
                child: Column(children: [
                  Text(monthLabel,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800)),
                  Text(caption,
                      style: TextStyle(
                          fontSize: 11,
                          decoration: TextDecoration.underline,
                          color: cs.primary)),
                ]),
              ),
              IconButton(
                key: const Key('instMonthNext'),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => setState(
                    () => _month = DateTime(month.year, month.month + 1)),
              ),
            ]),
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                Text('Due in $monthLabel',
                    style: const TextStyle(fontSize: 12.5)),
                const Spacer(),
                Text(fmt(monthTotal),
                    key: const Key('instMonthTotal'),
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w800)),
              ]),
            ),
            if (dueRows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('No instalments fall in $monthLabel.',
                    style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface.withValues(alpha: 0.6))),
              ),
          ],
          if (plans.isEmpty)
            Text(
              l10n.card_instalmentsNone,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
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
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.card_instalmentLeft(
                              plan.remainingPayments ?? 0,
                              plan.totalPayments ?? 0,
                            ),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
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
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('d MMM').format(entry.value.first),
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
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
                  DateFormat('d MMM yyyy').format(_effectiveFirst),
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
                      widget.card.statementDay!),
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
