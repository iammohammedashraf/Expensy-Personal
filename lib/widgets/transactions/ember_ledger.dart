// lib/widgets/transactions/ember_ledger.dart
//
// The ledger's own pieces in the Ember language: the square well a row leads
// with, the row itself, and the card one day of the ledger sits in. They live
// here rather than inside the screen so a render test can draw a day card
// without the whole ledger's state, and so the row and the day card stay one
// design wherever the ledger is rebuilt.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../theme/ember.dart';
import '../../utils/numerals.dart';

/// A short tag under a row's title: the split count, a fee, a due date, a
/// settled mark. Small on purpose, so four of them still fit on one line at
/// 360dp and a long one wraps instead of pushing the row wider.
class EmberTag extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const EmberTag({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: Ember.tint(color, 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Ember.tint(color, 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// One ledger row on the Ember ground: what it was, where it came from, the
/// time it was recorded, and the figure on the trailing edge. The figure never
/// wraps and never shrinks, so two rows can be read down one column.
class EmberLedgerRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;

  /// The recorded time, or null for a row saved without one.
  final String? meta;
  final String amount;
  final Color amountColor;

  /// Drawn as a struck-through figure: money that has been settled.
  final bool amountSettled;
  final List<Widget> badges;
  final bool hasNote;
  final bool selected;
  final bool selectionMode;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const EmberLedgerRow({
    super.key,
    required this.leading,
    required this.title,
    required this.amount,
    required this.amountColor,
    this.subtitle,
    this.meta,
    this.amountSettled = false,
    this.badges = const [],
    this.hasNote = false,
    this.selected = false,
    this.selectionMode = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Ember.tint(Ember.accent, 0.10) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 11, 14, 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (selectionMode) ...[
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 21,
                  color: selected ? Ember.accent : Ember.faint,
                ),
                const SizedBox(width: 11),
              ] else ...[
                leading,
                const SizedBox(width: 11),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Ember.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.1,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Ember.muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    if (badges.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Wrap(spacing: 5, runSpacing: 4, children: badges),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    amount,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: amountColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      decoration:
                          amountSettled ? TextDecoration.lineThrough : null,
                      decorationColor: Ember.faint,
                    ),
                  ),
                  if (meta != null && meta!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      meta!,
                      style: const TextStyle(
                        color: Ember.faint,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (hasNote) ...[
                    const SizedBox(height: 3),
                    const Icon(Icons.sticky_note_2_outlined,
                        size: 12, color: Ember.faint),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One day of the ledger: the date on the leading edge as a badge, the day's
/// own word next to it, how many entries it holds, the day's net on the
/// trailing edge, and the rows underneath in one card.
class EmberDayCard extends StatelessWidget {
  /// The day of the month, already in the app's numeral set.
  final String dayNumber;

  /// The month as the badge writes it: three letters in English, the whole
  /// name in Arabic.
  final String month;

  /// Today, yesterday, or the weekday.
  final String label;

  /// How many entries the day holds, and the year when it is not this one.
  final String detail;

  /// The day's net, signed and with its currency.
  final String net;
  final Color netColor;
  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  const EmberDayCard({
    super.key,
    required this.dayNumber,
    required this.month,
    required this.label,
    required this.detail,
    required this.net,
    required this.netColor,
    required this.children,
    this.margin = const EdgeInsets.only(bottom: 10),
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(const Padding(
          padding: EdgeInsetsDirectional.only(start: 63, end: 14),
          child: Divider(height: 1, thickness: 1, color: Ember.line),
        ));
      }
      rows.add(children[i]);
    }
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Ember.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 11),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Ember.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Ember.lineStrong),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        dayNumber,
                        style: const TextStyle(
                          color: Ember.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            month,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Ember.muted,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Ember.text,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Ember.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  net,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: netColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Ember.lineStrong),
          ...rows,
        ],
      ),
    );
  }
}

/// The ledger with nothing in it: one mark, the words, and nothing else on the
/// ground.
class EmberLedgerEmpty extends StatelessWidget {
  final String title;
  final String hint;
  const EmberLedgerEmpty({super.key, required this.title, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 40, 32, 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Ember.tint(Ember.accent, 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Ember.lineStrong),
              ),
              child: const Icon(Icons.receipt_long_outlined,
                  size: 28, color: Ember.accent),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Ember.text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Ember.muted,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The month as a day badge writes it: uppercase in English, the spelled name
/// in Arabic, in the app's own words rather than intl's locale data.
String emberMonthBadge(DateTime when) {
  final name = AppDate('MMM').format(when);
  return Numerals.arabicIndic ? name : name.toUpperCase();
}

/// The word a day card leads with: today, yesterday, or the weekday.
String emberDayWord(
  DateTime when,
  DateTime now, {
  required String today,
  required String yesterday,
}) {
  final d = DateTime(when.year, when.month, when.day);
  final t = DateTime(now.year, now.month, now.day);
  if (d == t) return today;
  if (d == t.subtract(const Duration(days: 1))) return yesterday;
  return AppDate('EEEE').format(when);
}
