// lib/screens/card_instalments_screen.dart
// note: All instalment purchases across credit cards in one place, with the
// remaining payments, the monthly commitment and a way to start a new plan.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/card_instalments_section.dart';
import '../theme/ember.dart';
import '../theme/app_theme.dart';
import 'accounts_screen.dart';
import '../utils/numerals.dart';

class CardInstalmentsScreen extends StatefulWidget {
  const CardInstalmentsScreen({super.key});

  @override
  State<CardInstalmentsScreen> createState() => _CardInstalmentsScreenState();
}

class _CardInstalmentsScreenState extends State<CardInstalmentsScreen> {
  // The month lives here, once, above the total: the cards below are a
  // breakdown of this month, not one month each.
  int _monthOffset = 0;
  late final PageController _pager;
  static const int _baseIndex = 12;
  static const int _monthPages = 60;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final cards = app.accounts.where((a) => a.isCreditLike).toList();
    final allPlans = <RecurringPayment>[];
    for (final card in cards) {
      allPlans.addAll(app.recurring.where((r) =>
          r.accountId == card.id &&
          r.recurringType == 'installment' &&
          r.paymentType == 'expense' &&
          !r.isInstallmentEnded));
    }
    final now = DateTime.now();
    final cur = DateTime(now.year, now.month);
    final auto = defaultInstalmentMonth(allPlans, now);
    _monthOffset = (auto.year - cur.year) * 12 + (auto.month - cur.month);
    _pager = PageController(initialPage: _baseIndex + _monthOffset);
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    // Paylater accounts have instalments too (CardDetailScreen shows the
    // section for all credit-like accounts).
    final cards = app.accounts.where((a) => a.isCreditLike).toList();

    final now = DateTime.now();
    final curMonth = DateTime(now.year, now.month);
    final month = DateTime(curMonth.year, curMonth.month + _monthOffset);

    // What the screen is for: how many plans are running and what this month
    // costs him. Both figures come from the plans themselves.
    var activePlans = 0;
    var monthTotal = 0.0;
    var remainingTotal = 0.0;
    DateTime? lastPayment;
    String fmt(double v) => formatAmount(v, app.settings.currency);
    for (final card in cards) {
      final currency =
          card.currency.isEmpty ? app.settings.currency : card.currency;
      final plans = app.recurring.where((r) =>
          r.accountId == card.id &&
          r.recurringType == 'installment' &&
          r.paymentType == 'expense' &&
          !r.isInstallmentEnded);
      for (final plan in plans) {
        activePlans++;
        monthTotal += app.convertToMain(
            plan.amount * planDatesInMonth(plan, month).length, currency);
      }
      // The same function the card below uses, so the header and the card
      // cannot disagree about what is left.
      final t = planTotals(plans,
          currency: currency, toMain: app.convertToMain);
      remainingTotal += t.remaining;
      if (t.lastPayment != null &&
          (lastPayment == null || t.lastPayment!.isAfter(lastPayment))) {
        lastPayment = t.lastPayment;
      }
    }

    return EmberPage(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Centred, because the block under it is: the month, the figure
              // and the plan count all sit on the screen's axis, so a title
              // pinned to the leading edge was the one thing off it.
              EmberHeader(
                title: l10n.card_instalments,
                centerTitle: true,
                onBack: () => Navigator.maybePop(context),
              ),
              // The month, once, above the total it belongs to. Tall enough
              // for the Arabic line box: at 32 the Tajawal month was clipped
              // at the top of the pager in Arabic while the Latin one fitted.
              SizedBox(
                height: 42,
                child: PageView.builder(
                  key: const Key('instScreenMonthPager'),
                  controller: _pager,
                  itemCount: _monthPages,
                  onPageChanged: (i) => setState(() {
                    _monthOffset = i - _baseIndex;
                  }),
                  itemBuilder: (_, i) {
                    final m =
                        DateTime(curMonth.year, curMonth.month + (i - _baseIndex));
                    final selected = i - _baseIndex == _monthOffset;
                    return Center(
                      child: Text(
                        AppDate('MMMM yyyy').format(m),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? Ember.text : Ember.faint,
                          fontSize: selected ? 15.5 : 13.5,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // The screen's answer, as the headline: what this month costs
              // him across every plan, with how many plans that is under it.
              // The cards below are the breakdown, not a second answer.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      l10n.card_instalmentsDueLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Ember.muted),
                    ),
                    const SizedBox(height: 2),
                    EmberMoney(
                      formatAmount(monthTotal, app.settings.currency),
                      key: const Key('instScreenTotal'),
                      size: 30,
                      weight: FontWeight.w900,
                      color: Ember.accent,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.card_instalmentsPlansCount(
                          activePlans, Numerals.count(activePlans)),
                      textAlign: TextAlign.center,
                      style:
                          const TextStyle(fontSize: 11.5, color: Ember.muted),
                    ),
                    // The month against the whole picture: what is left across
                    // every plan, so a small month cannot read as nearly done.
                    if (remainingTotal > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          // The count is this line's own plural, not a
                          // borrowed one: the Arabic sentence puts a
                          // preposition before it and a nominative count
                          // cannot follow one.
                          l10n.card_instalmentsRemainingOf(fmt(remainingTotal),
                              activePlans, Numerals.count(activePlans)),
                          key: const Key('instHeaderRemaining'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Ember.muted),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: cards.isEmpty
                    ? EmberEmptyState(
                        icon: Icons.credit_score_outlined,
                        message: l10n.card_instalmentsNoCards,
                        action: FilledButton.icon(
                          onPressed: () =>
                              AccountsScreen.openSheet(context, isCard: true),
                          icon: const Icon(Icons.add_card_rounded, size: 18),
                          label: Text(l10n.card_instalmentsAddCard),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        itemCount: cards.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => FadeSlideIn(
                          index: i,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                    start: 4, bottom: 6),
                                child: Text(
                                  cards[i].name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface.withValues(alpha: 0.65),
                                  ),
                                ),
                              ),
                              CardInstalmentsSection(
                                  card: cards[i], month: month),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
