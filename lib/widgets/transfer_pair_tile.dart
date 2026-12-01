import 'package:flutter/material.dart';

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
          ? cs.primaryContainer.withValues(alpha: 0.28)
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
                  color: cs.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.swap_horiz_rounded,
                    color: cs.primary, size: 22),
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
            if (feeText != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: cs.errorContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Fee $feeText',
                    style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onErrorContainer)),
              ),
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
                    color: cs.primary)),
            if (inText != null)
              Text('→ $inText',
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: cs.primary.withValues(alpha: 0.8))),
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
