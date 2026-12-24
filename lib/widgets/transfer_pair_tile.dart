import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/ember.dart';

import 'shared_widgets.dart';
import 'motion.dart';

/// One ledger row for a whole transfer: titled by its type, with the two
/// accounts it moved between in one faded tab blended from their own colours
/// and an arrow pointing at the account the money reached - the same tab the
/// shared row draws for a single leg. One icon, one time, the amount that left
/// and (when it differs) the amount that arrived, and a fee badge when a fee
/// was charged. Display only.
class TransferPairTile extends StatelessWidget {
  final String fromName;
  final String toName;
  final Color fromColor;
  final Color toColor;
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
    this.fromColor = Ember.transfer,
    this.toColor = Ember.transfer,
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
      child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
        // The row is exactly as tall as every other row in the list, fee or no
        // fee. A fee used to switch the tile to the three-line height, which
        // left one line standing taller than its neighbours and read as a gap;
        // the chip now fits inside the two-line height, the trailing column
        // being scaled to it. Same padding as the shared payment row.
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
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
        // The type is the row's name, the same word the shared row puts on a
        // transfer leg, and whatever he called this one follows it on the same
        // line: a third line would make this row taller than its neighbours.
        title: Row(children: [
          Text(
            AppLocalizations.of(context)!.transfer_transfer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          if (title.isNotEmpty) ...[
            Text(' \u00b7 ',
                style: TextStyle(fontSize: 11.5, color: muted)),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: muted),
              ),
            ),
          ],
        ]),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Wrap(spacing: 6, runSpacing: 3, children: [
            AccountBlendPill(arrow: true, accounts: [
              BlendedAccount(fromName, fromColor),
              BlendedAccount(toName, toColor),
            ]),
          ]),
        ),
        // The column is scaled to the height the row gives it rather than
        // trimmed: in Arabic the same chip and the same time need a few pixels
        // more than the tile has, and scaling the column keeps the chip the
        // same chip it is on a payment row.
        trailing: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerEnd,
          child: Column(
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
                // The same chip the payment row draws, at its own size: two
                // rows in one list cannot show the fee at two sizes.
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 104),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: FeeTab(
                        dense: true,
                        label: AppLocalizations.of(context)!
                            .transactions_feeTag(feeText!)),
                  ),
                ),
              ),
            if (hasNote)
              Icon(Icons.sticky_note_2_outlined, size: 12, color: muted),
          ],
        ),
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      )),
    );
  }
}
