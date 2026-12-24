// lib/screens/financial_calendar_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';
import '../utils/transfer_pairs.dart';
import '../widgets/shared_widgets.dart';
import 'add_transaction_screen.dart';
import 'loan_detail_screen.dart';
import 'recurring_detail_screen.dart';
import 'lended_person_screen.dart';
import '../widgets/split_transaction_sheet.dart';
import '../widgets/transactions/transaction_row.dart';
import '../widgets/transactions/transaction_detail_sheet.dart';
import '../utils/numerals.dart';
import '../widgets/motion.dart';

class FinancialCalendarScreen extends StatefulWidget {
  final DateTime? initialDate;
  const FinancialCalendarScreen({super.key, this.initialDate});

  @override
  State<FinancialCalendarScreen> createState() => _FinancialCalendarScreenState();
}

class _FinancialCalendarScreenState extends State<FinancialCalendarScreen> {
  late DateTime _selectedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = widget.initialDate ?? DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  void _prevMonth() {
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
      final daysInNewMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
      final clampedDay = _selectedDay.day.clamp(1, daysInNewMonth);
      _selectedDay = DateTime(_selectedMonth.year, _selectedMonth.month, clampedDay);
    });
  }

  void _nextMonth() {
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
      final daysInNewMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
      final clampedDay = _selectedDay.day.clamp(1, daysInNewMonth);
      _selectedDay = DateTime(_selectedMonth.year, _selectedMonth.month, clampedDay);
    });
  }

  void _goToToday() {
    AppHaptics.tap(context, HapticStrength.light);
    final now = DateTime.now();
    setState(() {
      _selectedMonth = DateTime(now.year, now.month, 1);
      _selectedDay = DateTime(now.year, now.month, now.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cur = app.settings.currency;
    final now = DateTime.now();

    final totalSpentMonth = app.monthTotalExpense(_selectedMonth);
    final totalIncomeMonth = app.monthTotalIncome(_selectedMonth);
    final zeroSpendDays = app.zeroSpendDaysCount(_selectedMonth, now);

    final daysInMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    final isCurrentMonth =
        _selectedMonth.year == now.year && _selectedMonth.month == now.month;
    final elapsedDays =
        isCurrentMonth ? now.day.clamp(1, daysInMonth) : daysInMonth;
    final avgDailyExpense =
        elapsedDays > 0 ? totalSpentMonth / elapsedDays : 0.0;

    // Weekday alignment
    final startDayOffset = app.settings.weekStart == 'sunday'
        ? _selectedMonth.weekday % 7
        : (_selectedMonth.weekday - 1) % 7;

    final localeName = Localizations.localeOf(context).toString();
    final weekdayBase =
        app.settings.weekStart == 'sunday' ? DateTime(2024, 1, 7) : DateTime(2024, 1, 1);
    final weekdayNames = List.generate(
      7,
      (i) => DateFormat.E(localeName).format(weekdayBase.add(Duration(days: i))),
    );

    // Selected day calculations
    final selectedDayExpense = app.dayExpense(_selectedDay);
    final selectedDayIncome = app.dayIncome(_selectedDay);
    // A fee is part of the payment that carried it, never a row of its own.
    final feeTxIds = {for (final t in app.transactions) t.id};
    final feeGroupIds = {
      for (final t in app.transactions)
        if (t.transferGroupId != null && t.transferGroupId!.isNotEmpty)
          t.transferGroupId!
    };
    final feesByTx = feesByParentTx(app.transactions);
    final selectedDayTxs = app
        .transactionsForDay(_selectedDay)
        .where((t) => !feeIsFolded(t,
            transactionIds: feeTxIds, transferGroupIds: feeGroupIds))
        .toList();
    final selectedDayRecurring = app.recurringDueOnDay(_selectedDay);
    final selectedDayLoans = app.loansDueOnDay(_selectedDay);
    final selectedDayLended = app.lendedDueOnDay(_selectedDay);

    final isSelectedDayPastOrToday = !_selectedDay.isAfter(DateTime(now.year, now.month, now.day));
    final isZeroSpendDay = isSelectedDayPastOrToday && selectedDayExpense <= 0.001;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendar_title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: l10n.calendar_today,
            icon: const Icon(Icons.today_rounded),
            onPressed: _goToToday,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Month Navigation Header ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: hairlineBorderColor(cs),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: _prevMonth,
                  ),
                  Text(
                    DateFormat.yMMMM(Localizations.localeOf(context).toString())
                        .format(_selectedMonth),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: _nextMonth,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── What the month ahead already owes ───────────────────────────
            // The calendar drew the due dates but never added them up, so the
            // one question a forward view exists for had no answer.
            Builder(builder: (context) {
              final due = app.forwardDue(30);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                // Full width: a card that shrink-wraps its own text leaves the
                // rest of the row as dead space.
                child: SizedBox(
                  width: double.infinity,
                  child: EmberSurface(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.calendar_forwardDue,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Ember.muted)),
                      const SizedBox(height: 2),
                      EmberMoney(
                        formatAmount(due.total, cur),
                        key: const Key('calendarForwardTotal'),
                        size: 24,
                        weight: FontWeight.w900,
                        color: due.total > 0 ? Ember.accent : Ember.ok,
                      ),
                      const SizedBox(height: 8),
                      Wrap(spacing: 12, runSpacing: 4, children: [
                        _ForwardPart(
                            label: l10n.calendar_forwardBills,
                            amount: formatAmount(due.recurring, cur)),
                        _ForwardPart(
                            label: l10n.calendar_forwardLoans,
                            amount: formatAmount(due.loans, cur)),
                        _ForwardPart(
                            label: l10n.calendar_forwardCards,
                            amount: formatAmount(due.cards, cur)),
                        // Money he owes people, not money coming to him.
                        _ForwardPart(
                            label: l10n.home_youOwe,
                            amount: formatAmount(due.lended, cur)),
                      ]),
                    ],
                  ),
                  ),
                ),
              );
            }),

            // ── Month Summary Strip ──────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _SummaryPill(
                    label: l10n.home_expenses,
                    amount: formatAmount(totalSpentMonth, cur),
                    color: kDangerColor,
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryPill(
                    label: l10n.home_income,
                    amount: formatAmount(totalIncomeMonth, cur),
                    color: kSuccessColor,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryPill(
                    // The pill's own value is the count, so the label carries
                    // only the name; the day count is not printed twice.
                    label: l10n.calendar_noSpendPill,
                    amount: l10n.common_daysShort(Numerals.count(zeroSpendDays)),
                    color: kCertificateColor,
                    icon: Icons.star_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Calendar Card & Heatmap ──────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hairlineBorderColor(cs),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Weekday headers
                    Row(
                      children: weekdayNames.map((d) {
                        return Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),

                    // Calendar Days Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: startDayOffset + daysInMonth,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                        childAspectRatio: 0.9,
                      ),
                      itemBuilder: (context, index) {
                        if (index < startDayOffset) {
                          return const SizedBox.shrink();
                        }
                        final dayNumber = index - startDayOffset + 1;
                        final cellDate = DateTime(_selectedMonth.year, _selectedMonth.month, dayNumber);
                        final isSelected = cellDate.year == _selectedDay.year &&
                            cellDate.month == _selectedDay.month &&
                            cellDate.day == _selectedDay.day;
                        final isToday = cellDate.year == now.year &&
                            cellDate.month == now.month &&
                            cellDate.day == now.day;
                        final isPastOrToday = !cellDate.isAfter(DateTime(now.year, now.month, now.day));

                        final expense = app.dayExpense(cellDate);
                        final hasBills = app.recurringDueOnDay(cellDate).isNotEmpty;
                        final hasLoans = app.loansDueOnDay(cellDate).isNotEmpty;
                        final hasLended = app.lendedDueOnDay(cellDate).isNotEmpty;

                        // Density tint
                        Color cellBg = Colors.transparent;
                        Color? borderCol;
                        if (isSelected) {
                          borderCol = cs.primary;
                        }

                        if (isPastOrToday) {
                          if (expense <= 0.001) {
                            cellBg = kSuccessColor.withValues(alpha: isDark ? 0.2 : 0.1);
                          } else if (expense > (avgDailyExpense * 1.5) && avgDailyExpense > 0) {
                            cellBg = kDangerColor.withValues(alpha: isDark ? 0.25 : 0.15);
                          } else {
                            cellBg = cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.45);
                          }
                        }

                        return InkWell(
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.light);
                            setState(() {
                              _selectedDay = cellDate;
                            });
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            decoration: BoxDecoration(
                              color: cellBg,
                              borderRadius: BorderRadius.circular(8),
                              border: borderCol != null
                                  ? Border.all(color: borderCol, width: 2)
                                  : (isToday
                                      ? Border.all(color: cs.primary.withValues(alpha: 0.5), width: 1.2)
                                      : null),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isToday || isSelected ? FontWeight.w800 : FontWeight.w600,
                                    color: isToday
                                        ? cs.primary
                                        : cs.onSurface.withValues(alpha: isPastOrToday ? 0.9 : 0.4),
                                  ),
                                ),
                                if (isPastOrToday && expense <= 0.001) ...[
                                  const Icon(Icons.star_rounded, size: 9, color: kSuccessColor),
                                ] else if (isPastOrToday && expense > 0) ...[
                                  Text(
                                    // A day cell has room for the number, not
                                    // the currency code as well.
                                    formatAmount(expense, '').trim(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                      color: expense > (avgDailyExpense * 1.5)
                                          ? kDangerColor
                                          : cs.onSurface.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ] else ...[
                                  // Future day dots
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (hasBills)
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 4,
                                          height: 4,
                                          decoration: const BoxDecoration(
                                            color: kAssetsColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (hasLoans)
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 4,
                                          height: 4,
                                          decoration: const BoxDecoration(
                                            color: kWarningColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (hasLended)
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 4,
                                          height: 4,
                                          decoration: const BoxDecoration(
                                            color: kCertificateColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Selected Day Ledger & Breakdown ──────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hairlineBorderColor(cs),
                ),
              ),
              // The rows here are tappable ListTiles. Their ink needs a
              // Material of its own: painted on the Scaffold's Material it
              // would sit under this container's background and never show.
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat.yMMMMEEEEd(Localizations.localeOf(context).toString())
                                .format(_selectedDay),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                        ),
                        Text(
                          l10n.calendar_dayTransactions(selectedDayTxs.length.toString()),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Day mini stats
                    Row(
                      children: [
                        Text(
                          '${l10n.home_expenses}: ${formatAmount(selectedDayExpense, cur)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kDangerColor),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${l10n.home_income}: ${formatAmount(selectedDayIncome, cur)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kSuccessColor),
                        ),
                      ],
                    ),
                    const Divider(height: 20),

                    // Zero-Spend Celebration Card
                    if (isZeroSpendDay) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: kSuccessColor.withValues(alpha: isDark ? 0.2 : 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: kSuccessColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.celebration_rounded, color: kSuccessColor, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.calendar_zeroSpendDayTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: kSuccessColor,
                                    ),
                                  ),
                                  Text(
                                    l10n.calendar_zeroSpendDayDesc,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: cs.onSurface.withValues(alpha: 0.75),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Upcoming Bills Due
                    if (selectedDayRecurring.isNotEmpty) ...[
                      Text(
                        l10n.calendar_billsDue,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kAssetsColor),
                      ),
                      const SizedBox(height: 6),
                      ...selectedDayRecurring.map((r) {
                        final rAcc = app.accountById(r.accountId);
                        final rToAcc = r.toAccountId != null
                            ? app.accountById(r.toAccountId!)
                            : null;
                        final rCur = rAcc?.currency ?? cur;
                        return PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          // The day lists what is due; the row opens the
                          // payment itself, where it is paid or skipped.
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.light);
                            Navigator.push(
                                context,
                                ExpensyRoute(
                                    builder: (_) => RecurringDetailScreen(
                                        recurring: r,
                                        fmt: (v) =>
                                            formatAmount(v, rCur))));
                          },
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor:
                                r.isTransfer ? cs.primary : kAssetsColor,
                            child: Icon(
                              r.isTransfer
                                  ? Icons.swap_horiz_rounded
                                  : Icons.repeat_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(r.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                          subtitle: r.isTransfer && rAcc != null && rToAcc != null
                              ? Text(
                                  '${rAcc.name} → ${rToAcc.name}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: cs.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              EmberMoney(formatAmount(r.amount, rCur),
                                  size: 13, weight: FontWeight.w800),
                              const SizedBox(width: 2),
                              Icon(Icons.chevron_right_rounded,
                                  size: 16,
                                  color: cs.onSurface.withValues(alpha: 0.35)),
                            ],
                          ),
                        ));
                      }),
                      const SizedBox(height: 10),
                    ],

                    // Loans Due
                    if (selectedDayLoans.isNotEmpty) ...[
                      Text(
                        l10n.calendar_loansDue,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kWarningColor),
                      ),
                      const SizedBox(height: 6),
                      ...selectedDayLoans.map((l) => PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            onTap: () {
                              AppHaptics.tap(context, HapticStrength.light);
                              Navigator.push(
                                  context,
                                  ExpensyRoute(
                                      builder: (_) =>
                                          LoanDetailScreen(loan: l)));
                            },
                            leading: const CircleAvatar(
                              radius: 14,
                              backgroundColor: kWarningColor,
                              child: Icon(Icons.account_balance_outlined, size: 14, color: Colors.white),
                            ),
                            title: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                EmberMoney(
                                    formatAmount(l.monthlyPayment, l.currency),
                                    size: 13, weight: FontWeight.w800),
                                const SizedBox(width: 2),
                                Icon(Icons.chevron_right_rounded,
                                    size: 16,
                                    color:
                                        cs.onSurface.withValues(alpha: 0.35)),
                              ],
                            ),
                          ))),
                      const SizedBox(height: 10),
                    ],

                    // Expected Repayments Due
                    if (selectedDayLended.isNotEmpty) ...[
                      Text(
                        l10n.calendar_lendedDue,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kCertificateColor),
                      ),
                      const SizedBox(height: 6),
                      ...selectedDayLended.map((m) {
                        final person = app.personById(m.personId);
                        return PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          onTap: person == null
                              ? null
                              : () {
                                  AppHaptics.tap(
                                      context, HapticStrength.light);
                                  Navigator.push(
                                      context,
                                      ExpensyRoute(
                                          builder: (_) => LendedPersonScreen(
                                              person: person)));
                                },
                          leading: const CircleAvatar(
                            radius: 14,
                            backgroundColor: kCertificateColor,
                            child: Icon(Icons.handshake_outlined, size: 14, color: Colors.white),
                          ),
                          title: Text(person?.name ?? l10n.calendar_repayment, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              EmberMoney(
                                  formatAmount(m.amount, app.lendedCurrency(m)),
                                  size: 13, weight: FontWeight.w800),
                              if (person != null) ...[
                                const SizedBox(width: 2),
                                Icon(Icons.chevron_right_rounded,
                                    size: 16,
                                    color:
                                        cs.onSurface.withValues(alpha: 0.35)),
                              ],
                            ],
                          ),
                        ));
                      }),
                      const SizedBox(height: 10),
                    ],

                    // Transactions List
                    if (selectedDayTxs.isNotEmpty) ...[
                      ...selectedDayTxs.map((t) => TransactionRow(
                            key: Key('calTx_${t.id}'),
                            data: transactionRowData(app, t,
                                fees: feesByTx[t.id] ?? const [], feeTag: AppLocalizations.of(context)!.transactions_feeTag),
                            onTap: () {
                              if (app.isTransactionSplit(t.id)) {
                                SplitTransactionSheet.show(
                                  context,
                                  transaction: t,
                                  splits: app.getSplits(t.id),
                                  app: app,
                                );
                              } else if (t.isTransfer) {
                                // The same card every entry opens, so a
                                // transfer read from the calendar behaves like
                                // one read from the ledger.
                                showTransactionDetailSheet(context,
                                    transaction: t,
                                    fees: feesByTx[t.id] ?? const []);
                              } else if (t.isInvestment) {
                                showCertificateTransactionDialog(context, t);
                              } else {
                                Navigator.push(
                                  context,
                                  ExpensySlideUpRoute(
                                    builder: (_) =>
                                        AddTransactionScreen(existing: t),
                                  ),
                                );
                              }
                            },
                            onLongPress: () => Navigator.push(
                              context,
                              ExpensySlideUpRoute(
                                builder: (_) => AddTransactionScreen(existing: t),
                              ),
                            ),
                          )),
                    ] else if (!isZeroSpendDay &&
                        selectedDayRecurring.isEmpty &&
                        selectedDayLoans.isEmpty &&
                        selectedDayLended.isEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: Text(
                            l10n.calendar_noActivity,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One part of the forward figure: what it is, then what it comes to.
class _ForwardPart extends StatelessWidget {
  final String label;
  final String amount;
  const _ForwardPart({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(label,
          style: const TextStyle(fontSize: 10.5, color: Ember.faint)),
      const SizedBox(width: 5),
      EmberMoney(amount, size: 11, weight: FontWeight.w700, color: Ember.muted),
    ]);
  }
}

class _SummaryPill extends StatelessWidget {
  final String label, amount;
  final Color color;
  final IconData icon;

  const _SummaryPill({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
