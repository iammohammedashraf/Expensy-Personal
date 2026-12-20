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
            // The fee is named the way the screen names it: رسوم in Arabic,
            // never the English word on an Arabic page.
            if (feeText != null)
              FeeTab(
                  label: AppLocalizations.of(context)!
                      .transactions_feeTag(feeText!)),
          ]),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(timeText, style: TextStyle(fontSize: 10.5, color: muted)),
            const SizedBox(height: 2),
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
