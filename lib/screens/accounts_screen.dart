// lib/screens/accounts_screen.dart
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/account_names.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import 'position_screen.dart';
import 'account_detail_screen.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/credit_card_settlement_sheet.dart';
import 'card_detail_screen.dart';
import '../utils/notification_permissions.dart';
import '../utils/haptics.dart';
import '../utils/nav_metrics.dart';
import '../utils/numerals.dart';

/// Formats [v] for display, honoring the hide-balance privacy switch.
  /// The account's kind as the app writes it, not the stored type token: a
  /// Latin BANK or CASH inside an Arabic card is a Latin token like any other.
  String _kindLabel(AppLocalizations l10n, Account acc) {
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
      // A card kind the switch forgot printed its stored token: a Latin
      // "DEBIT" on an Arabic card, where the app already has the word.
      case 'debit':
        return l10n.card_kindDebit;
      case 'prepaid':
        return l10n.card_kindPrepaid;
    }
    return acc.type;
  }

String _amt(AppProvider app, double v, String currency) =>
    app.settings.hideBalance ? '• • •' : formatAmount(v, currency);

/// The figure without its currency: the header prints the code once at the
/// top, so a sub-line does not repeat it.
String _amtBare(AppProvider app, double v, String currency) {
  final text = _amt(app, v, currency);
  final cut = text.lastIndexOf(' ');
  return cut < 0 ? text : text.substring(0, cut);
}

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  static void openSheet(BuildContext context,
      {Account? existing, bool isCard = false}) {
    showModalBottomSheet(
      sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      backgroundColor: Ember.surface,
      barrierColor: const Color(0xCC000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: Ember.lineStrong),
      ),
      // The form wears the page's scheme, or it comes up white on a black app.
      builder: (_) => EmberTheme(
        child: isCard
            ? _CardSheet(existing: existing, isCard: true)
            : _AccountSheet(existing: existing),
      ),
    );
  }

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  int _tabIndex = 0;
  AppProvider? _app;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    _tabIndex = app.accountsTabNotifier.value;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _app = context.read<AppProvider>();
    _app?.accountsTabNotifier.removeListener(_onTabNotified);
    _app?.accountsTabNotifier.addListener(_onTabNotified);
  }

  void _onTabNotified() {
    final newTab = _app?.accountsTabNotifier.value;
    if (mounted && newTab != null && _tabIndex != newTab) {
      setState(() => _tabIndex = newTab);
    }
  }

  @override
  void dispose() {
    _app?.accountsTabNotifier.removeListener(_onTabNotified);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    const tabOrange = Ember.accent;

    final hasMultiCurrency =
        app.accounts.any((a) => a.currency != app.settings.currency);

    final regularAccounts =
        app.accounts.where((a) => !a.isCard && !a.isPaylater).toList();

    final cardAccounts =
        app.accounts.where((a) => a.isCard || a.isPaylater).toList();

    return Scaffold(
      backgroundColor: Ember.bg,
      body: EmberPage(
      screenId: 'accounts',
        child: Column(
        children: [
          // ── Transparent Edge-to-Edge Header ────────────────────────
          EmberHeader(
            title: l10n.accounts_accounts,
            subtitle: l10n.accounts_headerSub(
                l10n.accounts_countLabel(regularAccounts.length, Numerals.count(regularAccounts.length)),
                l10n.accounts_cardCountLabel(cardAccounts.length, Numerals.count(cardAccounts.length))),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              if (hasMultiCurrency)
                FintechCircleButton(
                  icon: app.ratesFetching ? null : Icons.sync_rounded,
                  tooltip: l10n.accounts_refreshExchangeRates,
                  color: tabOrange.withValues(alpha: 0.16),
                  iconColor: tabOrange,
                  onPressed: app.ratesFetching
                      ? null
                      : () => context.read<AppProvider>().refreshRates(),
                  child: app.ratesFetching
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: tabOrange,
                          ),
                        )
                      : null,
                ),
            ]),
          ),

          // ── Elevated Net Liquidity Hero Card ────────────────────────
          EmberCard(
            hero: true,
            tint: Ember.accent,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            onTap: () {
              AppHaptics.tap(context, HapticStrength.light);
              Navigator.push(
                  context,
                  ExpensyRoute(
                      builder: (_) =>
                          const PositionScreen(open: PositionOpen.worth)));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            tabOrange.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              tabOrange.withValues(alpha: 0.32),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                              _tabIndex == 0
                                  ? Icons.account_balance_wallet_rounded
                                  : Icons.credit_card_rounded,
                              size: 12,
                              color: tabOrange),
                          const SizedBox(width: 5),
                          Text(
                            (_tabIndex == 0
                                    ? l10n.accounts_totalBalance
                                    : l10n.accounts_tabCards)
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: tabOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Numerals.currency(app.settings.currency),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Ember.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Accounts read one net figure. Cards read two, because the
                // only question a card answers is how much is owed and how much
                // room is left.
                if (_tabIndex == 0) ...[
                  EmberMoney(
                    _amt(app, app.totalBalance, app.settings.currency),
                    color: Ember.text,
                    size: 30,
                    weight: FontWeight.w800,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.accounts_totalBalanceSub,
                    style: TextStyle(fontSize: 11.5, color: Ember.muted),
                  ),
                  // The same sentence Home says from the other side, so the two
                  // figures read as two questions rather than one mistake.
                  if (app.totalCardsOwed > 0.005) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.accounts_cardsCountedHere(_amt(app, app.totalCardsOwed, app.settings.currency)),
                      key: const Key('totalCardsCounted'),
                      style: const TextStyle(fontSize: 11.5, color: Ember.faint),
                    ),
                  ],
                ] else if (app.countedCardCount == 0) ...[
                  // Nothing credit-like in the deck: the pair would read zero
                  // over a debit card holding money. The header answers with
                  // the balance those cards actually carry.
                  _cardFigure(
                    label: l10n.accounts_balance,
                    value: _amt(
                        app, app.totalCardsBalance, app.settings.currency),
                    color: Ember.text,
                    keyName: 'cardsBalanceFigure',
                  ),
                  const SizedBox(height: 2),
                  Text(
                    app.excludedBalanceCardNames.isEmpty
                        ? l10n.accounts_cardsBalanceCounted(
                            app.countedBalanceCardCount,
                            Numerals.count(app.countedBalanceCardCount))
                        : l10n.accounts_cardsBalanceExcluded(
                            Numerals.count(app.countedBalanceCardCount),
                            app.excludedBalanceCardNames.join('، '),
                          ),
                    key: const Key('cardsCountLine'),
                    style: TextStyle(fontSize: 11.5, color: Ember.muted),
                  ),
                ] else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _cardFigure(
                          label: l10n.accounts_cardsOwedLabel,
                          value: _amt(
                              app, app.totalCardsOwed, app.settings.currency),
                          color: Ember.danger,
                          keyName: 'cardsOwedFigure',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _cardFigure(
                          label: l10n.accounts_cardsAvailableLabel,
                          value: _amt(app, app.totalCardsAvailable,
                              app.settings.currency),
                          color: Ember.income,
                          keyName: 'cardsAvailableFigure',
                        ),
                      ),
                    ],
                  ),
                  // Both commitment lines run the full width under the pair:
                  // in half a column the English one wrapped, and a label that
                  // wraps reads as a different figure.
                  if (app.totalCardsCommitted > 0) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.creditCard_stillToBeBilledShort}: '
                      '${_amtBare(app, app.totalCardsCommitted, app.settings.currency)}',
                      key: const Key('cardsCommittedLine'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Ember.danger.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.creditCard_availableAfterInstalments}: '
                      '${_amtBare(app, app.totalCardsAvailable - app.totalCardsCommitted, app.settings.currency)}',
                      key: const Key('cardsAvailableAfterLine'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Ember.income.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    app.excludedCardNames.isEmpty
                        ? l10n.accounts_cardsCounted(app.countedCardCount,
                            Numerals.count(app.countedCardCount))
                        : l10n.accounts_cardsExcluded(
                            app.countedCardCount,
                            Numerals.count(app.countedCardCount),
                            app.excludedCardNames.join('، '),
                          ),
                    key: const Key('cardsCountLine'),
                    style: TextStyle(fontSize: 11.5, color: Ember.muted),
                  ),
                ],
                if (hasMultiCurrency) ...[
                  const SizedBox(height: 10),
                  _RatesBanner(app: app),
                ],
              ],
            ),
          ),

          // ── Pill Segmented Control (Accounts / Cards) ───────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: EmberSegmented(
              index: _tabIndex,
              onChanged: (val) => setState(() => _tabIndex = val),
              // The counts live in the header line, so the tabs are words.
              segments: [
                EmberSegment(l10n.accounts_tabAccounts, Ember.accent),
                EmberSegment(l10n.accounts_tabCards, Ember.accent),
              ],
            ),
          ),

          // ── Tab Content ─────────────────────────────────────────────
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _tabIndex == 0
                  ? (regularAccounts.isEmpty
                      ? EmptyState(
                          icon: Icons.account_balance_wallet_outlined,
                          message: l10n.accounts_noAccounts,
                          subMessage: l10n.accounts_tapPlusToAddYourFirst,
                        )
                      : ListView.builder(
                          key: const ValueKey('accounts_list'),
                          padding: EdgeInsets.fromLTRB(14, 4, 14,
                              NavMetrics.scrollBottomPadding(context)),
                          itemCount: regularAccounts.length,
                          itemBuilder: (_, i) =>
                              FadeSlideIn(index: i, child: _AccountCard(acc: regularAccounts[i])),
                        ))
                  : (cardAccounts.isEmpty
                      ? EmptyState(
                          icon: Icons.credit_card,
                          message: l10n.accounts_noCardsYet,
                          subMessage: l10n.accounts_tapToAddCard,
                        )
                      // The FAB lane is reserved inside the scroll view, as
                      // the accounts list does it, not outside it: a padding
                      // around the list shortens the viewport by the height of
                      // the FAB and leaves a band at the foot of the tab that
                      // the list can never paint into, whatever it holds.
                      : ListView(
                          key: const ValueKey('cards_list'),
                          padding: EdgeInsets.fromLTRB(14, 4, 14,
                              NavMetrics.scrollBottomPadding(context)),
                          children: [_CardDeck(cards: cardAccounts)],
                        )),
            ),
          ),
        ],
        ),
      ),
      floatingActionButtonLocation: NavAwareFabLocation(
        bottomOffset: NavMetrics.fabBottomOffset(context),
      ),
      floatingActionButton: ExpandableFab(
        label: l10n.home_add,
        color: tabOrange,
        items: [
          ExpandableFabItem(
            label: l10n.accounts_addAccount,
            icon: Icons.account_balance_wallet_rounded,
            color: tabOrange,
            onTap: () => AccountsScreen.openSheet(context, isCard: false),
          ),
          ExpandableFabItem(
            label: l10n.accounts_addCardBtn,
            icon: Icons.credit_card_rounded,
            color: tabOrange,
            onTap: () => AccountsScreen.openSheet(context, isCard: true),
          ),
        ],
      ),
    );
  }
}

// ── A small figure on a card's face ──────────────────────────────────────────
Widget _faceFigure({
  required String label,
  required String value,
  bool end = false,
}) {
  return Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: const TextStyle(
            color: Ember.muted,
            fontSize: 8.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1),
      ),
      const SizedBox(height: 2),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: end
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: EmberMoney(
          value,
          color: Ember.text,
          size: 12.5,
          weight: FontWeight.w800,
        ),
      ),
    ],
  );
}

// ── One of the two card figures ──────────────────────────────────────────────
Widget _cardFigure({
  required String label,
  required String value,
  required Color color,
  required String keyName,
  String? sub,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: color.withValues(alpha: 0.85)),
      ),
      const SizedBox(height: 2),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: EmberMoney(
          value,
          key: Key(keyName),
          color: color,
          size: 24,
          weight: FontWeight.w800,
        ),
      ),
      if (sub != null)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            sub,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: color.withValues(alpha: 0.75),
            ),
          ),
        ),
    ],
  );
}

// ── Rates status banner ───────────────────────────────────────────────────────
class _RatesBanner extends StatelessWidget {
  final AppProvider app;
  const _RatesBanner({required this.app});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    String label;
    Color bgColor;
    Color fgColor;
    IconData icon;

    if (app.ratesFetching && !app.ratesLoaded) {
      label = l10n.accounts_fetchingExchangeRates;
      bgColor = cs.surfaceContainerHigh;
      fgColor = Ember.muted;
      icon = Icons.sync_rounded;
    } else if (app.exchangeRates.isEmpty) {
      label = l10n.accounts_exchangeRatesUnavailable;
      bgColor = cs.errorContainer.withValues(alpha: 0.4);
      fgColor = cs.error;
      icon = Icons.wifi_off_rounded;
    } else {
      final lastFetched = app.ratesLastFetched;
      final timeStr = lastFetched != null
          ? AppDate('d MMM, h:mm a').format(lastFetched)
          : l10n.accounts_unknown;
      label = l10n.accounts_ratesUpdated(timeStr);
      bgColor = cs.surfaceContainerHigh;
      fgColor = cs.onSurface.withValues(alpha: 0.5);
      icon = Icons.currency_exchange_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Icon(icon, size: 13, color: fgColor),
        const SizedBox(width: 6),
        Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: fgColor))),
      ]),
    );
  }
}

// ── Account Card ──────────────────────────────────────────────────────────────
class _AccountCard extends StatelessWidget {
  final Account acc;
  const _AccountCard({required this.acc});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final color = Color(acc.colorValue);
    final showConverted = app.canShowConverted(acc);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Ember.lineStrong),
      ),
      child: InkWell(
        key: ValueKey('accountCard_${acc.id}'),
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => AccountDetailScreen(accountId: acc.id))),
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Ember.line)),
            ),
            child: Row(children: [
              AccountTypeIcon(type: acc.type, size: 28, color: color),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                      child: Text(
                          accountDisplayName(
                              acc,
                              context
                                  .read<AppProvider>()
                                  .accounts),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: color)),
                    ),
                    if (acc.excludeFromTotal) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: cs.errorContainer,
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(l10n.accounts_excluded,
                            style: TextStyle(
                                fontSize: 9,
                                color: cs.error,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ]),
                  // Type label row with optional gold badge
                  Row(children: [
                    Text(
                        _kindLabel(l10n, acc).toUpperCase(),
                        style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1,
                            color: color.withValues(alpha: 0.7))),
                    if (acc.isGold &&
                        acc.goldKarat != null &&
                        acc.goldGrams != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: kGoldColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${acc.goldKarat}k · ${acc.goldGrams!.toStringAsFixed(2)} g',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                    if (acc.isCreditLike && acc.dueDay != null) ...[
                      Builder(builder: (context) {
                        final now = DateTime.now();
                        int maxDays = DateTime(now.year, now.month + 1, 0).day;
                        int safeDay =
                            acc.dueDay! > maxDays ? maxDays : acc.dueDay!;
                        DateTime due = DateTime(now.year, now.month, safeDay);
                        if (due
                            .isBefore(DateTime(now.year, now.month, now.day))) {
                          int nm = now.month + 1, ny = now.year;
                          if (nm > 12) {
                            nm = 1;
                            ny++;
                          }
                          maxDays = DateTime(ny, nm + 1, 0).day;
                          safeDay =
                              acc.dueDay! > maxDays ? maxDays : acc.dueDay!;
                          due = DateTime(ny, nm, safeDay);
                        }
                        final diff = due
                            .difference(DateTime(now.year, now.month, now.day))
                            .inDays;
                        final isDueSoon = diff <= 5;

                        return Container(
                          margin: const EdgeInsetsDirectional.only(start: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isDueSoon
                                ? cs.errorContainer
                                : cs.primaryContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isDueSoon
                                ? (diff == 0
                                    ? l10n.recurring_dueToday
                                    : l10n.recurring_dueInDays(diff))
                                : l10n.accounts_dueOnDay(Numerals.count(acc.dueDay!)),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: isDueSoon ? cs.error : cs.primary,
                            ),
                          ),
                        );
                      }),
                    ],
                  ]),
                ],
              )),
            ]),
          ),
          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: acc.isGold
                ? _goldStatsRow(context, app, cs, color, showConverted)
                : _regularStatsRow(context, app, cs, color, showConverted),
          ),
        ]),
      ),
    );
  }

  /// What is in the account, and under it what the month did to it. The row is
  /// read for the balance first - an accounts list that cannot say what is in
  /// CIB is not a list of accounts - and the month's movement is the second
  /// line, where it adds to the figure instead of replacing it. A month that
  /// did nothing says nothing: one short sentence repeated down the list is
  /// noise, not information.
  Widget _regularStatsRow(BuildContext context, AppProvider app, ColorScheme cs,
      Color color, bool showConverted) {
    final l10n = AppLocalizations.of(context)!;
    final hide = app.settings.hideBalance;
    final balance =
        acc.type == 'bank' ? app.getBankTotalBalance(acc.id) : acc.balance;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);
    double sum(String type) => app
        .getAccountTransactions(acc.id)
        .where((t) =>
            t.type == type &&
            !t.date.isBefore(start) &&
            t.date.isBefore(end) &&
            !app.isExcludedFromReporting(t))
        .fold(0.0, (s, t) => s + app.txShareForAccount(t, acc.id));

    final net = sum('income') - sum('expense');
    final moved = net.abs() >= 0.005;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              l10n.accounts_balance,
              style: const TextStyle(fontSize: 11, color: Ember.muted),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              hide
                  ? const Text(
                      '• • •',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: Ember.text),
                    )
                  : EmberMoney(
                      formatAmount(balance, acc.currency),
                      size: 17,
                      color: Ember.text,
                      weight: FontWeight.w900,
                    ),
              if (moved)
                Text(
                  '${l10n.accounts_movedThisMonth}  '
                  '${hide ? '• • •' : signedAmount(net.abs(), acc.currency, net > 0 ? '+' : '-')}',
                  key: const Key('accountMonthMove'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: net > 0 ? kSuccessColor : kDangerColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _goldStatsRow(BuildContext context, AppProvider app, ColorScheme cs,
      Color color, bool showConverted) {
    final l10n = AppLocalizations.of(context)!;
    final karat = acc.goldKarat ?? 24;
    final grams = acc.goldGrams ?? 0;
    final pricePerGram = grams > 0 && acc.balance > 0
        ? acc.balance / grams
        : app.goldPricePerGram(acc.currency) != null
            ? (app.goldPricePerGram(acc.currency)! * karat / 24)
            : null;

    return Row(children: [
      _Stat(
        label: l10n.accounts_value,
        value: _amt(app, acc.balance, acc.currency),
        subValue: showConverted && !app.settings.hideBalance
            ? '≈ ${formatAmount(app.convertToMain(acc.balance, acc.currency), app.settings.currency)}'
            : null,
        subIsMoney: true,
        color: color,
      ),
      _Divider(),
      _Stat(
        label: l10n.accounts_karat,
        value: '${karat}k',
        subValue: l10n.accounts_pure(Numerals.percent(karat / 24 * 100, decimals: 1)),
        color: kGoldColor,
      ),
      _Divider(),
      _Stat(
        label: l10n.accounts_weightLabel,
        value: '${grams.toStringAsFixed(2)} g',
        color: color,
      ),
      _Divider(),
      _Stat(
        label: l10n.accounts_perGram,
        value: pricePerGram != null
            ? _amt(app, pricePerGram, acc.currency)
            : '—',
        color: cs.secondary,
      ),
    ]);
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final String? subValue;

  /// The sub-line is a figure about money, so it draws like one. A pure
  /// count or a percentage passes false and keeps the plain treatment.
  final bool subIsMoney;
  final Color color;
  const _Stat(
      {required this.label,
      required this.value,
      this.subValue,
      this.subIsMoney = false,
      required this.color});
  @override
  Widget build(BuildContext context) => Expanded(
          child: Column(children: [
        Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Ember.muted,
                letterSpacing: 0.1)),
        const SizedBox(height: 2),
        EmberMoney(value,
            size: 11, weight: FontWeight.w700, color: color),
        if (subValue != null)
          subIsMoney
              ? EmberMoney(subValue!,
                  size: 9, weight: FontWeight.w500, color: Ember.faint)
              : Text(subValue!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: Ember.faint,
              )),
      ]));
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
      height: 28,
      width: 1,
      color: Ember.line);
}

// ── Account Sheet ─────────────────────────────────────────────────────────────
// _kTypeOptions removed, initialized in build method instead

// Supported gold karats
const _kKarats = [24, 22, 21, 18, 14, 10, 9];

IconData _typeIcon(String type) {
  switch (type) {
    case 'cash':
      return Icons.payments_outlined;
    case 'savings':
      return Icons.savings_outlined;
    case 'credit':
      return Icons.credit_card_outlined;
    case 'wallet':
      return Icons.account_balance_wallet_outlined;
    case 'gold':
      return Icons.diamond_outlined;
    case 'paylater':
      return Icons.shopping_bag_outlined;
    default:
      return Icons.account_balance_outlined;
  }
}

const List<int> _kColors = [
  0xFF6750A4,
  0xFF7D5260,
  kAssetsColorValue,
  kSuccessColorValue,
  kWarningColorValue,
  kCertificateColorValue,
  kDangerColorValue,
  0xFF37474F,
  0xFF0077B6,
  0xFF9C27B0,
  0xFF00BFA5,
  0xFFF9A825,
  0xFF6D4C41,
  0xFF283593,
  0xFFAD1457,
  0xFF558B2F,
  0xFF00838F,
  0xFFBF360C,
  0xFF4527A0,
  0xFF1B5E20,
  0xFF880E4F,
  0xFF33691E,
  0xFF004D40,
  0xFFB71C1C,
];

class _AccountSheet extends StatefulWidget {
  final Account? existing;
  const _AccountSheet({this.existing});
  @override
  State<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<_AccountSheet> {
  final _nameCtrl = TextEditingController();
  final _balCtrl = TextEditingController();
  final _gramsCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _yieldCtrl = TextEditingController();
  final _limitCtrl = TextEditingController();
  final _stmtDayCtrl = TextEditingController();
  final _dueDayCtrl = TextEditingController();
  DateTime? _lockUntil;

  late String _type;
  String _currency = 'EGP';
  int _color = 0xFF6750A4;
  bool _excludeFromTotal = false;
  bool _setAside = false;
  bool _setAsideTouched = false;
  int _goldKarat = 24;

  // Linked card for new bank accounts.
  bool _hasLinkedCard = false;
  String _linkedCardType = 'debit';
  final _linkedCardNumberCtrl = TextEditingController();
  final _linkedCardExpiryCtrl = TextEditingController();

  bool _submitted = false;

  bool get isEdit => widget.existing != null;
  bool get isGold => _type == 'gold';

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    _currency = app.settings.currency;
    _type = widget.existing?.type ?? 'bank';

    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _type = e.type;
      _currency = e.currency;
      _color = e.colorValue;
      _excludeFromTotal = e.excludeFromTotal;
      _setAside = e.setAside;
      if (e.isGold) {
        _goldKarat = e.goldKarat ?? 24;
        _gramsCtrl.text = e.goldGrams?.toStringAsFixed(2) ?? '';
      } else if (e.isCreditLike && e.balance < 0) {
        _balCtrl.text = (-e.balance).toStringAsFixed(2);
      } else {
        _balCtrl.text = e.balance.toStringAsFixed(2);
      }
      _phoneCtrl.text = e.walletPhone ?? '';
      _targetCtrl.text = e.savingsTarget?.toStringAsFixed(2) ?? '';
      _yieldCtrl.text = e.savingsYield?.toString() ?? '';
      _limitCtrl.text = e.creditLimit?.toStringAsFixed(2) ?? '';
      _stmtDayCtrl.text = e.statementDay?.toString() ?? '';
      _dueDayCtrl.text = e.dueDay?.toString() ?? '';
      if (e.savingsLockUntil != null) {
        _lockUntil = DateTime.tryParse(e.savingsLockUntil!);
      }
    } else {
      _type = 'bank';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balCtrl.dispose();
    _gramsCtrl.dispose();
    _phoneCtrl.dispose();
    _targetCtrl.dispose();
    _yieldCtrl.dispose();
    _limitCtrl.dispose();
    _stmtDayCtrl.dispose();
    _dueDayCtrl.dispose();
    _linkedCardNumberCtrl.dispose();
    _linkedCardExpiryCtrl.dispose();
    super.dispose();
  }

  /// The chosen currency in one line: its symbol once, and its name only when
  /// the name is in the screen's own language. The row used to print the code
  /// twice and an English name on an Arabic sheet.
  String _currencyLabel(AppLocalizations l10n) {
    final info = currencyInfo(_currency);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final name = info.displayName(arabic: arabic);
    final latinNameOnArabic = arabic && !info.name.startsWith(RegExp(r'[\u0600-\u06FF]'));
    if (latinNameOnArabic) return info.symbol;
    return '${info.symbol}  —  $name';
  }

  /// Live-preview the gold value in the selected currency.
  double? _previewGoldValue(AppProvider app) {
    final grams = parseAmountText(_gramsCtrl.text);
    if (grams == null || grams <= 0) return null;
    return app.computeGoldValue(
      grams: grams,
      karat: _goldKarat,
      currency: _currency,
    );
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final l10n = AppLocalizations.of(context)!;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final app = context.read<AppProvider>();

    if (isGold) {
      final grams = parseAmountText(_gramsCtrl.text);
      if (grams == null || grams <= 0) return;

      // Guard: gold price must be available before saving.
      final computedBalance = app.computeGoldValue(
        grams: grams,
        karat: _goldKarat,
        currency: _currency,
      );
      if (computedBalance == null) {
        if (mounted) {
          showAppSnackbar(context, l10n.accounts_goldPriceNotYetLoade);
        }
        return;
      }

      if (isEdit) {
        await app.updateAccount(widget.existing!.copyWith(
          name: name,
          type: _type,
          currency: _currency,
          balance: computedBalance,
          colorValue: _color,
          excludeFromTotal: _excludeFromTotal,
          setAside: _setAside,
          goldKarat: _goldKarat,
          goldGrams: grams,
        ));
      } else {
        await app.addAccount(Account(
          id: app.newId(),
          name: name,
          type: _type,
          currency: _currency,
          balance: computedBalance,
          colorValue: _color,
          excludeFromTotal: _excludeFromTotal,
          setAside: _setAside,
          goldKarat: _goldKarat,
          goldGrams: grams,
        ));
      }
    } else {
      final rawAmount = parseAmountText(_balCtrl.text);
      // Paylater balance is entered as the amount currently owed and stored
      // negative, mirroring credit cards, so limit/utilization math works.
      final balance = _type == 'paylater'
          ? -((rawAmount ?? (isEdit ? widget.existing!.balance.abs() : 0.0))
              .abs())
          : rawAmount ?? (isEdit ? widget.existing!.balance : 0.0);

      // Validate the linked credit card's days up front so a bad value
      // never leaves the bank created without its card.
      if (_type == 'bank' &&
          !isEdit &&
          _hasLinkedCard &&
          _linkedCardType == 'credit') {
        final stmtTxt = _stmtDayCtrl.text.trim();
        if (stmtTxt.isNotEmpty) {
          final d = int.tryParse(stmtTxt);
          if (d == null || d < 1 || d > 31) {
            showAppSnackbar(context, l10n.common_invalid);
            return;
          }
        }
        final dueTxt = _dueDayCtrl.text.trim();
        if (dueTxt.isNotEmpty) {
          final d = int.tryParse(dueTxt);
          if (d == null || d < 1 || d > 31) {
            showAppSnackbar(context, l10n.common_invalid);
            return;
          }
        }
      }

      int? stmtDay;
      int? dueDay;
      if (_type == 'paylater') {
        final stmtTxt = _stmtDayCtrl.text.trim();
        if (stmtTxt.isNotEmpty) {
          stmtDay = int.tryParse(stmtTxt);
          if (stmtDay == null || stmtDay < 1 || stmtDay > 31) {
            showAppSnackbar(context, l10n.common_invalid);
            return;
          }
        }
        final dueTxt = _dueDayCtrl.text.trim();
        if (dueTxt.isNotEmpty) {
          dueDay = int.tryParse(dueTxt);
          if (dueDay == null || dueDay < 1 || dueDay > 31) {
            showAppSnackbar(context, l10n.common_invalid);
            return;
          }
        }
      }

      final walletPhone = _type == 'wallet' && _phoneCtrl.text.trim().isNotEmpty
          ? _phoneCtrl.text.trim()
          : null;
      final savingsTarget =
          _type == 'savings' ? parseAmountText(_targetCtrl.text) : null;
      final savingsYield =
          _type == 'savings' ? parseAmountText(_yieldCtrl.text) : null;
      final lockUntil = _type == 'savings' ? _lockUntil : null;

      if (isEdit) {
        await app.updateAccount(widget.existing!.copyWith(
          name: name,
          type: _type,
          currency: _currency,
          balance: balance,
          colorValue: _color,
          excludeFromTotal: _excludeFromTotal,
          setAside: _setAside,
          excludeFromBankTotal: widget.existing!.excludeFromBankTotal,
          dontLinkToCard: widget.existing!.dontLinkToCard,
          clearGold: true,
          clearCredit: _type != 'paylater',
          creditLimit:
              _type == 'paylater' ? parseAmountText(_limitCtrl.text) : null,
          statementDay: stmtDay,
          dueDay: dueDay,
          walletPhone: walletPhone,
          clearWalletPhone: walletPhone == null,
          savingsTarget: savingsTarget,
          savingsYield: savingsYield,
          savingsLockUntil: lockUntil?.toIso8601String(),
          clearSavings: _type != 'savings',
        ));
      } else {
        final newAccId = app.newId();
        await app.addAccount(Account(
          id: newAccId,
          name: name,
          type: _type,
          currency: _currency,
          balance: balance,
          colorValue: _color,
          excludeFromTotal: _excludeFromTotal,
          setAside: _setAside,
          creditLimit:
              _type == 'paylater' ? parseAmountText(_limitCtrl.text) : null,
          statementDay: stmtDay,
          dueDay: dueDay,
          walletPhone: walletPhone,
          savingsTarget: savingsTarget,
          savingsYield: savingsYield,
          savingsLockUntil: lockUntil?.toIso8601String(),
        ));

        // Bank + linked card: create the card alongside the bank.
        if (_type == 'bank' && _hasLinkedCard) {
          final cardNumber = _linkedCardNumberCtrl.text.trim();
          final cardExpiry = _linkedCardExpiryCtrl.text.trim();
          int? cardStmtDay;
          int? cardDueDay;
          if (_linkedCardType == 'credit') {
            cardStmtDay = int.tryParse(_stmtDayCtrl.text.trim());
            cardDueDay = int.tryParse(_dueDayCtrl.text.trim());
          }
          await app.addAccount(Account(
            id: app.newId(),
            name:
                '$name ${_linkedCardType == 'credit' ? l10n.accounts_creditCard : l10n.accounts_debitCard}',
            type: _linkedCardType,
            balance: 0,
            currency: _currency,
            colorValue: _color,
            cardNumberLast4: cardNumber.isEmpty ? null : cardNumber,
            cardExpiry: cardExpiry.isEmpty ? null : cardExpiry,
            creditLimit: _linkedCardType == 'credit'
                ? parseAmountText(_limitCtrl.text)
                : null,
            statementDay: cardStmtDay,
            dueDay: cardDueDay,
            linkedAccountId: newAccId,
          ));
        }
      }
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Watch so live gold preview rebuilds when rates arrive.
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final preview = isGold ? _previewGoldValue(app) : null;

    final typeOptions = [
      ['cash', l10n.accounts_cash],
      ['bank', l10n.accounts_bank],
      ['wallet', l10n.accounts_eWallet],
      ['savings', l10n.accounts_savings],
      // Paylater and gold are legacy types: existing accounts keep their
      // option so they stay editable, but new ones live under Cards / are
      // no longer creatable.
      if (_type == 'paylater') ['paylater', l10n.accounts_paylater],
      if (_type == 'gold') ['gold', l10n.accounts_gold],
    ];

    return SheetShell(
      maxHeightFactor: 0.85,
      children: [
        Text(isEdit ? l10n.accounts_editAccount : l10n.accounts_addAccount,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),

        // ── Kind ────────────────────────────────────────────────────
        // The kind is the first decision, because it is the one that decides
        // which fields the rest of the sheet asks for. It used to sit under
        // the name, so the form asked what to call the account before it
        // asked what the account is.
        Text(l10n.accounts_accountType,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(letterSpacing: 1)),
        const SizedBox(height: 8),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: typeOptions.map((opt) {
              final val = opt[0];
              final lbl = opt[1];
              final sel = _type == val;
              return GestureDetector(
                onTap: () => setState(() {
                  _type = val;
                  if (!_setAsideTouched) _setAside = val == 'savings';
                  // When switching to gold, default currency to main currency.
                  if (val == 'gold') {
                    _currency = app.settings.currency;
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: sel
                        ? (val == 'gold' ? kGoldColor : cs.primary)
                        : cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(_typeIcon(val),
                        size: 16, color: sel ? Colors.white : cs.onSurface),
                    const SizedBox(width: 6),
                    Text(lbl,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: sel ? Colors.white : cs.onSurface)),
                  ]),
                ),
              );
            }).toList()),
        const SizedBox(height: 14),

        // ── Name ────────────────────────────────────────────────────
        TextField(
          textInputAction: TextInputAction.next,
          controller: _nameCtrl,
          decoration: InputDecoration(
            labelText: l10n.accounts_accountName,
            errorText: _submitted && _nameCtrl.text.trim().isEmpty
                ? l10n.error_required
                : null,
          ),
        ),
        const SizedBox(height: 14),

        // ── Currency picker ─────────────────────────────────────────
        Text(l10n.accounts_currency,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(letterSpacing: 1)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final picked =
                await showCurrencyPicker(context, current: _currency);
            if (picked != null) setState(() => _currency = picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.primary.withValues(alpha: 0.5)),
            ),
            child: Row(children: [
              Icon(Icons.monetization_on_outlined, size: 18, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(
                      _currencyLabel(l10n),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14))),
              const Icon(Icons.arrow_drop_down_rounded),
            ]),
          ),
        ),
        const SizedBox(height: 14),

        // ── Gold-specific fields ────────────────────────────────────
        if (isGold) ...[
          // Karat selector
          Text(l10n.accounts_goldPurityKarat,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(letterSpacing: 1)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _kKarats.map((k) {
              final sel = _goldKarat == k;
              return GestureDetector(
                onTap: () => setState(() => _goldKarat = k),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: sel ? kGoldColor : kGoldColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color:
                          sel ? kGoldColor : kGoldColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('${k}k',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: sel ? Colors.white : kGoldColor)),
                    Text(Numerals.percent((k / 24 * 100), decimals: 0),
                        style: TextStyle(
                            fontSize: 9,
                            color: sel
                                ? Colors.white.withValues(alpha: 0.8)
                                : kGoldColor.withValues(alpha: 0.7))),
                  ]),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Weight field
          Text(l10n.accounts_weight,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(letterSpacing: 1)),
          const SizedBox(height: 8),
          TextField(
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            controller: _gramsCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [ThousandsFormatter()],
            decoration: InputDecoration(
              labelText: l10n.accounts_weightInGrams,
              prefixIcon: const Icon(Icons.scale_outlined),
              suffixText: 'g',
              errorText:
                  _submitted && (parseAmountText(_gramsCtrl.text) ?? 0) <= 0
                      ? l10n.error_required
                      : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),

          // Live value preview card
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: app.goldRatesAvailable
                ? _GoldPreviewCard(
                    key: ValueKey(preview?.toStringAsFixed(0) ?? 'no'),
                    preview: preview,
                    currency: _currency,
                    karat: _goldKarat,
                    grams: parseAmountText(_gramsCtrl.text),
                    app: app,
                  )
                : _GoldRatesUnavailableBanner(
                    key: ValueKey(app.ratesFetching),
                    fetching: app.ratesFetching,
                  ),
          ),
          const SizedBox(height: 14),
        ] else ...[
          // ── Regular balance field ─────────────────────────────────
          TextField(
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            controller: _balCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [ThousandsFormatter()],
            decoration: InputDecoration(
                labelText: _type == 'paylater'
                    ? l10n.accounts_currentlyOwedOptional
                    : (isEdit
                        ? l10n.accounts_balance
                        : l10n.accounts_initialBalance),
                prefixText: '${currencyInfo(_currency).symbol} '),
          ),
        ],
        if (_type != 'gold') const SizedBox(height: 6),

        // ── Bank: linked card (new accounts only) ──────────────────
        if (_type == 'bank' && !isEdit) ...[
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.accounts_linkedCard,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(l10n.accounts_linkedCardSub,
                style: TextStyle(
                    fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5))),
            value: _hasLinkedCard,
            onChanged: (v) => setState(() => _hasLinkedCard = v),
          ),
          if (_hasLinkedCard) ...[
            Row(children: [
              Expanded(
                child: ChoiceChip(
                  label: Text(l10n.accounts_debitCard),
                  selected: _linkedCardType == 'debit',
                  onSelected: (_) => setState(() => _linkedCardType = 'debit'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Text(l10n.accounts_creditCard),
                  selected: _linkedCardType == 'credit',
                  onSelected: (_) => setState(() => _linkedCardType = 'credit'),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _linkedCardNumberCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: l10n.accounts_last4Digits(Numerals.count(4)),
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _linkedCardExpiryCtrl,
                  keyboardType: TextInputType.datetime,
                  decoration: InputDecoration(
                    labelText: l10n.accounts_expiryDate,
                  ),
                ),
              ),
            ]),
            if (_linkedCardType == 'credit') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _limitCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: const [ThousandsFormatter()],
                decoration: InputDecoration(
                  labelText: l10n.accounts_creditLimitOptional,
                  prefixText: '${currencyInfo(_currency).symbol} ',
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _stmtDayCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.accounts_statementDayOptional,
                      hintText: l10n.accounts_statementDayExample(Numerals.count(20)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _dueDayCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.accounts_dueDayOptional,
                      hintText: l10n.accounts_dueDayExample(Numerals.count(10)),
                    ),
                  ),
                ),
              ]),
            ],
            const SizedBox(height: 6),
          ],
        ],

        // ── Wallet phone ────────────────────────────────────────────
        if (_type == 'wallet') ...[
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.accounts_walletPhoneOptional,
              prefixIcon: const Icon(Icons.phone_iphone_rounded),
            ),
          ),
          const SizedBox(height: 6),
        ],

        // ── Savings parameters ──────────────────────────────────────
        if (_type == 'savings') ...[
          TextField(
            controller: _targetCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [ThousandsFormatter()],
            decoration: InputDecoration(
              labelText: l10n.accounts_savingsTargetOptional,
              prefixText: '${currencyInfo(_currency).symbol} ',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _yieldCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [ThousandsFormatter()],
            decoration: InputDecoration(
              labelText: l10n.accounts_savingsYieldOptional,
              suffixText: '%',
            ),
          ),
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lock_clock_outlined),
            title: Text(
              _lockUntil != null
                  ? l10n.accounts_savingsLockedUntil(
                      AppDate('d MMM yyyy').format(_lockUntil!))
                  : l10n.accounts_savingsLockUntilOptional,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            trailing: _lockUntil != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _lockUntil = null),
                  )
                : null,
            onTap: () async {
              final p = await showDatePicker(
                context: context,
                initialDate:
                    _lockUntil ?? DateTime.now().add(const Duration(days: 365)),
                firstDate: DateTime.now(),
                lastDate: DateTime(2140),
              );
              if (p != null) setState(() => _lockUntil = p);
            },
          )),
          const SizedBox(height: 6),
        ],

        // ── Paylater (BNPL) parameters ──────────────────────────────
        if (_type == 'paylater') ...[
          TextField(
            controller: _limitCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [ThousandsFormatter()],
            decoration: InputDecoration(
              labelText: l10n.accounts_creditLimitOptional,
              prefixText: '${currencyInfo(_currency).symbol} ',
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _stmtDayCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.accounts_statementDayOptional,
                  hintText: l10n.accounts_statementDayExample(Numerals.count(20)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _dueDayCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.accounts_dueDayOptional,
                  hintText: l10n.accounts_dueDayExample(Numerals.count(10)),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 6),
        ],

        // ── Exclude from total ──────────────────────────────────────
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.accounts_excludeFromTotalBala,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          subtitle: Text(l10n.accounts_wontCountTowardYourHome,
              style: TextStyle(
                  fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5))),
          value: _excludeFromTotal,
          onChanged: (v) => setState(() => _excludeFromTotal = v),
        ),
        // Putting money aside is what a savings account is for; on a wallet
        // or a cash box it is a switch with nothing behind it. An account that
        // already has it keeps the switch, so it can still be turned off.
        if (_type == 'savings' || _setAside)
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.accounts_setAside,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(l10n.accounts_setAsideHint,
                style: TextStyle(
                    fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5))),
            value: _setAside,
            onChanged: (v) => setState(() {
              _setAside = v;
              _setAsideTouched = true;
            }),
          ),
        const SizedBox(height: 14),

        // ── Color picker ────────────────────────────────────────────
        Text(l10n.accounts_color,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(letterSpacing: 1)),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _kColors.map((c) {
                final sel = _color == c;
                return GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 36,
                    height: 36,
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: sel
                          ? Border.all(color: cs.onSurface, width: 2)
                          : null,
                      boxShadow: sel
                          ? [
                              BoxShadow(
                                  color: Color(c).withValues(alpha: 0.4),
                                  blurRadius: 8)
                            ]
                          : [],
                    ),
                    child: sel
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
      // Pinned, not scrolled: with the keyboard up the form scrolls under this
      // bar, and the last field can never end up behind the Save button.
      pinnedBottom: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(children: [
          Expanded(
              child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Ember.muted,
              side: const BorderSide(color: Ember.lineStrong),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.shared_widgets_cancel),
          )),
          const SizedBox(width: 12),
          Expanded(
              child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Ember.saveExpense,
              foregroundColor: Ember.saveText,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              AppHaptics.tap(context, HapticStrength.light);
              _submit();
            },
            child: Text(
                isEdit ? l10n.accounts_saveChanges : l10n.settings_save,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          )),
        ]),
      ),
    );
  }
}

// ── Real World Card UI ────────────────────────────────────────────────────────
class _CardSheet extends StatefulWidget {
  final Account? existing;
  final bool isCard;
  const _CardSheet({this.existing, this.isCard = false});
  @override
  State<_CardSheet> createState() => _CardSheetState();
}

class _CardSheetState extends State<_CardSheet> {
  final _nameCtrl = TextEditingController();
  final _balCtrl = TextEditingController();

  // Card specific
  final _creditLimitCtrl = TextEditingController();
  final _statementDayCtrl = TextEditingController();
  final _dueDayCtrl = TextEditingController();
  final _minPaymentAmountCtrl = TextEditingController();
  final _cardHolderNameCtrl = TextEditingController();
  final _cardNumberLast4Ctrl = TextEditingController();
  final _cardExpiryCtrl = TextEditingController();
  String? _linkedAccountId;

  late String _type;
  String _currency = 'EGP';
  int _color = 0xFF6750A4;
  bool _excludeFromTotal = false;

  // Reminders
  bool _creditReminderEnabled = false;
  bool _creditEarlyReminderEnabled = false;
  TimeOfDay _creditReminderTime = const TimeOfDay(hour: 9, minute: 0);

  bool _submitted = false;

  bool get isEdit => widget.existing != null;
  bool get isCredit => _type == 'credit';
  bool get isDebit => _type == 'debit';
  bool get isPrepaid => _type == 'prepaid';
  bool get isPaylater => _type == 'paylater';
  bool get isCreditLike => isCredit || isPaylater;
  bool get isCard => widget.isCard;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    _currency = app.settings.currency;
    _type = widget.existing?.type ?? 'credit';

    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _type = e.type;
      _currency = e.currency;
      _color = e.colorValue;
      _excludeFromTotal = e.excludeFromTotal;
      _balCtrl.text = (e.isCreditLike && e.balance < 0)
          ? (-e.balance).toStringAsFixed(2)
          : e.balance.toStringAsFixed(2);
      _cardHolderNameCtrl.text = e.cardHolderName ?? '';
      _cardNumberLast4Ctrl.text = e.cardNumberLast4 ?? '';
      _cardExpiryCtrl.text = e.cardExpiry ?? '';
      _linkedAccountId = e.linkedAccountId;
      if (e.isCreditLike) {
        _creditLimitCtrl.text = e.creditLimit?.toString() ?? '';
        _statementDayCtrl.text = e.statementDay?.toString() ?? '';
        _dueDayCtrl.text = e.dueDay?.toString() ?? '';
        _minPaymentAmountCtrl.text = e.minPaymentAmount?.toString() ?? '';
        _creditReminderEnabled = e.creditReminderEnabled;
        _creditEarlyReminderEnabled = e.creditEarlyReminderEnabled;
        final parts = e.creditReminderTime.split(':');
        if (parts.length == 2) {
          _creditReminderTime = TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 9,
            minute: int.tryParse(parts[1]) ?? 0,
          );
        }
      }
    } else {
      _type = 'credit';
      _linkedAccountId = null;
    }
    // (Live preview now updated via ValueListenableBuilder)
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balCtrl.dispose();
    _creditLimitCtrl.dispose();
    _statementDayCtrl.dispose();
    _dueDayCtrl.dispose();
    _minPaymentAmountCtrl.dispose();
    _cardHolderNameCtrl.dispose();
    _cardNumberLast4Ctrl.dispose();
    _cardExpiryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _creditReminderTime,
    );
    if (picked != null) setState(() => _creditReminderTime = picked);
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final l10n = AppLocalizations.of(context)!;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final app = context.read<AppProvider>();

    if (isDebit && _linkedAccountId == null) {
      showAppSnackbar(context, l10n.accounts_selectLinkedBank);
      return;
    }

    final rawAmount = parseAmountText(_balCtrl.text);
    final double balance;
    if (isDebit) {
      balance = isEdit ? widget.existing!.balance : 0.0;
    } else if (isCreditLike) {
      final owed = rawAmount?.abs() ??
          (isEdit
              ? (widget.existing!.balance < 0 ? -widget.existing!.balance : 0.0)
              : 0.0);
      balance = owed > 0 ? -owed : 0.0;
    } else {
      balance = rawAmount ?? (isEdit ? widget.existing!.balance : 0.0);
    }
    double? creditLimit;
    int? dueDay;
    int? statementDay;
    double? minPaymentAmount;
    final cardHolderName = _cardHolderNameCtrl.text.trim();
    final cardNumberLast4 = _cardNumberLast4Ctrl.text.trim();
    final cardExpiry = _cardExpiryCtrl.text.trim();
    final linkedAccountId = isPrepaid ? null : _linkedAccountId;
    if (isCreditLike) {
      creditLimit = parseAmountText(_creditLimitCtrl.text);
      final dueTxt = _dueDayCtrl.text.trim();
      if (dueTxt.isNotEmpty) {
        dueDay = int.tryParse(dueTxt);
        if (dueDay == null || dueDay < 1 || dueDay > 31) {
          showAppSnackbar(context, l10n.common_invalid);
          return;
        }
      }
      final stmtTxt = _statementDayCtrl.text.trim();
      if (stmtTxt.isNotEmpty) {
        statementDay = int.tryParse(stmtTxt);
        if (statementDay == null || statementDay < 1 || statementDay > 31) {
          showAppSnackbar(context, l10n.common_invalid);
          return;
        }
      }
      if (isCredit) {
        minPaymentAmount = parseAmountText(_minPaymentAmountCtrl.text);
      }
    }

    final reminderTimeStr =
        '${_creditReminderTime.hour.toString().padLeft(2, '0')}:${_creditReminderTime.minute.toString().padLeft(2, '0')}';

    if (isEdit) {
      await app.updateAccount(widget.existing!.copyWith(
        name: name,
        type: _type,
        currency: _currency,
        balance: balance,
        colorValue: _color,
        excludeFromTotal: _excludeFromTotal,
        excludeFromBankTotal: widget.existing!.excludeFromBankTotal,
        dontLinkToCard: widget.existing!.dontLinkToCard,
        cardHolderName: cardHolderName,
        cardNumberLast4: cardNumberLast4,
        cardExpiry: cardExpiry,
        creditLimit: creditLimit,
        statementDay: statementDay,
        dueDay: dueDay,
        minPaymentAmount: minPaymentAmount,
        creditReminderEnabled: _creditReminderEnabled,
        creditEarlyReminderEnabled: _creditEarlyReminderEnabled,
        creditReminderTime: reminderTimeStr,
        linkedAccountId: linkedAccountId,
        clearLinkedAccount: linkedAccountId == null,
        clearGold: true,
        clearCredit: !isCreditLike,
      ));
    } else {
      await app.addAccount(Account(
        id: app.newId(),
        name: name,
        type: _type,
        currency: _currency,
        balance: balance,
        colorValue: _color,
        excludeFromTotal: _excludeFromTotal,
        excludeFromBankTotal: false,
        cardHolderName: cardHolderName,
        cardNumberLast4: cardNumberLast4,
        cardExpiry: cardExpiry,
        creditLimit: creditLimit,
        linkedAccountId: linkedAccountId,
        statementDay: statementDay,
        dueDay: dueDay,
        minPaymentAmount: minPaymentAmount,
        creditReminderEnabled: _creditReminderEnabled,
        creditEarlyReminderEnabled: _creditEarlyReminderEnabled,
        creditReminderTime: reminderTimeStr,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    // The four kinds as plain words, so a person choosing for a bank card is
    // picking debit or credit and not decoding two card names that both say
    // "card". Pay later is named as the thing it is: paying in instalments,
    // which is what a Valu card does.
    final typeOptions = [
      ['debit', l10n.card_kindDebit],
      ['credit', l10n.card_kindCredit],
      ['prepaid', l10n.card_kindPrepaid],
      ['paylater', l10n.card_kindPaylater],
    ];

    return SheetShell(
      maxHeightFactor: 0.85,
      children: [
        Text(isEdit ? l10n.accounts_editCard : l10n.accounts_addCardBtn,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),

        TextField(
          textInputAction: TextInputAction.next,
          controller: _nameCtrl,
          decoration: InputDecoration(
            labelText: l10n.accounts_cardNameHint,
            prefixIcon: const Icon(Icons.label_outline),
            errorText: _submitted && _nameCtrl.text.trim().isEmpty
                ? l10n.error_required
                : null,
          ),
        ),
        const SizedBox(height: 14),

        // ── Type cards ──────────────────────────────────────────────
        Text(l10n.accounts_accountType,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(letterSpacing: 1)),
        const SizedBox(height: 8),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: typeOptions.map((opt) {
              final val = opt[0];
              final lbl = opt[1];
              final sel = _type == val;
              return GestureDetector(
                onTap: () => setState(() {
                  _type = val;
                  // When switching to gold, default currency to main currency.
                  if (val == 'gold') {
                    _currency = app.settings.currency;
                  } else if (val == 'debit' && _linkedAccountId == null) {
                    final banks =
                        app.accounts.where((a) => a.type == 'bank').toList();
                    if (banks.isNotEmpty) {
                      _linkedAccountId = banks.first.id;
                    }
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: sel
                        ? (val == 'gold' ? kGoldColor : cs.primary)
                        : cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(_typeIcon(val),
                        size: 16, color: sel ? Colors.white : cs.onSurface),
                    const SizedBox(width: 6),
                    Text(lbl,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: sel ? Colors.white : cs.onSurface)),
                  ]),
                ),
              );
            }).toList()),
        const SizedBox(height: 14),

        // ── Currency picker ─────────────────────────────────────────
        Text(l10n.accounts_currency,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(letterSpacing: 1)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final picked =
                await showCurrencyPicker(context, current: _currency);
            if (picked != null) setState(() => _currency = picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.primary.withValues(alpha: 0.5)),
            ),
            child: Row(children: [
              Icon(Icons.monetization_on_outlined, size: 18, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(
                      '$_currency  ${currencyInfo(_currency).symbol}  —  ${currencyInfo(_currency).name}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14))),
              const Icon(Icons.arrow_drop_down_rounded),
            ]),
          ),
        ),
        const SizedBox(height: 14),

        // ── Card-specific fields ────────────────────────────────────
        if (isDebit) ...[
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 20, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.accounts_debitSharesBalance,
                    style: TextStyle(fontSize: 13, color: cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          // ── Regular balance field ─────────────────────────────────
          TextField(
            textInputAction: TextInputAction.next,
            controller: _balCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [ThousandsFormatter()],
            decoration: InputDecoration(
                labelText: isCredit
                    ? (isEdit
                        ? l10n.accounts_amountCurrentlyOwed
                        : l10n.accounts_initialAmountOwed)
                    : (isEdit
                        ? l10n.accounts_balance
                        : l10n.accounts_initialBalance),
                helperText: isCredit ? l10n.accounts_cardDebtHint : null,
                helperMaxLines: 2,
                prefixText: '${currencyInfo(_currency).symbol} '),
          ),
        ],
        if (_type != 'gold') const SizedBox(height: 6),

        if (isCard) ...[
          const SizedBox(height: 12),
          TextField(
            textInputAction: TextInputAction.next,
            controller: _cardHolderNameCtrl,
            decoration: InputDecoration(
              labelText: l10n.accounts_cardHolderOptional,
              prefixIcon: const Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  textInputAction: TextInputAction.next,
                  controller: _cardNumberLast4Ctrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: l10n.accounts_last4Digits(Numerals.count(4)),
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextField(
                  textInputAction:
                      isCredit ? TextInputAction.next : TextInputAction.done,
                  onSubmitted: (_) {
                    if (!isCredit) _submit();
                  },
                  controller: _cardExpiryCtrl,
                  keyboardType: TextInputType.datetime,
                  maxLength: 5,
                  inputFormatters: [CardExpiryInputFormatter()],
                  decoration: InputDecoration(
                    labelText: l10n.accounts_expiryDate,
                    prefixIcon: const Icon(Icons.calendar_month),
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        if (isCreditLike) ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  textInputAction: TextInputAction.next,
                  controller: _creditLimitCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: const [ThousandsFormatter()],
                  decoration: InputDecoration(
                    labelText: l10n.accounts_creditLimitOptional,
                    prefixText: '${currencyInfo(_currency).symbol} ',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  textInputAction: TextInputAction.next,
                  controller: _minPaymentAmountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: const [ThousandsFormatter()],
                  decoration: InputDecoration(
                    labelText: l10n.accounts_minPaymentOptional,
                    prefixText: '${currencyInfo(_currency).symbol} ',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  textInputAction: TextInputAction.next,
                  controller: _statementDayCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                  decoration: InputDecoration(
                    labelText: l10n.accounts_statementDayOptional,
                    hintText: l10n.accounts_statementDayExample(Numerals.count(20)),
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  controller: _dueDayCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                  decoration: InputDecoration(
                    labelText: l10n.accounts_dueDayOptional,
                    hintText: l10n.accounts_dueDayExample(Numerals.count(10)),
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
        ],

        if (!isPrepaid) ...[
          const SizedBox(height: 16),
          Text(
              isDebit
                  ? l10n.accounts_linkedBankRequired
                  : l10n.accounts_linkedAccountOptional,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(letterSpacing: 1)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (!isDebit)
                  GestureDetector(
                    onTap: () => setState(() => _linkedAccountId = null),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      margin: const EdgeInsetsDirectional.only(end: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: _linkedAccountId == null
                            ? cs.primary
                            : cs.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(l10n.shared_widgets_none,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _linkedAccountId == null
                                  ? Colors.white
                                  : cs.onSurface)),
                    ),
                  ),
                ...app.accounts.where((a) => a.type == 'bank').map((a) {
                  final sel = _linkedAccountId == a.id;
                  return GestureDetector(
                    onTap: () => setState(() => _linkedAccountId = a.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      margin: const EdgeInsetsDirectional.only(end: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: sel ? cs.primary : cs.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(a.name,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: sel ? Colors.white : cs.onSurface)),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 4),
        ],

        if (isCreditLike) ...[
          const SizedBox(height: 8),
          _CreditReminderSection(
            enabled: _creditReminderEnabled,
            earlyEnabled: _creditEarlyReminderEnabled,
            time: _creditReminderTime,
            onEnabledChanged: (v) async {
              if (v) {
                final granted = await NotificationPermissions.ensure(context);
                if (!granted) return;
              }
              if (mounted) setState(() => _creditReminderEnabled = v);
            },
            onEarlyEnabledChanged: (v) =>
                setState(() => _creditEarlyReminderEnabled = v),
            onPickTime: _pickTime,
          ),
        ],

        // ── Exclude from total ──────────────────────────────────────
        if (!isDebit)
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.accounts_excludeFromTotalBala,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            subtitle: Text(l10n.accounts_wontCountTowardYourHome,
                style: TextStyle(
                    fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5))),
            value: _excludeFromTotal,
            onChanged: (v) => setState(() => _excludeFromTotal = v),
          ),
        const SizedBox(height: 14),

        // ── Color picker ────────────────────────────────────────────
        Text(l10n.accounts_color,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(letterSpacing: 1)),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _kColors.map((c) {
                final sel = _color == c;
                return GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 36,
                    height: 36,
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: sel
                          ? Border.all(color: cs.onSurface, width: 2)
                          : null,
                      boxShadow: sel
                          ? [
                              BoxShadow(
                                  color: Color(c).withValues(alpha: 0.4),
                                  blurRadius: 8)
                            ]
                          : [],
                    ),
                    child: sel
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
      // Pinned like the account sheet: the form scrolls under this bar, so the
      // last field can never sit behind the Save button.
      pinnedBottom: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(children: [
          Expanded(
              child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Ember.muted,
              side: const BorderSide(color: Ember.lineStrong),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.shared_widgets_cancel),
          )),
          const SizedBox(width: 12),
          Expanded(
              child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Ember.saveExpense,
              foregroundColor: Ember.saveText,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              AppHaptics.tap(context, HapticStrength.light);
              _submit();
            },
            child: Text(isEdit ? l10n.accounts_saveChanges : l10n.settings_save,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          )),
        ]),
      ),
    );
  }
}

// ── Real World Card UI ────────────────────────────────────────────────────────

const double kDeckCardHeight = 242;

enum _CardPart { full, cardOnly, panelOnly }

/// Wallet-style deck: cards stacked with the next two peeking below, pull
/// down to fan them all out, swipe the top card left/right to cycle.
class _CardDeck extends StatefulWidget {
  final List<Account> cards;
  const _CardDeck({required this.cards});
  @override
  State<_CardDeck> createState() => _CardDeckState();
}

class _CardDeckState extends State<_CardDeck> {
  int _top = 0;
  bool _fanned = false;
  double _dy = 0;

  void _shift(int by) {
    final n = widget.cards.length;
    if (n < 2) return;
    setState(() =>
        _top = (_top + by) % n < 0 ? (_top + by) % n + n : (_top + by) % n);
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.cards;
    final n = cards.length;
    if (_top >= n) _top = 0;
    const gap = 12.0;
    const peek = 16.0;
    final visible = n < 3 ? n : 3;
    final stackH = _fanned
        ? n * (kDeckCardHeight + gap)
        : kDeckCardHeight + (visible - 1) * peek;

    final order = List<int>.generate(n, (d) => d);
    final children = <Widget>[];
    for (final d in order.reversed) {
      final acc = cards[(_top + d) % n];
      final double topPos;
      final double inset;
      double opacity = 1;
      if (_fanned) {
        topPos = d * (kDeckCardHeight + gap);
        inset = 0;
      } else {
        final dd = d < 3 ? d : 2;
        topPos = dd * peek;
        inset = dd * 9.0;
        if (d >= 3) opacity = 0;
      }
      children.add(AnimatedPositioned(
        key: ValueKey('deck_${acc.id}'),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        top: topPos,
        left: inset,
        right: inset,
        height: kDeckCardHeight,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: opacity,
          child: IgnorePointer(
            ignoring: opacity == 0 || (!_fanned && d != 0),
            // Only the front card shows its face. The cards behind it are the
            // stack's edge; drawing their full faces put two sets of names and
            // numbers under the front card, which reads as cards overlapping.
            child: !_fanned && d != 0
                ? _CardStackEdge(acc: acc)
                : _RealWorldCard(acc: acc, part: _CardPart.cardOnly),
          ),
        ),
      ));
    }

    final topAcc = cards[_top];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          key: const ValueKey('cardDeck'),
          behavior: HitTestBehavior.translucent,
          // Only the collapsed deck listens for the pull-down. When fanned the
          // drag is left to the page so it keeps scrolling; the chevron below
          // folds the deck back up.
          onVerticalDragUpdate: _fanned ? null : (d) => _dy += d.delta.dy,
          onVerticalDragEnd: _fanned
              ? null
              : (_) {
                  if (_dy > 30) setState(() => _fanned = true);
                  _dy = 0;
                },
          onHorizontalDragEnd: (d) {
            if (_fanned) return;
            final v = d.primaryVelocity ?? 0;
            if (v < -250) _shift(1);
            if (v > 250) _shift(-1);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            height: stackH,
            child: Stack(clipBehavior: Clip.none, children: children),
          ),
        ),
        if (n > 1)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Center(
              child: IconButton(
                key: const ValueKey('deckToggle'),
                visualDensity: VisualDensity.compact,
                icon: Icon(_fanned
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded),
                onPressed: () => setState(() => _fanned = !_fanned),
              ),
            ),
          ),
        if (!_fanned)
          _RealWorldCard(
              key: ValueKey('panel_${topAcc.id}'),
              acc: topAcc,
              part: _CardPart.panelOnly),
      ],
    );
  }
}

/// Face of a Paylater/BNPL card: what is owed, what is still available and
/// when the next payment is due. No card number or holder name.
List<Widget> _bnplFaceRows(Account acc, AppProvider app, AppLocalizations l10n) {
  final owed = app.getEffectiveBalance(acc).abs();
  final limit = acc.creditLimit ?? 0;
  final available = limit > 0 ? acc.availableCredit : null;
  Widget stat(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.white54, fontSize: 9, letterSpacing: 1)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ],
      );
  return [
    Text(l10n.accounts_owedLabel.toUpperCase(),
        style: const TextStyle(
            color: Colors.white54, fontSize: 9, letterSpacing: 1)),
    const SizedBox(height: 2),
    EmberMoney(_amt(app, owed, acc.currency),
        color: Colors.white, size: 22, weight: FontWeight.w800),
    const SizedBox(height: 10),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        stat(
            l10n.creditCard_availableCredit.toUpperCase(),
            available == null
                ? '-'
                : _amt(app, available, acc.currency)),
        if (limit > 0)
          stat(l10n.creditCard_limit.toUpperCase(),
              _amt(app, limit, acc.currency)),
        if (acc.dueDay != null)
          stat(l10n.accounts_dueDayLabel.toUpperCase(),
              Numerals.count(acc.dueDay!)),
      ],
    ),
  ];
}

class _RealWorldCard extends StatelessWidget {
  final Account acc;
  final _CardPart part;
  const _RealWorldCard(
      {super.key, required this.acc, this.part = _CardPart.full});

  @override
  Widget build(BuildContext context) {
    final color = Color(acc.colorValue);
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();

    final cardWidget = GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CardDetailScreen(account: acc)),
      ),
      child: Container(
        height: kDeckCardHeight,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Ember.surface,
          border: Border.all(color: Ember.lineStrong),
          gradient: LinearGradient(
            // A light sweep, not a reading direction: physical in both languages.
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.34),
              Ember.surface,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative elements
            PositionedDirectional(
              end: -20,
              top: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.16),
                ),
              ),
            ),
            PositionedDirectional(
              start: -30,
              bottom: -40,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.08),
                ),
              ),
            ),
            PositionedDirectional(
              top: 11,
              end: 12,
              child: IconButton(
                key: ValueKey('cardTrash_${acc.id}'),
                icon: const Icon(Icons.delete_outline,
                    color: Ember.muted, size: 17),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.22),
                  minimumSize: const Size(28, 28),
                  maximumSize: const Size(28, 28),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () async {
                  final blockReason =
                      app.getAccountDeletionBlockReason(acc.id, l10n);
                  if (blockReason != null) {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        icon: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: cs.error.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.info_outline_rounded,
                              color: cs.error, size: 24),
                        ),
                        title: Text(l10n.accounts_cannotDeleteAccount,
                            textAlign: TextAlign.center),
                        content: Text(blockReason, textAlign: TextAlign.center),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          FilledButton(
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(l10n.common_ok),
                          ),
                        ],
                      ),
                    );
                    return;
                  }
                  if (await showDeleteConfirm(context, acc.name) &&
                      context.mounted) {
                    final undo = await context
                        .read<AppProvider>()
                        .deleteAccountWithUndo(acc.id);
                    if (context.mounted) {
                      showAppSnackbar(context, l10n.common_cardDeleted,
                          onUndo: undo);
                    }
                  }
                },
              ),
            ),
            // Card Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 34),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            acc.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            // A Latin name keeps its own order inside an Arabic
                            // frame: without this "Fawry+" prints as "+Fawry".
                            textDirection:
                                RegExp(r'[A-Za-z]').hasMatch(acc.name)
                                    ? TextDirection.ltr
                                    : null,
                            style: const TextStyle(
                              color: Ember.text,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Ember.bg.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Ember.lineStrong),
                          ),
                          child: Text(
                            _kindLabel(l10n, acc).toUpperCase(),
                            style: const TextStyle(
                              color: Ember.text,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (acc.isPaylater)
                    ..._bnplFaceRows(acc, app, l10n)
                  else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('**** **** **** ',
                          style: TextStyle(
                              color: Ember.muted,
                              fontSize: 18,
                              letterSpacing: 2)),
                      Text(
                          acc.cardNumberLast4?.isNotEmpty == true
                              ? acc.cardNumberLast4!
                              : '0000',
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 18,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.accounts_cardHolderHeader,
                              style: const TextStyle(
                                  color: Ember.muted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1)),
                          const SizedBox(height: 2),
                          Text(
                              (acc.cardHolderName?.isNotEmpty == true
                                      ? acc.cardHolderName!
                                      : l10n.settings_yourName)
                                  .toUpperCase(),
                              style: const TextStyle(
                                  color: Ember.text,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1)),
                        ],
                      ),
                      if (acc.cardExpiry?.isNotEmpty == true)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(l10n.accounts_expHeader,
                                style: const TextStyle(
                                    color: Ember.muted,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1)),
                            const SizedBox(height: 2),
                            Text(acc.cardExpiry!,
                                style: const TextStyle(
                                    color: Ember.text,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1)),
                          ],
                        ),
                      // A credit card's money lives on the row below, which
                      // carries the limit, what is used and what is left. The
                      // face prints the figure once; a debit or prepaid card has
                      // no such row, so its balance sits here.
                      if (!acc.isCreditLike)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(l10n.accounts_balance.toUpperCase(),
                              style: const TextStyle(
                                  color: Ember.muted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1)),
                          const SizedBox(height: 2),
                          EmberMoney(
                              _amt(
                                  app,
                                  acc.isCreditLike
                                      ? app
                                          .getEffectiveBalance(acc)
                                          .abs()
                                      : app.getEffectiveBalance(acc),
                                  acc.currency),
                              color: Ember.text,
                              size: 16,
                              weight: FontWeight.w800),
                        ],
                      ),
                    ],
                  ),
                  // A credit card or a paylater answers what the limit is, what
                  // is used and what is left, and when the money is due. A
                  // debit or prepaid card answers one thing: its balance, which
                  // the figure above already gives.
                  if (acc.isCreditLike) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _faceFigure(
                            label: l10n.creditCard_limit,
                            value:
                                _amt(app, acc.creditLimit ?? 0, acc.currency),
                          ),
                        ),
                        Expanded(
                          child: _faceFigure(
                            label: l10n.accounts_owedLabel,
                            value: _amt(app,
                                app.getEffectiveBalance(acc).abs(), acc.currency),
                          ),
                        ),
                        Expanded(
                          child: _faceFigure(
                            label: l10n.creditCard_availableCredit,
                            value: _amt(app, acc.availableCredit, acc.currency),
                            end: true,
                          ),
                        ),
                      ],
                    ),
                    if (acc.dueDay != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.accounts_cardDueLine(
                          Numerals.count(acc.dueDay!),
                          _amt(app, app.getEffectiveBalance(acc).abs(),
                              acc.currency),
                        ),
                        key: Key('cardDue_${acc.id}'),
                        style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (part == _CardPart.cardOnly) return cardWidget;
    if (acc.type != 'credit') {
      if (part == _CardPart.panelOnly) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: cardWidget,
      );
    }

    // Credit Card Statement & Settlement Workflow
    final statement = app.getCreditCardStatement(acc);
    final Color tierColor;
    if (statement.utilizationPercent < 30.0) {
      tierColor = kSuccessColor; // Low: Emerald Green
    } else if (statement.utilizationPercent <= 70.0) {
      tierColor = kWarningColor; // Moderate: Amber
    } else {
      tierColor = kDangerColor; // High: Crimson Red
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (part == _CardPart.full) cardWidget,
          if (part == _CardPart.full) const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Utilization Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tierColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.creditCard_utilization,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: tierColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        Numerals.percent(statement.utilizationPercent, decimals: 1),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: tierColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Utilization Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value:
                        (statement.utilizationPercent / 100.0).clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: cs.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(tierColor),
                  ),
                ),
                const SizedBox(height: 8),
                // Limits & Available Details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${l10n.creditCard_availableCredit}: ${_amt(app, statement.availableCredit, acc.currency)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (statement.creditLimit > 0)
                      Text(
                        '${l10n.creditCard_limit}: ${_amt(app, statement.creditLimit, acc.currency)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),

                const Divider(height: 24),

                // 2. Statement & Due Info Banner
                if (statement.totalOutstandingDebt > 0) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.creditCard_statementBalance,
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          EmberMoney(
                            _amt(app,
                                statement.statementBalance, acc.currency),
                            size: 16,
                            weight: FontWeight.w800,
                          ),
                          if (statement.unbilledBalance > 0) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.creditCard_unbilledBalance}: ${_amt(app, statement.unbilledBalance, acc.currency)}',
                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    cs.onSurfaceVariant.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (statement.dueDate != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            // The Ember scheme's error container can fall back
                            // to its error foreground. Keep the status ink legible.
                            color: (statement.isOverdue || statement.isDueSoon)
                                ? cs.error.withValues(alpha: 0.12)
                                : cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                statement.isOverdue
                                    ? l10n.creditCard_overdueDays(l10n.creditCard_dayCount(
                                        -statement.daysUntilDue!,
                                        Numerals.count(-statement.daysUntilDue!)))
                                    : statement.daysUntilDue == 0
                                        ? l10n.recurring_dueToday
                                        : l10n.recurring_dueInDays(
                                            Numerals.count(
                                                statement.daysUntilDue!)),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: (statement.isOverdue ||
                                          statement.isDueSoon)
                                      ? cs.error
                                      : cs.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                AppDate('d MMM', l10n.localeName).format(statement.dueDate!),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: (statement.isOverdue ||
                                          statement.isDueSoon)
                                      ? cs.error.withValues(alpha: 0.8)
                                      : cs.onSurfaceVariant
                                          .withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Pay Card Bill Action Button
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.payments_rounded, size: 18),
                      label: Text(
                        l10n.creditCard_payBill,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () {
                        AppHaptics.tap(context, HapticStrength.light);
                        CreditCardSettlementSheet.show(context, acc);
                      },
                    ),
                  ),
                ] else ...[
                  // All caught up banner
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: kSuccessColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: kSuccessColor,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              // "All caught up" is only true when nothing is
                              // scheduled either: a card with a zero posted
                              // balance can still have instalments waiting.
                              app.cardCommitment(acc.id).isScheduled
                                  ? l10n.creditCard_nothingDueNow
                                  : l10n.creditCard_allCaughtUp,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (app.cardCommitment(acc.id).isScheduled &&
                                app.cardCommitment(acc.id).nextDate != null)
                              Text(
                                l10n.creditCard_nextDueOn(
                                  formatAmount(
                                      app.cardCommitment(acc.id).nextAmount,
                                      acc.currency),
                                  AppDate('d MMM', l10n.localeName).format(
                                      app.cardCommitment(acc.id).nextDate!),
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            if (statement.statementDate != null)
                              Text(
                                l10n.accounts_nextCycleCloses(
                                    Numerals.count(acc.statementDay ?? 1)),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          AppHaptics.tap(context, HapticStrength.light);
                          CreditCardSettlementSheet.show(context, acc);
                        },
                        child: Text(l10n.creditCard_payBill),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldPreviewCard extends StatelessWidget {
  final double? preview;
  final String currency;
  final int karat;
  final double? grams;
  final AppProvider app;

  const _GoldPreviewCard({
    super.key,
    required this.preview,
    required this.currency,
    required this.karat,
    required this.grams,
    required this.app,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    const goldColor = kGoldColor;

    // Price per gram of this karat in the chosen currency
    final pricePerGram24k = app.goldPricePerGram(currency);
    final pricePerGramKarat =
        pricePerGram24k != null ? pricePerGram24k * karat / 24 : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: goldColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: goldColor.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.diamond_outlined, size: 14, color: goldColor),
          const SizedBox(width: 6),
          Text(l10n.accounts_liveGoldValue,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: goldColor,
                  letterSpacing: 0.5)),
        ]),
        const SizedBox(height: 8),

        // Big value display
        if (preview != null)
          EmberMoney(_amt(app, preview!, currency),
              size: 22, weight: FontWeight.w800, color: goldColor)
        else
          Text(l10n.accounts_enterWeightAboveToSe,
              style: TextStyle(
                  fontSize: 13, color: cs.onSurface.withValues(alpha: 0.4))),

        // Breakdown info
        if (pricePerGramKarat != null) ...[
          const SizedBox(height: 6),
          Divider(color: goldColor.withValues(alpha: 0.2), height: 12),
          _InfoRow(
            label: l10n.accounts_spotPriceLabel(Numerals.count(karat)),
            value: _amt(app, pricePerGramKarat, currency),
            color: goldColor,
          ),
          if (grams != null && grams! > 0) ...[
            _InfoRow(
              label: l10n.accounts_weightTimesPurity,
              value:
                  '${grams!.toStringAsFixed(2)} g × ${Numerals.percent(karat / 24 * 100, decimals: 1)}',
              color: Ember.muted,
            ),
          ],
        ],
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  final Color color;
  const _InfoRow(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5))),
          Text(value,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ]),
      );
}

class _GoldRatesUnavailableBanner extends StatelessWidget {
  final bool fetching;
  const _GoldRatesUnavailableBanner({super.key, required this.fetching});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        if (fetching)
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: cs.onSurface.withValues(alpha: 0.4)),
          )
        else
          Icon(Icons.wifi_off_rounded,
              size: 16, color: cs.onSurface.withValues(alpha: 0.4)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            fetching
                ? l10n.accounts_fetchingGoldPrice
                : l10n.accounts_goldPriceUnavailable,
            style: TextStyle(
                fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5)),
          ),
        ),
      ]),
    );
  }
}

class _CreditReminderSection extends StatelessWidget {
  final bool enabled;
  final bool earlyEnabled;
  final TimeOfDay time;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<bool> onEarlyEnabledChanged;
  final VoidCallback onPickTime;

  const _CreditReminderSection({
    required this.enabled,
    required this.earlyEnabled,
    required this.time,
    required this.onEnabledChanged,
    required this.onEarlyEnabledChanged,
    required this.onPickTime,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: enabled ? cs.primaryContainer.withValues(alpha: 0.2) : null,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              enabled ? cs.primary.withValues(alpha: 0.3) : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          SwitchListTile.adaptive(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            secondary: Icon(
              enabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              color: enabled ? cs.primary : null,
            ),
            title: Text(l10n.recurring_paymentReminder,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: enabled ? cs.primary : null)),
            subtitle: Text(
              enabled
                  ? l10n.accounts_notifyOnDueDate
                  : l10n.accounts_notifyWhenDue,
              style: TextStyle(
                  fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            value: enabled,
            onChanged: onEnabledChanged,
          ),
          if (enabled) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: InkWell(
                onTap: onPickTime,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: cs.primary.withValues(alpha: 0.35)),
                  ),
                  child: Row(children: [
                    Icon(Icons.access_time_rounded,
                        size: 20, color: cs.primary),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(l10n.recurring_remindMeAt,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Ember.muted)),
                          Text(time.format(context),
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary)),
                        ])),
                    Icon(Icons.chevron_right_rounded, color: cs.primary),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 12),
              secondary: Icon(
                earlyEnabled
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_outlined,
                color: earlyEnabled ? cs.secondary : null,
                size: 22,
              ),
              title: Text(l10n.recurring_remind2DaysBefore,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: earlyEnabled ? cs.secondary : null)),
              subtitle: Text(l10n.accounts_remind2DaysBeforeDesc,
                  style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.45))),
              value: earlyEnabled,
              onChanged: onEarlyEnabledChanged,
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

// â”€â”€ Gold value live preview card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

/// The sliver of a card that shows behind the front card in the collapsed
/// deck. Plain colour on purpose: the cards behind are an edge, not a second
/// set of figures to read.
class _CardStackEdge extends StatelessWidget {
  final Account acc;
  const _CardStackEdge({required this.acc});

  @override
  Widget build(BuildContext context) {
    final color = Color(acc.colorValue);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          // A light sweep, not a reading direction: physical in both languages.
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.55),
            color.withValues(alpha: 0.32),
          ],
        ),
      ),
    );
  }
}

/// The one delete flow for an account: why it cannot be deleted, the
  /// confirmation, then the undo. It is here rather than on the row because the
  /// row no longer carries a destructive button - the account page does.
Future<void> confirmDeleteAccount(
    BuildContext context, Account acc) async {
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

                        final blockReason =
                            app.getAccountDeletionBlockReason(acc.id, l10n);
                        if (blockReason != null) {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              icon: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: cs.error.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.info_outline_rounded,
                                    color: cs.error, size: 24),
                              ),
                              title: Text(l10n.accounts_cannotDeleteAccount,
                                  textAlign: TextAlign.center),
                              content:
                                  Text(blockReason, textAlign: TextAlign.center),
                              actionsAlignment: MainAxisAlignment.center,
                              actions: [
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14)),
                                  ),
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(l10n.common_ok),
                                ),
                              ],
                            ),
                          );
                          return;
                        }
                        if (!context.mounted) return;
                        if (!await showDeleteConfirm(context, acc.name)) return;
                        if (!context.mounted) return;
                        final undo = await context
                            .read<AppProvider>()
                            .deleteAccountWithUndo(acc.id);
                        if (context.mounted) {
                          showAppSnackbar(context, l10n.common_accountDeleted,
                              onUndo: undo);
                        }
}
