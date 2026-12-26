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
import 'entry_card.dart';
import 'entry_fee_sheet.dart';
import 'app_numeric_keypad.dart';
import '../utils/instalment_math.dart';
import '../utils/numerals.dart';
import '../utils/snackbar.dart';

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

  /// A plan being reopened: its three lines are read back into the sheet, so
  /// what he entered is what he sees.
  final RecurringPayment? existing;

  const InstalmentPurchaseSheet({super.key, required this.card, this.existing});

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
  /// The interest's unit: a rate on what is financed, or a fixed amount
  /// financed and spread the same way.
  bool _interestFixed = false;

  /// The interest as typed, in whichever unit the row is set to.
  String _interestText = '';

  /// The extra fee, charged today from an account.
  String _extraFeeText = '';

  /// The advance fees, paid today together with the down payment.
  String _advanceFeeText = '';
  String _advanceFeeTarget = 'same';
  String? _advanceFeeOtherId;
  String _extraFeeTarget = 'same';
  String? _extraFeeOtherId;
  bool _showKeypad = false;

  @override
  void initState() {
    super.initState();
    final plan = widget.existing;
    if (plan == null) return;
    _nameCtrl.text = plan.name;
    _totalCtrl.text = _plain(plan.price);
    _monthsCtrl.text = '${plan.totalPayments ?? 12}';
    _everyCtrl.text = '${plan.freqVal}';
    _reminderEnabled = plan.reminderEnabled;
    _first = plan.startDate;
    _categoryId = plan.categoryId;
    _interestFixed = plan.interestType == 'amount';
    _interestText = _plain(plan.interestValue);
    _extraFeeText = _plain(plan.extraFeeAmount);
    _advanceFeeText = _plain(plan.advanceFeeAmount);
    // The down payment is not a column on the plan: it is the expense posted
    // with the plan's id in its note. Read back from that row, or a reopened
    // plan opens with no down payment - and the charges, which are written
    // inside `if (_down > 0)`, would show, count in the total, and never be
    // written.
    final app = context.read<AppProvider>();
    final down = _downRow(app, plan.id);
    if (down == null) return;
    _downCtrl.text = _plain(down.amount);
    // Which account pays each charge is read back too: the sheet rewrites both
    // rows on save, so an account it forgot would silently move the charge to
    // the card.
    final extra = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(down.id))
        .firstOrNull;
    // Both sides resolved the way the app resolves an account everywhere: a
    // card with a linked account is paid through the linked one, and comparing
    // a stored balance id to a card id flipped this branch and named the
    // linked account as the payer.
    if (extra != null &&
        app.balanceAccountIdFor(extra.accountId) !=
            app.balanceAccountIdFor(widget.card.id)) {
      _extraFeeTarget = 'other';
      _extraFeeOtherId = extra.accountId;
    }
    final advance = app.transactions
        .where(
            (t) => t.feeGroupId == AppProvider.xadvanceGroupIdFor(down.id))
        .firstOrNull;
    if (advance != null &&
        app.balanceAccountIdFor(advance.accountId) !=
            app.balanceAccountIdFor(widget.card.id)) {
      _advanceFeeTarget = 'other';
      _advanceFeeOtherId = advance.accountId;
    }
  }

  /// The expense that paid this plan's down payment, if it was entered.
  ///
  /// The charge rows carry their parent's note, so a note match alone returns
  /// three rows and whichever comes first: when a charge came first the sheet
  /// opened on it, read its 40 as the down payment, and the next save built
  /// two charges under a charge. The payment is the tagged row that is not a
  /// charge.
  AppTransaction? _downRow(AppProvider app, String planId) => app.transactions
      .where((t) =>
          t.note.contains('[instalment:$planId]') &&
          (t.feeGroupId == null || t.feeGroupId!.isEmpty))
      .firstOrNull;

  /// A stored amount as the sheet shows it: no trailing zeros, and grouped
  /// the way every other figure in the app is. Seeded bare, the price read
  /// "12000.00" on the hero while the total cost three lines down read
  /// "13,140.00" - the same screen writing the same kind of number two ways.
  String _plain(double? v) {
    if (v == null || v <= 0) return '';
    final text =
        v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    return groupThousandsText(text);
  }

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

  double get _interestValue =>
      parseAmountText(_interestText.replaceAll(',', '').trim()) ?? 0;

  double get _extraFeeValue =>
      parseAmountText(_extraFeeText.replaceAll(',', '').trim()) ?? 0;

  double get _advanceFeeValue =>
      parseAmountText(_advanceFeeText.replaceAll(',', '').trim()) ?? 0;
  double get _down =>
      parseAmountText(_downCtrl.text.replaceAll(',', '').trim()) ?? 0;

  /// Anything that makes the plan cost more than its instalments: the total
  /// cost line is about what he pays, so every charge that adds to it counts.
  /// Keying it on the interest and the down payment alone hid the line on a
  /// plan whose only extra cost was a fee.
  bool get _hasCosts =>
      _interestValue > 0 ||
      _down > 0 ||
      _extraFeeValue > 0 ||
      _advanceFeeValue > 0;

  /// Amount actually financed after the down payment, plus interest/fees.
  /// What is repaid across the instalments, from `instalment_math` so the
  /// arithmetic can be proven without a widget tree.
  double get _financed => instalmentFinanced(
        total: _total,
        down: _down,
        interest: _interestValue,
        interestFixed: _interestFixed,
      );

  double get _monthly => instalmentMonthly(
        total: _total,
        down: _down,
        interest: _interestValue,
        interestFixed: _interestFixed,
        months: _months,
      );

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

  /// A number in its unit: a percentage, or an amount in the card's currency.
  String _amountInUnit(
      AppLocalizations l10n, String text, bool fixed, String currencyLabel) {
    final v = parseAmountText(text.replaceAll(',', '').trim()) ?? 0;
    if (v <= 0) return l10n.card_instalmentInterestNone;
    if (fixed) return formatAmount(v, currencyLabel);
    final trimmed =
        v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    return '$trimmed%';
  }

  Future<void> _openInterestSheet() async {
    final app = context.read<AppProvider>();
    final code = widget.card.currency.isEmpty
        ? app.settings.currency
        : widget.card.currency;
    final res = await showEntryFeeSheet(
      context,
      amountText: _interestText,
      target: 'same',
      otherId: null,
      currency: emberCurrencyLabel(
          code, Localizations.localeOf(context).languageCode),
      currencyCode: code,
      sameAccountName: widget.card.name,
      accounts: const [],
      percent: !_interestFixed,
      title: AppLocalizations.of(context)!.card_instalmentInterestLabel,
      // Interest is financed, not charged from an account.
      showAccount: false,
    );
    if (res == null) return;
    setState(() => _interestText = res.amountText);
  }

  Future<void> _openChargeSheet({required bool advance}) async {
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final code = widget.card.currency.isEmpty
        ? app.settings.currency
        : widget.card.currency;
    final res = await showEntryFeeSheet(
      context,
      amountText: advance ? _advanceFeeText : _extraFeeText,
      target: advance ? _advanceFeeTarget : _extraFeeTarget,
      otherId: advance ? _advanceFeeOtherId : _extraFeeOtherId,
      currency: emberCurrencyLabel(
          code, Localizations.localeOf(context).languageCode),
      currencyCode: code,
      sameAccountName: widget.card.name,
      accounts: app.spendableAccounts,
      title: advance
          ? l10n.card_instalmentAdvanceFeeLabel
          : l10n.entry_row_extraFee,
    );
    if (res == null) return;
    setState(() {
      if (advance) {
        _advanceFeeText = res.amountText;
        _advanceFeeTarget = res.target;
        _advanceFeeOtherId = res.otherId;
      } else {
        _extraFeeText = res.amountText;
        _extraFeeTarget = res.target;
        _extraFeeOtherId = res.otherId;
      }
    });
  }

  Future<void> _openExtraFeeSheet() => _openChargeSheet(advance: false);

  Future<void> _openAdvanceFeeSheet() => _openChargeSheet(advance: true);

  Future<void> _save() async {
    setState(() => _submitted = true);
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || _total <= 0 || _months <= 0) return;
    final categoryId = _categoryId ??
        app.autoCategoryFor(source: 'instalment', title: name);
    final currency = widget.card.currency.isEmpty
        ? app.settings.currency
        : widget.card.currency;
    final plan = _plan(name: name, categoryId: categoryId);
    final feeAccountId =
        _extraFeeTarget == 'other' ? _extraFeeOtherId : widget.card.id;
    final advanceFeeAccountId =
        _advanceFeeTarget == 'other' ? _advanceFeeOtherId : widget.card.id;
    final reopened = widget.existing;

    if (reopened == null) {
      await app.addRecurring(plan);
      if (_down > 0) {
        await _postDownPayment(app, plan.id, name, categoryId, currency, l10n,
            feeAccountId, advanceFeeAccountId);
      }
    } else {
      // The refusal comes before the plan is written, not after: a save that
      // refuses and has already rewritten the plan leaves the higher monthly
      // behind the sheet, and the down payment still on the card.
      final down = _downRow(app, plan.id);
      if (_down <= 0 && down != null) {
        // The money already left the card. Clearing the plan's field cannot
        // take a posted expense back, so the save is refused and says why
        // rather than leaving the plan and the card disagreeing.
        if (mounted) {
          showAppSnackbar(context, l10n.card_instalmentDownPosted);
        }
        return;
      }
      // A reopened plan keeps its id: saving it again updates the plan instead
      // of adding a second one beside it.
      await app.updateRecurring(plan);
      if (_down > 0) {
        if (down == null) {
          await _postDownPayment(app, plan.id, name, categoryId, currency,
              l10n, feeAccountId, advanceFeeAccountId);
        } else {
          // The down payment is the row already posted for this plan, so it is
          // edited rather than posted again. The charges are replaced with what
          // the sheet holds now: an edit that left the old fee behind is the
          // drop this round exists to remove, and a cleared fee is one he
          // removed.
          await app.updateTransaction(
            down.copyWith(
              amount: _down,
              description: l10n.card_instalmentDownPaymentDesc(name),
              categoryId: categoryId,
              currency: currency,
            ),
            down,
            feeAmount: _extraFeeValue,
            feeAccountId: feeAccountId,
            advanceFeeAmount: _advanceFeeValue,
            advanceFeeAccountId: advanceFeeAccountId,
          );
        }
      }
    }
    if (mounted) Navigator.pop(context);
  }

  /// The plan as the sheet holds it. On a reopened plan the fields this window
  /// does not ask about - auto-pay and its time, the note, the reminder time,
  /// how many payments have gone - come back exactly as they were.
  RecurringPayment _plan({required String name, required String categoryId}) {
    final base = widget.existing;
    return RecurringPayment(
      id: base?.id ?? context.read<AppProvider>().newId(),
      name: name,
      accountId: widget.card.id,
      categoryId: categoryId,
      amount: _monthly,
      paymentType: base?.paymentType ?? 'expense',
      recurringType: base?.recurringType ?? 'installment',
      freqVal: _every,
      freqUnit: 'months',
      startDate: _effectiveFirst,
      // Moving the first payment moves the schedule; leaving it alone keeps a
      // plan that has already posted a few months where it is.
      nextDate: base == null || base.startDate != _effectiveFirst
          ? _effectiveFirst
          : base.nextDate,
      endDate: _lastPayment,
      paidPayments: base?.paidPayments ?? 0,
      notes: base?.notes ?? '',
      reminderEnabled: _reminderEnabled,
      reminderTime: base?.reminderTime ?? '09:00',
      earlyReminderEnabled: base?.earlyReminderEnabled ?? false,
      autoPayEnabled: base?.autoPayEnabled ?? false,
      autoPayTime: base?.autoPayTime ?? '09:00',
      toAccountId: base?.toAccountId,
      toAmount: base?.toAmount,
      // The plan keeps its interest and its charges, so reopening it reads the
      // same lines it was entered on instead of a bare monthly figure.
      interestType:
          _interestValue > 0 ? (_interestFixed ? 'amount' : 'percent') : null,
      interestValue: _interestValue > 0 ? _interestValue : null,
      extraFeeAmount: _extraFeeValue > 0 ? _extraFeeValue : null,
      advanceFeeAmount: _advanceFeeValue > 0 ? _advanceFeeValue : null,
      price: _total > 0 ? _total : null,
    );
  }


  /// A section heading, drawn the way this app draws every caption: the same
  /// size, weight and tracking the entry screen's review label uses, so a
  /// section here looks like a section everywhere else.
  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            color: Ember.muted,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      );

  /// The down payment, posted today on this card, with both charges under it:
  /// one transaction, two lines - the extra fee and the advance fees.
  Future<void> _postDownPayment(
    AppProvider app,
    String planId,
    String name,
    String categoryId,
    String currency,
    AppLocalizations l10n,
    String? feeAccountId,
    String? advanceFeeAccountId,
  ) async {
    await app.addTransaction(
      AppTransaction(
        id: app.newId(),
        type: 'expense',
        amount: _down,
        description: l10n.card_instalmentDownPaymentDesc(name),
        note: '[instalment:$planId]',
        accountId: widget.card.id,
        categoryId: categoryId,
        date: DateTime.now(),
        currency: currency,
      ),
      feeAmount: _extraFeeValue,
      feeAccountId: feeAccountId,
      advanceFeeAmount: _advanceFeeValue,
      advanceFeeAccountId: advanceFeeAccountId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final app = context.watch<AppProvider>();
    final currency =
        widget.card.currency.isEmpty ? app.settings.currency : widget.card.currency;
    final currencyLabel = emberCurrencyLabel(currency, localeName);
    final cats =
        app.userCategories.where((c) => c.type == 'expense').toList();
    final cat = cats.where((c) => c.id == _categoryId).firstOrNull;
    final cardColor = Color(widget.card.colorValue);

    String money(double v) =>
        formatAmount(v, currency).replaceAll(currency, currencyLabel);

    // The three sections, in the order he reads them: what he is buying, what
    // it costs him, and the plan itself. The price and what it comes to a
    // month are pinned above the scroll, so the answer stays put while the
    // fields under it are filled in.
    final buying = <Widget>[
      EntryTextRow(
        rowKey: const Key('instalmentName'),
        icon: Icons.shopping_bag_outlined,
        label: l10n.card_instalmentDesc,
        controller: _nameCtrl,
        hint: l10n.card_instalmentDesc,
        accent: cardColor,
        showRequiredError: _submitted,
        onChanged: (_) => setState(() {}),
      ),
      EntryTextRow(
        rowKey: const Key('instalmentMonths'),
        icon: Icons.calendar_view_month_rounded,
        label: l10n.card_instalmentMonths,
        controller: _monthsCtrl,
        hint: '6',
        accent: cardColor,
        onChanged: (_) => setState(() {}),
      ),
      EntryTextRow(
        rowKey: const Key('instalmentEvery'),
        icon: Icons.repeat_rounded,
        label: l10n.card_instalmentEveryN,
        controller: _everyCtrl,
        hint: '1',
        accent: cardColor,
        onChanged: (_) => setState(() {}),
      ),
      EntryChoiceRow(
        rowKey: const Key('instalmentFirst'),
        icon: Icons.event_outlined,
        // The date belongs in the value, not in the label too.
        label: l10n.card_instalmentFirst('').trim(),
        value: AppDate('d MMM yyyy', localeName).format(_effectiveFirst),
        placeholder: AppDate('d MMM yyyy', localeName).format(_effectiveFirst),
        accent: cardColor,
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
        EmberRow(
          icon: Icons.receipt_long_outlined,
          label: l10n.card_instalmentStatementCycle,
          labelMaxLines: 2,
          accent: cardColor,
          trailing: Switch(
            value: _alignToStatement,
            activeThumbColor: cardColor,
            onChanged: (v) => setState(() => _alignToStatement = v),
          ),
          onTap: () => setState(() => _alignToStatement = !_alignToStatement),
        ),
      EntryChoiceRow(
        rowKey: const Key('instalmentCategory'),
        icon: Icons.category_outlined,
        label: l10n.card_instalmentCategory,
        // An unset category must not read as the label said twice.
        value: cat?.name,
        placeholder: l10n.shared_widgets_none,
        accent: cardColor,
        onTap: () async {
          final picked = await showEmberOptionSheet<String>(
            context,
            title: l10n.card_instalmentCategory,
            selected: _categoryId,
            options: [for (final c in cats) (c.name, c.id)],
          );
          if (picked != null) setState(() => _categoryId = picked);
        },
      ),
    ];

    final costs = <Widget>[
      // Interest, with its unit inside the line it governs: a rate on what is
      // financed, or a fixed amount financed and spread the same way.
      // The value sits in the row's own value column, before the switch: as a
      // band of its own under the row it read as an empty row that happened to
      // have a number in it.
      EmberRow(
        key: const Key('instalmentInterest'),
        icon: Icons.percent_rounded,
        label: l10n.card_instalmentInterestLabel,
        accent: cardColor,
        hugValue: true,
        labelMaxLines: 2,
        valueWidget: Text(
          _amountInUnit(l10n, _interestText, _interestFixed, currencyLabel),
          key: const Key('instalmentInterestValue'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _interestValue > 0 ? cardColor : Ember.muted,
          ),
        ),
        trailing: EntryPills(
          label: null,
          accent: cardColor,
          options: [
            EntryPillOption(
              label: '%',
              selected: !_interestFixed,
              color: cardColor,
              onTap: () => setState(() => _interestFixed = false),
            ),
            EntryPillOption(
              label: currencyLabel,
              selected: _interestFixed,
              color: cardColor,
              onTap: () => setState(() => _interestFixed = true),
            ),
          ],
        ),
        onTap: _openInterestSheet,
      ),
      // What he pays today. Both charges below are charged from this payment,
      // so it comes before them rather than after.
      EntryTextRow(
        rowKey: const Key('instalmentDown'),
        icon: Icons.savings_outlined,
        label: l10n.card_instalmentDownPayment,
        controller: _downCtrl,
        hint: currencyLabel,
        accent: cardColor,
        onChanged: (_) => setState(() {}),
      ),
    ];

    // The two charges: rows of the costs card, in the same shape as the down
    // payment above them - the name, the line that says when the money leaves,
    // the amount on the value column, and a tap that opens the sheet. As chips
    // under the card they read as an appendix to the form rather than as what
    // the plan costs. They appear once there is a payment to charge them from,
    // or once one is already set.
    final chargeRows = <Widget>[
      if (_down > 0 || _extraFeeValue > 0 || _advanceFeeValue > 0) ...[
        EmberRow(
          key: const Key('instalmentFee'),
          icon: Icons.request_quote_outlined,
          label: l10n.entry_row_extraFee,
          sub: l10n.card_instalmentExtraFeeWhere,
          value: _extraFeeValue > 0 ? money(_extraFeeValue) : null,
          valueColor: cardColor,
          accent: cardColor,
          hugValue: true,
          labelMaxLines: 2,
          onTap: _openExtraFeeSheet,
        ),
        // The advance fees: paid today together with the down payment, and
        // they do not reduce what is financed.
        EmberRow(
          key: const Key('instalmentAdvanceFee'),
          icon: Icons.payments_outlined,
          label: l10n.card_instalmentAdvanceFeeLabel,
          sub: l10n.card_instalmentAdvanceFeeWhere,
          value: _advanceFeeValue > 0 ? money(_advanceFeeValue) : null,
          valueColor: cardColor,
          accent: cardColor,
          hugValue: true,
          labelMaxLines: 2,
          onTap: _openAdvanceFeeSheet,
        ),
      ],
    ];

    final planRows = <Widget>[
      EmberRow(
        icon: Icons.notifications_outlined,
        label: l10n.recurring_reminder,
        accent: cardColor,
        trailing: Switch(
          value: _reminderEnabled,
          activeThumbColor: cardColor,
          onChanged: (v) => setState(() => _reminderEnabled = v),
        ),
        onTap: () => setState(() => _reminderEnabled = !_reminderEnabled),
      ),
    ];

    return EntryCard(
      // A plan opened from its own page is the plan, not a new purchase: the
      // sheet holds its total, its months and its fees, and a title that said
      // "new" over them read as though the edit had started something else.
      title: widget.existing == null
          ? l10n.card_instalmentNew
          : l10n.card_instalmentEdit,
      pinnedTop: EntryAmountHero(
        controller: _totalCtrl,
        currencyLabel: currencyLabel,
        eyebrow: l10n.card_instalmentTotal,
        meta: _monthly > 0
            ? l10n.card_instalmentPerMonth(money(_monthly))
            : null,
        accent: cardColor,
        dotColor: cardColor,
        // Pinned, the hero keeps a line of the form on screen underneath it:
        // on a short phone the full-size figure took the room the first field
        // needed.
        size: MediaQuery.sizeOf(context).height < 720 ? 34 : 42,
        onTapAmount: () => setState(() => _showKeypad = true),
      ),
      rows: const <Widget>[],
      extras: [
        _sectionLabel(l10n.card_instalmentSectionBuying),
        EmberGroup(children: buying),
        const SizedBox(height: 16),
        _sectionLabel(l10n.card_instalmentSectionCosts),
        EmberGroup(children: [...costs, ...chargeRows]),

        if (_monthly > 0 && _hasCosts) ...[
          const SizedBox(height: 12),
          // Everything he pays: what leaves today and what is repaid. The
          // advance fees are cash out today, so they belong here too.
          Text(
            l10n.card_instalmentTotalCost(money(instalmentCashToday(
                    down: _down,
                    extraFee: _extraFeeValue,
                    advanceFee: _advanceFeeValue) +
                _financed)),
            key: const Key('instalmentTotalCost'),
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Ember.muted),
          ),
        ],
        const SizedBox(height: 16),
        _sectionLabel(l10n.card_instalmentSectionPlan),
        // The plan in one line, first: how many payments, what each one is,
        // the account it comes from and when the first one lands. The settings
        // under it are settings, not the plan.
        if (_monthly > 0) ...[
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
            child: Text(
            l10n.card_instalmentSchedule(
              Numerals.count(_months),
              money(_monthly),
              widget.card.name,
              AppDate('d MMM', localeName).format(_effectiveFirst),
            ),
              key: const Key('instalmentSchedule'),
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                fontWeight: FontWeight.w700,
                color: Ember.text,
              ),
            ),
          ),
        ],
        EmberGroup(children: planRows),
        const SizedBox(height: 10),
        Text(
          l10n.card_instalmentHint,
          style: const TextStyle(
            fontSize: 11.5,
            height: 1.35,
            color: Ember.faint,
          ),
        ),
      ],
      keypad: _showKeypad && MediaQuery.of(context).viewInsets.bottom < 100
          ? AppNumericKeypad(
              compact: true,
              controller: _totalCtrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      // The button under a plan he opened says what it will do to that plan,
      // not what it would do to a new one.
      saveLabel: widget.existing == null
          ? l10n.card_instalmentSave
          : l10n.card_instalmentSaveEdit,
      saveKey: const Key('instalmentSave'),
      saveColor: cardColor,
      saveLabelColor: Colors.white,
      onSave: _save,
    );
  }
}
