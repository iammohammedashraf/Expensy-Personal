// lib/screens/gam3ya_screen.dart
// note: جمعية circles - rotating savings groups. Each circle knows its monthly
// instalment, how many months it runs, when the user's turn comes, and how many
// instalments were already paid before the app started tracking. The money
// itself still moves through ordinary transactions; this screen only keeps the
// schedule and shows it honestly (paid, remaining, next due, payout).
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/gam3ya_sheets.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';
import 'gam3ya_detail_screen.dart';
import '../utils/numerals.dart';

class Gam3yaScreen extends StatefulWidget {
  const Gam3yaScreen({super.key});

  @override
  State<Gam3yaScreen> createState() => _Gam3yaScreenState();
}

class _Gam3yaScreenState extends State<Gam3yaScreen> {
  /// The one question this screen answers is "where does each circle stand, and
  /// what is still due". The filter is how a figure becomes an action: the
  /// count of circles due this month narrows the list to exactly those.
  String _filter = 'all'; // all | due | done

  /// The month this circle is waiting on, or null when it is paid up.
  int? _dueIndex(Gam3ya g, AppProvider app, DateTime today) {
    final tracked = app.gam3yaTrackedPaid(g.id);
    final paid = g.paidMonths(today, tracked: tracked);
    if (paid >= g.durationMonths) return null;
    return paid;
  }

  bool _isPaidUp(Gam3ya g, AppProvider app, DateTime today) =>
      _dueIndex(g, app, today) == null;

  /// What "due" has to mean to be honest. `_isDueThisMonth` only answers "is a
  /// payment expected in this calendar month", so a circle six months behind
  /// reads as nothing at all. A period whose date has passed and that has not
  /// been paid is owed, whatever month it fell in.
  ({int count, DateTime? oldest}) _overdue(
          Gam3ya g, AppProvider app, DateTime today) =>
      gam3yaOverdue(g, app, today);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final circles = app.gam3yas;
    final today = DateTime.now();

    final owedCount =
        circles.where((g) => _overdue(g, app, today).count > 0).length;
    final doneCount = circles.where((g) => _isPaidUp(g, app, today)).length;
    final visible = switch (_filter) {
      'due' => circles.where((g) => _overdue(g, app, today).count > 0).toList(),
      'done' => circles.where((g) => _isPaidUp(g, app, today)).toList(),
      _ => circles,
    };
    final index = switch (_filter) { 'due' => 1, 'done' => 2, _ => 0 };

    return Scaffold(
      backgroundColor: Ember.bg,
      body: EmberPage(
        glowColor: const Color(0x00000000),
        child: Column(
          children: [
            EmberHeader(
              title: l10n.gam3ya_title,
              // The card below carries what is owed. A second clause here said
              // "nothing due this month" directly above a card saying
              // otherwise, so the header only counts circles now.
              subtitle: l10n.gam3ya_headerSub(
                  circles.length, Numerals.count(circles.length)),
              onBack: () => Navigator.maybePop(context),
            ),
            if (circles.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: EmberSegmented(
                  segments: [
                    EmberSegment(
                        '${l10n.gam3ya_filterAll} · ${Numerals.count(circles.length)}',
                        Ember.accent),
                    EmberSegment(
                        '${l10n.gam3ya_filterDue} · ${Numerals.count(owedCount)}',
                        Ember.accent),
                    EmberSegment(
                        '${l10n.gam3ya_filterPaid} · ${Numerals.count(doneCount)}',
                        Ember.accent),
                  ],
                  index: index,
                  onChanged: (i) {
                    AppHaptics.tap(context, HapticStrength.selection);
                    setState(() => _filter =
                        switch (i) { 1 => 'due', 2 => 'done', _ => 'all' });
                  },
                ),
              ),
            Expanded(
              child: circles.isEmpty
                  ? EmptyState(
                      icon: Icons.groups_2_outlined,
                      message: l10n.gam3ya_empty,
                      action: Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Ember.saveExpense,
                            foregroundColor: Ember.saveText,
                            minimumSize: const Size(0, 46),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () => _openSheet(context, l10n, app, null),
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: Text(l10n.gam3ya_add,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                    )
                  : visible.isEmpty
                      ? EmptyState(
                          icon: Icons.filter_alt_off_outlined,
                          message: l10n.gam3ya_noneInView,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 132),
                          itemCount: visible.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) => FadeSlideIn(
                            index: i,
                            child: _card(context, l10n, app, visible[i], today),
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: circles.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: () => _openSheet(context, l10n, app, null),
              backgroundColor: Ember.saveExpense,
              foregroundColor: Ember.saveText,
              tooltip: l10n.gam3ya_add,
              child: const Icon(Icons.add_rounded),
            ),
    );
  }

  Widget _card(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    Gam3ya g,
    DateTime today,
  ) {
    final currency = g.currency.isEmpty ? app.settings.currency : g.currency;
    String fmt(double v) => formatAmount(v, currency);
    final tracked = app.gam3yaTrackedPaid(g.id);
    final paid = g.paidMonths(today, tracked: tracked);
    final remaining = g.remainingMonths(today, tracked: tracked);
    final next = app.gam3yaNextDueDate(g);
    final overdue = gam3yaOverdue(g, app, today);
    final progress =
        g.durationMonths <= 0 ? 0.0 : (paid / g.durationMonths).clamp(0.0, 1.0);
    final payoutDue = g.payoutDue(today);
    final derivedTurn = app.derivedGam3yaTurn(g);
    final turnKnown = g.hasTurn || derivedTurn != null;

    return EmberCard(
      padding: const EdgeInsets.all(16),
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => Gam3yaDetailScreen(gam3yaId: g.id)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  g.name.isEmpty ? l10n.gam3ya_title : g.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Ember.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined, size: 18),
                color: Ember.faint,
                onPressed: () => _openSheet(context, l10n, app, g),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline, size: 18),
                color: Ember.faint,
                onPressed: () => _confirmDelete(context, l10n, app, g),
              ),
            ],
          ),
          Text(
            l10n.gam3ya_ofPaid(
                Numerals.count(paid), Numerals.count(g.durationMonths)),
            style: const TextStyle(
              color: Ember.muted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Ember.surfaceAlt,
              valueColor: const AlwaysStoppedAnimation<Color>(Ember.accent),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _stat(l10n.gam3ya_monthly, fmt(g.monthlyAmount)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _stat(
                  l10n.gam3ya_remaining,
                  remaining == 0
                      ? l10n.gam3ya_fullyPaid
                      // "Remaining / 7 months left" said the same word
                      // twice; the label does that work.
                      : l10n.gam3ya_monthsCount(
                          remaining, Numerals.count(remaining)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.savings_outlined, size: 15, color: Ember.income),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  // The date lives on the turn row below; printing it here as
                  // well was the same fact twice in two consecutive rows.
                  g.payoutDate == null
                      ? l10n.gam3ya_payoutNoTurn(fmt(g.payoutAmount))
                      : l10n.gam3ya_payoutAmount(fmt(g.payoutAmount)),
                  style: const TextStyle(
                    color: Ember.income,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // The turn, on the card: the forecast reads it from here, so it is
          // never a question asked in chat. A circle with no turn says so in
          // words and says what that costs it, rather than showing a zero that
          // reads as a real month.
          InkWell(
            key: const Key('gam3yaTurnRow'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openSheet(context, l10n, app, g),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Ember.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color:
                        turnKnown ? Ember.lineStrong : const Color(0x33FF9A82)),
              ),
              child: Row(
                children: [
                  Icon(Icons.event_repeat_rounded,
                      size: 16, color: turnKnown ? Ember.muted : Ember.faint),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.gam3ya_turnRow,
                          style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (!g.hasTurn && derivedTurn != null)
                          Text(
                            l10n.gam3ya_turnDerived(AppDate('d MMM yyyy')
                                .format(g.dueDateForMonth(derivedTurn - 1))),
                            style: const TextStyle(
                                color: Ember.faint, fontSize: 10.5),
                          )
                        else if (!turnKnown)
                          Text(
                            l10n.gam3ya_turnUnsetHint,
                            style: const TextStyle(
                                color: Ember.faint, fontSize: 10.5),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    g.hasTurn
                        ? l10n.gam3ya_turnValue(
                            Numerals.count(g.turnMonth),
                            AppDate('d MMM yyyy').format(g.payoutDate!),
                          )
                        : (derivedTurn == null
                            ? l10n.gam3ya_turnNotSet
                            : l10n.gam3ya_turnValue(
                                Numerals.count(derivedTurn),
                                AppDate('d MMM yyyy')
                                    .format(g.dueDateForMonth(derivedTurn - 1)),
                              )),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      // A turn already behind us with the pot not received is
                      // the case the forecast has to assume away: say it here
                      // in the same colour as that assumption.
                      color: (!g.payoutReceived &&
                              g.payoutDate != null &&
                              g.payoutDate!.isBefore(today))
                          ? Ember.danger
                          : (turnKnown ? Ember.text : Ember.muted),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded,
                      size: 16, color: Ember.faint),
                ],
              ),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.savings_outlined, size: 15, color: Ember.faint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.gam3ya_potReceived,
                  style: const TextStyle(
                    color: Ember.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Switch.adaptive(
                key: const Key('gam3yaPotReceived'),
                value: g.payoutReceived,
                activeTrackColor: Ember.income,
                onChanged: (v) {
                  AppHaptics.tap(context, HapticStrength.light);
                  if (v) {
                    app.markGam3yaPayoutReceivedOnly(g);
                  } else {
                    app.undoGam3yaPayout(g);
                  }
                },
              ),
            ],
          ),
          if (overdue.count > 0) ...[
            Row(
              key: const Key('gam3yaOverdue'),
              children: [
                const Icon(Icons.error_outline_rounded,
                    size: 15, color: Ember.danger),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.gam3ya_overdueLine(
                        overdue.count,
                        Numerals.count(overdue.count),
                        AppDate('d MMM yyyy').format(overdue.oldest!)),
                    style: const TextStyle(
                      color: Ember.danger,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          // Only when nothing is waiting on a payment: an unpaid period
          // already shows its date and its button below, and the same date
          // printed twice is the same fact reported twice.
          if (next == null) ...[
            Row(
              children: [
                const Icon(Icons.event_outlined, size: 15, color: Ember.faint),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.gam3ya_finished,
                    style: const TextStyle(
                      color: Ember.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (payoutDue || g.payoutReceived) ...[
            const SizedBox(height: 10),
            GestureDetector(
              key: const Key('payoutPill'),
              behavior: HitTestBehavior.opaque,
              onTap: g.payoutReceived
                  ? () => _payoutMenu(context, l10n, app, g)
                  : null,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Ember.income.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Ember.income.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Icon(
                      g.payoutReceived
                          ? Icons.check_circle_outline
                          : Icons.savings_outlined,
                      size: 16,
                      color: Ember.income,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        g.payoutReceived
                            ? l10n.gam3ya_payoutReceived
                            : l10n.gam3ya_payoutReady(
                                fmt(g.payoutAmount),
                                AppDate('d MMM yyyy').format(g.payoutDate!),
                              ),
                        style: const TextStyle(
                          color: Ember.text,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ),
                    if (!g.payoutReceived)
                      TextButton(
                        onPressed: () {
                          AppHaptics.tap(context, HapticStrength.light);
                          showGam3yaLogSheet(context,
                              circle: g, mode: Gam3yaSheetMode.payout);
                        },
                        child: Text(l10n.gam3ya_markReceived),
                      )
                    else
                      const Icon(Icons.more_horiz_rounded,
                          size: 18, color: Ember.faint),
                  ],
                ),
              ),
            ),
          ],
          // The month this circle is waiting on, with the way to record it.
          if (_dueIndex(g, app, today) != null) ...[
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: Text(
                  l10n.gam3ya_nextDueLine(
                      AppDate('d MMM yyyy')
                          .format(g.dueDateForMonth(_dueIndex(g, app, today)!)),
                      fmt(g.monthlyAmount)),
                  style: const TextStyle(
                    color: Ember.faint,
                    fontSize: 11.5,
                  ),
                ),
              ),
              TextButton(
                key: Key('gam3yaCardPay${g.id}'),
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  showGam3yaLogSheet(context,
                      circle: g,
                      mode: Gam3yaSheetMode.pay,
                      index: _dueIndex(g, app, today));
                },
                child: Text(l10n.gam3ya_markPaid),
              ),
            ]),
          ],
        ],
      ),
    );
  }

  void _payoutMenu(
      BuildContext context, AppLocalizations l10n, AppProvider app, Gam3ya g) {
    showModalBottomSheet<void>(
      sheetAnimationStyle: kSheetMotion,
      context: context,
      // The shell draws its own handle; two of them stacked read as a stray bar.
      backgroundColor: Ember.surface,
      barrierColor: const Color(0xCC000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: Ember.lineStrong),
      ),
      builder: (ctx) => EmberTheme(
        child: SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              key: const Key('payoutEdit'),
              leading: const Icon(Icons.edit_outlined, color: Ember.muted),
              title: Text(l10n.gam3ya_editPayoutTitle),
              onTap: () {
                Navigator.pop(ctx);
                final rec = app.gam3yaPayoutRecord(g.id);
                showGam3yaLogSheet(context,
                    circle: g,
                    mode: rec == null
                        ? Gam3yaSheetMode.payout
                        : Gam3yaSheetMode.editPayout,
                    record: rec);
              },
            ),
            ListTile(
              key: const Key('payoutUndo'),
              leading: const Icon(Icons.undo_rounded, color: Ember.danger),
              title: Text(l10n.gam3ya_markUnreceived),
              onTap: () async {
                Navigator.pop(ctx);
                await app.undoGam3yaPayout(g);
              },
            ),
          ]),
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Ember.faint,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            maxLines: 1,
            style: const TextStyle(
              color: Ember.text,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    Gam3ya g,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.gam3ya_delete),
        content: Text(l10n.gam3ya_deleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.gam3ya_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.gam3ya_delete),
          ),
        ],
      ),
    );
    if (ok == true) await app.deleteGam3yaWithUndo(g.id);
  }

  Future<void> _openSheet(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    Gam3ya? existing,
  ) =>
      openGam3yaSheet(context, existing);
}

/// Owed periods: dates that have passed with no payment recorded against them.
({int count, DateTime? oldest}) gam3yaOverdue(
    Gam3ya g, AppProvider app, DateTime today) {
  final paid = g.paidMonths(today, tracked: app.gam3yaTrackedPaid(g.id));
  final day = DateTime(today.year, today.month, today.day);
  // Walk forward from the first unpaid period, which is the one the card's
  // next-due row names. Starting anywhere else (the circle's first period, or
  // elapsed-minus-paid) can print a date earlier than the row directly below
  // it, and this is the one number where a month of drift reads as owing less.
  var count = 0;
  DateTime? oldest;
  for (var i = paid; i < g.durationMonths; i++) {
    final due = g.dueDateForMonth(i);
    if (due.isAfter(day)) break;
    oldest ??= due;
    count++;
  }
  return (count: count, oldest: oldest);
}

Future<void> openGam3yaSheet(BuildContext context, Gam3ya? existing) async {
  await showModalBottomSheet<void>(
    sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // The shell draws its own handle; two stacked read as a stray bar.
    backgroundColor: Ember.surface,
    barrierColor: const Color(0xCC000000),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      side: BorderSide(color: Ember.lineStrong),
    ),
    builder: (_) => EmberTheme(
      child: SafeArea(top: false, child: _Gam3yaSheet(existing: existing)),
    ),
  );
}

class _Gam3yaSheet extends StatefulWidget {
  final Gam3ya? existing;
  const _Gam3yaSheet({this.existing});

  @override
  State<_Gam3yaSheet> createState() => _Gam3yaSheetState();
}

class _Gam3yaSheetState extends State<_Gam3yaSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _monthsCtrl;
  late final TextEditingController _startCtrl;
  late final TextEditingController _paidCtrl;
  late final TextEditingController _turnCtrl;
  late final TextEditingController _noteCtrl;
  // The date picker edits a date value, not the localized display text.
  late DateTime _startAt;
  late final TextEditingController _feeCtrl;
  String _frequency = 'monthly';
  String? _accountId;
  bool _reminder = false;
  bool _autoPay = false;
  bool _payoutReceived = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _amountCtrl = TextEditingController(
      text: e == null
          ? ''
          : e.monthlyAmount.toStringAsFixed(2).replaceAll('.00', ''),
    );
    _monthsCtrl =
        TextEditingController(text: e == null ? '' : '${e.durationMonths}');
    _startAt = e?.startDate ?? DateTime.now();
    _startCtrl = TextEditingController(text: _fmtDate(_startAt));
    _paidCtrl =
        TextEditingController(text: e == null ? '0' : '${e.monthsPaid}');
    // Blank means the circle has no turn the app can trust yet. It is not
    // filled with a default: an invented position is what the forecast would
    // then present as fact.
    // An old row's turn_month 1 is the default it was created with, not a
    // position he chose, so it opens blank like any other unset turn.
    _turnCtrl = TextEditingController(
        text: e == null || !e.hasTurn ? '' : '${e.turnMonth}');
    _noteCtrl = TextEditingController(text: e?.notes ?? '');
    _feeCtrl = TextEditingController(
      text: e?.adminFee == null
          ? ''
          : e!.adminFee!.toStringAsFixed(2).replaceAll('.00', ''),
    );
    _frequency = e?.frequency ?? 'monthly';
    _accountId = e?.accountId;
    _reminder = e?.reminderEnabled ?? false;
    _autoPay = e?.autoPay ?? false;
    _payoutReceived = e?.payoutReceived ?? false;
  }

  static String _fmtDate(DateTime d) => AppDate('d MMM yyyy').format(d);

  DateTime _dueAt(DateTime start, int i) {
    if (_frequency == 'weekly') return start.add(Duration(days: 7 * i));
    if (_frequency == 'biweekly') return start.add(Duration(days: 14 * i));
    final m = DateTime(start.year, start.month + i, 1);
    final last = DateTime(m.year, m.month + 1, 0).day;
    return DateTime(m.year, m.month, start.day > last ? last : start.day);
  }

  /// The start date is the first scheduled contribution, not cycle zero.
  DateTime? get _lastContribution {
    final periods = int.tryParse(_monthsCtrl.text.trim()) ?? 0;
    return periods <= 0 ? null : _dueAt(_startAt, periods - 1);
  }

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );

  Future<void> _pickStart() async {
    final d = await _pick(_startAt);
    if (!mounted || d == null) return;
    setState(() {
      _startAt = d;
      _startCtrl.text = _fmtDate(d);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _monthsCtrl.dispose();
    _startCtrl.dispose();
    _paidCtrl.dispose();
    _turnCtrl.dispose();
    _noteCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    final app = context.read<AppProvider>();
    final name = _nameCtrl.text.trim();
    final amount =
        parseAmountText(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0;
    final months = int.tryParse(_monthsCtrl.text.trim()) ?? 0;
    final start = _startAt;
    final paid = int.tryParse(_paidCtrl.text.trim()) ?? 0;
    final turn = int.tryParse(_turnCtrl.text.trim()) ?? 0;
    if (name.isEmpty || amount <= 0 || months <= 0) return;

    final circle = Gam3ya(
      id: widget.existing?.id ?? app.newId(),
      name: name,
      monthlyAmount: amount,
      durationMonths: months,
      startDate: start,
      monthsPaid: paid < 0 ? 0 : (paid > months ? months : paid),
      turnMonth: turn < 1 ? 0 : (turn > months ? months : turn),
      // Saving the field is what turns a stored number into a position he
      // chose, month 1 included. A blank field leaves the flag off.
      turnMonthSet: turn >= 1,
      accountId: _accountId,
      currency: widget.existing?.currency ?? app.settings.currency,
      payoutReceived: _payoutReceived,
      notes: _noteCtrl.text.trim(),
      createdAt: widget.existing?.createdAt,
      memberCount: widget.existing?.memberCount ?? 0,
      adminFee: parseAmountText(_feeCtrl.text.replaceAll(',', '').trim()),
      frequency: _frequency,
      reminderEnabled: _reminder,
      reminderDay: widget.existing?.reminderDay ?? 1,
      reminderTime: widget.existing?.reminderTime ?? '09:00',
      autoPay: _autoPay,
    );
    if (widget.existing == null) {
      await app.addGam3ya(circle);
    } else {
      await app.updateGam3ya(circle);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final currency = widget.existing?.currency ?? app.settings.currency;
    final lastContribution = _lastContribution;
    final amount = parseAmountText(_amountCtrl.text) ?? 0;
    final periods = int.tryParse(_monthsCtrl.text.trim()) ?? 0;
    final total = amount > 0 && periods > 0 ? amount * periods : null;
    Widget pair(Widget first, Widget second) => LayoutBuilder(
          builder: (context, bounds) {
            if (bounds.maxWidth < 330 ||
                MediaQuery.textScalerOf(context).scale(16) > 18) {
              return Column(
                  children: [first, const SizedBox(height: 8), second]);
            }
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: first),
              const SizedBox(width: 12),
              Expanded(child: second),
            ]);
          },
        );
    // SheetShell owns the keyboard inset and the horizontal padding; adding
    // either here again squeezed the form to nothing.
    return SheetShell(
      showHandle: true,
      fadeAtRest: true,
      maxHeightFactor: 1,
      title: widget.existing == null ? l10n.gam3ya_add : l10n.gam3ya_edit,
      // The form is long and the save bar is pinned, so the last field can
      // never sit behind it and the bar is reachable without scrolling.
      pinnedBottom: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(children: [
          Expanded(
              child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Ember.muted,
              side: const BorderSide(color: Ember.lineStrong),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => Navigator.maybePop(context),
            child: Text(l10n.shared_widgets_cancel),
          )),
          const SizedBox(width: 12),
          Expanded(
              child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Ember.saveIncome,
              foregroundColor: Ember.saveText,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: _save,
            child: Text(
              widget.existing == null
                  ? l10n.settings_save
                  : l10n.accounts_saveChanges,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          )),
        ]),
      ),
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                labelText: l10n.gam3ya_name,
                border: const OutlineInputBorder(),
                errorText: _submitted && _nameCtrl.text.trim().isEmpty
                    ? l10n.common_required
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('gam3yaMonthly'),
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: const [ThousandsFormatter()],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      labelText: l10n.gam3ya_monthly,
                      suffixText: currency,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('gam3yaMonths'),
                    controller: _monthsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      labelText: l10n.gam3ya_months,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (total != null) ...[
              Wrap(
                key: const Key('gam3yaTotal'),
                spacing: 10,
                runSpacing: 4,
                children: [
                  Text(l10n.gam3ya_totalAmount,
                      style: const TextStyle(color: Ember.muted)),
                  Text(formatAmount(total, currency),
                      style: const TextStyle(
                          color: Ember.text, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 8),
            ],
            pair(
              TextField(
                key: const Key('gam3yaStart'),
                controller: _startCtrl,
                readOnly: true,
                onTap: _pickStart,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  labelText: l10n.gam3ya_start,
                  border: const OutlineInputBorder(),
                  suffixIconConstraints: const BoxConstraints(minWidth: 30),
                  suffixIcon:
                      const Icon(Icons.calendar_today_outlined, size: 16),
                ),
              ),
              DropdownButtonFormField<String>(
                initialValue: _frequency,
                isExpanded: true,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  labelText: l10n.gam3ya_frequency,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                      value: 'monthly', child: Text(l10n.gam3ya_freqMonthly)),
                  DropdownMenuItem(
                      value: 'biweekly', child: Text(l10n.gam3ya_freqBiweekly)),
                  DropdownMenuItem(
                      value: 'weekly', child: Text(l10n.gam3ya_freqWeekly)),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _frequency = v;
                    });
                  }
                },
              ),
            ),
            if (lastContribution != null) ...[
              const SizedBox(height: 8),
              Wrap(
                key: const Key('gam3yaEnd'),
                spacing: 10,
                runSpacing: 4,
                children: [
                  Text(l10n.gam3ya_endDate,
                      style: const TextStyle(color: Ember.muted)),
                  Text(_fmtDate(lastContribution),
                      style: const TextStyle(
                          color: Ember.text, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _paidCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      labelText: l10n.gam3ya_paid,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('gam3yaSheetTurn'),
                    controller: _turnCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      labelText: l10n.gam3ya_turn,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (_turnCtrl.text.trim().isEmpty &&
                widget.existing != null &&
                app.derivedGam3yaTurn(widget.existing!) != null) ...[
              Text(
                l10n.gam3ya_turnDerived(AppDate('d MMM yyyy').format(
                    widget.existing!.dueDateForMonth(
                        app.derivedGam3yaTurn(widget.existing!)! - 1))),
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.35,
                  color: kWarningColor,
                ),
              ),
              const SizedBox(height: 6),
            ],
            const SizedBox(height: 8),
            Text(
              l10n.gam3ya_turnHint,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('gam3yaSheetPotReceived'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: _payoutReceived,
              onChanged: (v) => setState(() => _payoutReceived = v),
              title: Text(l10n.gam3ya_potReceived,
                  style: const TextStyle(fontSize: 13.5)),
            ),
            pair(
              TextField(
                key: const Key('gam3yaNote'),
                controller: _noteCtrl,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  labelText: l10n.gam3ya_note,
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              TextField(
                controller: _feeCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: const [ThousandsFormatter()],
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  labelText: l10n.gam3ya_adminFee,
                  suffixText: currency,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.gam3ya_linkedAccount,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            AccountCardPicker(
              accounts: app.spendableAccounts,
              selectedId: _accountId,
              allowNone: true,
              inlineNone: true,
              excludePaylater: true,
              onSelected: (v) => setState(() => _accountId = v),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.gam3ya_reminder,
                  style: const TextStyle(fontSize: 13.5)),
              value: _reminder,
              onChanged: (v) => setState(() => _reminder = v),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.gam3ya_autoPay,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: _accountId == null ? Ember.muted : null,
                  )),
              subtitle: _accountId == null
                  ? Text(l10n.gam3ya_autoPayNeedsAccount,
                      style:
                          const TextStyle(color: Ember.muted, fontSize: 11.5))
                  : null,
              value: _autoPay,
              onChanged: _accountId == null
                  ? null
                  : (v) => setState(() => _autoPay = v),
            ),
            // Room for the last field to scroll clear of the pinned bar and
            // its fade, instead of stopping under it.
            const SizedBox(height: 8),
          ],
        ),
      ],
    );
  }
}
