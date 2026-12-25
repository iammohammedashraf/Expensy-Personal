// note: ONE transaction row for the whole app. Every screen that lists a
// transaction renders this widget, so a row looks the same, in the same colours
// with the same chips, wherever it appears: the ledger, an account's history, a
// card's purchases, a calendar day, a debt's payments. It also carries the
// shared multi-select actions (bulk edit and delete with undo), so those behave
// the same everywhere too.
import 'package:flutter/material.dart';

import '../../theme/ember.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/snackbar.dart';
import '../../utils/transfer_pairs.dart';
import '../fintech_components.dart';
import '../motion.dart';
import '../shared_widgets.dart';
import 'bulk_edit_sheet.dart';
import '../../utils/numerals.dart';
import '../../utils/record_time.dart';

/// Everything the shared row draws, worked out once from a transaction so every
/// screen gets the same title, time, amount and chips.
class TransactionRowData {
  final String title;
  final String timeText;
  final String amountText;
  final bool isIncome;
  final bool isExpense;
  final bool isSplit;
  final int splitCount;
  final String accountLabel;
  final AppCategory? category;
  final IconData? leadingIcon;
  final List<Widget> chips;

  /// The fee on this payment, drawn under the amount and aligned with it.
  /// It is not a chip: chips sit under the title, the fee belongs to the
  /// figure it was charged on, the same way the entry screen puts it under
  /// the amount in the amount card.
  final Widget? feeTab;
  final bool hasNote;

  /// Set when the figure is not money in or out: a movement into a
  /// certificate reads neutral, in the transfer indigo.
  final Color? amountColor;

  const TransactionRowData({
    required this.title,
    required this.timeText,
    required this.amountText,
    required this.isIncome,
    required this.isExpense,
    this.isSplit = false,
    this.splitCount = 0,
    this.accountLabel = '',
    this.category,
    this.leadingIcon,
    this.chips = const [],
    this.feeTab,
    this.hasNote = false,
    this.amountColor,
  });
}

/// Builds the row data for [t]. [fees] are the fee rows folded into this
/// payment; they are never rows of their own.
TransactionRowData transactionRowData(
  AppProvider app,
  AppTransaction t, {
  List<AppTransaction> fees = const [],
  bool hideAmount = false,
  String Function(String amount)? feeTag,
  String splitLabel = 'Split',
  String correctionLabel = 'Balance correction',
  String correctionDepositLabel = 'Deposit',
  String correctionWithdrawalLabel = 'Withdrawal',
  String transferLabel = 'Transfer',
  String incomeLabel = 'Income',
  String expenseLabel = 'Expense',
  String? localeName,
}) {
  final acc = app.accountById(t.paidViaAccountId ?? t.accountId);
  final accCurrency = acc?.currency ?? app.settings.currency;
  final displayCurrency = t.currency.isNotEmpty ? t.currency : accCurrency;
  final cat = app.categoryById(t.categoryId);
  final mainCat = (cat != null && cat.isSubcategory)
      ? (app.categoryById(cat.parentId!) ?? cat)
      : cat;
  final isSplit = app.isTransactionSplit(t.id);
  final splitCount = isSplit ? app.getSplits(t.id).length : 0;
  final isIncome = t.type == 'income';

  final chips = <Widget>[
    // A payment drawn from several accounts gets ONE faded tab naming them,
    // with their colours blended, instead of a pill per account with amounts.
    if (app.isAccountSplit(t.id))
      AccountBlendPill(accounts: [
        for (final sp in app.getAccountSplits(t.id))
          if (app.accountById(sp.accountId) != null)
            BlendedAccount(app.accountById(sp.accountId)!.name,
                Color(app.accountById(sp.accountId)!.colorValue))
      ])
    else if (t.isTransfer)
      // A transfer draws on two accounts: one faded tab with both names in a
      // blend of their own colours, the same treatment the split uses.
      AccountBlendPill(arrow: true, accounts: [
        for (final a in _transferEnds(app, t))
          BlendedAccount(a.name, Color(a.colorValue))
      ])
    else if (acc != null)
      TintedPill(label: acc.name, color: Color(acc.colorValue)),
    if (t.recurringId != null) const RecurringTab(),
    // A split of any kind is one tab reading "split", carrying the colours of
    // its parts. The amounts and the names live on the entry's own page: a
    // row is for reading at a glance, and a long bill made a wall of pills.
    if (app.billSharesFor(t.id).isNotEmpty || app.isTransactionSplit(t.id))
      SplitBlendPill(
        label: splitLabel,
        colors: [
          for (final s in app.billSharesFor(t.id))
            s.isPaid ? Ember.income : Ember.accent,
          for (final sp in app.getSplits(t.id))
            if (app.categoryById(sp.categoryId) != null)
              Color(app.categoryById(sp.categoryId)!.colorValue),
        ],
      ),
    // A correction says which way the balance moved, not which category it
    // would have been filed under: it is not income and not spending.
    if (t.isCorrection)
      TintedPill(
          label: t.isCorrectionDeposit
              ? correctionDepositLabel
              : correctionWithdrawalLabel,
          color: Ember.muted)
    // No category pill: the title IS the category. One name for one thing, so
    // the row cannot read "Food & Drinks" over "Food & Drinks". The account,
    // the repeat, the split and the state keep their tabs; the category's own
    // colour stays on the dot at the start of the row.
  ];

  return TransactionRowData(
    // The title is the name of the category he filed the entry under - not the
    // description, the payee or the note. The category is the one thing every
    // row has and the one thing he chose, so it is what the row is called.
    // A row that has no category of its own names its type instead: a transfer
    // is "Transfer", money in is "Income", money out is "Expense". A split
    // has several categories and cannot be called by one of them, so it says
    // what it is and the pill under it carries the count.
    title: t.isCorrection
        ? correctionLabel
        : t.isTransfer
        ? transferLabel
        : isSplit
        ? splitLabel
        : mainCat != null
        ? app.categoryDisplayName(mainCat.id, fallback: mainCat.name)
        : (isIncome ? incomeLabel : expenseLabel),
    // A record saved without a time carries midnight; the app never shows
    // that as 12:00, so the row prints the day alone when no time was picked.
    // The row's trailing column is narrow: the long form overflows it, so the
    // row keeps the short date and the long form lives on the day headers and
    // the sheets.
    // One date shape across the build: the same short day and month the
    // detail card uses, in figures for Arabic.
    // One run, so the day stays with the month on an Arabic page instead of
    // being lifted off the front of the line by bidi.
    timeText: '\u2066'
        '${hasRecordedTime(t.date) ? emberDateTimeShort(t.date, localeName ?? (Numerals.arabicIndic ? 'ar' : 'en')) : emberDateOnlyShort(t.date, localeName ?? (Numerals.arabicIndic ? 'ar' : 'en'))}'
        '\u2069',
    // A deposit into a certificate moves money into another asset; it is not
    // spending, so it carries no sign and no expense colour.
    amountText: hideAmount
        ? kHiddenAmount
        : (t.isInvestment || t.isCorrection
            // Neither carries a sign: the figure is a size, and the row's chip
            // says which way it went.
            ? formatAmount(t.amount, displayCurrency)
            : signedAmount(t.amount, displayCurrency, isIncome ? '+' : '-')),
    // Pending money is drawn muted: the row shows state, the detail card
    // carries the action that settles it.
    amountColor: !t.settled
        ? Ember.muted
        : (t.isCorrection
            ? Ember.muted
            : (t.isInvestment ? Ember.transfer : null)),
    isIncome: isIncome,
    isExpense: t.type == 'expense',
    isSplit: isSplit,
    splitCount: splitCount,
    accountLabel: acc?.name ?? '',
    category: cat,
    leadingIcon: isSplit ? Icons.call_split_rounded : null,
    chips: chips,
    feeTab: fees.isEmpty
        ? null
        : FeeTab(
            dense: true,
            label: (feeTag ?? (amount) => 'Fee $amount')(formatAmount(
                feeTotal(fees),
                fees.first.currency.isEmpty
                    ? displayCurrency
                    : fees.first.currency))),
    hasNote: t.note.isNotEmpty,
  );
}

/// What a row prints in place of a figure when balances are hidden.
const String kHiddenAmount = '• • •';

/// The shared row. Pixel-for-pixel the row the Transactions list has always
/// drawn: 40px leading, 14px w600 title, muted time, coloured amount, and the
/// chip line underneath.
class TransactionRow extends StatelessWidget {
  final TransactionRowData data;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const TransactionRow({
    super.key,
    required this.data,
    required this.onTap,
    required this.onLongPress,
    this.isSelected = false,
    this.selectionMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final d = data;
    return PressLift(
      listenOnly: true,
      borderRadius: BorderRadius.circular(14),
      shadowBlur: 12,
      child: Material(
      color: isSelected
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: selectionMode
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : (d.isSplit
                ? Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF81C784).withValues(alpha: 0.2)
                          : Ember.income.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(d.leadingIcon ?? Icons.call_split_rounded,
                        color: isDark ? const Color(0xFF81C784) : Ember.income,
                        size: 20),
                  )
                : CategoryDot(category: d.category, size: 40)),
        title: Text(d.title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: d.isSplit
            ? Row(children: [
                Flexible(
                  child: Text('${d.accountLabel}  ·  ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.5))),
                ),
                if (d.splitCount > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.call_split_rounded,
                            size: 10, color: cs.onSecondaryContainer),
                        const SizedBox(width: 2),
                        Text(
                            AppLocalizations.of(context)!
                                .transactions_splitCategories(d.splitCount,
                                    Numerals.count(d.splitCount)),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: cs.onSecondaryContainer,
                            )),
                      ],
                    ),
                  ),
              ])
            : Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Wrap(spacing: 6, runSpacing: 3, children: d.chips),
              ),
        trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(d.timeText,
                  style: TextStyle(
                      fontSize: 10.5,
                      color: cs.onSurface.withValues(alpha: 0.5))),
              const SizedBox(height: 2),
              // The hidden figure is a placeholder, not an amount: it keeps
              // the plain text treatment so the dots are not read as a
              // currency and a fraction.
              if (d.amountText == kHiddenAmount)
                Text(d.amountText,
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: d.amountColor ??
                            (d.isIncome ? Ember.income : Ember.accent)))
              else
                EmberMoney(
                  d.amountText,
                  size: 13.5,
                  color: d.amountColor ??
                      (d.isIncome ? Ember.income : Ember.accent),
                  weight: FontWeight.w800,
                ),
              // The fee, under the figure it was charged on and flush with
              // it. It is bounded and scaled rather than allowed to widen the
              // column: the amount keeps its place on the narrowest row.
              if (d.feeTab != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 104),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: d.feeTab!,
                    ),
                  ),
                ),
              if (d.hasNote)
                Icon(Icons.sticky_note_2_outlined,
                    size: 12, color: cs.onSurface.withValues(alpha: 0.4)),
            ]),
        onTap: onTap,
        onLongPress: onLongPress,
      )),
      ),
    );
  }
}

/// Holds the selected ids for any screen that lists transactions.
class TransactionSelection extends ChangeNotifier {
  final Set<String> ids = {};

  bool get active => ids.isNotEmpty;
  bool contains(String id) => ids.contains(id);

  void toggle(String id) {
    if (!ids.remove(id)) ids.add(id);
    notifyListeners();
  }

  void clear() {
    if (ids.isEmpty) return;
    ids.clear();
    notifyListeners();
  }
}

/// The selection header: count, clear, bulk edit and delete. The same actions
/// on every screen, so multi-select never means something different twice.
class TransactionSelectionBar extends StatelessWidget {
  final int count;
  final VoidCallback onClear;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Color accent;

  const TransactionSelectionBar({
    super.key,
    required this.count,
    required this.onClear,
    required this.onEdit,
    required this.onDelete,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final n = count;
    return FintechHeader(
      title: l10n.transactions_selectedCount(n, Numerals.count(n)),
      subtitle: l10n.transactions_selectedItemsCount(n, Numerals.count(n)),
      leading: FintechCircleButton(
        icon: Icons.close_rounded,
        tooltip: l10n.transactions_clearSelection,
        onTap: onClear,
      ),
      actions: [
        FintechCircleButton(
          icon: Icons.edit_outlined,
          tooltip: l10n.transactions_bulkEdit,
          color: accent.withValues(alpha: isDark ? 0.25 : 0.15),
          iconColor: accent,
          onTap: onEdit,
        ),
        const SizedBox(width: 8),
        FintechCircleButton(
          icon: Icons.delete_outline_rounded,
          tooltip: l10n.transactions_deleteSelected,
          color: cs.error.withValues(alpha: isDark ? 0.25 : 0.15),
          iconColor: cs.error,
          onTap: onDelete,
        ),
      ],
    );
  }
}

/// Opens the bulk edit sheet for [ids] and reports how many rows changed.
Future<int?> editSelectedTransactions(BuildContext context, List<String> ids) =>
    showBulkEditSheet(context, ids);

/// Deletes every id, whatever kind of row it is, and offers one undo for the
/// whole batch. Returns true when something was deleted.
Future<bool> deleteSelectedTransactions(
    BuildContext context, AppProvider app, List<String> ids) async {
  if (ids.isEmpty) return false;
  final l10n = AppLocalizations.of(context)!;
  final undo = <VoidCallback>[];
  for (final id in ids) {
    if (app.transactions.any((t) => t.id == id)) {
      undo.add(await app.deleteTransactionWithUndo(id));
    } else if (app.lended.any((l) => l.id == id)) {
      undo.add(await app.deleteLendedWithUndo(id));
    } else if (app.loanPayments.any((p) => p.id == id)) {
      undo.add(await app.deleteLoanPaymentWithUndo(id));
    } else if (app.savingsContributions.any((c) => c.id == id)) {
      undo.add(await app.deleteSavingsContributionWithUndo(id));
    }
  }
  if (undo.isEmpty) return false;
  if (context.mounted) {
    showAppSnackbar(
        context,
        l10n.transactions_deletedCount(
            undo.length, Numerals.count(undo.length)), onUndo: () {
      for (final u in undo.reversed) {
        u();
      }
    });
  }
  return true;
}

/// The two accounts a transfer moved between, source first. A transfer is
/// stored as two legs under one group, so the pair is read from the group; a
/// lone leg falls back to the account its own row names.
List<Account> _transferEnds(AppProvider app, AppTransaction t) {
  final g = t.transferGroupId;
  if (g != null && g.isNotEmpty) {
    final pair = pairTransfers(app.transactions)[g];
    if (pair != null) {
      final from = app.accountById(pair.out.accountId);
      final to = app.accountById(pair.inn.accountId);
      if (from != null && to != null) return [from, to];
    }
  }
  final own = app.accountById(t.paidViaAccountId ?? t.accountId);
  return [if (own != null) own];
}
