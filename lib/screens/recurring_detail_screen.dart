// lib/screens/recurring_detail_screen.dart
// note: Detail screen for a recurring payment or subscription displaying schedule metadata, payment history, and manual pay/skip controls.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
import 'package:flutter/material.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/motion.dart';
import '../widgets/payment_sheets.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../l10n/app_localizations.dart';
import '../widgets/shared_widgets.dart';
import '../utils/snackbar.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/numerals.dart';
import 'recurring_screen.dart'; // To access openRecurringSheet
import '../widgets/card_instalments_section.dart'; // the instalment sheet

// ── class RecurringDetailScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for RecurringDetailScreen.
class RecurringDetailScreen extends StatefulWidget {
  final RecurringPayment recurring;
  final String Function(double) fmt;
  const RecurringDetailScreen({super.key, required this.recurring, required this.fmt});

  @override
  State<RecurringDetailScreen> createState() => _RecurringDetailScreenState();
}

// ── class _RecurringDetailScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _RecurringDetailScreenState.
class _RecurringDetailScreenState extends State<RecurringDetailScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;
  List<RecurringHistoryEntry>? _history;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    _loadHistory();
  }

  // Helper method `_loadHistory`: handles user action or computes derived UI state.
  Future<void> _loadHistory() async {
    final h = await context.read<AppProvider>().getHistoryFor(widget.recurring.id);
    if (mounted) setState(() => _history = h);
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    
    // Attempt to find the up-to-date recurring payment in case it was edited
    final r = app.recurring.firstWhere(
      (x) => x.id == widget.recurring.id,
      orElse: () => widget.recurring,
    );

    final cat = app.categoryById(r.categoryId);
    final acc = app.accountById(r.accountId);
    final toAcc =
        r.toAccountId != null ? app.accountById(r.toAccountId!) : null;
    final nativeCur = acc?.currency ?? app.settings.currency;
    String nativeFmt(double v) => formatAmount(v, nativeCur);
    final catColor =
        r.isTransfer ? cs.primary : (cat != null ? Color(cat.colorValue) : cs.primary);
    final total = r.totalPayments;
    final progress = (total != null && total > 0)
        ? (app.paidProgressFor(r) / total).clamp(0.0, 1.0)
        : null;

    final days = r.nextDate.difference(DateTime.now()).inDays;
    final overdue = days < 0;

    final upcoming = r.upcomingPaymentDates;

    // Render Scaffold layout container.
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Ember.bg,
        foregroundColor: Ember.text,
        elevation: 0,
        title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          // An instalment plan is edited on the sheet it was entered on: the
          // generic recurring sheet knows nothing about its three lines, its
          // price or its down payment, and saving from there would blank them.
          // When the card itself is gone there is no such sheet to open, so
          // the action is not offered at all rather than falling through to
          // the one that would wipe the plan.
          if (!(r.recurringType == 'installment' &&
              app.accountById(r.accountId) == null))
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                final card = app.accountById(r.accountId);
                if (r.recurringType == 'installment' && card != null) {
                  showModalBottomSheet<void>(
                    sheetAnimationStyle: kSheetMotion,
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (_) =>
                        InstalmentPurchaseSheet(card: card, existing: r),
                  );
                  return;
                }
                openRecurringSheet(context, existing: r);
              },
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              () async {
              final posted = await app.postedTransactionsFor(r);
              var alsoPayments = false;
              if (!context.mounted) return;
              showDialog(
                context: context,
                builder: (c) => StatefulBuilder(builder: (c, setD) => AlertDialog(
                  icon: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: cs.error.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.delete_outline_rounded,
                        color: cs.error, size: 26),
                  ),
                  title:
                      Text(l10n.recurring_del, textAlign: TextAlign.center),
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(l10n.recurring_confirmDelete,
                        textAlign: TextAlign.center),
                    if (posted.isNotEmpty)
                      CheckboxListTile(
                        key: const Key('alsoRemovePayments'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: alsoPayments,
                        onChanged: (v) => setD(() => alsoPayments = v ?? false),
                        title: Text(
                            'Also remove ${posted.length} posted payment(s) (${formatAmount(posted.fold<double>(0, (a, t) => a + t.amount), app.accountById(r.accountId)?.currency ?? app.settings.currency)}) from the account',
                            style: const TextStyle(fontSize: 13)),
                      ),
                  ]),
                  actionsAlignment: MainAxisAlignment.center,
                  actions: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(46),
                              side: BorderSide(
                                  color: cs.outlineVariant
                                      .withValues(alpha: 0.6)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => Navigator.pop(c),
                            child: Text(l10n.shared_widgets_cancel),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: cs.error,
                              foregroundColor: cs.onError,
                              minimumSize: const Size.fromHeight(46),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () async {
                              Navigator.pop(c); // close dialog
                              Navigator.pop(context); // close screen
                              if (alsoPayments) {
                                await app.deleteRecurringWithPayments(r.id);
                                if (context.mounted) {
                                  showAppSnackbar(context,
                                      l10n.common_itemDeleted(r.name));
                                }
                                return;
                              }
                              final undo =
                                  await app.deleteRecurringWithUndo(r.id);
                              if (context.mounted) {
                                showAppSnackbar(
                                  context,
                                  l10n.common_itemDeleted(r.name),
                                  onUndo: undo,
                                );
                              }
                            },
                            child: Text(l10n.shared_widgets_delete_),
                          ),
                        ),
                      ],
                    ),
                  ],
                )),
              );
              }();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: staggerChildren([
          // A tap from the activity log names this payment by id, and the
          // summary card says "I am here" once.
          FlashOnTarget(
            kind: 'recurring',
            id: widget.recurring.id,
            radius: 20,
            child: // Header Summary Card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Ember.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Ember.lineStrong,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.recurring_paymentDetails,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: overdue
                              ? kDangerColor.withValues(alpha: 0.12)
                              : kSuccessColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: overdue
                                ? kDangerColor.withValues(alpha: 0.25)
                                : kSuccessColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          overdue
                              ? l10n.recurring_overdue.toUpperCase()
                              : (days == 0
                                  ? l10n.recurring_dueToday.toUpperCase()
                                  : l10n.recurring_dueInDays(days.toString()).toUpperCase()),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: overdue
                                ? kDangerColor
                                : kSuccessColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${nativeFmt(r.amount)} · ${r.localizedFrequencyLabel(l10n)}',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (total != null && total > 0) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.recurring_paidPayments(app.paidProgressFor(r).toString(), total.toString()),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                        Text(
                          Numerals.percent((progress! * 100), decimals: 0),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressCard(
                      value: progress,
                      color: catColor,
                    ),
                  ],
                ],
              ),
            ),
            ),
          ),
          
          // Recurring Metadata Stats Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Ember.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Ember.lineStrong,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (r.isTransfer) ...[
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_fromAccount,
                              acc?.name ?? l10n.recurring_deletedAccount,
                            ),
                          ),
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_toAccount,
                              toAcc?.name ?? l10n.recurring_deletedAccount,
                            ),
                          ),
                        ] else ...[
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_linkedAccount,
                              acc?.name ?? l10n.recurring_deletedAccount,
                            ),
                          ),
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_category,
                              app.categoryDisplayName(
                                r.categoryId,
                                fallback: l10n.common_none,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (r.isTransfer && r.toAmount != null && toAcc != null) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        children: [
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_targetAmount(toAcc.currency),
                              formatAmount(r.toAmount!, toAcc.currency),
                            ),
                          ),
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_category,
                              l10n.recurring_transfer,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_frequency,
                            r.localizedFrequencyLabel(l10n),
                          ),
                        ),
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_type,
                            r.isTransfer
                                ? l10n.recurring_transferCaps
                                : (r.paymentType == 'income'
                                    ? l10n.recurring_income
                                    : l10n.recurring_expense.toUpperCase()),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_startDate,
                            AppDate('MMM dd, yyyy').format(r.startDate),
                          ),
                        ),
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_nextDueDate,
                            AppDate('MMM dd, yyyy').format(r.nextDate),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_autoPay,
                            r.autoPayEnabled
                                ? l10n.common_enabledAt(r.autoPayTime)
                                : l10n.common_disabled,
                          ),
                        ),
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_reminder,
                            r.reminderEnabled
                                ? l10n.common_enabledAt(r.reminderTime)
                                : l10n.common_disabled,
                          ),
                        ),
                      ],
                    ),
                    if (r.endDate != null) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        children: [
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_endDate,
                              AppDate('MMM dd, yyyy').format(r.endDate!),
                            ),
                          ),
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_totalValue,
                              nativeFmt(r.totalAmount),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (r.notes.trim().isNotEmpty) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.recurring_notes,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r.notes,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Upcoming Payments Section (Installment Schedule)
          if (r.endDate != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.recurring_upcomingPayments,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface.withValues(alpha: 0.6),
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (upcoming.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.recurring_remainingCount(Numerals.count(upcoming.length)),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (upcoming.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Ember.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Ember.line,
                    ),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline_rounded,
                            size: 18, color: kSuccessColor),
                        const SizedBox(width: 8),
                        Text(
                          l10n.recurring_allInstallmentsCompleted,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    for (int i = 0; i < upcoming.length; i++)
                      _UpcomingRow(
                        index: i,
                        dueDate: upcoming[i],
                        recurring: r,
                        fmt: nativeFmt,
                        isFirst: i == 0,
                        onPay: () async {
                          if (await payRecurringWithConfirm(context, app, r)) {
                            await _loadHistory();
                          }
                        },
                        onSkip: () async {
                          final confirmed =
                              await showPaymentConfirmSheet(context,
                              skip: true,
                              initial: r.nextDate,
                              summary: paymentSummaryLine(
                                  r.name,
                                  r.amount,
                                  app.accountById(r.accountId)?.currency ??
                                      app.settings.currency,
                                  l10n.recurring_amountVaries));
                          if (confirmed?.at != null && mounted) {
                            await app.skipNextRecurring(r, at: confirmed!.at);
                            await _loadHistory();
                          }
                        },
                      ),
                  ],
                ),
              ),
          ],

          // Payment History Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Row(
              children: [
                Text(
                  l10n.recurring_paymentHistory,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface.withValues(alpha: 0.6),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          if (_history == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_history!.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  l10n.recurring_noHistoryYet,
                  style: TextStyle(
                    fontSize: 14,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  for (final h in _history!)
                    _HistoryRow(
                      entry: h,
                      onTap: () async {
                        await showRecurringHistoryEditSheet(context, h);
                        await _loadHistory();
                      },
                    ),
                ],
              ),
            ),
        ]),
      ),
    );
  }
}

// ── class _UpcomingRow ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _UpcomingRow.
class _UpcomingRow extends StatelessWidget {
  final int index;
  final DateTime dueDate;
  final RecurringPayment recurring;
  final String Function(double) fmt;
  final bool isFirst;
  final VoidCallback onPay;
  final VoidCallback onSkip;

  const _UpcomingRow({
    required this.index,
    required this.dueDate,
    required this.recurring,
    required this.fmt,
    required this.isFirst,
    required this.onPay,
    required this.onSkip,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final installmentNum = recurring.paidPayments + index + 1;
    final total = recurring.totalPayments;
    final installmentLabel = total != null && total > 0
        ? l10n.recurring_installmentOf(Numerals.count(installmentNum), Numerals.count(total))
        : '#$installmentNum';

    final days = dueDate.difference(DateTime.now()).inDays;
    final overdue = days < 0;

    // Render Container layout container.
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isFirst
            ? (overdue
                ? kDangerColor.withValues(alpha: isDark ? 0.08 : 0.04)
                : cs.primary.withValues(alpha: isDark ? 0.08 : 0.04))
            : cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFirst
              ? (overdue
                  ? kDangerColor.withValues(alpha: 0.35)
                  : cs.primary.withValues(alpha: 0.35))
              : (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.05)),
          width: isFirst ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isFirst
                        ? (overdue
                            ? kDangerColor.withValues(alpha: 0.15)
                            : cs.primary.withValues(alpha: 0.15))
                        : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '#$installmentNum',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isFirst
                            ? (overdue ? kDangerColor : cs.primary)
                            : cs.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            AppDate('MMM dd, yyyy').format(dueDate),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          if (isFirst) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: overdue
                                    ? kDangerColor.withValues(alpha: 0.12)
                                    : kSuccessColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                overdue
                                    ? l10n.recurring_overdue
                                    : (days == 0
                                        ? l10n.recurring_dueToday
                                        : l10n.recurring_dueInDays(days.toString())),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: overdue
                                      ? kDangerColor
                                      : kSuccessColor,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        installmentLabel,
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                EmberMoney(
                
                  fmt(recurring.amount),
                size: 14,
                weight: FontWeight.w800,
                color: cs.onSurface,
              ),
              ],
            ),
            if (isFirst) ...[
              const SizedBox(height: 10),
              Divider(
                height: 1,
                thickness: 0.5,
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: const Size(0, 34),
                      side: BorderSide(
                        color: const Color(0xFF785900).withValues(alpha: 0.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.skip_next_rounded, size: 16, color: Color(0xFF785900)),
                    label: Text(
                      l10n.recurring_skip,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF785900),
                      ),
                    ),
                    onPressed: onSkip,
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      minimumSize: const Size(0, 34),
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                    label: Text(
                      l10n.recurring_pay,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: onPay,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── class _HistoryRow ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _HistoryRow.
class _HistoryRow extends StatelessWidget {
  final RecurringHistoryEntry entry;
  final VoidCallback onTap;
  const _HistoryRow({required this.entry, required this.onTap});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPaid = entry.action == 'paid';
    final color = isPaid ? kSuccessColor : const Color(0xFF785900);

    // Render Container layout container.
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isPaid ? Icons.check_rounded : Icons.skip_next_rounded,
            size: 18,
            color: color,
          ),
        ),
        title: Text(
          isPaid ? l10n.recurring_paymentPaid : l10n.recurring_paymentSkipped,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        subtitle: Text(
          AppDate('MMM dd, yyyy · h:mm a').format(entry.date),
          style: TextStyle(
            fontSize: 11,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
        ),
        trailing: EmberMoney(
          formatAmount(entry.amount, entry.currency),
          size: 13,
          weight: FontWeight.bold,
          color: color,
        ),
      )),
    );
  }
}
