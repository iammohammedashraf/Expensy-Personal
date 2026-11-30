// lib/widgets/payment_sheets.dart
// note: Shared bottom sheets for instalment style payments (loans, plans,
// Paylater/Valu): a Pay/Skip confirmation with editable date and time, and
// an edit sheet for history rows with a Paid/Skipped switch and Delete.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

const _kSkipColor = Color(0xFF785900);

/// Date and time pickers on one row pair. Calls [onChanged] with the result.
class DateTimeFields extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  const DateTimeFields({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    Widget field(
        {required Key key,
        required IconData icon,
        required String label,
        required String text,
        required VoidCallback onTap}) {
      return Expanded(
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
            ),
            child: Row(children: [
              Icon(icon, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(
                            fontSize: 10,
                            color: cs.onSurface.withValues(alpha: 0.55))),
                    Text(text,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );
    }

    return Row(children: [
      field(
        key: const Key('payDate'),
        icon: Icons.calendar_today_outlined,
        label: l10n.payConfirm_date,
        text: DateFormat('d MMM yyyy').format(value),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (d != null) {
            onChanged(DateTime(d.year, d.month, d.day, value.hour, value.minute));
          }
        },
      ),
      const SizedBox(width: 10),
      field(
        key: const Key('payTime'),
        icon: Icons.schedule_outlined,
        label: l10n.payConfirm_time,
        text: DateFormat('h:mm a').format(value),
        onTap: () async {
          final t = await showTimePicker(
              context: context, initialTime: TimeOfDay.fromDateTime(value));
          if (t != null) {
            onChanged(DateTime(
                value.year, value.month, value.day, t.hour, t.minute));
          }
        },
      ),
    ]);
  }
}

/// Asks the user to confirm a Pay or Skip, with an editable date and time.
/// Returns the chosen moment, or null when cancelled.
Future<DateTime?> showPaymentConfirmSheet(
  BuildContext context, {
  required bool skip,
  required String summary,
  DateTime? initial,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PaymentConfirmSheet(
        skip: skip, summary: summary, initial: initial ?? DateTime.now()),
  );
}

class _PaymentConfirmSheet extends StatefulWidget {
  final bool skip;
  final String summary;
  final DateTime initial;
  const _PaymentConfirmSheet(
      {required this.skip, required this.summary, required this.initial});

  @override
  State<_PaymentConfirmSheet> createState() => _PaymentConfirmSheetState();
}

class _PaymentConfirmSheetState extends State<_PaymentConfirmSheet> {
  late DateTime _at = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final color = widget.skip ? _kSkipColor : cs.primary;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.skip ? l10n.payConfirm_skipTitle : l10n.payConfirm_payTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(widget.summary,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: cs.onSurface.withValues(alpha: 0.7))),
            if (widget.skip) ...[
              const SizedBox(height: 4),
              Text(l10n.payConfirm_skipNote,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 11, color: cs.onSurface.withValues(alpha: 0.5))),
            ],
            const SizedBox(height: 16),
            DateTimeFields(value: _at, onChanged: (v) => setState(() => _at = v)),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46)),
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.recurring_cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const Key('payConfirmBtn'),
                  style: FilledButton.styleFrom(
                      backgroundColor: color,
                      minimumSize: const Size.fromHeight(46)),
                  onPressed: () => Navigator.pop(context, _at),
                  child: Text(widget.skip ? l10n.recurring_skip : l10n.recurring_pay),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Edit sheet for a recurring/instalment history row (paid or skipped).
Future<void> showRecurringHistoryEditSheet(
    BuildContext context, RecurringHistoryEntry entry) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _HistoryEditSheet(entry: entry),
  );
}

class _HistoryEditSheet extends StatefulWidget {
  final RecurringHistoryEntry entry;
  const _HistoryEditSheet({required this.entry});

  @override
  State<_HistoryEditSheet> createState() => _HistoryEditSheetState();
}

class _HistoryEditSheetState extends State<_HistoryEditSheet> {
  late bool _paid = widget.entry.action == 'paid';
  late DateTime _at = widget.entry.date;
  bool _removeExpense = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.read<AppProvider>();
    final e = widget.entry;
    final wasPaid = e.action == 'paid';
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.payEdit_title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(formatAmount(e.amount, e.currency),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: cs.onSurface.withValues(alpha: 0.65))),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              key: const Key('historyStatus'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: Text(l10n.recurring_pay)),
                ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.skip_next_rounded, size: 16),
                    label: Text(l10n.recurring_skip)),
              ],
              selected: {_paid},
              onSelectionChanged: (s) => setState(() => _paid = s.first),
            ),
            const SizedBox(height: 14),
            DateTimeFields(value: _at, onChanged: (v) => setState(() => _at = v)),
            const SizedBox(height: 18),
            FilledButton(
              key: const Key('historySave'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              onPressed: () async {
                final nav = Navigator.of(context);
                await app.editRecurringHistory(e, paid: _paid, date: _at);
                nav.pop();
              },
              child: Text(l10n.payEdit_save),
            ),
            const SizedBox(height: 10),
            if (wasPaid)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _removeExpense,
                onChanged: (v) => setState(() => _removeExpense = v ?? true),
                title: Text(l10n.payEdit_alsoRemoveExpense,
                    style: const TextStyle(fontSize: 12)),
              ),
            OutlinedButton.icon(
              key: const Key('historyDelete'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kDangerColor,
                minimumSize: const Size.fromHeight(46),
                side: BorderSide(color: kDangerColor.withValues(alpha: 0.5)),
              ),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(l10n.payEdit_delete),
              onPressed: () async {
                final nav = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                await app.deleteRecurringHistoryEntry(e,
                    removeTransaction: wasPaid && _removeExpense);
                nav.pop();
                messenger.showSnackBar(
                    SnackBar(content: Text(l10n.payEdit_deleted)));
              },
            ),
          ],
        ),
      ),
    );
  }
}
