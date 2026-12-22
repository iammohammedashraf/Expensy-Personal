import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/ember.dart';

import 'shared_widgets.dart';

/// One ledger row for a whole transfer: "Source → Destination", one icon, one
/// time, the amount that left and (when it differs) the amount that arrived,
/// and a fee badge when a fee was charged. Display only.
class TransferPairTile extends StatelessWidget {
  final String fromName;
  final String toName;
  final String title;
  final String timeText;
  final String outText;
  final String? inText;
  final String? feeText;
  final bool hasNote;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const TransferPairTile({
    super.key,
    required this.fromName,
    required this.toName,
    required this.title,
    required this.timeText,
    required this.outText,
    required this.onTap,
    required this.onLongPress,
    this.inText,
    this.feeText,
    this.hasNote = false,
    this.isSelected = false,
    this.selectionMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final muted = cs.onSurface.withValues(alpha: 0.5);
    return Material(
      color: isSelected
          ? Ember.tint(Ember.transfer, 0.18)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        // A fee under the amount makes the trailing column one line taller
        // than the two-line tile allows, in Arabic especially, so the tile
        // takes the three-line height when a fee is present and keeps the
        // compact one when it is not.
        isThreeLine: feeText != null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: selectionMode
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Ember.tint(Ember.transfer, 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.swap_horiz_rounded,
                    color: Ember.transfer, size: 22),
              ),
        title: Text(
          '$fromName → $toName',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Wrap(spacing: 6, runSpacing: 3, children: [
            if (title.isNotEmpty)
              Text(title, style: TextStyle(fontSize: 11.5, color: muted)),
          ]),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(timeText, style: TextStyle(fontSize: 10.5, color: muted)),
            Text(outText,
                style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Ember.transfer)),
            if (inText != null)
              Text('→ $inText',
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Ember.transfer.withValues(alpha: 0.8))),
            // The fee, under the amount and flush with it: the same place the
            // shared row puts it on a payment, so a transfer and an expense
            // read alike. It is bounded and scaled rather than allowed to
            // widen the column, so the two account names keep their room.
            if (feeText != null)
              Padding(
                padding: const EdgeInsets.only(top: 1),
                // Scaled to the line the column has left rather than given a
                // line of its own: the time stays where every other row puts
                // it, and the chip still reads under the amount.
                child: SizedBox(
                  height: 13,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    // Named the way the screen names it: رسوم in Arabic, never
                    // the English word on an Arabic page.
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 104),
                      child: FeeTab(
                          label: AppLocalizations.of(context)!
                              .transactions_feeTag(feeText!)),
                    ),
                  ),
                ),
              ),
            if (hasNote)
              Icon(Icons.sticky_note_2_outlined, size: 12, color: muted),
          ],
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }
}
