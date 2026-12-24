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
import '../providers/aggregations.dart';
import '../screens/recurring_detail_screen.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/ember_motion.dart';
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

/// What is still to be paid across a set of plans, and the month the last
/// payment lands. One function, used by the card's line and by the screen's
/// header, so two figures that are supposed to be the same cannot come out a
/// piastre apart.
///
/// Remaining is the sum of what each plan still owes, not the original total
/// minus one payment: a settled plan contributes nothing, and its row already
/// reads zero. The last payment is stepped from the plan's own next date, so it
/// is a computed month rather than a stored estimate.
({double remaining, double original, DateTime? lastPayment}) planTotals(
  Iterable<RecurringPayment> plans, {
  required String currency,
  required double Function(double amount, String currency) toMain,
}) {
  var remaining = 0.0;
  var original = 0.0;
  DateTime? last;
  for (final p in plans) {
    remaining += toMain(p.remainingAmount, currency);
    original += toMain(p.totalAmount, currency);
    final left = p.remainingPayments ?? 0;
    if (left <= 0) continue;
    var d = p.nextDate;
    for (var i = 1; i < left; i++) {
      d = p.advanceDateFrom(d);
    }
    if (last == null || d.isAfter(last)) last = d;
  }
  return (remaining: remaining, original: original, lastPayment: last);
}

class CardInstalmentsSection extends StatefulWidget {
  final Account card;

  /// The month the block describes. When the screen above owns the month
  /// control it passes it in here, and the block drops its own pager and its
  /// own month title: the month is stated once, at the top of the screen.
  final DateTime? month;

  const CardInstalmentsSection({super.key, required this.card, this.month});

  @override
  State<CardInstalmentsSection> createState() => _CardInstalmentsSectionState();
}

class _CardInstalmentsSectionState extends State<CardInstalmentsSection> {
  /// Which month is on screen, as an offset from this month. Null means the
  /// month the block opens on: this one while anything is still pending.
  int? _monthOffset;

  /// The month the block opens on when he has not swiped: 0 unless everything
  /// this month is already paid, in which case the next month with something
  /// in it.
  int _autoOffset = 0;

  late final PageController _pager;
  static const int _baseIndex = 12;
  static const int _monthPages = 60;

  Account get card => widget.card;

  List<RecurringPayment> _plansFor(AppProvider app) => app.recurring
      .where((r) =>
          r.accountId == card.id &&
          r.recurringType == 'installment' &&
          r.paymentType == 'expense' &&
          !r.isInstallmentEnded)
      .toList();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final auto = defaultInstalmentMonth(_plansFor(context.read<AppProvider>()), now);
    final cur = DateTime(now.year, now.month);
    _autoOffset = (auto.year - cur.year) * 12 + (auto.month - cur.month);
    _pager = PageController(initialPage: _baseIndex + _autoOffset);
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final currency =
        card.currency.isEmpty ? app.settings.currency : card.currency;
    String fmt(double v) => formatAmount(v, currency);

    final plans = _plansFor(app);

    final now = DateTime.now();
    final curMonth = DateTime(now.year, now.month);
    final offset = _monthOffset ?? _autoOffset;
    final owned = widget.month == null;
    final month = widget.month ??
        DateTime(curMonth.year, curMonth.month + offset);
    final dueRows = <MapEntry<RecurringPayment, List<DateTime>>>[
      for (final p in plans)
        if (planDatesInMonth(p, month).isNotEmpty)
          MapEntry(p, planDatesInMonth(p, month))
    ];
    final monthTotal = dueRows.fold<double>(
        0, (a, e) => a + e.key.amount * e.value.length);
    final monthLabel = AppDate('MMMM yyyy').format(month);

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
            // The month is a title he swipes, not two arrows that read like a
            // form control: the strip itself moves and the month under his
            // finger is the one the figures below describe.
            if (owned)
            // Tall enough for the Arabic line box: at 32 the Tajawal month
            // was clipped at the top of the pager in Arabic while the Latin
            // one fitted.
            SizedBox(
              height: 42,
              child: PageView.builder(
                key: const Key('instMonthPager'),
                controller: _pager,
                itemCount: _monthPages,
                onPageChanged: (i) => setState(() {
                  _monthOffset = i - _baseIndex;
                }),
                itemBuilder: (_, i) {
                  final m = DateTime(curMonth.year, curMonth.month + (i - _baseIndex));
                  final selected = i - _baseIndex == offset;
                  return Center(
                    child: Text(
                      AppDate('MMMM yyyy').format(m),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected ? Ember.text : Ember.faint,
                        fontSize: selected ? 15.5 : 13.5,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            // The block's first answer: what this month costs him, in one
            // figure, before any plan is named.
            EmberAmountTile(
              key: const Key('instMonthTotal'),
              // The label names the month too: "Due this month" over a
              // month that is not this one read as a different figure.
              label: l10n.card_instalmentsDueInMonth(monthLabel),
              amount: fmt(monthTotal),
              color: Ember.accent,
              size: 20,
            ),
            // The line he asked to sit beside the month's own figure: what the
            // rest of the plans costs him a month, from what is still due and
            // the months left before the last payment lands.
            Builder(builder: (_) {
              final t = planTotals(plans,
                  currency: currency, toMain: app.convertToMain);
              final last = t.lastPayment;
              if (t.remaining <= 0 || last == null) return const SizedBox.shrink();
              // What this month itself still takes: it comes out of the pot
              // before the rest is divided, so the months on the line are the
              // months the money is actually divided across.
              final thisMonthDue = plans.fold<double>(
                  0,
                  (a, p) =>
                      a +
                      p.amount *
                          planDatesInMonth(p, DateTime(now.year, now.month))
                              .length);
              final setAside = setAsidePerMonth(t.remaining, last, now,
                  dueThisMonth: thisMonthDue);
              final amount = fmt(setAside.perMonth);
              // Arabic takes a plural for three to ten and the singular for
              // eleven and up, so the count picks the sentence rather than
              // being dropped into one form.
              final line = setAside.monthsLeft <= 0
                  ? l10n.card_instalmentsSetAsideDueNow
                  : setAside.monthsLeft == 1
                      ? l10n.card_instalmentsSetAsideOneMonth(amount)
                      : setAside.monthsLeft == 2
                          ? l10n.card_instalmentsSetAsideTwoMonths(amount)
                          : setAside.monthsLeft <= 10
                              ? l10n.card_instalmentsSetAsideMonths(amount,
                                  Numerals.count(setAside.monthsLeft))
                              : l10n.card_instalmentsSetAsideManyMonths(amount,
                                  Numerals.count(setAside.monthsLeft));
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  line,
                  key: const Key('instSetAside'),
                  style: const TextStyle(fontSize: 12, color: Ember.muted),
                ),
              );
            }),
            if (dueRows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(l10n.card_instalmentsNoneInMonth(monthLabel),
                    style: const TextStyle(fontSize: 12, color: Ember.muted)),
              ),
            // What the month above is a slice of: what is left across this
            // card's plans, out of what they started at, and when the last
            // payment lands. Absent entirely when nothing is open.
            if (plans.isNotEmpty)
              Builder(builder: (_) {
                final t = planTotals(plans,
                    currency: currency, toMain: app.convertToMain);
                if (t.remaining <= 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.card_instalmentsRemainingLine(
                        fmt(t.remaining),
                        fmt(t.original),
                        t.lastPayment == null
                            ? ''
                            : AppDate('MMMM yyyy').format(t.lastPayment!)),
                    key: const Key('instCardRemaining'),
                    style: const TextStyle(fontSize: 12, color: Ember.muted),
                  ),
                );
              }),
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
                final total = plan.totalPayments ?? 0;
                final left = plan.remainingPayments ?? 0;
                final paid = total - left;
                final progress = total <= 0 ? 0.0 : (paid / total).clamp(0.0, 1.0);
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.push(
                      context,
                      EmberMotion.page((_) => RecurringDetailScreen(
                            recurring: plan,
                            fmt: fmt,
                          )),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                            child: Text(
                              plan.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Ember.text,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // What is still owed on the plan, not only what this
                          // month takes.
                          EmberMoney(
                            fmt(plan.remainingAmount),
                            size: 13,
                            weight: FontWeight.w800,
                            color: Ember.text,
                          ),
                        ]),
                        const SizedBox(height: 6),
                        // What is left, in payments and in money, as one bar.
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            height: 8,
                            width: double.infinity,
                            color: Ember.surfaceAlt,
                            child: FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: progress,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Ember.accent,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(children: [
                          Text(
                            l10n.card_instalmentLeft(
                                Numerals.count(left), Numerals.count(total)),
                            style: const TextStyle(
                                fontSize: 11, color: Ember.muted),
                          ),
                          const Spacer(),
                          Text(
                            l10n.transactions_due(
                                AppDate('d MMM').format(entry.value.first)),
                            style: const TextStyle(
                                fontSize: 11, color: Ember.muted),
                          ),
                        ]),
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
            PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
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
            )),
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
