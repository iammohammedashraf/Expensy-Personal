// lib/screens/account_detail_screen.dart
// Account details & history: balance overview, account type, linked cards and
// the account's transactions for the shared period. Editing lives in the top
// bar so tapping an account anywhere in the app lands here first.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/aggregations.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/fintech_components.dart';
import '../theme/ember.dart';
import '../utils/transfer_pairs.dart';
import '../utils/haptics.dart';
import '../widgets/balance_changes_section.dart';
import '../widgets/home/select_period_sheet.dart';
import '../widgets/shared_widgets.dart';
import 'accounts_screen.dart';
import 'card_detail_screen.dart';
import 'add_transaction_screen.dart';
import '../widgets/transactions/transaction_row.dart';
import 'gam3ya_detail_screen.dart';
import 'loan_detail_screen.dart';
import 'recurring_detail_screen.dart';
import '../utils/numerals.dart';

class AccountDetailScreen extends StatefulWidget {
  final String accountId;
  const AccountDetailScreen({super.key, required this.accountId});

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  String _filter = 'all'; // all | income | expense | dw
  String _query = '';
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final accountId = widget.accountId;
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final acc = app.accountById(accountId);
    if (acc == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.accounts_unknown)),
      );
    }
    final isCard = acc.isCard || acc.isPaylater;
    final color = Color(acc.colorValue);
    final range = app.periodRange;
    final from = range.from;
    final to = range.to;

    double balanceOf(Account a) =>
        a.type == 'bank' ? app.getBankTotalBalance(a.id) : a.balance;

    // Transactions that touch this account (directly or through a split).
    final txs = <AppTransaction>[];
    for (final t in app.transactions) {
      final inPeriod = (from == null || !t.date.isBefore(from)) &&
          (to == null || !t.date.isAfter(to.add(const Duration(days: 1))));
      if (!inPeriod) continue;
      // A split payment is attributed by its parts, not by its main account.
      if (app.txTouchesAccount(t, acc.id)) txs.add(t);
    }
    txs.sort((a, b) => b.date.compareTo(a.date));

    // A transfer is stored as two linked legs plus an optional fee row. They
    // belong to one story, so the history shows the pair once instead of three
    // unrelated rows.
    final pairs = pairTransfers(txs);
    final hiddenIds = <String>{};
    for (final p in pairs.values) {
      hiddenIds.add(p.inn.id);
      for (final f in p.fees) {
        hiddenIds.add(f.id);
      }
    }
    // Fees charged on a single payment in this history, and the fee that
    // belongs to each transfer group (only one leg of a transfer is in this
    // account's rows, so the pair itself may not form here).
    final feesByTx = feesByParentTx(txs);
    final groupFeeTotal = <String, double>{};
    final groupFeeRow = <String, AppTransaction>{};
    for (final t in app.transactions) {
      if (!isFeeRow(t) || feeParentTxId(t) != null) continue;
      final g = t.feeGroupId;
      if (g == null || g.isEmpty) continue;
      groupFeeTotal[g] = (groupFeeTotal[g] ?? 0) + t.amount;
      groupFeeRow.putIfAbsent(g, () => t);
    }
    final feeTxIds = {for (final t in txs) t.id};
    final feeGroupIds = {
      for (final t in txs)
        if (t.transferGroupId != null && t.transferGroupId!.isNotEmpty)
          t.transferGroupId!
    };

    // Movements that changed this balance without a transaction row. Without
    // them the tiles below report zero against a balance that is not zero.
    final movements = app
        .accountMovements(acc.id)
        .where((m) =>
            (from == null || !m.date.isBefore(from)) &&
            (to == null || !m.date.isAfter(to.add(const Duration(days: 1)))))
        .toList();

    double inSum = 0;
    double outSum = 0;
    double moved = 0;
    for (final t in txs) {
      if (t.isTransfer) {
        moved += t.amount;
      } else if (FinancialAggregations.isExcludedFromTotals(t)) {
        continue;
      } else if (t.type == 'income') {
        inSum += app.txShareForAccount(t, acc.id);
      } else if (t.type == 'expense') {
        outSum += app.txShareForAccount(t, acc.id);
      }
    }
    for (final m in movements) {
      if (m.amount > 0) {
        inSum += m.amount;
      } else {
        outSum += m.absAmount;
      }
    }
    final periodCount = txs.length + movements.length;
    bool isDw(AppTransaction t) =>
        t.categoryId == 'sys_deposit' || t.categoryId == 'sys_withdraw';
    final shown = txs.where((t) {
      // A fee row is never a row of its own, whatever the filter: the payment
      // that carried it shows a fee tab instead.
      if (feeIsFolded(t,
          transactionIds: feeTxIds, transferGroupIds: feeGroupIds)) {
        return false;
      }
      switch (_filter) {
        case 'income':
          return t.type == 'income' && !t.isTransfer;
        case 'expense':
          return t.type == 'expense' && !t.isTransfer;
        case 'dw':
          return isDw(t);
      }
      // The second leg and the fee row of a paired transfer are drawn as part
      // of the pair, not as separate entries.
      if (_filter == 'all' && hiddenIds.contains(t.id)) return false;
      return true;
    }).where((t) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return t.description.toLowerCase().contains(q) ||
          t.amount.toString().contains(q) ||
          (app.categoryById(t.categoryId)?.name.toLowerCase().contains(q) ??
              false);
    }).toList();

    final linkedGam3yas =
        app.gam3yas.where((g) => g.accountId == acc.id).toList();
    final linkedLoans = app.loans.where((l) => l.accountId == acc.id).toList();
    final linkedRecurring =
        app.recurring.where((r) => r.accountId == acc.id).toList();

    // Cards that point at this account.
    final linkedCards =
        app.accounts.where((a) => a.linkedAccountId == acc.id).toList();
    final childAccounts = accountChildrenByParent(
            app.accounts.where((a) => !a.isCard && !a.isPaylater).toList())[
        acc.id] ??
        const <Account>[];
    final linkedAccount = acc.linkedAccountId == null
        ? null
        : app.accountById(acc.linkedAccountId!);

    final hideBalance = app.settings.hideBalance;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Ember.bg,
      appBar: AppBar(
        backgroundColor: Ember.bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Ember.text,
        title: Text(
          acc.name,
          style: const TextStyle(
              color: Ember.text, fontWeight: FontWeight.w800),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: isCard ? l10n.accounts_editAccount : l10n.accounts_editAccount,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => AccountsScreen.openSheet(context,
                existing: acc, isCard: isCard),
          ),
          // The destructive action lives here now, not on the row: a list is
          // for reading, and this page is where the account is managed.
          IconButton(
            key: const Key('accountDelete'),
            tooltip: l10n.shared_widgets_delete_,
            icon: const Icon(Icons.delete_outline_rounded),
            color: Theme.of(context).colorScheme.error,
            onPressed: () async {
              await AccountsScreen.confirmDeleteAccount(context, acc);
              if (context.mounted) Navigator.maybePop(context);
            },
          ),
        ],
      ),
      body: EmberPage(
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: staggerChildren([
          // ── Balance hero ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Ember.surface,
              border: Border.all(color: Ember.lineStrong),
              // The account's own colour stays, as a wash behind the figure
              // rather than a slab the page has to fight.
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  color.withValues(alpha: 0.18),
                  Ember.surface,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AccountTypeIcon(type: acc.type, size: 26, color: color),
                    const SizedBox(width: 8),
                    Text(
                      _typeLabel(acc, l10n).toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                        color: Ember.muted,
                      ),
                    ),
                    if (acc.excludeFromTotal) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Ember.surfaceAlt,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.accounts_excluded,
                          style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Ember.text),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (isCard)
                      Text(
                        '•••• ${acc.cardNumberLast4 ?? '----'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Ember.muted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (hideBalance)
                  const Text(
                    '• • • •',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Ember.text,
                      letterSpacing: -0.6,
                    ),
                  )
                else
                  EmberMoney(
                    formatAmount(balanceOf(acc), acc.currency),
                    size: 30,
                    color: Ember.text,
                    weight: FontWeight.w900,
                    variant: EmberMoneyVariant.hero,
                  ),
                const SizedBox(height: 4),
                Text(
                  l10n.accounts_balance,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Ember.muted,
                  ),
                ),
                if (acc.isCreditLike && acc.creditLimit != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${l10n.accounts_creditLimitOptional.split(' (').first}: '
                    '${formatAmount(acc.creditLimit!, acc.currency)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Ember.faint,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Period + in/out summary ─────────────────────────────────
          Material(
            color: Ember.surfaceAlt.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                AppHaptics.tap(context);
                showSelectPeriodSheet(context);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                  children: [
                    Icon(Icons.filter_alt_outlined, size: 16, color: cs.primary),
                    const SizedBox(width: 8),
                    Text(
                      periodLabel(context, app),
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    Icon(Icons.expand_more_rounded,
                        size: 18, color: Ember.muted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AddTransactionScreen(
                            initialAccountId: acc.id, initialType: 'income'))),
                style: FilledButton.styleFrom(
                  backgroundColor: Ember.income.withValues(alpha: 0.14),
                  foregroundColor: Ember.income,
                  side: BorderSide(color: Ember.income.withValues(alpha: 0.35)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: const Icon(Icons.south_west_rounded, size: 18),
                label: Text(l10n.accountDetail_addIncome,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AddTransactionScreen(initialAccountId: acc.id))),
                style: FilledButton.styleFrom(
                  backgroundColor: Ember.accent.withValues(alpha: 0.14),
                  foregroundColor: Ember.accent,
                  side: BorderSide(color: Ember.accent.withValues(alpha: 0.35)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: const Icon(Icons.north_east_rounded, size: 18),
                label: Text(l10n.accountDetail_addExpense,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: _StatTile(
                label: l10n.accounts_income,
                value: hideBalance ? '• • •' : formatAmount(inSum, acc.currency),
                color: kSuccessColor,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatTile(
                label: l10n.accounts_expense,
                value:
                    hideBalance ? '• • •' : formatAmount(outSum, acc.currency),
                color: kDangerColor,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatTile(
                label: l10n.accountDetail_net,
                value: hideBalance
                    ? '• • •'
                    : formatAmount(inSum - outSum, acc.currency),
                color: inSum - outSum >= 0 ? kSuccessColor : kDangerColor,
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: _StatTile(
                label: l10n.accountDetail_transfers,
                value:
                    hideBalance ? '• • •' : formatAmount(moved, acc.currency),
                color: cs.secondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatTile(
                label: l10n.accounts_txs,
                value: Numerals.count(periodCount),
                color: cs.primary,
              ),
            ),
          ]),

          // ── Linked gam3ya / loans / recurring ───────────────────────
          if (linkedGam3yas.isNotEmpty ||
              linkedLoans.isNotEmpty ||
              linkedRecurring.isNotEmpty) ...[
            const SizedBox(height: 18),
            _SectionLabel(text: l10n.accountDetail_linkedItems),
            ...linkedGam3yas.map((g) => _LinkTile(
                  icon: Icons.groups_2_outlined,
                  title: g.name,
                  subtitle: formatAmount(g.monthlyAmount, g.currency),
                  color: kGoldColor,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => Gam3yaDetailScreen(gam3yaId: g.id))),
                )),
            ...linkedLoans.map((l) => _LinkTile(
                  icon: Icons.account_balance_outlined,
                  title: l.name,
                  subtitle: formatAmount(l.principal, l.currency),
                  color: cs.primary,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => LoanDetailScreen(loan: l))),
                )),
            ...linkedRecurring.map((r) => _LinkTile(
                  icon: Icons.repeat_rounded,
                  title: r.name,
                  subtitle: formatAmount(r.amount, acc.currency),
                  color: cs.secondary,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => RecurringDetailScreen(
                              recurring: r,
                              fmt: (v) => formatAmount(v, acc.currency)))),
                )),
          ],

          // ── Linked cards / account ──────────────────────────────────
          if (linkedCards.isNotEmpty) ...[
            const SizedBox(height: 18),
            _SectionLabel(text: l10n.accountDetail_linkedCards),
            ...linkedCards.map((card) => _LinkTile(
                  icon: Icons.credit_card_outlined,
                  title: card.name,
                  subtitle: [
                    '•••• ${card.cardNumberLast4 ?? '----'}',
                    if (card.cardExpiry != null) card.cardExpiry!,
                  ].join(' · '),
                  color: Color(card.colorValue),
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => CardDetailScreen(account: card)),
                    );
                  },
                )),
          ],
          if (childAccounts.isNotEmpty) ...[
            const SizedBox(height: 18),
            _SectionLabel(text: l10n.accountDetail_linkedItems),
            ...childAccounts.map((c) => _LinkTile(
                  icon: Icons.subdirectory_arrow_right_rounded,
                  title: c.name,
                  subtitle: formatAmount(balanceOf(c), c.currency),
                  color: Color(c.colorValue),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AccountDetailScreen(accountId: c.id))),
                )),
          ],
          if (linkedAccount != null) ...[
            const SizedBox(height: 18),
            _SectionLabel(text: l10n.accountDetail_linkedAccount),
            _LinkTile(
              icon: Icons.account_balance_outlined,
              title: linkedAccount.name,
              subtitle: _typeLabel(linkedAccount, l10n),
              color: Color(linkedAccount.colorValue),
              onTap: () {
                AppHaptics.tap(context, HapticStrength.light);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          AccountDetailScreen(accountId: linkedAccount.id)),
                );
              },
            ),
          ],

          // ── Other movements ──────────────────────────────────────────
          if (movements.isNotEmpty) ...[
            const SizedBox(height: 18),
            _SectionLabel(text: l10n.accountDetail_linkedItems),
            for (final m in movements)
              _MovementRow(
                movement: m,
                currency: acc.currency,
                hideAmount: hideBalance,
              ),
          ],

          // ── Balances moved by hand ───────────────────────────────────
          // Old, new, the difference, the date and why: the trace a hand
          // edit leaves. Never a transaction, so never spending.
          BalanceChangesSection(
            accountId: acc.id,
            currency: acc.currency,
            hideAmount: hideBalance,
          ),

          // ── History ─────────────────────────────────────────────────
          const SizedBox(height: 18),
          _SectionLabel(text: l10n.accountDetail_transactions),
          Wrap(
            spacing: 8,
            runSpacing: 2,
            children: [
              for (final f in const ['all', 'income', 'expense', 'dw'])
                ChoiceChip(
                  key: ValueKey('accFilter_$f'),
                  showCheckmark: false,
                  backgroundColor: Ember.surface,
                  selectedColor: Ember.accent.withValues(alpha: 0.18),
                  side: BorderSide(
                      color: _filter == f
                          ? Ember.accent.withValues(alpha: 0.55)
                          : Ember.line),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  labelStyle:
                      Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _filter == f ? Ember.accent : Ember.muted,
                  ),
                  label: Text(f == 'all'
                      ? l10n.accountDetail_filterAll
                      : f == 'income'
                          ? l10n.accounts_income
                          : f == 'expense'
                              ? l10n.accounts_expense
                              : l10n.accountDetail_filterDw),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('accSearch'),
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              hintText: l10n.accountDetail_search,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  l10n.accountDetail_empty,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Ember.muted,
                  ),
                ),
              ),
            )
          else
            ..._buildHistory(context, app, l10n, shown, acc, hideBalance, pairs,
                feesByTx, groupFeeTotal, groupFeeRow),
        ]),
        ),
      ),
    );
  }

  String _typeLabel(Account acc, AppLocalizations l10n) {
    if (acc.isGold) return l10n.accounts_goldCaps;
    switch (acc.type) {
      case 'bank':
        return l10n.accounts_bank;
      case 'cash':
        return l10n.accounts_cash;
      case 'savings':
        return l10n.accounts_savings;
      case 'wallet':
        return l10n.accounts_eWallet;
      case 'paylater':
        return l10n.accounts_paylater;
      case 'credit':
        return l10n.accounts_creditCard;
      default:
        return acc.type;
    }
  }

  List<Widget> _buildHistory(
    BuildContext context,
    AppProvider app,
    AppLocalizations l10n,
    List<AppTransaction> txs,
    Account acc,
    bool hideBalance,
    Map<String, TransferPair> pairs,
    Map<String, List<AppTransaction>> feesByTx,
    Map<String, double> groupFeeTotal,
    Map<String, AppTransaction> groupFeeRow,
  ) {
    final out = <Widget>[];
    final cs = Theme.of(context).colorScheme;
    if (_selected.isNotEmpty) {
      out.add(TransactionSelectionBar(
        count: _selected.length,
        accent: cs.primary,
        onClear: () => setState(_selected.clear),
        onEdit: () async {
          final updated =
              await editSelectedTransactions(context, _selected.toList());
          if (updated != null) setState(_selected.clear);
        },
        onDelete: () async {
          final ids = _selected.toList();
          setState(_selected.clear);
          await deleteSelectedTransactions(context, app, ids);
        },
      ));
    }
    // One card per day, the way the ledger draws it: the rows sit inside a
    // contained panel instead of on the page, so the ground does not show
    // through between them.
    final dayRows = <String, List<Widget>>{};
    final dayOrder = <String>[];
    for (final t in txs) {
      final day = AppDate('EEEE, d MMMM').format(t.date);
      if (!dayRows.containsKey(day)) {
        dayRows[day] = <Widget>[];
        dayOrder.add(day);
      }
      // The same row the ledger uses: same shape, colours, chips and tabs.
      final fees = <AppTransaction>[
        ...(feesByTx[t.id] ?? const <AppTransaction>[]),
        if (t.transferGroupId != null &&
            groupFeeRow[t.transferGroupId] != null &&
            (pairs[t.transferGroupId]?.fees.isEmpty ?? true))
          groupFeeRow[t.transferGroupId]!,
      ];
      dayRows[day]!.add(TransactionRow(
        key: Key('accTx_${t.id}'),
        data: transactionRowData(app, t, fees: fees, localeName: Localizations.localeOf(context).languageCode, hideAmount: hideBalance, feeTag: AppLocalizations.of(context)!.transactions_feeTag, splitLabel: AppLocalizations.of(context)!.chip_split, correctionLabel: AppLocalizations.of(context)!.correction_title,
          correctionDepositLabel: AppLocalizations.of(context)!.correction_deposit,
          correctionWithdrawalLabel: AppLocalizations.of(context)!.correction_withdrawal),
        isSelected: _selected.contains(t.id),
        selectionMode: _selected.isNotEmpty,
        onTap: () {
          if (_selected.isNotEmpty) {
            setState(() {
              if (!_selected.remove(t.id)) _selected.add(t.id);
            });
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => AddTransactionScreen(existing: t)),
          );
        },
        onLongPress: () => setState(() => _selected.add(t.id)),
      ));
    }
    for (final day in dayOrder) {
      out.add(FintechContainedLedger(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        dividerIndent: 66,
        header: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Text(
            day,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: Ember.muted,
            ),
          ),
        ),
        children: dayRows[day]!,
      ));
    }
    return out;
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8, start: 2),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatTile(
      {required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Ember.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Ember.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Ember.muted,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w900, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Ember.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    size: 20, color: Ember.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One non-transaction movement (loan, loan payment, savings goal, lending)
/// drawn in the account's own history so the balance is never unexplained.
class _MovementRow extends StatelessWidget {
  final AccountMovement movement;
  final String currency;
  final bool hideAmount;
  const _MovementRow({
    required this.movement,
    required this.currency,
    this.hideAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isIncome = movement.amount > 0;
    final color = switch (movement.kind) {
      AccountMovementKind.loan => cs.primary,
      AccountMovementKind.loanPayment => cs.primary,
      AccountMovementKind.savingsContribution => kSuccessColor,
      AccountMovementKind.savingsWithdrawal => kWarningColor,
      AccountMovementKind.lending => isIncome ? kSuccessColor : kDangerColor,
    };
    final icon = switch (movement.kind) {
      AccountMovementKind.loan => Icons.account_balance_outlined,
      AccountMovementKind.loanPayment => Icons.payments_outlined,
      AccountMovementKind.savingsContribution => Icons.savings_outlined,
      AccountMovementKind.savingsWithdrawal => Icons.savings_outlined,
      AccountMovementKind.lending => Icons.handshake_outlined,
    };
    final kindLabel = switch (movement.kind) {
      AccountMovementKind.loan => 'Loan received',
      AccountMovementKind.loanPayment => 'Loan payment',
      AccountMovementKind.savingsContribution => 'Savings contribution',
      AccountMovementKind.savingsWithdrawal => 'Savings withdrawal',
      AccountMovementKind.lending => isIncome ? 'Borrowed' : 'Lent',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.label.isEmpty ? kindLabel : movement.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                Text(
                  '$kindLabel · ${AppDate('d MMM yyyy').format(movement.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Ember.muted,
                  ),
                ),
              ],
            ),
          ),
          if (hideAmount)
            Text(
              '• • •',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isIncome ? kSuccessColor : kDangerColor,
              ),
            )
          else
            EmberMoney(
              '${isIncome ? '+' : '-'}'
              '${formatAmount(movement.absAmount, currency)}',
              size: 13,
              color: isIncome ? kSuccessColor : kDangerColor,
              weight: FontWeight.w800,
            ),
        ],
      ),
    );
  }
}
