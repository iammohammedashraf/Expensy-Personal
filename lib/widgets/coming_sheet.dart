// lib/widgets/coming_sheet.dart
// Future entries never sit in the ledger. They are reached from two quiet
// lines at the top of the transactions page: the ones inside 48 hours open a
// flat list of their own so they are never buried a level down, and the ones
// further out open a list of dates, each carrying its own total, and a date
// opens that day's entries.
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

/// Whether [t] is dated after today.
bool isComingEntry(AppTransaction t) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return DateTime(t.date.year, t.date.month, t.date.day).isAfter(today);
}

/// Whether [t] is due within 48 hours: the ones that must not be buried.
bool isDueSoon(AppTransaction t) {
  if (!isComingEntry(t)) return false;
  return t.date.difference(DateTime.now()).inHours <= 48;
}

String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

/// Numbers, dates and currency read left to right even inside an Arabic row:
/// one isolate around the whole string, so the sign, the digits, the
/// separators and the currency mark stay in that order.
String _ltr(String s) => '\u2066$s\u2069';

String _dayLabel(BuildContext context, DateTime d) =>
    emberDateOnlyShort(d, Localizations.localeOf(context).languageCode);

double _netOf(AppProvider app, List<AppTransaction> items) {
  var net = 0.0;
  for (final t in items) {
    final amt = app.convertToMain(t.amount, app.txCurrency(t));
    net += t.type == 'income' ? amt : -amt;
  }
  return net;
}

/// The shell every one of these lists shares: a floating card inset from the
/// screen's edges, opening low, dragged up by its whole header, scrolling
/// inside itself when its content outgrows it, and closed by dragging down
/// past the bottom.
class _ListShell extends StatefulWidget {
  final String title;
  final String count;
  final List<Widget> children;
  const _ListShell({
    super.key,
    required this.title,
    required this.count,
    required this.children,
  });

  @override
  State<_ListShell> createState() => _ListShellState();
}

class _ListShellState extends State<_ListShell> {
  bool _tall = false;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    return Material(
      type: MaterialType.transparency,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              // At rest: the content's own height. Dragged up: the tall card.
              height: _tall ? screen.height * 0.82 : null,
              constraints: BoxConstraints(
                maxHeight: screen.height * 0.82,
                minHeight: 96,
              ),
              decoration: BoxDecoration(
                color: Ember.surfaceSunken,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: Ember.line),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 30,
                    spreadRadius: -6,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: _tall ? MainAxisSize.max : MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The whole header is the drag target: up lifts the card to
                  // its tall rest, down brings it back and then closes it.
                  GestureDetector(
                    key: const Key('popupHeader'),
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragEnd: (d) {
                      final v = d.primaryVelocity ?? 0;
                      if (v < -50) {
                        setState(() => _tall = true);
                      } else if (v > 50) {
                        if (_tall) {
                          setState(() => _tall = false);
                        } else {
                          Navigator.of(context).maybePop();
                        }
                      }
                    },
                    child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Column(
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
                            const Icon(Icons.schedule_rounded,
                                size: 16, color: Ember.muted),
                            const SizedBox(width: 8),
                            Text(
                              widget.title,
                              style: const TextStyle(
                                  color: Ember.text,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800),
                            ),
                            const Spacer(),
                            Text(widget.count,
                                style: const TextStyle(
                                    color: Ember.faint,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: widget.children,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }
}

/// One entry, drawn like a normal transaction with its amount muted.
class _EntryRow extends StatelessWidget {
  final AppTransaction t;
  final String currency;
  const _EntryRow({required this.t, required this.currency});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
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
        padding: const EdgeInsets.fromLTRB(2, 9, 2, 9),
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
                    _ltr(emberDateOnlyShort(
                        t.date, Localizations.localeOf(context).languageCode)),
                    style: const TextStyle(color: Ember.faint, fontSize: 11),
                  ),
                ],
              ),
            ),
            Text(
              _ltr(signedAmount(t.amount, currency, isIncome ? '+' : '-')),
              // Pending money reads muted, in the tone of what it is.
              style: TextStyle(
                  color: (isIncome ? Ember.income : Ember.accent)
                      .withValues(alpha: 0.55),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ones inside 48 hours: a flat list, one level only.
Future<void> showDueSoonSheet(
  BuildContext context, {
  required List<AppTransaction> entries,
}) {
  return showGlassSheet<void>(
    context,
    builder: (ctx) {
      final app = ctx.watch<AppProvider>();
      final l10n = AppLocalizations.of(ctx)!;
      return _ListShell(
        title: l10n.coming_soonTitle,
        count: _ltr(Numerals.count(entries.length)),
        children: [
          for (final t in entries)
            _EntryRow(t: t, currency: app.settings.currency),
        ],
      );
    },
  );
}

/// The dates further out, each with its own total.
Future<void> showComingSheet(
  BuildContext context, {
  required List<AppTransaction> entries,
}) {
  return showGlassSheet<void>(
    context,
    builder: (ctx) {
      final app = ctx.watch<AppProvider>();
      final l10n = AppLocalizations.of(ctx)!;
      final groups = <String, List<AppTransaction>>{};
      for (final t in entries) {
        (groups[_dayKey(t.date)] ??= []).add(t);
      }
      final keys = groups.keys.toList()
        ..sort((a, b) =>
            groups[a]!.first.date.compareTo(groups[b]!.first.date));
      return _ListShell(
        key: const Key('comingSheetTitle'),
        title: l10n.coming_title,
        count: _ltr(Numerals.count(entries.length)),
        children: [
          for (final k in keys)
            _DayRow(
              dayKey: k,
              date: groups[k]!.first.date,
              entries: groups[k]!,
              currency: app.settings.currency,
            ),
        ],
      );
    },
  );
}

/// One date inside the coming list: the day, its total, and the way in.
class _DayRow extends StatelessWidget {
  final String dayKey;
  final DateTime date;
  final List<AppTransaction> entries;
  final String currency;
  const _DayRow({
    required this.dayKey,
    required this.date,
    required this.entries,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final net = _netOf(app, entries);
    return GestureDetector(
      key: Key('comingDate_$dayKey'),
      behavior: HitTestBehavior.opaque,
      onTap: () => showComingDaySheet(context,
          date: date, entries: entries, currency: currency),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 11, 2, 11),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_ltr(_dayLabel(context, date)),
                      style: const TextStyle(
                          color: Ember.text,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  // What is coming, not only how much: the entry's own name,
                  // and a count of the rest when the day holds more.
                  Text(
                    entries.length == 1
                        ? _nameOf(app, entries.first)
                        : '${_nameOf(app, entries.first)}  ·  '
                            '${l10n.coming_moreCount(Numerals.count(entries.length - 1))}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Ember.faint, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _ltr(signedAmount(net.abs(), currency, net >= 0 ? '+' : '-')),
              style: const TextStyle(
                  color: Ember.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: Ember.faint),
          ],
        ),
      ),
    );
  }

  String _nameOf(AppProvider app, AppTransaction t) {
    if (t.description.isNotEmpty) return t.description;
    final cat = app.categoryById(t.categoryId);
    return cat == null ? '' : app.categoryDisplayName(cat.id);
  }
}

/// One day's entries, opened from the date above.
Future<void> showComingDaySheet(
  BuildContext context, {
  required DateTime date,
  required List<AppTransaction> entries,
  required String currency,
}) {
  return showGlassSheet<void>(
    context,
    builder: (ctx) {
      return _ListShell(
        title: _dayLabel(ctx, date),
        count: _ltr(Numerals.count(entries.length)),
        children: [
          for (final t in entries) _EntryRow(t: t, currency: currency),
        ],
      );
    },
  );
}
