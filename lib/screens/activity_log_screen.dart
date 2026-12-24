// note: the activity log. Everything that happened to his records in the last
// 24 hours, newest first: what was added, edited, deleted, restored, imported
// or brought back with a backup.
//
// A row opens the thing it names when that thing is still there, and the screen
// that opens lights it up once so the eye lands on it. Long-press starts a
// selection; tap toggles while it is on. Delete from the selection removes the
// items themselves through the app's own delete functions, never the log line
// only, and it names every item before it does. Edit is one item at a time and
// opens that item's own form.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/numerals.dart';
import '../utils/snackbar.dart';
import '../widgets/transactions/transaction_detail_sheet.dart';
import 'account_detail_screen.dart';
import '../theme/glass.dart';
import '../widgets/certificate_sheet.dart';
import '../widgets/preset_sheet.dart';
import '../widgets/savings_goal_sheet.dart';
import 'accounts_screen.dart';
import 'gam3ya_screen.dart';
import 'lended_screen.dart';
import 'loans_screen.dart';
import 'recurring_screen.dart';
import 'add_transaction_screen.dart';
import 'assets_screen.dart';
import 'backup_screen.dart';
import 'budget_screen.dart';
import 'categories_screen.dart';
import 'certificate_detail_screen.dart';
import 'gam3ya_detail_screen.dart';
import 'lended_person_screen.dart';
import 'loan_detail_screen.dart';
import 'recurring_detail_screen.dart';
import 'presets_screen.dart';
import 'savings_goal_detail_screen.dart';
import 'trash_screen.dart';
import 'wishlist_screen.dart';

/// The kinds the Trash keeps, so a deleted row of one of them can still be
/// reached. Everything else is gone for good and its row does not open.
const Set<String> kTrashKinds = {
  'transaction',
  'transaction_group',
  'transfer',
  'recurring',
  'lended_person',
  'person',
  'loan',
  'gam3ya',
  'account',
};

/// The kinds a selection can act on: the app has a real delete for each, so
/// the item itself can go, not just the row that remembers it.
const Set<String> kDeletableKinds = {
  'transaction',
  'transfer',
  'account',
  'category',
  'budget',
  'loan',
  'person',
  'goal',
  'wishlist',
  'asset',
  'certificate',
  'recurring',
  'gam3ya',
  'lended',
  'preset',
};

IconData activityKindIcon(String kind) {
  switch (kind) {
    case 'transaction':
    case 'transfer':
      return Icons.receipt_long_rounded;
    case 'account':
      return Icons.account_balance_wallet_rounded;
    case 'category':
      return Icons.sell_outlined;
    case 'budget':
      return Icons.pie_chart_outline_rounded;
    case 'loan':
      return Icons.account_balance_rounded;
    case 'person':
    case 'lending':
      return Icons.handshake_rounded;
    case 'goal':
      return Icons.flag_rounded;
    case 'wishlist':
      return Icons.favorite_border_rounded;
    case 'asset':
      return Icons.diamond_outlined;
    case 'certificate':
      return Icons.workspace_premium_outlined;
    case 'recurring':
      return Icons.autorenew_rounded;
    case 'preset':
      return Icons.bolt_rounded;
    case 'gam3ya':
      return Icons.groups_rounded;
    case 'import':
      return Icons.file_download_outlined;
    case 'backup':
      return Icons.restore_rounded;
    default:
      return Icons.history_rounded;
  }
}

String activityActionLabel(AppLocalizations l10n, String action) {
  switch (action) {
    case 'added':
      return l10n.activity_added;
    case 'edited':
      return l10n.activity_edited;
    case 'deleted':
      return l10n.activity_deleted;
    case 'restored':
      return l10n.activity_restored;
    case 'imported':
      return l10n.activity_imported;
    case 'backup_restored':
      return l10n.activity_backupRestored;
    case 'trash_emptied':
      return l10n.activity_trashEmptied;
    default:
      return action;
  }
}

/// The clock time of a row, in the app's numeral set.
String activityTime(DateTime at) {
  final h = at.hour.toString().padLeft(2, '0');
  final m = at.minute.toString().padLeft(2, '0');
  return Numerals.digits('$h:$m');
}

/// The row's words, in the language the app is in now.
///
/// The amount and the category were formatted when the action happened and
/// stored in the log, so a row written in English kept English figures and
/// "EGP" after he switched the app to Arabic. The object is still there for a
/// row that names one, so the label is rebuilt from it at draw time - through
/// the app's one money builder - and a row whose object is gone keeps what was
/// written, because that is all that is left of it.
///
/// One function for every surface that draws a label: the row and the delete
/// confirmation. Two of them disagreeing is how the same entry read
/// "2,420.50 EGP" in the dialog and "ج.م ٢,٤٢٠.٥٠" behind it.
String activityEntryLabel(AppProvider app, ActivityEntry entry) {
  final id = entry.objectId;
  if (id != null && (entry.kind == 'transaction' || entry.kind == 'transfer')) {
    for (final t in app.transactions) {
      if (t.id == id) return app.activityLabelForTx(t);
    }
  }
  return entry.label;
}

/// One helper for a label made of a figure, a currency and a name, used
/// everywhere this round draws one: the log row and the confirmation.
///
/// The string is isolated as a single left-to-right run, so Arabic cannot pull
/// the currency in front of the figure, and it is drawn with an explicit
/// left-to-right direction so the truncation ellipsis lands at the logical end
/// instead of in front of the amount. The line is then aligned to the row's own
/// start, which is the right in Arabic and the left in English; the action and
/// the time under it stay in the screen's direction.
String activityLabelRun(String label) => '\u2068$label\u2069';

Widget activityLabelText(
  BuildContext context,
  String label, {
  TextStyle? style,
  int? maxLines,
}) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Text(
      activityLabelRun(label),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textAlign: rtl ? TextAlign.right : TextAlign.left,
      style: style,
    ),
  );
}

/// Whether a row's object still exists and the app has a delete for its kind.
bool activityCanAct(ActivityEntry e) =>
    e.action != 'deleted' &&
    e.objectId != null &&
    e.objectId!.isNotEmpty &&
    kDeletableKinds.contains(e.kind);

/// Whether the app has an edit form this row can open for its kind.
bool activityCanEdit(ActivityEntry e) => const {
      'transaction',
      'transfer',
      'category',
      'budget',
      'asset',
      'account',
      'loan',
      'person',
      'goal',
      'gam3ya',
      'certificate',
      'recurring',
      'wishlist',
      'preset',
    }.contains(e.kind) &&
    activityCanAct(e);

class ActivityLogScreen extends StatefulWidget {
  const ActivityLogScreen({super.key});

  @override
  State<ActivityLogScreen> createState() => _ActivityLogScreenState();
}

class _ActivityLogScreenState extends State<ActivityLogScreen> {
  final Set<String> _selected = <String>{};

  bool get _selecting => _selected.isNotEmpty;

  void _toggle(String id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  void _clear() => setState(_selected.clear);

  List<ActivityEntry> _selectedEntries(AppProvider app) =>
      app.activity.where((e) => _selected.contains(e.id)).toList();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final entries = app.activity;
    // A row that leaves the window while it is selected must not stay counted.
    final ids = entries.map((e) => e.id).toSet();
    if (_selected.any((id) => !ids.contains(id))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selected.retainAll(ids));
      });
    }
    final selected = _selectedEntries(app);
    final single = selected.length == 1 ? selected.first : null;
    final canEdit = single != null && activityCanEdit(single);

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selecting) _clear();
      },
      child: Scaffold(
        backgroundColor: Ember.bg,
        appBar: AppBar(
          backgroundColor: Ember.bg,
          leading: _selecting
              ? IconButton(
                  key: const Key('activityCloseSelection'),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _clear,
                )
              : null,
          title: Text(
              _selecting
                  ? l10n.activity_selectedCount(
                      _selected.length, Numerals.count(_selected.length))
                  : l10n.activity_title,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          actions: _selecting
              ? [
                  IconButton(
                    key: const Key('activityEditSelected'),
                    tooltip: l10n.activity_edit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed:
                        canEdit ? () => _editOne(context, single) : null,
                  ),
                  IconButton(
                    key: const Key('activityDeleteSelected'),
                    tooltip: l10n.activity_delete,
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Ember.danger),
                    onPressed: selected.isEmpty
                        ? null
                        : () => _confirmDelete(context, selected),
                  ),
                ]
              : null,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(22),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, bottom: 8),
                child: Text(
                    _selecting
                        ? (canEdit
                            ? l10n.activity_editHint
                            : (selected.length > 1
                                ? l10n.activity_editOneOnly
                                : l10n.activity_editUnavailable))
                        : l10n.activity_window(Numerals.count(24)),
                    style: const TextStyle(fontSize: 12, color: Ember.muted)),
              ),
            ),
          ),
        ),
        body: entries.isEmpty
            ? Center(
                key: const Key('activityEmpty'),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.history_rounded,
                        size: 34, color: Ember.faint),
                    const SizedBox(height: 10),
                    Text(l10n.activity_empty(Numerals.count(24)),
                        textAlign: TextAlign.center,
                        style:
                            const TextStyle(fontSize: 13, color: Ember.muted)),
                  ]),
                ),
              )
            : ListView.separated(
                key: const Key('activityList'),
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
                itemCount: entries.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: Ember.line),
                itemBuilder: (context, i) => _ActivityRow(
                  entry: entries[i],
                  selectionMode: _selecting,
                  selected: _selected.contains(entries[i].id),
                  onTap: () {
                    if (_selecting) {
                      if (activityCanAct(entries[i])) _toggle(entries[i].id);
                    } else {
                      openActivityEntry(context, entries[i]);
                    }
                  },
                  onLongPress: activityCanAct(entries[i])
                      ? () => _toggle(entries[i].id)
                      : null,
                ),
              ),
      ),
    );
  }

  Future<void> _editOne(BuildContext context, ActivityEntry e) async {
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final id = e.objectId!;
    _clear();
    switch (e.kind) {
      case 'transaction':
      case 'transfer':
        final t = app.transactions.where((x) => x.id == id).firstOrNull;
        if (t == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        await Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => AddTransactionScreen(existing: t)));
        break;
      case 'category':
        final c = app.categories.where((x) => x.id == id).firstOrNull;
        if (c == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        CategoriesScreen.openSheet(context, existing: c);
        break;
      case 'budget':
        final b = app.budgets.where((x) => x.id == id).firstOrNull;
        if (b == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        BudgetScreen.openSheet(context, existing: b);
        break;
      case 'asset':
        final a = app.assets.where((x) => x.id == id).firstOrNull;
        if (a == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        AssetsScreen.openAssetSheet(context, existing: a);
        break;
      case 'account':
        final a = app.accountById(id);
        if (a == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        AccountsScreen.openSheet(context, existing: a);
        break;
      case 'loan':
        final l = app.loans.where((x) => x.id == id).firstOrNull;
        if (l == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        await showGlassSheet<void>(
            context, builder: (_) => LoanSheet(existing: l));
        break;
      case 'person':
        final p = app.lendedPeople.where((x) => x.id == id).firstOrNull;
        if (p == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        await showGlassSheet<void>(
            context, builder: (_) => LendedPersonSheet(existing: p));
        break;
      case 'goal':
        final g = app.savingsGoals.where((x) => x.id == id).firstOrNull;
        if (g == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        await showGlassSheet<void>(
            context, builder: (_) => SavingsGoalSheet(existing: g));
        break;
      case 'gam3ya':
        final g = app.gam3yas.where((x) => x.id == id).firstOrNull;
        if (g == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        await openGam3yaSheet(context, g);
        break;
      case 'certificate':
        final c = app.certificates.where((x) => x.id == id).firstOrNull;
        if (c == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        await showGlassSheet<void>(context,
            builder: (_) => EmberTheme(child: CertificateSheet(existing: c)));
        break;
      case 'recurring':
        final r = app.recurring.where((x) => x.id == id).firstOrNull;
        if (r == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        openRecurringSheet(context, existing: r);
        break;
      case 'wishlist':
        final w = app.wishlist.where((x) => x.id == id).firstOrNull;
        if (w == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        WishlistScreen.openSheet(context, existing: w);
        break;
      case 'preset':
        final p = app.presets.where((x) => x.id == id).firstOrNull;
        if (p == null) {
          if (context.mounted) showAppSnackbar(context, l10n.activity_gone);
          return;
        }
        await PresetSheet.show(context, existing: p);
        break;
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, List<ActivityEntry> entries) async {
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final trashKeeps =
        entries.any((e) => kTrashKinds.contains(e.kind));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Ember.surface,
        title: Text(l10n.activity_deleteTitle(
            entries.length, Numerals.count(entries.length))),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(activityKindIcon(e.kind),
                            size: 15, color: Ember.accentSoft),
                        const SizedBox(width: 8),
                        Expanded(
                          child: activityEntryLabel(app, e).isEmpty
                              ? Text(activityActionLabel(l10n, e.action),
                                  style: const TextStyle(
                                      fontSize: 13, color: Ember.text))
                              : activityLabelText(
                                  ctx, activityEntryLabel(app, e),
                                  style: const TextStyle(
                                      fontSize: 13, color: Ember.text)),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Text(l10n.activity_deleteWarn,
                    style: const TextStyle(fontSize: 12.5, color: Ember.muted)),
                if (trashKeeps) ...[
                  const SizedBox(height: 6),
                  Text(l10n.activity_deleteTrashNote,
                      style:
                          const TextStyle(fontSize: 12.5, color: Ember.muted)),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            key: const Key('activityDeleteCancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.activity_cancel),
          ),
          FilledButton(
            key: const Key('activityDeleteConfirm'),
            style: FilledButton.styleFrom(backgroundColor: Ember.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.activity_delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final gone = <ActivityEntry>[];
    for (final e in entries) {
      final id = e.objectId!;
      switch (e.kind) {
        case 'transaction':
        case 'transfer':
          await app.deleteTransaction(id);
          break;
        case 'account':
          await app.deleteAccount(id);
          break;
        case 'category':
          await app.deleteCategory(id);
          break;
        case 'budget':
          await app.deleteBudget(id);
          break;
        case 'loan':
          await app.deleteLoan(id);
          break;
        case 'person':
          await app.deleteLendedPerson(id);
          break;
        case 'lended':
          await app.deleteLended(id);
          break;
        case 'goal':
          await app.deleteSavingsGoal(id);
          break;
        case 'wishlist':
          await app.deleteWishlist(id);
          break;
        case 'asset':
          await app.deleteAsset(id);
          break;
        case 'certificate':
          await app.deleteCertificate(id);
          break;
        case 'recurring':
          await app.deleteRecurring(id);
          break;
        case 'gam3ya':
          await app.deleteGam3ya(id);
          break;
        case 'preset':
          await app.deletePreset(id);
          break;
        default:
          gone.add(e);
      }
    }
    _clear();
    if (!context.mounted) return;
    showAppSnackbar(
        context,
        l10n.activity_deletedDone(entries.length - gone.length,
            Numerals.count(entries.length - gone.length)));
  }
}

class _ActivityRow extends StatelessWidget {
  final ActivityEntry entry;
  final bool selectionMode;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  const _ActivityRow({
    required this.entry,
    required this.selectionMode,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  bool get _deleted => entry.action == 'deleted';

  /// The row's words, in the language the app is in now.
  ///
  /// The amount and the category were formatted when the action happened and
  /// stored in the log, so a row written in English kept English figures and
  /// "EGP" after he switched the app to Arabic. The object is still there for
  /// a row that names one, so the label is rebuilt from it at draw time; a row
  /// whose object is gone keeps what was written, because that is all that is
  /// left of it.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final label = activityEntryLabel(app, entry);
    final cs = Theme.of(context).colorScheme;
    final canOpen = !_deleted || kTrashKinds.contains(entry.kind);
    final subtitle = _deleted
        ? (kTrashKinds.contains(entry.kind)
            ? '${activityActionLabel(l10n, entry.action)} · ${l10n.activity_openTrash}'
            : l10n.activity_deleted)
        : activityActionLabel(l10n, entry.action);
    final selectable = activityCanAct(entry);
    return Material(
      color: selected
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : Colors.transparent,
      child: ListTile(
        key: Key('activity_${entry.id}'),
        enabled: !selectionMode || selectable,
        leading: selectionMode
            ? Checkbox(
                key: Key('activityCheck_${entry.id}'),
                value: selected,
                onChanged: selectable ? (_) => onTap() : null,
              )
            : Icon(activityKindIcon(entry.kind), color: Ember.accentSoft),
        // The label is a figure, a currency and a name in one string: without
        // isolating it, Arabic bidi puts the currency in front of the figure
        // and strands the ellipsis on the wrong side.
        title: label.isEmpty
            ? Text(subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Ember.text))
            : activityLabelText(context, label,
                maxLines: 1,
                style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Ember.text)),
        subtitle: Text(
          '${label.isEmpty ? '' : '$subtitle · '}${activityTime(entry.at)}',
          style: const TextStyle(fontSize: 11.5, color: Ember.muted),
        ),
        trailing: canOpen
            ? const Icon(Icons.chevron_right_rounded, color: Ember.faint)
            : null,
        onTap: canOpen || selectionMode ? onTap : null,
        onLongPress: onLongPress,
      ),
    );
  }
}

/// The screen a kind's records are listed on, for a row that has no single
/// object to open.
WidgetBuilder? _listRouteFor(String kind) {
  switch (kind) {
    case 'backup':
      return (_) => const BackupScreen();
    case 'budget':
      return (_) => const BudgetScreen();
    case 'category':
      return (_) => const CategoriesScreen();
    case 'asset':
      return (_) => const AssetsScreen();
    case 'wishlist':
      return (_) => const WishlistScreen();
    default:
      return null;
  }
}

/// Opens what a row names, when it is still there, and asks that screen to
/// light the item up so the eye lands on it.
Future<void> openActivityEntry(BuildContext context, ActivityEntry e) async {
  final app = context.read<AppProvider>();
  final l10n = AppLocalizations.of(context);
  if (e.action == 'deleted') {
    if (kTrashKinds.contains(e.kind)) {
      await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const TrashScreen()));
    }
    return;
  }
  final id = e.objectId;
  if (id == null) {
    // No id to look up: a restored row carries the label only, and an import
    // or a backup has no single object. Open the list the thing belongs to.
    final route = _listRouteFor(e.kind);
    if (route != null) {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: route));
    }
    return;
  }
  switch (e.kind) {
    case 'transaction':
    case 'transfer':
      final t = app.transactions.where((x) => x.id == id).firstOrNull;
      if (t == null) break;
      // A transaction lives on the Transactions tab, so go there rather than
      // covering it with its own card: the list scrolls the row into view and
      // then lights it up, so a payment far down the ledger is seen and not
      // lit where nobody can look.
      if (app.goToTab('transactions')) {
        app.requestReveal('transaction', id);
      } else {
        await showTransactionDetailSheet(context, transaction: t);
      }
      return;
    case 'account':
      if (app.accountById(id) != null) {
        app.requestHighlight('account', id);
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => AccountDetailScreen(accountId: id)));
      }
      break;
    case 'loan':
      final loan = app.loans.where((x) => x.id == id).firstOrNull;
      if (loan != null) {
        app.requestHighlight('loan', id);
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => LoanDetailScreen(loan: loan)));
      }
      break;
    case 'certificate':
      final c = app.certificates.where((x) => x.id == id).firstOrNull;
      if (c != null) {
        app.requestHighlight('certificate', id);
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => CertificateDetailScreen(certificate: c)));
      }
      break;
    case 'recurring':
      final r = app.recurring.where((x) => x.id == id).firstOrNull;
      if (r != null) {
        app.requestHighlight('recurring', id);
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => RecurringDetailScreen(
                recurring: r,
                fmt: (v) => formatAmount(v, app.settings.currency))));
      }
      break;
    case 'goal':
      final g = app.savingsGoals.where((x) => x.id == id).firstOrNull;
      if (g != null) {
        app.requestHighlight('goal', id);
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => SavingsGoalDetailScreen(goal: g)));
      }
      break;
    case 'person':
      final p = app.lendedPeople.where((x) => x.id == id).firstOrNull;
      if (p != null) {
        app.requestHighlight('person', id);
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => LendedPersonScreen(person: p)));
      }
      break;
    case 'lended':
      // A lent or borrowed amount is a row on the same ledger.
      if (app.goToTab('transactions')) {
        app.requestReveal('lended', id);
      }
      break;
    case 'preset':
      app.requestHighlight('preset', id);
      await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PresetsScreen()));
      break;
    case 'gam3ya':
      app.requestHighlight('gam3ya', id);
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => Gam3yaDetailScreen(gam3yaId: id)));
      break;
    case 'budget':
      app.requestHighlight('budget', id);
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const BudgetScreen()));
      break;
    case 'category':
      app.requestHighlight('category', id);
      await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()));
      break;
    case 'asset':
      app.requestHighlight('asset', id);
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const AssetsScreen()));
      break;
    case 'wishlist':
      app.requestHighlight('wishlist', id);
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const WishlistScreen()));
      break;
    default:
      if (context.mounted) {
        showAppSnackbar(context, l10n?.activity_gone ?? 'Not there any more');
      }
  }
}
