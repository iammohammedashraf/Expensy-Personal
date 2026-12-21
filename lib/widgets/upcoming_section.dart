// lib/widgets/upcoming_section.dart
// The entries whose date has not come yet, at the top of the transactions
// page: one collapsed row each, a Pay button beside the row (Deposit when it
// is income), and the row opens to show what it is. Nothing here is a second
// kind of transaction - it is the same entry, waiting for its day.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';

/// Whether [date] is still ahead of today.
bool isUpcomingDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // A later calendar day, whatever the hour: tomorrow's midnight entry is
  // still ahead of today.
  return DateTime(date.year, date.month, date.day).isAfter(today);
}

/// Whether [tx] is still ahead of today.
bool isUpcomingEntry(AppTransaction tx) => isUpcomingDate(tx.date);

/// Due within two days: expanded on its own, on open and on the tick.
bool isWithinTwoDays(AppTransaction tx) {
  final now = DateTime.now();
  return tx.date.difference(now).inHours <= 48;
}

/// The section, drawn above the day ledgers.
class UpcomingSection extends StatefulWidget {
  final List<AppTransaction> entries;
  final void Function(AppTransaction tx) onPay;
  const UpcomingSection({
    super.key,
    required this.entries,
    required this.onPay,
  });

  @override
  State<UpcomingSection> createState() => _UpcomingSectionState();
}

class _UpcomingSectionState extends State<UpcomingSection> {
  // What he collapsed by hand; everything else follows the two-day rule.
  final Set<String> _closedByHand = {};
  final Set<String> _openedByHand = {};

  bool _open(AppTransaction tx) {
    if (_closedByHand.contains(tx.id)) return false;
    if (_openedByHand.contains(tx.id)) return true;
    return isWithinTwoDays(tx);
  }

  void _toggle(AppTransaction tx) {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() {
      if (_open(tx)) {
        _closedByHand.add(tx.id);
        _openedByHand.remove(tx.id);
      } else {
        _openedByHand.add(tx.id);
        _closedByHand.remove(tx.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final currency = app.settings.currency;
    if (widget.entries.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const Key('upcomingSection'),
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Ember.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 14, color: Ember.faint),
              const SizedBox(width: 6),
              Text(
                l10n.upcoming_sectionTitle,
                style: const TextStyle(
                    color: Ember.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                Numerals.count(widget.entries.length),
                style: const TextStyle(
                    color: Ember.faint,
                    fontSize: 11,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final tx in widget.entries)
            _UpcomingRow(
              key: Key('upcomingRow_${tx.id}'),
              tx: tx,
              open: _open(tx),
              currency: currency,
              onToggle: () => _toggle(tx),
              onPay: () => widget.onPay(tx),
            ),
        ],
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  final AppTransaction tx;
  final bool open;
  final String currency;
  final VoidCallback onToggle;
  final VoidCallback onPay;
  const _UpcomingRow({
    super.key,
    required this.tx,
    required this.open,
    required this.currency,
    required this.onToggle,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cat = app.categoryById(tx.categoryId);
    final acc = app.accountById(tx.accountId);
    final isIncome = tx.type == 'income';
    final name = tx.description.isNotEmpty
        ? tx.description
        : (cat == null ? '' : app.categoryDisplayName(cat.id));
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: GestureDetector(
              key: Key('upcomingTap_${tx.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatAmount(tx.amount, currency),
                        style: TextStyle(
                            color: isIncome ? Ember.income : Ember.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    // Day and month with the time: the spelled-out year made
                    // the Arabic line wrap and clip its own time.
                    emberDateTimeShort(tx.date,
                        Localizations.localeOf(context).languageCode),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Ember.faint, fontSize: 11),
                  ),
                  if (open) ...[
                    const SizedBox(height: 6),
                    Text(
                      [
                        if (acc != null) acc.name,
                        if (cat != null) app.categoryDisplayName(cat.id),
                        if (tx.note.isNotEmpty) tx.note,
                      ].join(' · '),
                      style: const TextStyle(color: Ember.muted, fontSize: 11.5),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          EmberPill(
            key: Key('upcomingPay_${tx.id}'),
            label: isIncome ? l10n.upcoming_deposit : l10n.upcoming_pay,
            icon: isIncome
                ? Icons.south_west_rounded
                : Icons.check_circle_outline_rounded,
            accent: isIncome ? Ember.income : Ember.accent,
            compact: true,
            plain: true,
            onTap: onPay,
          ),
        ],
      ),
    );
  }
}

/// What the Pay button opens: the entry as it stands, with the two things he
/// can do about it - record it now, or change it first.
Future<String?> showUpcomingConfirmSheet(
  BuildContext context, {
  required AppTransaction tx,
}) {
  return showGlassSheet<String>(
    context,
    builder: (ctx) {
      final app = context.watch<AppProvider>();
      final l10n = AppLocalizations.of(ctx)!;
      final cat = app.categoryById(tx.categoryId);
      final acc = app.accountById(tx.accountId);
      final isIncome = tx.type == 'income';
      return EmberPage(
        ground: false,
        glow: false,
        child: Container(
          decoration: glassDecoration(base: Ember.surfaceSunken),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Ember.lineStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                tx.description.isNotEmpty
                    ? tx.description
                    : (cat == null ? '' : app.categoryDisplayName(cat.id)),
                key: const Key('upcomingSheetTitle'),
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                formatAmount(tx.amount, app.settings.currency),
                style: TextStyle(
                    color: isIncome ? Ember.income : Ember.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              _line(l10n.add_transaction_account, acc?.name ?? '—'),
              _line(l10n.add_transaction_category,
                  cat == null ? '—' : app.categoryDisplayName(cat.id)),
              _line(l10n.add_transaction_date,
                  emberDateTime(tx.date,
                      Localizations.localeOf(ctx).languageCode)),
              if (tx.note.isNotEmpty) _line(l10n.add_transaction_noteOptional, tx.note),
              const SizedBox(height: 14),
              Row(
                children: [
                  EmberPill(
                    key: const Key('upcomingEdit'),
                    label: l10n.upcoming_edit,
                    icon: Icons.edit_outlined,
                    compact: true,
                    plain: true,
                    onTap: () => Navigator.of(ctx).pop('edit'),
                  ),
                  const Spacer(),
                  EmberPill(
                    key: const Key('upcomingConfirm'),
                    label: isIncome ? l10n.upcoming_deposit : l10n.upcoming_pay,
                    icon: Icons.check_rounded,
                    selected: true,
                    accent: isIncome ? Ember.income : Ember.accent,
                    onTap: () => Navigator.of(ctx).pop('confirm'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _line(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(label,
                style: const TextStyle(color: Ember.faint, fontSize: 11.5)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(color: Ember.muted, fontSize: 12)),
          ),
        ],
      ),
    );
