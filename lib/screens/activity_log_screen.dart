// note: the activity log. Everything that happened to his records in the last
// 24 hours, newest first: what was added, edited, deleted, restored, imported
// or brought back with a backup. A row opens the thing it names when that
// thing is still there; a deleted row says Deleted and opens the Trash for the
// kinds the Trash keeps, because the deletes are hard and the object is gone
// (D-005).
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
import 'assets_screen.dart';
import 'backup_screen.dart';
import 'budget_screen.dart';
import 'categories_screen.dart';
import 'certificate_detail_screen.dart';
import 'gam3ya_detail_screen.dart';
import 'lended_person_screen.dart';
import 'loan_detail_screen.dart';
import 'recurring_detail_screen.dart';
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

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final entries = app.activity;
    return Scaffold(
      backgroundColor: Ember.bg,
      appBar: AppBar(
        backgroundColor: Ember.bg,
        title: Text(l10n.activity_title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(22),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16, bottom: 8),
              child: Text(l10n.activity_window(Numerals.count(24)),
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
                      style: const TextStyle(fontSize: 13, color: Ember.muted)),
                ]),
              ),
            )
          : ListView.separated(
              key: const Key('activityList'),
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
              itemCount: entries.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Ember.line),
              itemBuilder: (context, i) =>
                  _ActivityRow(entry: entries[i]),
            ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final ActivityEntry entry;
  const _ActivityRow({required this.entry});

  bool get _deleted => entry.action == 'deleted';

  /// The row's words, in the language the app is in now.
  ///
  /// The amount and the category were formatted when the action happened and
  /// stored in the log, so a row written in English kept English figures and
  /// "EGP" after he switched the app to Arabic. The object is still there for
  /// a row that names one, so the label is rebuilt from it at draw time; a row
  /// whose object is gone keeps what was written, because that is all that is
  /// left of it.
  String _label(AppProvider app) {
    final id = entry.objectId;
    if (id != null && (entry.kind == 'transaction' || entry.kind == 'transfer')) {
      for (final t in app.transactions) {
        if (t.id == id) return app.activityLabelForTx(t);
      }
    }
    return entry.label;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final label = _label(app);
    final canOpen = !_deleted || kTrashKinds.contains(entry.kind);
    final subtitle = _deleted
        ? (kTrashKinds.contains(entry.kind)
            ? '${activityActionLabel(l10n, entry.action)} · ${l10n.activity_openTrash}'
            : l10n.activity_deleted)
        : activityActionLabel(l10n, entry.action);
    return ListTile(
      key: Key('activity_${entry.id}'),
      leading: Icon(activityKindIcon(entry.kind), color: Ember.accentSoft),
      title: Text(
        label.isEmpty ? subtitle : label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
            fontSize: 13.5, fontWeight: FontWeight.w700, color: Ember.text),
      ),
      subtitle: Text(
        '${label.isEmpty ? '' : '$subtitle · '}${activityTime(entry.at)}',
        style: const TextStyle(fontSize: 11.5, color: Ember.muted),
      ),
      trailing: canOpen
          ? const Icon(Icons.chevron_right_rounded, color: Ember.faint)
          : null,
      onTap: canOpen ? () => openActivityEntry(context, entry) : null,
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

/// Opens what a row names, when it is still there. A deleted row of a kind the
/// Trash keeps opens the Trash; anything else says the item is gone.
Future<void> openActivityEntry(BuildContext context, ActivityEntry e) async {
  final app = context.read<AppProvider>();
  final l10n = AppLocalizations.of(context);
  if (e.action == 'deleted') {
    if (kTrashKinds.contains(e.kind)) {
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const TrashScreen()));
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
      if (t != null) await showTransactionDetailSheet(context, transaction: t);
      break;
    case 'account':
      if (app.accountById(id) != null) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => AccountDetailScreen(accountId: id)));
      }
      break;
    case 'loan':
      final loan = app.loans.where((x) => x.id == id).firstOrNull;
      if (loan != null) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => LoanDetailScreen(loan: loan)));
      }
      break;
    case 'certificate':
      final c = app.certificates.where((x) => x.id == id).firstOrNull;
      if (c != null) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => CertificateDetailScreen(certificate: c)));
      }
      break;
    case 'recurring':
      final r = app.recurring.where((x) => x.id == id).firstOrNull;
      if (r != null) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => RecurringDetailScreen(
                recurring: r,
                fmt: (v) => formatAmount(v, app.settings.currency))));
      }
      break;
    case 'goal':
      final g = app.savingsGoals.where((x) => x.id == id).firstOrNull;
      if (g != null) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => SavingsGoalDetailScreen(goal: g)));
      }
      break;
    case 'person':
      final p = app.lendedPeople.where((x) => x.id == id).firstOrNull;
      if (p != null) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => LendedPersonScreen(person: p)));
      }
      break;
    case 'gam3ya':
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => Gam3yaDetailScreen(gam3yaId: id)));
      break;
    case 'budget':
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const BudgetScreen()));
      break;
    case 'category':
      await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()));
      break;
    case 'asset':
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const AssetsScreen()));
      break;
    case 'wishlist':
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const WishlistScreen()));
      break;
    default:
      if (context.mounted) {
        showAppSnackbar(context, l10n?.activity_gone ?? 'Not there any more');
      }
  }
}
