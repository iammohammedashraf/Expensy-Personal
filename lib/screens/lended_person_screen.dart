// lib/screens/lended_person_screen.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../utils/record_time.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/app_numeric_keypad.dart';
import '../services/lended_notification_service.dart';
import 'lended_screen.dart' show LendedPersonSheet;
import '../utils/haptics.dart';
import 'debt_detail_screen.dart';
import '../utils/numerals.dart';
import '../widgets/motion.dart';

/// Detail page for a single [LendedPerson] — shows their net balance and
/// their full ledger of [LendedMoney] entries (add/edit/settle/delete),
/// the same way an account detail area shows a running balance plus its
/// own transaction history.
class LendedPersonScreen extends StatelessWidget {
  final LendedPerson person;
  const LendedPersonScreen({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    // Re-resolve in case the person was edited since this screen was pushed.
    final current = app.personById(person.id) ?? person;
    String fmt(double v) => formatAmount(v, app.settings.currency);

    final entries = app.lendedFor(current.id);
    final active = entries.where((l) => !l.isSettled).toList();
    final settled = entries.where((l) => l.isSettled).toList();
    final balance = app.personBalance(current.id);
    final color = Color(current.colorValue);

    final balColor = balance > 0
        ? kSuccessColor
        : balance < 0
            ? kDangerColor
            : cs.onPrimary;
    final balLabel = balance > 0
        ? l10n.lended_person_owesYou(current.name)
        : balance < 0
            ? l10n.lended_person_youOwe(current.name)
            : l10n.lended_person_allSettledUp;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => editEntry(context, current),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (v) async {
              if (v == 'delete') {
                AppHaptics.tap(context, HapticStrength.medium);
                final undo = await context
                    .read<AppProvider>()
                    .deleteLendedPersonWithUndo(current.id);
                if (context.mounted) {
                  showAppSnackbar(
                      context, l10n.common_itemDeleted(current.name),
                      onUndo: undo);
                  Navigator.pop(context);
                }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    const Icon(Icons.delete_outline_rounded,
                        size: 18, color: kDangerColor),
                    const SizedBox(width: 8),
                    Text(l10n.lended_person_deletePerson),
                  ])),
            ],
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Column(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(28)),
                child: Center(
                    child: Text(
                  current.name.isNotEmpty ? current.name[0].toUpperCase() : '?',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: color),
                )),
              ),
              const SizedBox(height: 10),
              EmberMoney(
                fmt(balance.abs()),
                size: 28,
                weight: FontWeight.w900,
                color: cs.onSurface,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: balColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(balLabel,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: balColor)),
              ),
            ]),
          ),
        ),
        Expanded(
            child: entries.isEmpty
                ? EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: l10n.lended_person_noRecordsYet,
                    subMessage: l10n.lended_person_tapPlusToLog)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 110),
                    children: [
                      if (active.isNotEmpty) ...[
                        SectionHeader(title: l10n.lended_person_active),
                        ...active.map((l) => _EntryCard(l: l, fmt: fmt)),
                      ],
                      if (settled.isNotEmpty) ...[
                        SectionHeader(title: l10n.lended_person_settled_),
                        ...settled.map((l) => _EntryCard(l: l, fmt: fmt)),
                      ],
                    ],
                  )),
      ]),
      floatingActionButton: ExpandableFab(
        label: l10n.home_add,
        color: color,
        alignment: CrossAxisAlignment.end,
        items: [
          ExpandableFabItem(
            label: l10n.lended_person_lent,
            icon: Icons.arrow_upward_rounded,
            color: kSuccessColor,
            onTap: () => openEntrySheet(context, current, initialType: 'lent'),
          ),
          ExpandableFabItem(
            label: l10n.lended_person_borrowed,
            icon: Icons.arrow_downward_rounded,
            color: kDangerColor,
            onTap: () =>
                openEntrySheet(context, current, initialType: 'borrowed'),
          ),
        ],
      ),
    );
  }

  static void editEntry(BuildContext ctx, LendedPerson p) {
    showGlassSheet(
      ctx,
      builder: (_) => LendedPersonSheet(existing: p),
    );
  }

  static void openEntrySheet(BuildContext ctx, LendedPerson person,
      {LendedMoney? existing, String initialType = 'lent'}) {
    showGlassSheet(
      ctx,
      builder: (_) => _EntrySheet(
        person: person,
        existing: existing,
        initialType: initialType,
      ),
    );
  }
}

// ── Entry card (one lend/borrow ledger row) ─────────────────────────────────
class _EntryCard extends StatelessWidget {
  final LendedMoney l;
  final String Function(double) fmt;
  const _EntryCard({required this.l, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isLent = l.type == 'lent';
    final color = isLent ? kSuccessColor : kDangerColor;

    final now = DateTime.now();
    final isOverdue = l.dueDate != null &&
        !l.isSettled &&
        l.dueDate!.isBefore(DateTime(now.year, now.month, now.day));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final payments = context.watch<AppProvider>().paymentsFor(l.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => DebtDetailScreen(entry: l))),
        child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(
                    isLent
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: color)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      isLent
                          ? l10n.lended_person_lent
                          : l10n.lended_person_borrowed,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(dateWithOptionalTime(l.date),
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.5))),
                ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              EmberMoney(
                  formatAmount(
                    l.outstanding,
                    context.read<AppProvider>().lendedCurrency(l),
                  ),
                  size: 16,
                  color: color,
                  weight: FontWeight.w800),
              if (l.paidAmount > 0.005)
                Text(
                  l10n.lended_paidOf(
                    formatAmount(l.paidAmount,
                        context.read<AppProvider>().lendedCurrency(l)),
                    formatAmount(l.amount,
                        context.read<AppProvider>().lendedCurrency(l)),
                  ),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface.withValues(alpha: 0.55)),
                ),
              if (l.dueDate != null)
                Text(
                  isOverdue
                      ? l10n.lended_person_overdue
                      : l10n.lended_person_due(
                          AppDate('d MMM yy').format(l.dueDate!)),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isOverdue
                          ? cs.error
                          : cs.onSurface.withValues(alpha: 0.5)),
                ),
            ]),
          ]),
          if (payments.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final pay in payments.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(children: [
                  Icon(Icons.history, size: 12,
                      color: cs.onSurface.withValues(alpha: 0.45)),
                  const SizedBox(width: 6),
                  Text(dateWithOptionalTime(pay.date, datePattern: 'd MMM yy'),
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.55))),
                  const Spacer(),
                  EmberMoney(
                      formatAmount(
                          pay.amount,
                          context.read<AppProvider>().lendedCurrency(l)),
                      size: 11,
                      color: cs.onSurface.withValues(alpha: 0.7),
                      weight: FontWeight.w600),
                ]),
              ),
          ],
          if (l.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(l.notes,
                style: TextStyle(
                    fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6))),
          ],
          if (l.reminderEnabled && l.dueDate != null && !l.isSettled) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.notifications_active_outlined,
                    size: 11, color: cs.primary),
                const SizedBox(width: 4),
                Text(
                  l10n.lended_person_reminderAt(l.reminderTime),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: cs.primary),
                ),
              ]),
            ),
          ],
          const SizedBox(height: 8),
          Row(children: [
            if (l.isSettled)
              StatusBadge(
                label: l10n.lended_person_settled,
                color: kSuccessColor,
              )
            else ...[
              TextButton.icon(
                icon: const Icon(Icons.payments_outlined, size: 16),
                label: Text(
                    l.type == 'lent'
                        ? l10n.lended_payment_receive
                        : l10n.lended_payment_repay,
                    style: const TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                onPressed: () => _openPaymentDialog(context, l),
              ),
              TextButton.icon(
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: Text(l10n.lended_person_settle,
                    style: const TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                onPressed: () => _confirmSettle(context, l),
              ),
            ],
            const Spacer(),
            IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () {
                  final app = context.read<AppProvider>();
                  final person = app.personById(l.personId);
                  if (person != null) {
                    LendedPersonScreen.openEntrySheet(context, person,
                        existing: l);
                  }
                }),
            IconButton(
                icon: Icon(Icons.delete_outline_rounded,
                    size: 18, color: cs.error),
                onPressed: () async {
                  final app = context.read<AppProvider>();
                  final undo = await app.deleteLendedWithUndo(l.id);
                  if (context.mounted) {
                    showAppSnackbar(
                        context, l10n.common_recordDeleted,
                        onUndo: undo);
                  }
                }),
          ]),
        ]),
      ),
      ),
    );
  }
}

// ── Add/Edit entry sheet (scoped to one person) ──────────────────────────────
class _EntrySheet extends StatefulWidget {
  final LendedPerson person;
  final LendedMoney? existing;
  final String initialType;
  const _EntrySheet({
    required this.person,
    this.existing,
    this.initialType = 'lent',
  });
  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  final _amtCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late String _type = widget.existing?.type ?? widget.initialType;
  String? _accountId;
  DateTime _date = DateTime.now();
  DateTime? _dueDate;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);

  bool _submitted = false;
  bool _showKeypad = true;

  bool get isEdit => widget.existing != null;

  String get _reminderTimeStr =>
      '${_reminderTime.hour.toString().padLeft(2, '0')}:'
      '${_reminderTime.minute.toString().padLeft(2, '0')}';

  bool get _reminderTimeAlreadyPassedToday {
    if (_dueDate == null) return false;
    final now = DateTime.now();
    if (_dueDate!.year == now.year &&
        _dueDate!.month == now.month &&
        _dueDate!.day == now.day) {
      return now.hour > _reminderTime.hour ||
          (now.hour == _reminderTime.hour &&
              now.minute >= _reminderTime.minute);
    }
    return false;
  }

  static TimeOfDay _parseTime(String s) {
    final parts = s.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _amtCtrl.text = Numerals.amount(e.amount);
      _notesCtrl.text = e.notes;
      _type = e.type;
      _accountId = e.accountId;
      _date = e.date;
      _dueDate = e.dueDate;
      _reminderEnabled = e.reminderEnabled;
      _reminderTime = _parseTime(e.reminderTime);
    }
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleReminder(bool enable) async {
    if (!enable) {
      setState(() => _reminderEnabled = false);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (_dueDate == null) {
      if (mounted) {
        showAppSnackbar(context, l10n.lended_person_setADueDateFirstToEn);
      }
      return;
    }
    final hasPermission = await LendedNotificationService().hasPermission();
    if (!hasPermission) {
      final granted = await LendedNotificationService().requestPermissions();
      if (!granted) {
        if (mounted) {
          showAppSnackbar(context, l10n.lended_person_notificationPermissionDenied);
        }
        return;
      }
    }
    setState(() => _reminderEnabled = true);
  }

  Future<void> _pickTime() async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      helpText: l10n.lended_person_remindMeAtPrompt,
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final amount = parseAmountText(_amtCtrl.text);
    if (amount == null || amount <= 0) return;
    final app = context.read<AppProvider>();

    final effectiveReminder = _reminderEnabled && _dueDate != null;
    final entryCurrency = _accountId != null
        ? (app.accountById(_accountId!)?.currency ?? app.settings.currency)
        : app.settings.currency;

    if (isEdit) {
      final updated = widget.existing!.copyWith(
        amount: amount,
        type: _type,
        accountId: _accountId,
        currency: entryCurrency,
        date: _date,
        dueDate: _dueDate,
        clearDueDate: _dueDate == null,
        notes: _notesCtrl.text.trim(),
        clearAccount: _accountId == null,
        reminderEnabled: effectiveReminder,
        reminderTime: _reminderTimeStr,
      );
      await app.updateLended(updated, widget.existing!);
    } else {
      await app.addLended(LendedMoney(
        id: app.newId(),
        personId: widget.person.id,
        amount: amount,
        type: _type,
        accountId: _accountId,
        currency: entryCurrency,
        date: _date,
        dueDate: _dueDate,
        notes: _notesCtrl.text.trim(),
        reminderEnabled: effectiveReminder,
        reminderTime: _reminderTimeStr,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final entryCurrency = _accountId != null
        ? (app.accountById(_accountId!)?.currency ?? app.settings.currency)
        : app.settings.currency;
    final sym = currencyInfo(entryCurrency).symbol;

    return SheetShell(
      title: isEdit
          ? l10n.lended_person_editRecord
          : l10n.lended_person_addRecord,
      subtitle: widget.person.name,
      children: [
          // Type toggle
          TypeToggleChips(
            selectedValue: _type,
            firstValue: 'lent',
            firstLabel: l10n.lended_person_iLent,
            firstColor: kSuccessColor,
            firstLightTint: kSuccessColor.withValues(alpha: 0.12),
            secondValue: 'borrowed',
            secondLabel: l10n.lended_person_iBorrowed,
            secondColor: kDangerColor,
            secondLightTint: kDangerColor.withValues(alpha: 0.12),
            onChanged: (v) => setState(() => _type = v),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _amtCtrl,
            readOnly: true,
            showCursor: true,
            onTap: () {
              FocusScope.of(context).unfocus();
              setState(() => _showKeypad = true);
            },
            decoration: InputDecoration(
              labelText: l10n.lended_person_amount,
              prefixText: '$sym ',
              suffixIcon: _showKeypad
                  ? IconButton(
                      icon: const Icon(Icons.keyboard_hide_outlined),
                      onPressed: () => setState(() => _showKeypad = false),
                    )
                  : null,
              errorText:
                  _submitted && (parseAmountText(_amtCtrl.text) ?? 0) <= 0
                      ? l10n.error_required
                      : null,
            ),
          ),
          if (_showKeypad && MediaQuery.of(context).viewInsets.bottom < 100) ...[
            const SizedBox(height: 8),
            AppNumericKeypad(
              compact: true,
              controller: _amtCtrl,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 14),

          Text(l10n.lended_person_accountOptional,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(letterSpacing: 1)),
          const SizedBox(height: 8),
          AccountCardPicker(
            accounts: app.spendableAccounts,
            selectedId: _accountId,
            allowNone: true,
            onSelected: (id) => setState(() => _accountId = id),
          ),
          const SizedBox(height: 12),

          // Occurrence date (when the debt actually happened)
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history_outlined),
            title: Text(
                l10n.lended_person_dateColon(
                    AppDate('d MMM yyyy').format(_date)),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: ActionChip(
              key: const Key('lendedTime'),
              avatar: const Icon(Icons.schedule_outlined, size: 16),
              label: Text(recordedTimeLabel(_date) ?? 'Add time'),
              onPressed: () async {
                final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_date));
                if (t != null) setState(() => _date = withPickedTime(_date, t));
              },
            ),
            onTap: () async {
              final p = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 366)));
              if (p != null) setState(() => _date = keepTimeOfDay(p, _date));
            },
          )),

          // Due date picker
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(
                _dueDate != null
                    ? l10n.lended_person_dueColon(
                        AppDate('d MMM yyyy').format(_dueDate!))
                    : l10n.lended_person_noDueDate,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: _dueDate != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() {
                          _dueDate = null;
                          _reminderEnabled = false;
                        }))
                : null,
            onTap: () async {
              final p = await showDatePicker(
                  context: context,
                  initialDate:
                      _dueDate ?? DateTime.now().add(const Duration(days: 30)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100));
              if (p != null) setState(() => _dueDate = p);
            },
          )),

          const Divider(height: 20),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              _reminderEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none_outlined,
              color: _reminderEnabled ? cs.primary : null,
            ),
            title: Text(
              l10n.lended_person_dueDateReminder,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _reminderEnabled ? cs.primary : null),
            ),
            subtitle: Text(
              _dueDate == null
                  ? l10n.lended_person_setDueFirst
                  : _reminderEnabled
                      ? l10n.lended_person_notifiedOnDue
                      : l10n.lended_person_getNotifiedWhenDue,
              style: TextStyle(
                  fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            value: _reminderEnabled,
            onChanged: _dueDate == null ? null : _toggleReminder,
          ),

          if (_reminderEnabled && _dueDate != null) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: _pickTime,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
                ),
                child: Row(children: [
                  Icon(Icons.access_time_rounded, size: 20, color: cs.primary),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(l10n.lended_person_remindMeAt,
                            style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurface.withValues(alpha: 0.55))),
                        Text(_reminderTime.format(context),
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: cs.primary)),
                      ])),
                  Icon(Icons.chevron_right_rounded, color: cs.primary),
                ]),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 2),
              child: Text(
                _reminderTimeAlreadyPassedToday
                    ? l10n.lended_person_thatTimePassed
                    : l10n.lended_person_notificationFiresOn(
                        AppDate('d MMM yyyy').format(_dueDate!),
                        _reminderTime.format(context)),
                style: TextStyle(
                    fontSize: 11, color: cs.onSurface.withValues(alpha: 0.4)),
              ),
            ),
          ],

          const SizedBox(height: 12),
          TextField(
              controller: _notesCtrl,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              onTap: () {
                if (_showKeypad) setState(() => _showKeypad = false);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                  labelText: l10n.lended_person_notesOptional,
                  prefixIcon: const Icon(Icons.sticky_note_2_outlined))),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              AppHaptics.tap(context, HapticStrength.light);
              _submit();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Ember.saveExpense,
              foregroundColor: Ember.saveText,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28))),
            child: Text(isEdit
                ? l10n.lended_person_saveChangesBtn
                : l10n.lended_person_addRecordBtn),
          ),
        ],
    );
  }
}

// ── Settle confirmation dialog ──────────────────────────────────────────────
/// Replaces instant settlement: summarizes the remaining amount, the impact on
/// the linked account balance and the status change, then lets the user either
/// confirm a full settlement or switch to a partial payment instead.
Future<void> _confirmSettle(BuildContext ctx, LendedMoney l) async {
  final app = ctx.read<AppProvider>();
  final l10n = AppLocalizations.of(ctx)!;
  final currency = app.lendedCurrency(l);
  String fmt(double v) => formatAmount(v, currency);
  final preview = app.lendedSettlePreview(l);

  await showDialog<void>(
    context: ctx,
    builder: (dialogCtx) => AlertDialog(
      title: Text(l10n.lended_settle_title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.lended_settle_remaining(fmt(l.outstanding))),
          const SizedBox(height: 8),
          if (preview != null)
            Text(l10n.lended_settle_impact(
              preview.$1.name,
              fmt(preview.$1.balance),
              fmt(preview.$3),
            ))
          else
            Text(l10n.lended_settle_impactNone),
          const SizedBox(height: 8),
          Text(l10n.lended_settle_status),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(dialogCtx);
            _openPaymentDialog(ctx, l);
          },
          child: Text(l10n.lended_settle_partial),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx),
          child: Text(l10n.settings_cancel),
        ),
        FilledButton(
          onPressed: () async {
            Navigator.pop(dialogCtx);
            await app.settleLended(l);
          },
          child: Text(l10n.lended_settle_full),
        ),
      ],
    ),
  );
}

// ── Record payment dialog (partial or full) ─────────────────────────────────
/// Opens the record-payment dialog for one debt from anywhere in the app.
Future<void> openDebtPaymentSheet(BuildContext ctx, LendedMoney l) =>
    _openPaymentDialog(ctx, l);

/// Two paths, chosen and labelled up front, because they write different
/// things. Money that came out of a tracked account moves that account's
/// balance with the debt. Cash, or a payment settled by someone else, changes
/// only the debt and leaves every balance alone.
Future<void> _openPaymentDialog(BuildContext ctx, LendedMoney l) async {
  final app = ctx.read<AppProvider>();
  final l10n = AppLocalizations.of(ctx)!;
  final controller =
      TextEditingController(text: Numerals.amount(l.outstanding));
  final noteController = TextEditingController();
  var date = DateTime.now();
  final accounts = app.spendableAccounts;
  String? payAccountId =
      l.accountId ?? (accounts.isNotEmpty ? accounts.first.id : null);
  // 'account'    -> a tracked account moved: its balance changes with the debt.
  // 'settlement' -> cash or someone else: only the debt changes.
  var path = payAccountId != null ? 'account' : 'settlement';
  final isLent = l.type == 'lent';
  final currency = app.lendedCurrency(l);
  final personName = app.lendedPeople
      .where((p) => p.id == l.personId)
      .map((p) => p.name)
      .firstOrNull;
  final what = personName == null
      ? l.notes.trim()
      : (l.notes.trim().isEmpty ? personName : '$personName · ${l.notes.trim()}');
  final accent = isLent ? Ember.income : Ember.accent;

  await showModalBottomSheet<void>(
    context: ctx,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (dialogCtx) => StatefulBuilder(
      builder: (dialogCtx, setLocal) {
        final typed = parseAmountText(
                controller.text.trim().replaceAll(',', '')) ??
            0;
        final left = l.outstanding - typed;
        final settles = left.abs() < 0.005;
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(dialogCtx).viewInsets.bottom),
          child: EmberPage(
            glowColor: isLent ? const Color(0x4035D6BE) : Ember.glow,
            child: Container(
              decoration: const BoxDecoration(
                color: Ember.surfaceSunken,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Ember.lineStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    isLent
                        ? l10n.lended_payment_receive
                        : l10n.lended_payment_repay,
                    style: const TextStyle(
                      color: Ember.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Ember.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Ember.tint(accent, 0.30)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              onChanged: (_) => setLocal(() {}),
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              inputFormatters: const [ThousandsFormatter()],
                              style: Ember.amountStyle(size: 42),
                              cursorColor: accent,
                              decoration: InputDecoration(
                                isCollapsed: true,
                                filled: false,
                                fillColor: Colors.transparent,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                hintText: '0',
                                hintStyle: Ember.amountStyle(size: 42)
                                    .copyWith(color: Ember.faint),
                                suffixIcon: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                      start: 6, top: 12),
                                  child: Text(
                                    currency,
                                    style: TextStyle(
                                      color: accent,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                suffixIconConstraints:
                                    const BoxConstraints(minWidth: 0),
                              ),
                            ),
                          ),
                        ]),
                        if (what.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            what,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Ember.muted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: settles
                                  ? Ember.income
                                  : (typed > l.outstanding + 0.005
                                      ? Ember.danger
                                      : Ember.muted),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              typed > l.outstanding + 0.005
                                  ? (isLent
                                      ? l10n.lended_payment_flipToBorrowed
                                      : l10n.lended_payment_flipToLent)
                                  : settles
                                      ? 'Settles the record'
                                      : '${formatAmount(left, currency)} left',
                              key: typed > l.outstanding + 0.005
                                  ? const ValueKey('flipHint')
                                  : null,
                              style: TextStyle(
                                color: settles
                                    ? Ember.income
                                    : (typed > l.outstanding + 0.005
                                        ? Ember.danger
                                        : Ember.muted),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  EmberGroup(children: [
                    if (path == 'account')
                      EmberRow(
                        icon: Icons.account_balance_wallet_outlined,
                        label: isLent ? 'Into' : 'From',
                        value: app.accountById(payAccountId ?? '')?.name,
                        accent: accent,
                        onTap: () async {
                          final id = (await showEmberAccountSheet(
                            dialogCtx,
                            accounts: accounts,
                            selectedId: payAccountId,
                            title: isLent ? 'Into' : 'From',
                            splitFormat: (v) => formatAmount(
                                v, app.settings.currency),
                          ))?.id;
                          if (id != null) setLocal(() => payAccountId = id);
                        },
                      ),
                    EmberRow(
                      icon: Icons.event_outlined,
                      label: l10n.lended_payment_date,
                      valueWidget: Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          AppDate('d MMM yyyy').format(date),
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      accent: accent,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: dialogCtx,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate:
                              DateTime.now().add(const Duration(days: 3650)),
                        );
                        if (picked != null) {
                          setLocal(() => date = keepTimeOfDay(picked, date));
                        }
                      },
                    ),
                    EmberRow(
                      key: const Key('lendedPayTime'),
                      icon: Icons.schedule_outlined,
                      label: l10n.payConfirm_time,
                      valueWidget: Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          AppDate('h:mm a').format(date),
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      accent: accent,
                      onTap: () async {
                        final t = await showTimePicker(
                            context: dialogCtx,
                            initialTime: TimeOfDay.fromDateTime(date));
                        if (t != null) {
                          setLocal(() => date = withPickedTime(date, t));
                        }
                      },
                    ),
                    EmberRow(
                      icon: Icons.sticky_note_2_outlined,
                      label: l10n.lended_payment_note,
                      value: noteController.text.trim().isEmpty
                          ? null
                          : noteController.text.trim(),
                      accent: accent,
                      onTap: () async {
                        final v = await showEmberTextSheet(
                          dialogCtx,
                          title: l10n.lended_payment_note,
                          initial: noteController.text,
                          maxLines: 3,
                        );
                        if (v != null) setLocal(() => noteController.text = v);
                      },
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    EmberPill(
                      key: const Key('debtPayPathAccount'),
                      label: isLent ? 'Into an account' : 'From an account',
                      icon: Icons.account_balance_outlined,
                      selected: path == 'account',
                      accent: accent,
                      onTap: accounts.isEmpty
                          ? null
                          : () => setLocal(() {
                                path = 'account';
                                payAccountId ??= accounts.first.id;
                              }),
                    ),
                    EmberPill(
                      key: const Key('debtPayPathSettlement'),
                      label: isLent
                          ? 'Cash, or someone else paid me'
                          : 'Cash, or someone else paid it',
                      icon: Icons.payments_outlined,
                      selected: path == 'settlement',
                      accent: accent,
                      onTap: () => setLocal(() => path = 'settlement'),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    path == 'account'
                        ? (isLent
                            ? 'That account goes up and the debt goes down by the same amount.'
                            : 'That account goes down and the debt goes down by the same amount.')
                        : 'Records the payment on the debt only. No account balance changes.',
                    style: const TextStyle(
                        fontSize: 11.5, height: 1.35, color: Ember.faint),
                  ),
                  const SizedBox(height: 14),
                  EmberSaveButton(
                    key: const Key('debtPaySave'),
                    label: l10n.settings_save,
                    color: isLent ? Ember.saveIncome : Ember.saveExpense,
                    onPressed: () async {
                      final amount = parseAmountText(
                              controller.text.trim().replaceAll(',', '')) ??
                          0;
                      if (amount <= 0) return;
                      Navigator.pop(dialogCtx);
                      await app.recordLendedPayment(l, amount,
                          date: date,
                          notes: noteController.text.trim(),
                          accountId: path == 'account' ? payAccountId : null,
                          noTransaction: path == 'settlement');
                      if (ctx.mounted) {
                        showAppSnackbar(ctx, l10n.lended_payment_saved);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  controller.dispose();
  noteController.dispose();
}
