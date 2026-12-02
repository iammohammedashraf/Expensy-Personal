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
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import 'gam3ya_detail_screen.dart';

class Gam3yaScreen extends StatelessWidget {
  const Gam3yaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final circles = app.gam3yas;
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gam3ya_title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openSheet(context, l10n, app, null),
        icon: const Icon(Icons.add),
        label: Text(l10n.gam3ya_add),
      ),
      body: circles.isEmpty
          ? _empty(context, l10n, cs)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: circles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => FadeSlideIn(index: i, child: _card(
                context,
                l10n,
                cs,
                app,
                circles[i],
                today,
              )),
            ),
    );
  }

  Widget _empty(BuildContext context, AppLocalizations l10n, ColorScheme cs) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.groups_2_outlined,
              size: 44,
              color: cs.onSurface.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.gam3ya_empty,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: cs.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    AppProvider app,
    Gam3ya g,
    DateTime today,
  ) {
    final currency = g.currency.isEmpty ? app.settings.currency : g.currency;
    String fmt(double v) => formatAmount(v, currency);
    final tracked = app.gam3yaTrackedPaid(g.id);
    final paid = g.paidMonths(today, tracked: tracked);
    final remaining = g.remainingMonths(today, tracked: tracked);
    final next = g.nextDueDate(today, tracked: tracked);
    final progress = g.durationMonths <= 0
        ? 0.0
        : (paid / g.durationMonths).clamp(0.0, 1.0);
    final payoutDue = g.payoutDue(today);

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          AppHaptics.tap(context, HapticStrength.light);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => Gam3yaDetailScreen(gam3yaId: g.id),
            ),
          );
        },
        child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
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
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () => _openSheet(context, l10n, app, g),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline, size: 18),
                onPressed: () => _confirmDelete(context, l10n, app, g),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.gam3ya_ofPaid(paid, g.durationMonths),
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: cs.onSurface.withValues(alpha: 0.08),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _stat(
                  cs,
                  l10n.gam3ya_monthly,
                  fmt(g.monthlyAmount),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _stat(
                  cs,
                  l10n.gam3ya_remaining,
                  remaining == 0 ? l10n.common_none : '$remaining',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.savings_outlined,
                size: 15,
                color: cs.primary.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.gam3ya_payoutLine(
                    fmt(g.payoutAmount),
                    DateFormat('d MMM yyyy').format(g.payoutDate),
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.event_outlined,
                size: 15,
                color: cs.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  next == null
                      ? l10n.gam3ya_finished
                      : l10n.gam3ya_dueSoon(
                          DateFormat('d MMM yyyy').format(next)),
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
          if (payoutDue || g.payoutReceived) ...[
            const SizedBox(height: 10),
            GestureDetector(
              key: const Key('payoutPill'),
              behavior: HitTestBehavior.opaque,
              onTap: g.payoutReceived
                  ? () => _payoutMenu(context, l10n, app, g)
                  : null,
              child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: (g.payoutReceived ? cs.primary : kSuccessColor)
                    .withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    g.payoutReceived
                        ? Icons.check_circle_outline
                        : Icons.savings_outlined,
                    size: 16,
                    color: g.payoutReceived ? cs.primary : kSuccessColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      g.payoutReceived
                          ? l10n.gam3ya_payoutReceived
                          : l10n.gam3ya_payoutReady(
                              fmt(g.payoutAmount),
                              DateFormat('d MMM yyyy').format(g.payoutDate),
                            ),
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: cs.onSurface.withValues(alpha: 0.8),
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
                    Icon(Icons.more_horiz_rounded,
                        size: 18, color: cs.onSurface.withValues(alpha: 0.5)),
                ],
              ),
            ),
            ),
          ],
        ],
      ),
        ),
      ),
    );
  }

  void _payoutMenu(BuildContext context, AppLocalizations l10n,
      AppProvider app, Gam3ya g) {
    showModalBottomSheet<void>(
 sheetAnimationStyle: kSheetMotion,
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            key: const Key('payoutEdit'),
            leading: const Icon(Icons.edit_outlined),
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
            leading: Icon(Icons.undo_rounded, color: kDangerColor),
            title: Text(l10n.gam3ya_markUnreceived),
            onTap: () async {
              Navigator.pop(ctx);
              await app.undoGam3yaPayout(g);
            },
          ),
        ]),
      ),
    );
  }

  Widget _stat(
    ColorScheme cs,
    String label,
    String value, {
    bool accent = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: accent ? cs.primary : cs.onSurface,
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
  ) async {
    await showModalBottomSheet<void>(
 sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _Gam3yaSheet(existing: existing),
    );
  }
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
  late final TextEditingController _totalCtrl;
  late final TextEditingController _endCtrl;
  late final TextEditingController _noteCtrl;
  bool _endManual = false;
  late final TextEditingController _feeCtrl;
  String _frequency = 'monthly';
  String? _accountId;
  bool _reminder = false;
  bool _autoPay = false;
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
    _monthsCtrl = TextEditingController(text: e == null ? '' : '${e.durationMonths}');
    _startCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd', 'en_US').format(e?.startDate ?? DateTime.now()),
    );
    _paidCtrl = TextEditingController(text: e == null ? '0' : '${e.monthsPaid}');
    _turnCtrl = TextEditingController(text: e == null ? '1' : '${e.turnMonth}');
    _totalCtrl = TextEditingController(
        text: e == null
            ? ''
            : (e.monthlyAmount * e.durationMonths)
                .toStringAsFixed(2)
                .replaceAll('.00', ''));
    _endCtrl = TextEditingController();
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
    _syncEnd();
  }

  static String _fmtNum(double v) =>
      v.toStringAsFixed(2).replaceAll(RegExp(r'\.00$'), '');

  DateTime _dueAt(DateTime start, int i) {
    if (_frequency == 'weekly') return start.add(Duration(days: 7 * i));
    if (_frequency == 'biweekly') return start.add(Duration(days: 14 * i));
    final m = DateTime(start.year, start.month + i, 1);
    final last = DateTime(m.year, m.month + 1, 0).day;
    return DateTime(m.year, m.month, start.day > last ? last : start.day);
  }

  /// End date = the due date of the last cycle (start + cycles x frequency).
  void _syncEnd() {
    if (_endManual) return;
    final start = DateTime.tryParse(_startCtrl.text.trim());
    final months = int.tryParse(_monthsCtrl.text.trim()) ?? 0;
    _endCtrl.text = (start == null || months <= 0)
        ? ''
        : DateFormat('yyyy-MM-dd', 'en_US').format(_dueAt(start, months - 1));
  }

  /// Keeps total, monthly amount and cycles consistent: whichever two are
  /// known fill the third.
  void _onMoney(String edited) {
    final monthly = parseAmountText(_amountCtrl.text.replaceAll(',', '')) ?? 0;
    final months = int.tryParse(_monthsCtrl.text.trim()) ?? 0;
    final total = parseAmountText(_totalCtrl.text.replaceAll(',', '')) ?? 0;
    if (edited == 'total') {
      if (total > 0 && monthly > 0) {
        _monthsCtrl.text = '${(total / monthly).round().clamp(1, 999)}';
      } else if (total > 0 && months > 0) {
        _amountCtrl.text = _fmtNum(total / months);
      }
    } else if (monthly > 0 && months > 0) {
      _totalCtrl.text = _fmtNum(monthly * months);
    }
    setState(_syncEnd);
  }

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );

  Future<void> _pickStart() async {
    final cur = DateTime.tryParse(_startCtrl.text.trim()) ?? DateTime.now();
    final d = await _pick(cur);
    if (d == null) return;
    setState(() {
      _startCtrl.text = DateFormat('yyyy-MM-dd', 'en_US').format(d);
      _syncEnd();
    });
  }

  Future<void> _pickEnd() async {
    final start = DateTime.tryParse(_startCtrl.text.trim()) ?? DateTime.now();
    final d = await _pick(DateTime.tryParse(_endCtrl.text.trim()) ?? start);
    if (d == null || d.isBefore(start)) return;
    // Manual override: the end date decides how many cycles there are.
    var n = 1;
    while (_dueAt(start, n).isBefore(d) || _dueAt(start, n) == d) {
      n++;
      if (n > 999) break;
    }
    setState(() {
      _endManual = true;
      _endCtrl.text = DateFormat('yyyy-MM-dd', 'en_US').format(d);
      _monthsCtrl.text = '$n';
      final monthly =
          parseAmountText(_amountCtrl.text.replaceAll(',', '')) ?? 0;
      if (monthly > 0) _totalCtrl.text = _fmtNum(monthly * n);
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
    _totalCtrl.dispose();
    _endCtrl.dispose();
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
    final start = DateTime.tryParse(_startCtrl.text.trim());
    final paid = int.tryParse(_paidCtrl.text.trim()) ?? 0;
    final turn = int.tryParse(_turnCtrl.text.trim()) ?? 1;
    if (name.isEmpty || amount <= 0 || months <= 0 || start == null) return;

    final circle = Gam3ya(
      id: widget.existing?.id ?? app.newId(),
      name: name,
      monthlyAmount: amount,
      durationMonths: months,
      startDate: start,
      monthsPaid: paid < 0 ? 0 : (paid > months ? months : paid),
      turnMonth: turn < 1 ? 1 : (turn > months ? months : turn),
      accountId: _accountId,
      currency: widget.existing?.currency ?? app.settings.currency,
      payoutReceived: widget.existing?.payoutReceived ?? false,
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
    final currency = app.settings.currency;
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
              widget.existing == null ? l10n.gam3ya_add : l10n.gam3ya_edit,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.gam3ya_name,
                border: const OutlineInputBorder(),
                errorText: _submitted && _nameCtrl.text.trim().isEmpty
                    ? l10n.common_required
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('gam3yaTotal'),
              controller: _totalCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: const [ThousandsFormatter()],
              onChanged: (_) => _onMoney('total'),
              decoration: InputDecoration(
                labelText: l10n.gam3ya_totalAmount,
                suffixText: currency,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('gam3yaMonthly'),
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: const [ThousandsFormatter()],
                    onChanged: (_) => _onMoney('monthly'),
                    decoration: InputDecoration(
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
                    onChanged: (_) {
                      _endManual = false;
                      _onMoney('months');
                    },
                    decoration: InputDecoration(
                      labelText: l10n.gam3ya_months,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _frequency,
              decoration: InputDecoration(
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
                    _syncEnd();
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('gam3yaNote'),
              controller: _noteCtrl,
              minLines: 2,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.gam3ya_note,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('gam3yaStart'),
                    controller: _startCtrl,
                    readOnly: true,
                    onTap: _pickStart,
                    decoration: InputDecoration(
                      labelText: l10n.gam3ya_start,
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('gam3yaEnd'),
                    controller: _endCtrl,
                    readOnly: true,
                    onTap: _pickEnd,
                    decoration: InputDecoration(
                      labelText: l10n.gam3ya_endDate,
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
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
                    controller: _paidCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.gam3ya_paid,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _turnCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.gam3ya_turn,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.gam3ya_turnHint,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _feeCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: const [ThousandsFormatter()],
              decoration: InputDecoration(
                labelText: l10n.gam3ya_adminFee,
                suffixText: currency,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.gam3ya_linkedAccount,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            AccountCardPicker(
              accounts: app.spendableAccounts,
              selectedId: _accountId,
              allowNone: true,
              excludePaylater: true,
              onSelected: (v) => setState(() => _accountId = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.gam3ya_reminder,
                  style: const TextStyle(fontSize: 13.5)),
              value: _reminder,
              onChanged: (v) => setState(() => _reminder = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.gam3ya_autoPay,
                  style: const TextStyle(fontSize: 13.5)),
              value: _autoPay,
              onChanged: _accountId == null
                  ? null
                  : (v) => setState(() => _autoPay = v),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(l10n.gam3ya_save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
