// lib/screens/outlook_screen.dart
// note: Rolling three-month cash-flow outlook. Shows what is genuinely free to
// spend now, then walks the next three months from scheduled commitments and
// real spending history. All maths lives in lib/providers/forecast.dart.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../providers/forecast.dart';
import '../theme/app_theme.dart';
import '../widgets/fintech_components.dart';
import 'recurring_screen.dart';
import 'gam3ya_screen.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';

class OutlookScreen extends StatefulWidget {
  const OutlookScreen({super.key});

  @override
  State<OutlookScreen> createState() => _OutlookScreenState();
}

class _OutlookScreenState extends State<OutlookScreen> {
  final Set<int> _expanded = {0};
  final TextEditingController _whatIfController = TextEditingController();
  bool _whatIfSpend = true;

  @override
  void dispose() {
    _whatIfController.dispose();
    super.dispose();
  }

  double get _whatIfAmount {
    final v = parseAmountText(_whatIfController.text.trim().replaceAll(',', ''));
    return (v == null || v < 0) ? 0 : v;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final currency = app.settings.currency;
    String fmt(double v) => formatAmount(v, currency);

    final plan = app.buildCashFlowPlanView();
    final projection = app.buildOutlook();

    // The header carries the horizon the whole screen is about, so the cards
    // below do not have to explain it again.
    final horizon = l10n.outlook_horizonMonths(Numerals.count(plan.horizonMonths));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            FintechHeader(
              title: l10n.outlook_title,
              subtitle: horizon,
              padding:
                  const EdgeInsetsDirectional.only(top: 8, start: 20, end: 16, bottom: 4),
            ),
            Expanded(
              child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _heroCard(context, l10n, cs, app, plan, fmt),
          if (plan.hasShortfall) ...[
            const SizedBox(height: 12),
            _breachCard(l10n, cs, plan, fmt),
          ],
          const SizedBox(height: 12),
          _paydayCard(l10n, cs, plan, fmt),
          const SizedBox(height: 12),
          _whatIfCard(l10n, cs, app, plan, fmt),
          const SizedBox(height: 12),
          _upcomingCard(l10n, cs, plan, fmt),
          const SizedBox(height: 16),
          _projectionSection(context, l10n, cs, plan, projection, fmt),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.outlook_estimateNote,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: cs.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The bar's colour follows its length: an empty bar is not a warning, and a
  /// nearly full one is not reassurance.
  Color _barColor(CashFlowPlan plan) {
    final share = plan.paydayShare;
    if (share >= 0.85) return kDangerColor;
    if (share >= 0.6) return kWarningColor;
    return kSuccessColor;
  }

  /// True when every circle that carries a pot was left out, so the card can
  /// say no circle is counted instead of naming circles as though some were.
  bool _everyCircleOut(AppProvider app, CashFlowPlan plan) {
    final withPot = app.gam3yas
        .where((g) => !g.payoutReceived && g.payoutAmount > 0)
        .length;
    return withPot > 0 && withPot == plan.leftOutNoTurn.length;
  }

  BoxDecoration _cardDeco(ColorScheme cs) => BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: hairlineBorderColor(cs)),
      );

  Widget _heroCard(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    AppProvider app,
    CashFlowPlan plan,
    String Function(double) fmt,
  ) {
    final short = plan.hasShortfall;
    final color = short
        ? kDangerColor
        : (plan.safeToSpend > 0 ? kSuccessColor : cs.onSurface);
    final breachDate = plan.firstBreachDate ?? plan.lowestDate;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDeco(cs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.outlook_safeToSpendNow,
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.4,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              fmt(short ? 0 : plan.safeToSpend),
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
                color: color,
              ),
            ),
          ),
          if (short) ...[
            const SizedBox(height: 4),
            Text(
              l10n.outlook_shortBy(fmt(plan.shortfall)),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: kDangerColor,
              ),
            ),
          ],
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: plan.paydayShare,
              minHeight: 6,
              backgroundColor: cs.onSurface.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(_barColor(plan)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plan.nextPayday == null
                ? l10n.outlook_dueInHorizon(fmt(plan.horizonCommitted),
                    Numerals.count(plan.horizonMonths))
                : l10n.outlook_committedBeforePayday(
                    fmt(plan.committed),
                    fmt(plan.availableNow),
                    AppDate('d MMM').format(plan.paydayWindowEnd),
                  ),
            style: TextStyle(
              fontSize: 11.5,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _stat(cs, l10n.outlook_availableNow, fmt(plan.availableNow)),
              ),
              const SizedBox(width: 12),
              Expanded(
                // The same window the bar measures, so the two figures on the
                // card can never disagree about what is committed.
                child: _stat(cs, l10n.outlook_committed, fmt(plan.committed)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: hairlineBorderColor(cs)),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _editReserve(context, l10n, app, cs),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 16,
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.outlook_reserve,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      fmt(plan.minReserve),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: cs.onSurface.withValues(alpha: 0.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (short) ...[
            Text(
              l10n.outlook_shortBody(
                AppDate('d MMM yyyy').format(breachDate),
                fmt(plan.firstBreachBalance),
                fmt(plan.minReserve),
              ),
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: kDangerColor,
              ),
            ),
            if (!(plan.lowestDate.year == breachDate.year &&
                plan.lowestDate.month == breachDate.month &&
                plan.lowestDate.day == breachDate.day)) ...[
              const SizedBox(height: 4),
              Text(
                l10n.outlook_lowPoint(
                  fmt(plan.lowest),
                  AppDate('d MMM yyyy').format(plan.lowestDate),
                ),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  color: kDangerColor,
                ),
              ),
            ],
          ] else
            Text(
              l10n.outlook_lowPoint(
                fmt(plan.lowest),
                AppDate('d MMM yyyy').format(plan.lowestDate),
              ),
              style: TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
          if (plan.leftOutNoTurn.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 15, color: kWarningColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _everyCircleOut(app, plan)
                        ? l10n.outlook_leftOutAll
                        : l10n.outlook_leftOutNoTurn(
                            plan.leftOutNoTurn.join(', ')),
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: kWarningColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (plan.assumedNoPayout.isNotEmpty) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                AppHaptics.tap(context, HapticStrength.selection);
                Navigator.push(context,
                    ExpensyRoute(builder: (_) => const Gam3yaScreen()));
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 15, color: kWarningColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.outlook_assumesNoPayout(
                            plan.assumedNoPayout.join(', ')),
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.35,
                          color: kWarningColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The lines that take the balance under the reserve: the date, what is due
  /// on it, and the total. Without this the shortfall is a number with no
  /// explanation attached.
  Widget _breachCard(
    AppLocalizations l10n,
    ColorScheme cs,
    CashFlowPlan plan,
    String Function(double) fmt,
  ) {
    final date = plan.firstBreachDate ?? plan.lowestDate;
    final items = plan.breachItems;
    final total = items.fold<double>(0, (sum, i) => sum + i.amount);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(cs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, size: 18, color: kDangerColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.outlook_whatBreaksIt,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                AppDate('d MMM yyyy').format(date),
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final it in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        it.label.isEmpty ? l10n.outlook_kindBill : it.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      fmt(it.amount),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Divider(height: 1, color: hairlineBorderColor(cs)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  l10n.outlook_total,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: cs.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const Spacer(),
                Text(
                  fmt(total),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _paydayCard(
    AppLocalizations l10n,
    ColorScheme cs,
    CashFlowPlan plan,
    String Function(double) fmt,
  ) {
    final p = plan.nextPayday;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(cs),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.event_available_rounded, size: 20, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.outlook_nextPayday,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  p == null
                      ? l10n.outlook_noPayday
                      : '${AppDate('EEEE d MMM', l10n.localeName).format(p.date)}'
                          '${p.label.isEmpty ? '' : ' · ${p.label}'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (p != null) ...[
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  fmt(p.amount),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: kSuccessColor,
                  ),
                ),
                Text(
                  l10n.outlook_inDays(Numerals.count(p.daysFrom(plan.today))),
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _whatIfCard(
    AppLocalizations l10n,
    ColorScheme cs,
    AppProvider app,
    CashFlowPlan plan,
    String Function(double) fmt,
  ) {
    final amount = _whatIfAmount;
    final result = simulateWhatIf(
      plan,
      extraSpend: _whatIfSpend ? amount : 0,
      extraIncome: _whatIfSpend ? 0 : amount,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(cs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.outlook_whatIf,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _whatIfController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: const [ThousandsFormatter()],
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText:
                        _whatIfSpend ? l10n.outlook_spend : l10n.outlook_receive,
                    suffixText: app.settings.currency,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 46,
                child: FilledButton.tonal(
                  onPressed: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    setState(() => _whatIfSpend = !_whatIfSpend);
                  },
                  child: Icon(
                    _whatIfSpend
                        ? Icons.shopping_bag_outlined
                        : Icons.savings_outlined,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (amount > 0) ...[
            Text(
              l10n.outlook_afterThat(fmt(result.safeToSpend)),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 3),
            Text(
              result.breaksReserve
                  ? l10n.outlook_dipsReserve(fmt(result.shortfall))
                  : l10n.outlook_keepsReserve,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: result.breaksReserve ? kDangerColor : kSuccessColor,
              ),
            ),
          ] else
            Text(
              l10n.outlook_whatIfHint,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
        ],
      ),
    );
  }

  Widget _upcomingCard(
    AppLocalizations l10n,
    ColorScheme cs,
    CashFlowPlan plan,
    String Function(double) fmt,
  ) {
    final items = plan.upcoming.take(14).toList();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(cs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.outlook_upcoming,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                l10n.outlook_next45,
                style: TextStyle(
                  fontSize: 11.5,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
              IconButton(
                key: const Key('outlookSeeCommitments'),
                visualDensity: VisualDensity.compact,
                tooltip: l10n.outlook_upcoming,
                icon: const Icon(Icons.chevron_right_rounded, size: 18),
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.selection);
                  Navigator.push(context,
                      ExpensyRoute(builder: (_) => const RecurringScreen()));
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n.outlook_nothingUpcoming,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
            )
          else
            for (final it in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 54,
                      child: Text(
                        AppDate('d MMM').format(it.date),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        it.label.isEmpty ? _kindLabel(l10n, it.kind) : it.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    if (!it.date.isAfter(plan.horizonEnd))
                      Padding(
                        // The gap belongs between the clock and the figure it
                        // marks, which is the icon's end side in either
                        // language; a physical right inset put it on the far
                        // side in Arabic and left the icon on the last digit.
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: Icon(
                          Icons.lock_clock,
                          size: 13,
                          color: cs.primary.withValues(alpha: 0.8),
                        ),
                      ),
                    Text(
                      fmt(it.amount),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  String _kindLabel(AppLocalizations l10n, ForecastItemKind kind) {
    switch (kind) {
      case ForecastItemKind.income:
        return l10n.outlook_kindIncome;
      case ForecastItemKind.recurring:
        return l10n.outlook_kindBill;
      case ForecastItemKind.installment:
        return l10n.outlook_kindInstallment;
      case ForecastItemKind.loan:
        return l10n.outlook_kindLoan;
      case ForecastItemKind.card:
        return l10n.outlook_kindCard;
      case ForecastItemKind.savings:
        return l10n.outlook_kindSavings;
    }
  }

  Widget _projectionSection(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    CashFlowPlan cash,
    List<ForecastMonth> plan,
    String Function(double) fmt,
  ) {
    return Container(
      decoration: _cardDeco(cs),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            l10n.outlook_projection,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            l10n.outlook_projectionSub,
            style: TextStyle(
              fontSize: 11.5,
              color: cs.onSurface.withValues(alpha: 0.55),
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.outlook_lowPoint(
                        fmt(cash.lowest),
                        AppDate('d MMM yyyy').format(cash.lowestDate),
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: cash.hasShortfall
                            ? kDangerColor
                            : cs.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < plan.length; i++) ...[
              _monthCard(context, l10n, cs, plan[i], i, fmt),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stat(
    ColorScheme cs,
    String label,
    String value, {
    bool accent = false,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: accent ? cs.primary : cs.onSurface,
            ),
          ),
        ),
        if (hint != null)
          Text(
            hint,
            style: TextStyle(
              fontSize: 10.5,
              color: cs.primary.withValues(alpha: 0.9),
            ),
          ),
      ],
    );
  }

  Widget _monthCard(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    ForecastMonth m,
    int index,
    String Function(double) fmt,
  ) {
    final isOpen = _expanded.contains(index);
    final monthName = DateFormat.MMMM().format(m.month);
    final year = m.month.year;
    final negative = m.closing < 0;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              AppHaptics.tap(context, HapticStrength.selection);
              setState(() {
                if (isOpen) {
                  _expanded.remove(index);
                } else {
                  _expanded.add(index);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '$monthName $year',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l10n.outlook_closing,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        fmt(m.closing),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: negative ? kDangerColor : cs.onSurface,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        isOpen
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 22,
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _mini(
                          cs,
                          l10n.outlook_income,
                          fmt(m.income),
                          kSuccessColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _mini(
                          cs,
                          l10n.outlook_bills,
                          fmt(m.commitments),
                          cs.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _mini(
                          cs,
                          l10n.outlook_variable,
                          fmt(m.variableEstimate),
                          cs.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isOpen) ...[
            Divider(height: 1, color: hairlineBorderColor(cs)),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _line(cs, l10n.outlook_opening, fmt(m.opening)),
                  if (m.items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        l10n.outlook_nothingScheduled,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  for (final item in m.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 42,
                            child: Text(
                              DateFormat.MMMd().format(item.date),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          ),
                          Text(
                            '${item.isIncome ? '+' : '−'}${fmt(item.amount)}',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: item.isIncome ? kSuccessColor : cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (m.variableEstimate > 0) ...[
                    const SizedBox(height: 6),
                    _line(
                      cs,
                      l10n.outlook_variableEstimate,
                      '${fmt(m.variableLow)} – ${fmt(m.variableHigh)}',
                      muted: true,
                    ),
                  ],
                  const SizedBox(height: 6),
                  _line(cs, l10n.outlook_netChange, fmt(m.net), bold: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _mini(ColorScheme cs, String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: cs.onSurface.withValues(alpha: 0.55),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
          ),
        ),
      ],
    );
  }

  Widget _line(
    ColorScheme cs,
    String label,
    String value, {
    bool bold = false,
    bool muted = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: cs.onSurface.withValues(alpha: muted ? 0.55 : 0.7),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: cs.onSurface.withValues(alpha: muted ? 0.6 : 1),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editReserve(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    ColorScheme cs,
  ) async {
    final controller = TextEditingController(
      text: app.settings.minCashReserve == 0
          ? ''
          : app.settings.minCashReserve.toStringAsFixed(2),
    );
    await showModalBottomSheet<void>(
 sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.outlook_reserveTitle,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.outlook_reserveBody,
              style: TextStyle(
                fontSize: 12.5,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: const [ThousandsFormatter()],
              decoration: InputDecoration(
                labelText: l10n.outlook_reserve,
                suffixText: app.settings.currency,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final v = parseAmountText(controller.text.trim()) ?? 0;
                  app.updateSetting('minCashReserve', v < 0 ? 0 : v);
                  AppHaptics.tap(ctx, HapticStrength.light);
                  Navigator.pop(ctx);
                },
                child: Text(l10n.outlook_save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
