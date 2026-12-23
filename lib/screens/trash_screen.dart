// note: Trash. Deleted items wait here until restored, deleted for good, or auto-deleted.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/snackbar.dart';
import '../utils/numerals.dart';
import '../widgets/motion.dart';

IconData trashKindIcon(String kind) {
  switch (kind) {
    case 'transaction':
    case 'transaction_group':
      return Icons.receipt_long_rounded;
    case 'recurring':
      return Icons.autorenew_rounded;
    case 'lended_person':
      return Icons.handshake_rounded;
    case 'loan':
      return Icons.account_balance_rounded;
    case 'gam3ya':
      return Icons.groups_rounded;
    case 'account':
      return Icons.account_balance_wallet_rounded;
    default:
      return Icons.delete_outline_rounded;
  }
}

String trashKindName(String kind) {
  switch (kind) {
    case 'transaction':
      return 'Transaction';
    case 'transaction_group':
      return 'Transfer';
    case 'recurring':
      return 'Recurring / instalment';
    case 'lended_person':
      return 'Debt person';
    case 'loan':
      return 'Loan';
    case 'gam3ya':
      return 'Gam3ya';
    case 'account':
      return 'Account';
    default:
      return kind;
  }
}

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final items = app.trash;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trash', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              key: const Key('emptyTrash'),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: const Text('Empty Trash?'),
                    content: Text(
                        'Delete ${items.length} item(s) for good. This cannot be undone.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(d, false),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () => Navigator.pop(d, true),
                          child: const Text('Empty')),
                    ],
                  ),
                );
                if (ok == true) await app.emptyTrash();
              },
              child: const Text('Empty'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SwitchListTile(
                key: const Key('trashAuto'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Auto-delete old items',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Items older than the period below are removed for good'),
                value: app.trashAutoDelete,
                onChanged: app.setTrashAutoDelete,
              ),
              if (app.trashAutoDelete)
                Wrap(spacing: 8, children: [
                  for (final d in const [7, 14, 30, 60, 90])
                    ChoiceChip(
                      key: Key('trashDays$d'),
                      label: Text('$d days'),
                      selected: app.trashRetentionDays == d,
                      onSelected: (_) => app.setTrashRetentionDays(d),
                    ),
                ]),
            ]),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Column(children: [
                Icon(Icons.delete_outline_rounded,
                    size: 56, color: cs.onSurface.withValues(alpha: 0.3)),
                const SizedBox(height: 10),
                Text('Trash is empty',
                    style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6))),
              ]),
            ),
          for (final t in items) _TrashTile(entry: t),
        ],
      ),
    );
  }
}

class _TrashTile extends StatelessWidget {
  final TrashEntry entry;
  const _TrashTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    String? expires;
    if (app.trashAutoDelete) {
      final left = entry.deletedAt
          .add(Duration(days: app.trashRetentionDays))
          .difference(DateTime.now())
          .inDays;
      expires = left <= 0 ? 'removes today' : 'removes in $left day(s)';
    }
    return Card(
      key: Key('trash_${entry.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cs.primary.withValues(alpha: 0.15),
          child: Icon(trashKindIcon(entry.kind), color: cs.primary, size: 20),
        ),
        title: Text(entry.label,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
            '${trashKindName(entry.kind)} · deleted ${AppDate('d MMM, HH:mm').format(entry.deletedAt)}${expires != null ? ' · $expires' : ''}',
            style: const TextStyle(fontSize: 11.5)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            key: Key('restore_${entry.id}'),
            tooltip: 'Restore',
            icon: const Icon(Icons.restore_rounded),
            onPressed: () async {
              final ok = await app.restoreFromTrash(entry.id);
              if (context.mounted) {
                showAppSnackbar(
                    context,
                    ok
                        ? 'Restored "${entry.label}"'
                        : 'Could not restore "${entry.label}" (something it belongs to is gone)');
              }
            },
          ),
          IconButton(
            key: Key('purge_${entry.id}'),
            tooltip: 'Delete for good',
            icon: Icon(Icons.delete_forever_rounded, color: cs.error),
            onPressed: () => app.deleteTrashForever(entry.id),
          ),
        ]),
      )),
    );
  }
}
