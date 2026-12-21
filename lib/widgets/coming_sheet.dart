// lib/widgets/coming_sheet.dart
// The entries that are further ahead than 48 hours. They do not sit in the
// ledger at all: they live here, behind one quiet line at the top of the
// transactions page, so a future day never pushes today off the screen.
// Inside, they group by day exactly as the ledger does, each day closed until
// it is opened, and each entry is drawn like a normal entry with its amount
// muted because it is not paid yet.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/numerals.dart';
import 'transactions/transaction_detail_sheet.dart';

/// Whether [t] is far enough ahead to live in the popup rather than the list:
/// a later day, more than 48 hours away.
bool isComingSoon(AppTransaction t) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.date.year, t.date.month, t.date.day);
  if (!day.isAfter(today)) return false;
  return t.date.difference(now).inHours > 48;
}

/// Opens the list of entries that are still ahead.
Future<void> showComingSheet(
  BuildContext context, {
  required List<AppTransaction> entries,
}) {
  return showGlassSheet<void>(
    context,
    builder: (ctx) => _ComingList(entries: entries),
  );
}

class _ComingList extends StatefulWidget {
  final List<AppTransaction> entries;
  const _ComingList({required this.entries});

  @override
  State<_ComingList> createState() => _ComingListState();
}

class _ComingListState extends State<_ComingList> {
  final Set<String> _open = {};

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final currency = app.settings.currency;

    // Day groups, soonest first: everything here is ahead of today.
    final groups = <String, List<AppTransaction>>{};
    for (final t in widget.entries) {
      final key = '${t.date.year}-${t.date.month}-${t.date.day}';
      (groups[key] ??= []).add(t);
    }
    final keys = groups.keys.toList()
      ..sort((a, b) {
        final da = groups[a]!.first.date;
        final db = groups[b]!.first.date;
        return da.compareTo(db);
      });

    return EmberPage(
      ground: false,
      glow: false,
      child: Container(
        decoration: glassDecoration(base: Ember.surfaceSunken),
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 16, color: Ember.muted),
                const SizedBox(width: 8),
                Text(
                  l10n.coming_title,
                  key: const Key('comingSheetTitle'),
                  style: const TextStyle(
                      color: Ember.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(Numerals.count(widget.entries.length),
                    style: const TextStyle(
                        color: Ember.faint,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final key in keys) ...[
                    _dayHeader(context, app, l10n, currency, key,
                        groups[key]!),
                    if (_open.contains(key))
                      for (final t in groups[key]!)
                        _row(context, app, l10n, currency, t),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayHeader(BuildContext context, AppProvider app,
      AppLocalizations l10n, String currency, String key,
      List<AppTransaction> items) {
    final date = items.first.date;
    final open = _open.contains(key);
    double net = 0;
    for (final t in items) {
      final amt = app.convertToMain(t.amount, app.txCurrency(t));
      net += t.type == 'income' ? amt : -amt;
    }
    return GestureDetector(
      key: Key('comingDay_$key'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() {
        if (open) {
          _open.remove(key);
        } else {
          _open.add(key);
        }
      }),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 12, 2, 6),
        child: Row(
          children: [
            Text(
              emberDateOnlyShort(date, Localizations.localeOf(context).languageCode),
              style: const TextStyle(
                  color: Ember.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            // Closed, the day says what it is worth; open, the rows do.
            if (!open || items.length > 1)
              Text(
                signedAmount(net.abs(), currency, net >= 0 ? '+' : '-'),
                style: TextStyle(
                    color: open ? Ember.accent : Ember.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700),
              ),
            const SizedBox(width: 6),
            Icon(
              open
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: Ember.faint,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, AppProvider app, AppLocalizations l10n,
      String currency, AppTransaction t) {
    final cat = app.categoryById(t.categoryId);
    final name = t.description.isNotEmpty
        ? t.description
        : (cat == null ? '' : app.categoryDisplayName(cat.id));
    final isIncome = t.type == 'income';
    return GestureDetector(
      key: Key('comingRow_${t.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => showTransactionDetailSheet(context, transaction: t),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Ember.text,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    emberDateOnlyShort(
                        t.date, Localizations.localeOf(context).languageCode),
                    style: const TextStyle(color: Ember.faint, fontSize: 11),
                  ),
                ],
              ),
            ),
            Text(
              signedAmount(t.amount, currency, isIncome ? '+' : '-'),
              // Pending money reads muted, in the tone of what it is.
              style: TextStyle(
                  color: isIncome
                      ? Ember.income.withValues(alpha: 0.55)
                      : Ember.accent.withValues(alpha: 0.55),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
