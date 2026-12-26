// lib/screens/account_detail_screen.dart
// Account details & history: balance overview, account type, linked cards and
// the account's transactions for the shared period. Editing lives in the top
// bar so tapping an account anywhere in the app lands here first.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../utils/hidden_text.dart';
import '../l10n/app_localizations.dart';
import '../utils/account_ledger.dart';
import '../models/models.dart';
import 'lended_person_screen.dart';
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
import '../utils/snackbar.dart';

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

  // The figures under the answer are the chips' own shortcuts: each sets the
  // chip that carries the same name, and the same tap again puts the whole
  // list back. Made once and kept, because a recognizer rebuilt every frame is
  // a recognizer that is never disposed.
  late final TapGestureRecognizer _incomeTap;
  late final TapGestureRecognizer _expenseTap;
  late final TapGestureRecognizer _movedTap;
  late final TapGestureRecognizer _balanceTap;

  @override
  void initState() {
    super.initState();
    _incomeTap = TapGestureRecognizer()..onTap = () => _showOnly('income');
    _expenseTap = TapGestureRecognizer()..onTap = () => _showOnly('expense');
    _movedTap = TapGestureRecognizer()..onTap = () => _showOnly('dw');
    _balanceTap = TapGestureRecognizer()..onTap = () => _showOnly('bc');
  }

  @override
  void dispose() {
    _incomeTap.dispose();
    _expenseTap.dispose();
    _movedTap.dispose();
    _balanceTap.dispose();
    super.dispose();
  }

  /// One chip, from the figure that carries its name.
  void _showOnly(String filter) {
    if (!mounted) return;
    setState(() => _filter = _filter == filter ? 'all' : filter);
  }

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
    // them the figure below reports zero against a balance that is not zero.
    final movements = app
        .accountMovements(acc.id)
        .where((m) =>
            (from == null || !m.date.isBefore(from)) &&
            (to == null || !m.date.isAfter(to.add(const Duration(days: 1)))))
        .toList();

    final shownMovements = _filter == 'bc'
        ? [
            for (final m in movements)
              if (!AccountPeriodMath._isRouted(m)) m
          ]
        : movements;

    final sums = _sumsFor(app, acc, from, to);
    final inSum = sums.income;
    final outSum = sums.expense;
    final moved = sums.moved;
    final balanceChanges = sums.balanceChanges;
    // What the balance did over the period: what came in, minus what went out,
    // plus what moved it without being either.
    final net = inSum - outSum + moved + balanceChanges;

    // The period before this one, so the figure above has a scale beside it.
    // All Time has nothing before it and shows no comparison.
    final prevRange = AppProvider.previousPeriodRangeFor(app.settings);
    final prevFrom = prevRange?.from;
    final prevTo = prevRange?.to;
    final prevSums = (prevFrom == null || prevTo == null)
        ? null
        : _sumsFor(app, acc, prevFrom, prevTo);
    final prevNet = prevSums == null
        ? null
        : prevSums.income -
            prevSums.expense +
            prevSums.moved +
            prevSums.balanceChanges;
    final prevLabel = (prevFrom == null || prevTo == null)
        ? null
        : '${AppDate('d MMM').format(prevFrom)} - '
            '${AppDate('d MMM').format(prevTo)}';
    // A figure without its unit, for the summary line under the panel's own
    // figure: the unit is already on the line above, and repeating it three
    // times wrapped the line and left a currency alone on its own row.
    String bare(double v) {
      final text = formatAmount(v, acc.currency);
      final cut = text.lastIndexOf(' ');
      return cut < 0 ? text : text.substring(0, cut);
    }

    final shown = txs.where((t) {
      // A fee row is never a row of its own, whatever the filter: the payment
      // that carried it shows a fee tab instead.
      if (feeIsFolded(t,
          transactionIds: feeTxIds, transferGroupIds: feeGroupIds)) {
        return false;
      }
      if (_filter != 'all' &&
          !accountRowMatchesFilter(t, _filter,
              movedHere: AccountPeriodMath.movesBalance(app, acc, t))) {
        return false;
      }
      // The second leg and the fee row of a paired transfer are drawn as part
      // of the pair, not as separate entries - in every view that can show a
      // transfer, so the same transfer is never one row here and two there.
      if ((_filter == 'all' || _filter == 'dw') &&
          hiddenIds.contains(t.id)) {
        return false;
      }
      return true;
    }).where((t) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return t.description.toLowerCase().contains(q) ||
          t.amount.toString().contains(q) ||
          (app.categoryById(t.categoryId)?.name.toLowerCase().contains(q) ??
              false);
    }).toList();

    // Rows that moved this account without ever being transactions: a lend, a
    // gam3ya turn, a loan instalment. Each lives in its own table, so no
    // transaction filter could have found it, and each is drawn here as its
    // own row of the same list.
    final lang = Localizations.localeOf(context).languageCode;
    String nameOf(Iterable<String> names) =>
        names.isEmpty ? '' : names.first;
    final ledgerExtras = mergeLedgerRows(
      accountId: acc.id,
      transactions: const <AppTransaction>[],
      lends: app.lended,
      gam3yaPayments: app.gam3yaPayments,
      loanPayments: app.loanPayments,
      personName: (id) => app.personById(id)?.name ?? '',
      gam3yaName: (id) =>
          nameOf(app.gam3yas.where((g) => g.id == id).map((g) => g.name)),
      loanName: (id) =>
          nameOf(app.loans.where((l) => l.id == id).map((l) => l.name)),
    ).where((r) {
      if (from != null && r.date.isBefore(from)) return false;
      if (to != null && r.date.isAfter(to.add(const Duration(days: 1)))) {
        return false;
      }
      if (_query.trim().isNotEmpty &&
          !r.label.toLowerCase().contains(_query.trim().toLowerCase())) {
        return false;
      }
      return ledgerRowMatchesFilter(r, _filter);
    }).toList();

    // What each day came to on this account. Computed from every row of the
    // day, including the transfer leg and the fee the list folds into another
    // row, so the header is the account's real movement and not the sum of the
    // rows that happen to be drawn.
    final dayTotals = AccountPeriodMath.dayNet(
        app, acc, txs, (d) => emberWeekdayDate(d, lang));
    // A lend, a turn and an instalment moved the balance on their own day, so
    // the day's header carries them too - the header is what the day did to
    // the account, not the sum of the rows that happen to be drawn.
    for (final r in ledgerExtras) {
      final day = emberWeekdayDate(r.date, lang);
      dayTotals[day] = (dayTotals[day] ?? 0) + r.amount;
    }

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
          // The list is for reading, so the two actions a row used to carry
          // live here with the delete: what the account is called, whether it
          // sits on the Home widget, and whether it exists at all.
          Builder(builder: (ctx) {
            final pinned =
                app.settings.pinnedWidgetAccountIds.contains(acc.id);
            return IconButton(
              key: const Key('accountPin'),
              tooltip: pinned
                  ? l10n.accounts_unpinFromWidget
                  : l10n.accounts_pinToWidget,
              icon: Icon(
                  pinned ? Icons.push_pin : Icons.push_pin_outlined,
                  size: 20),
              color: pinned ? cs.primary : null,
              onPressed: () {
                final ok = context.read<AppProvider>().toggleWidgetPin(acc.id);
                if (!ok && context.mounted) {
                  showAppSnackbar(
                      context,
                      l10n.accounts_maxPinnedWarning(Numerals.count(3)));
                }
              },
            );
          }),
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
              await confirmDeleteAccount(context, acc);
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
          // A tap from the activity log asks for this account by id,
          // and the balance card says "I am here" once.
          FlashOnTarget(
            kind: 'account',
            id: acc.id,
            radius: 20,
            child: Container(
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
                      kHiddenAmount,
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
          ),
          const SizedBox(height: 14),

          // ── What the period did to this account ─────────────────────
          // One figure answers the screen's question - what this account did
          // to the period - with the period before it beside it for scale.
          // Income, spending and transfers sit under it as one thin line, and
          // the transaction count moved down to the history header, where it
          // counts the list instead of competing with the figure.
          Container(
            key: const ValueKey('accNetPanel'),
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
            decoration: BoxDecoration(
              color: Ember.surfaceAlt.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Ember.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.accountDetail_netThisPeriod,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                          color: Ember.muted,
                        ),
                      ),
                    ),
                    // The period is still the shared one - Home and Insights
                    // read the same setting - but it sits on the figure it
                    // changes instead of standing as a second filter row.
                    _PeriodPill(
                      label: periodLabel(context, app),
                      onTap: () {
                        AppHaptics.tap(context);
                        showSelectPeriodSheet(context);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: hideBalance
                            ? const Text(
                                kHiddenAmount,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: Ember.text,
                                ),
                              )
                            : EmberMoney(
                                formatAmount(net, acc.currency),
                                size: 25,
                                color:
                                    net >= 0 ? kSuccessColor : kDangerColor,
                                weight: FontWeight.w900,
                              ),
                      ),
                    ),
                    if (prevNet != null) ...[
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.accountDetail_beforeThat,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Ember.faint,
                            ),
                          ),
                          if (prevLabel != null)
                            Text(
                              prevLabel,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Ember.faint,
                              ),
                            ),
                          const SizedBox(height: 2),
                          hideBalance
                              ? Text(
                                  kHiddenAmount,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Ember.muted,
                                  ),
                                )
                              : EmberMoney(
                                  formatAmount(prevNet, acc.currency),
                                  size: 12.5,
                                  color: Ember.muted,
                                  weight: FontWeight.w800,
                                ),
                        ],
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                // The three figures the tiles used to carry, on one line under
                // the answer they belong to.
                Text.rich(
                  key: const Key('accFigures'),
                  TextSpan(
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: Ember.muted,
                    ),
                    children: [
                      TextSpan(
                          text: '${l10n.accounts_income.replaceAll(' ', '\u00A0')}\u00A0',
                          recognizer: _incomeTap),
                      TextSpan(
                        text: hideBalance ? kHiddenAmount : bare(inSum),
                        recognizer: _incomeTap,
                        style: const TextStyle(
                            color: kSuccessColor, fontWeight: FontWeight.w800),
                      ),
                      TextSpan(
                          text: '  ·\u00A0${l10n.accounts_expense.replaceAll(' ', '\u00A0')}\u00A0',
                          recognizer: _expenseTap),
                      TextSpan(
                        text: hideBalance ? kHiddenAmount : bare(outSum),
                        recognizer: _expenseTap,
                        style: const TextStyle(
                            color: kDangerColor, fontWeight: FontWeight.w800),
                      ),
                      // The figure carries every row that moved money without
                      // being income or spending, not only the paired
                      // transfers it used to, so it carries the chip's name.
                      if (moved != 0) ...[
                        TextSpan(
                            text: '  ·\u00A0${l10n.accountDetail_filterDw.replaceAll(' ', '\u00A0')}\u00A0',
                            recognizer: _movedTap),
                        TextSpan(
                          text: hideBalance
                              ? kHiddenAmount
                              : (moved > 0 ? '+' : '') + bare(moved),
                          recognizer: _movedTap,
                          style: const TextStyle(
                              color: Ember.text, fontWeight: FontWeight.w800),
                        ),
                      ],
                      // The fourth figure gets the fourth figure's treatment:
                      // a tap that shows the rows summing to it. Half of them
                      // are correction transactions in the list below, the
                      // other half are the movements that are not routed, and
                      // the chip filters both.
                      if (balanceChanges.abs() >= 0.005) ...[
                        TextSpan(
                            text: '  ·\u00A0${l10n.balanceChanges_title.replaceAll(' ', '\u00A0')}\u00A0',
                            recognizer: _balanceTap),
                        TextSpan(
                          text: hideBalance ? kHiddenAmount : bare(balanceChanges),
                          recognizer: _balanceTap,
                          style: const TextStyle(
                              color: Ember.text, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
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
          // Under Balance changes the section carries only the movements that
          // figure counts: a loan landing and a savings contribution are
          // balance changes, a loan instalment and a lend are the moved
          // figure's. Every other chip leaves the section as it was.
          if (shownMovements.isNotEmpty) ...[
            const SizedBox(height: 18),
            _SectionLabel(text: l10n.accountDetail_otherMovements),
            for (final m in shownMovements)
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
                  child: Text(
                    l10n.accountDetail_transactions,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
              ),
              // The count of what the list is showing, where the list is,
              // instead of a tile competing with the period's figure.
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 2, bottom: 9),
                child: Text(
                  Numerals.count(shown.length),
                  key: const ValueKey('accCount'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Ember.muted,
                  ),
                ),
              ),
            ],
          ),
          // The filters, one line while they fit and two when they do not.
          //
          // Four chips were tuned to fit one line and five do not: at 390 wide
          // the fifth was cut mid-word in both languages, which reads as broken
          // rather than as "swipe me". Shortening a label was the other way and
          // it does not work either - All, Income, Expense and Money in / out
          // already come to about 379 of the 390, so the fifth would still have
          // to steal from the label that says what the figure means.
          //
          // So the row wraps, and it wraps by itself: one line on a wide screen,
          // a second when the width runs out, the same order either way. A Wrap
          // and not a scroller, because a chip sliced at the edge is the one
          // outcome that reads as a fault. The active chip is on whichever line
          // it lands on, fully drawn, with the row's own gap and radius.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in const ['all', 'income', 'expense', 'dw', 'bc'])
                ChoiceChip(
                    key: ValueKey('accFilter_$f'),
                    showCheckmark: false,
                    // The density and the label padding are what let the
                    // longest chip read at this size in both languages; the
                    // wrap above is what lets five of them live in the row.
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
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
                                : f == 'dw'
                                    ? l10n.accountDetail_filterDw
                                    : l10n.balanceChanges_title),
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
                dayTotals, ledgerExtras,
                feesByTx, groupFeeTotal, groupFeeRow),
        ]),
        ),
      ),
    );
  }

  /// What the account did inside one period: money in, money out, what was
  /// only moved between its own pockets, and what moved the balance without
  /// being either. The period on screen and the one before it go through the
  /// same arithmetic, so the two figures are comparable.
  ///
  /// A hand edit, a reconcile, a loan landing in the account and a savings
  /// contribution are all balance changes, not spending: counting them as
  /// income or expense told him he had earned money he had only moved.
  ///
  /// Every row that touches the account lands in exactly one of the four:
  /// income, expense, the moved figure, or a correction. A row that moves the
  /// balance cannot be absent from all of them, which is why the moved figure
  /// takes the neutral rows too and not only the paired transfers.
  ({double income, double expense, double moved, double balanceChanges, double routed})
      _sumsFor(AppProvider app, Account acc, DateTime? from, DateTime? to) {
    bool inRange(DateTime d) =>
        (from == null || !d.isBefore(from)) &&
        (to == null || !d.isAfter(to.add(const Duration(days: 1))));
    // Every row that touches the account in the period, and every movement
    // that touched it without being a row. The arithmetic itself lives in
    // AccountPeriodMath, where a test can hold it.
    final touching = <AppTransaction>[];
    for (final t in app.transactions) {
      if (!inRange(t.date)) continue;
      // A split payment is attributed by its parts, not by its main account.
      if (!app.txTouchesAccount(t, acc.id)) continue;
      touching.add(t);
    }
    final movements =
        app.accountMovements(acc.id).where((m) => inRange(m.date));
    return AccountPeriodMath.periodSums(app, acc, touching, movements);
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

  /// One row that moved this account without being a transaction. It wears
  /// the same row as everything else - the same shape, the same chips, the
  /// same right-hand figure - because a person reading his account should not
  /// have to learn a second row to read a lend.
  Widget _extraRow(
    BuildContext context,
    AppProvider app,
    AppLocalizations l10n,
    LedgerRow r,
    Account acc,
    bool hideBalance,
  ) {
    final IconData icon;
    final String kind;
    switch (r.kind) {
      case LedgerKind.lend:
        icon = Icons.call_made_rounded;
        kind = l10n.lended_lentMoney;
      case LedgerKind.borrow:
        icon = Icons.call_received_rounded;
        kind = l10n.lended_lentMoney;
      case LedgerKind.gam3yaTurn:
        icon = Icons.groups_2_outlined;
        kind = l10n.gam3ya_title;
      case LedgerKind.loanInstalment:
        icon = Icons.event_repeat_rounded;
        kind = l10n.loans_title;
      case LedgerKind.transaction:
        icon = Icons.receipt_long_outlined;
        kind = l10n.accountDetail_filterDw;
    }
    final amount = r.amount.abs();
    final text = moneyAmount(amount, r.currency.isEmpty ? acc.currency : r.currency,
        sign: r.amount > 0 ? '+' : '-');
    return TransactionRow(
      key: Key('accExtra_${r.id}'),
      data: TransactionRowData(
        title: r.label.isEmpty ? kind : r.label,
        timeText: '',
        amountText: text,
        isIncome: r.amount > 0,
        isExpense: r.amount < 0,
        leadingIcon: icon,
        chips: [
          TintedPill(label: kind, color: Color(acc.colorValue)),
        ],
      ),
      isSelected: false,
      selectionMode: false,
      onTap: () => _openExtra(context, app, r),
      onLongPress: () {},
    );
  }

  /// A row that stands for something he can open opens it: a lend to its
  /// person, a turn to its circle, an instalment to its loan.
  void _openExtra(BuildContext context, AppProvider app, LedgerRow r) {
    final id = r.id.split(':').last;
    Widget? page;
    switch (r.kind) {
      case LedgerKind.lend:
      case LedgerKind.borrow:
        final money = app.lended.where((l) => l.id == id).firstOrNull;
        final person = money == null ? null : app.personById(money.personId);
        if (person != null) page = LendedPersonScreen(person: person);
      case LedgerKind.gam3yaTurn:
        final pay = app.gam3yaPayments.where((g) => g.id == id).firstOrNull;
        if (pay != null) page = Gam3yaDetailScreen(gam3yaId: pay.gam3yaId);
      case LedgerKind.loanInstalment:
        final pay = app.loanPayments.where((p) => p.id == id).firstOrNull;
        final loan =
            pay == null ? null : app.loans.where((l) => l.id == pay.loanId).firstOrNull;
        if (loan != null) page = LoanDetailScreen(loan: loan);
      case LedgerKind.transaction:
        break;
    }
    if (page == null) return;
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page!));
  }

  List<Widget> _buildHistory(
    BuildContext context,
    AppProvider app,
    AppLocalizations l10n,
    List<AppTransaction> txs,
    Account acc,
    bool hideBalance,
    Map<String, TransferPair> pairs,
    Map<String, double> dayTotals,
    List<LedgerRow> extraRows,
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
    final dayDates = <String, DateTime>{};
    final lang = Localizations.localeOf(context).languageCode;
    for (final t in txs) {
      final day = emberWeekdayDate(t.date, lang);
      if (!dayRows.containsKey(day)) {
        dayRows[day] = <Widget>[];
        dayOrder.add(day);
      }
      dayDates[day] = DateTime(t.date.year, t.date.month, t.date.day);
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
        data: transactionRowData(app, t, fees: fees, localeName: Localizations.localeOf(context).languageCode, hideAmount: hideBalance, feeTag: AppLocalizations.of(context)!.transactions_feeTag, splitLabel: AppLocalizations.of(context)!.chip_split, correctionLabel: AppLocalizations.of(context)!.correction_title, transferLabel: AppLocalizations.of(context)!.transfer_transfer,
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
    // A lend, a turn and an instalment sit in the same list as the
    // transactions, each on its own day and under the same day headers.
    for (final r in extraRows) {
      final day = emberWeekdayDate(r.date, lang);
      if (!dayRows.containsKey(day)) {
        dayRows[day] = <Widget>[];
        dayOrder.add(day);
      }
      dayDates[day] = DateTime(r.date.year, r.date.month, r.date.day);
      dayRows[day]!.add(_extraRow(context, app, l10n, r, acc, hideBalance));
    }
    dayOrder.sort((a, b) =>
        (dayDates[b] ?? DateTime(0)).compareTo(dayDates[a] ?? DateTime(0)));

    for (final day in dayOrder) {
      out.add(FintechContainedLedger(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        dividerIndent: 66,
        header: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(children: [
            Expanded(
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
            // The day's total, beside its date: what the day did to this
            // account, signed, so a day of spending and a day of moving money
            // read at a glance without adding the rows up by hand.
            Builder(builder: (_) {
              final total = dayTotals[day] ?? 0;
              if (total == 0) return const SizedBox.shrink();
              // The transactions list's day header answers what came in minus
              // what went out. This one answers what the day did to the
              // balance, transfers and corrections included, so it says which
              // of the two it is: two headers over figures that can differ
              // must not carry the same word.
              return Row(mainAxisSize: MainAxisSize.min, children: [
                Text(
                  l10n.accountDetail_dayMovement,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Ember.muted,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  moneyAmount(total, acc.currency,
                      sign: total > 0 ? '+' : ''),
                  key: const Key('accDayTotal'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    color: total > 0 ? kSuccessColor : kDangerColor,
                  ),
                ),
              ]);
            }),
          ]),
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

class _PeriodPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PeriodPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Ember.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: const ValueKey('accPeriod'),
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 6, 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Ember.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.event_outlined, size: 13, color: Ember.muted),
              const SizedBox(width: 5),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
              Icon(Icons.expand_more_rounded, size: 16, color: Ember.muted),
            ],
          ),
        ),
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
    // The words are the app's, not the row's: a movement drawn inside an
    // Arabic screen read "Loan payment" in English.
    final l10n = AppLocalizations.of(context)!;
    final kindLabel = switch (movement.kind) {
      AccountMovementKind.loan => l10n.transactions_loanReceived,
      AccountMovementKind.loanPayment => l10n.transactions_loanPayment,
      AccountMovementKind.savingsContribution => l10n.savings_contribution,
      AccountMovementKind.savingsWithdrawal => l10n.savings_withdrawal,
      AccountMovementKind.lending =>
        isIncome ? l10n.debts_borrowed : l10n.debts_lent,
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
                  '$kindLabel · '
                  '${emberWeekdayDate(movement.date, Localizations.localeOf(context).languageCode)}',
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
              kHiddenAmount,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isIncome ? kSuccessColor : kDangerColor,
              ),
            )
          else
            EmberMoney(
              // The sign is the number's, not the string's: a concatenated
              // minus lands at the wrong end of the run in Arabic.
              moneyAmount(movement.absAmount, currency,
                  sign: isIncome ? '+' : '-'),
              size: 13,
              color: isIncome ? kSuccessColor : kDangerColor,
              weight: FontWeight.w800,
            ),
        ],
      ),
    );
  }
}

/// The two figures the account page computes itself: what the period moved by
/// transfer, and what each day came to. Top-level so a test can hold them
/// without building the screen.
class AccountPeriodMath {
  AccountPeriodMath._();

  /// The net a period's transfers moved on [acc]. One figure per transfer: the
  /// legs are summed by their group, because a transfer to this account's own
  /// debit card puts both legs on this account and adding them separately
  /// counted the same money twice. A transfer out reads negative, one in
  /// positive, so the figure can never overstate the movement.
  static double transfersMoved(
      AppProvider app, Account acc, Iterable<AppTransaction> txs) {
    final byGroup = <String, double>{};
    for (final t in txs) {
      if (!t.isTransfer) continue;
      final group =
          (t.transferGroupId ?? '').isEmpty ? t.id : t.transferGroupId!;
      final signed = t.type == 'income' ? t.amount : -t.amount;
      byGroup[group] = (byGroup[group] ?? 0) + signed;
    }
    return byGroup.values.fold(0.0, (a, b) => a + b);
  }

  /// The period's four figures over the rows and movements that touched the
  /// account. One place, so the period line and the period before it cannot
  /// drift apart, and so a test can hold the arithmetic without the screen.
  static ({double income, double expense, double moved, double balanceChanges, double routed})
      periodSums(AppProvider app, Account acc, Iterable<AppTransaction> txs,
          Iterable<AccountMovement> movements) {
    var income = 0.0;
    var expense = 0.0;
    var balanceChanges = 0.0;
    // Only the rows whose money moved on this account. A row can be listed
    // here because it was recorded through this account while its money moved
    // in the account that holds the balance: it is context, and no figure on
    // this page counts it.
    final counted = [for (final t in txs) if (movesBalance(app, acc, t)) t];
    for (final t in counted) {
      if (t.isTransfer) {
        // Counted once per transfer by movedMoney, not here: a transfer to
        // this account's own debit card puts both legs on this account, and
        // summing them added the same money twice.
        continue;
      } else if (t.isCorrection) {
        // The sign comes from the same place the engine takes it: a
        // correction's direction is its category, not its type.
        final share = app.txShareForAccount(t, acc.id);
        balanceChanges += t.isCorrectionDeposit ? share : -share;
      } else if (FinancialAggregations.isExcludedFromTotals(t)) {
        // Neutral rows are not income and not spending, but they did move the
        // balance: movedMoney carries them below.
        continue;
      } else if (t.type == 'income') {
        income += app.txShareForAccount(t, acc.id);
      } else if (t.type == 'expense') {
        expense += app.txShareForAccount(t, acc.id);
      }
    }
    for (final m in movements) {
      if (!_isRouted(m)) balanceChanges += m.amount;
    }
    final routed = movements.where(_isRouted).fold(0.0, (s, m) => s + m.amount);
    return (
      income: income,
      expense: expense,
      moved: movedMoney(app, acc, counted) + routed,
      balanceChanges: balanceChanges,
      routed: routed
    );
  }

  static bool _isRouted(AccountMovement m) =>
      m.kind == AccountMovementKind.lending ||
      m.kind == AccountMovementKind.loanPayment;

  /// Whether [t] moved the balance this account holds. A row is listed on the
  /// account it was recorded through as well as the one that holds the balance,
  /// and the two are not always the same account: a payment entered on a debit
  /// card sits on the card's page while its money moved in the linked bank. The
  /// page may list it, but a figure that counted it would add up to something
  /// the balance never saw.
  static bool movesBalance(AppProvider app, Account acc, AppTransaction t) {
    final parts = app.getAccountSplits(t.id);
    if (parts.isNotEmpty) {
      return parts.any((p) => app.balanceAccountIdFor(p.accountId) == acc.id);
    }
    return app.balanceAccountIdFor(t.accountId) == acc.id;
  }

  /// Every row in [txs] that moved the balance without being income or
  /// spending: the transfers, one figure per group, and the neutral rows that
  /// are not transfers at all - a deposit or a withdrawal he logged on its own,
  /// an investment, a bill's other people, a circle's row. Each of those used
  /// to be in no figure at all: the totals left it out for being neutral, the
  /// transfer figure only grouped rows that carry a transfer group, and the
  /// period line therefore under-reported the balance by its amount while the
  /// day header above it counted it.
  ///
  /// A correction is not here: it is the balance's own change and the period
  /// line carries it in its own figure.
  static double movedMoney(
      AppProvider app, Account acc, Iterable<AppTransaction> txs) {
    var moved = 0.0;
    for (final t in txs) {
      if (t.isTransfer || t.isCorrection) continue;
      if (!FinancialAggregations.isExcludedFromTotals(t)) continue;
      final share = app.txShareForAccount(t, acc.id);
      moved += t.type == 'income' ? share : -share;
    }
    return moved + transfersMoved(app, acc, txs);
  }

  /// What each day did to [acc], keyed by [label]'s day string: income and
  /// transfer legs in, spending and transfer legs out, fees included. Every
  /// row of the day counts, so the figure is the account's real movement even
  /// when the list folds two rows into one.
  static Map<String, double> dayNet(
      AppProvider app,
      Account acc,
      Iterable<AppTransaction> txs,
      String Function(DateTime) label) {
    final out = <String, double>{};
    for (final t in txs) {
      // The same rule the period figures keep: a row counts on this account
      // only if its money moved here.
      if (!movesBalance(app, acc, t)) continue;
      final share = app.txShareForAccount(t, acc.id);
      // A correction's direction is its category, not its type: the row that a
      // hand edit to the balance posts is type 'correction', so reading the
      // type alone made money added to the account read as money taken out.
      final sign = t.isCorrection
          ? (t.isCorrectionDeposit ? 1.0 : -1.0)
          : (t.type == 'income' ? 1.0 : -1.0);
      final key = label(t.date);
      out[key] = (out[key] ?? 0) + sign * share;
    }
    return out;
  }
}

/// Which rows each chip on the account page shows. The four chips are a
/// partition: All, Income, Expense, and Money in / out - the last being what
/// moved without being either, which is what a transfer is. Top-level so a
/// test can hold the rule without building the screen.
bool accountRowMatchesFilter(AppTransaction t, String filter,
        {bool movedHere = true}) {
  // Income and Expense count only the rows whose money moved on this account -
  // a row recorded through it while the money moved in the account that holds
  // the balance is context, and no figure on the page counts it. Their taps
  // listed it, so the list under a figure could hold a row the figure had left
  // out.
  if ((filter == 'income' || filter == 'expense' || filter == 'bc') &&
      !movedHere) {
    return false;
  }
  return ledgerTxMatches(t, filter);
}
