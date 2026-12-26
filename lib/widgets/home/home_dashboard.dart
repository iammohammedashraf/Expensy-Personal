// lib/widgets/home/home_dashboard.dart
// note: Customisable Home dashboard. The layout is a list of 'id:size' tokens
// saved in settings.homeLayout (so it travels with backups). Sizes: s = half
// width, m = full width, l = full width with extra detail. Hidden widgets are
// simply absent from the list and can be added back from the gallery.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/hidden_text.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/aggregations.dart';
import '../../providers/app_provider.dart';
import '../../screens/accounts_screen.dart';
import '../../screens/budget_screen.dart';
import '../../screens/card_instalments_screen.dart';
import '../../screens/debts_loans_screen.dart';
import '../../screens/gam3ya_screen.dart';
import '../../screens/loan_detail_screen.dart';
import '../../screens/position_screen.dart';
import '../../screens/recurring_detail_screen.dart';
import '../../screens/recurring_screen.dart';
import '../../screens/wishlist_screen.dart';
import '../../theme/app_theme.dart';
import '../../theme/ember.dart';
import '../../theme/glass.dart';
import '../../utils/haptics.dart';
import '../presets_carousel.dart';
import 'accounts_overview.dart';
import 'net_worth_card.dart';
import 'safe_to_spend_card.dart';
import '../motion.dart';
import 'home_dashboard_text.dart';
import '../../utils/numerals.dart';

enum HomeSize { s, m, l }

extension on HomeSize {
  String get token => name;
  String get label => this == HomeSize.s
      ? 'Small'
      : this == HomeSize.m
          ? 'Medium'
          : 'Large';
}

class HomeLayoutEntry {
  final String id;
  final HomeSize size;
  const HomeLayoutEntry(this.id, this.size);
  String get token => '$id:${size.token}';
}

typedef _Builder = Widget Function(BuildContext, HomeSize);

class _Spec {
  final String id;
  final String title;
  final IconData icon;
  final List<HomeSize> sizes;
  final HomeSize defaultSize;
  final _Builder builder;
  const _Spec(this.id, this.title, this.icon, this.sizes, this.defaultSize,
      this.builder);
}

const _fullOnly = [HomeSize.l];
const _allSizes = [HomeSize.s, HomeSize.m, HomeSize.l];

double _monthlyOf(RecurringPayment r) {
  final v = r.freqVal < 1 ? 1 : r.freqVal;
  switch (r.freqUnit) {
    case 'days':
      return r.amount * 30 / v;
    case 'weeks':
      return r.amount * 52 / 12 / v;
    case 'years':
      return r.amount / 12 / v;
    default:
      return r.amount / v;
  }
}

/// A tile's date, with a door to the plan it belongs to when that date has
/// already passed. Nothing is late, nothing to tap: the line is then plain
/// text and the only target on the card is the module behind it.
_TileWhen _whenFor<T>(BuildContext context, DateTime date,
    Widget Function(T item) screen, T item) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final late = DateTime(date.year, date.month, date.day).isBefore(today);
  return _TileWhen(date,
      late: late, open: late ? () => _open(context, screen(item)) : null);
}

void _open(BuildContext context, Widget screen) {
  AppHaptics.tap(context, HapticStrength.light);
  Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
}

/// The data a tile shows. [lines] only appear at the large size.
/// The date a module tile carries: when the next thing falls due, whether it
/// has already fallen, and the door to it when it has. The door exists only
/// when something is behind, so the marked line is always the late one.
class _TileWhen {
  final DateTime date;
  final bool late;
  final VoidCallback? open;
  const _TileWhen(this.date, {this.late = false, this.open});
}

class _TileData {
  final String value;
  final String subtitle;
  final List<String> lines;
  final Color? valueColor;
  final _TileWhen? when;
  /// Set by the tile helper when [value] is a plain money total, so it can
  /// count up.
  final double? number;
  final String Function(double)? formatter;
  const _TileData(this.value, this.subtitle,
      {this.lines = const [],
      this.valueColor,
      this.number,
      this.formatter,
      this.when});
}

class _DataTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final HomeSize size;
  final _TileData data0;
  final VoidCallback onTap;
  const _DataTile(
      {required this.icon,
      required this.title,
      required this.size,
      required _TileData data,
      required this.onTap})
      : data0 = data;

  @override
  Widget build(BuildContext context) {
    final muted = Ember.muted;
    final title = dash(context, this.title);
    final data = _TileData(data0.value, dash(context, data0.subtitle),
        lines: [for (final l in data0.lines) dash(context, l)],
        valueColor: data0.valueColor,
        number: data0.number,
        formatter: data0.formatter,
        when: data0.when);
    // The date, and a mark that says it leads somewhere. Without the mark it is
    // plain text with no target, so the only thing to tap on the card is the
    // module behind it.
    Widget whenLine(_TileWhen w) {
      final text = Text(
        w.late ? '${AppDate('d MMM').format(w.date)} · ${AppLocalizations.of(context)!.recurring_overdue}' : AppDate('d MMM').format(w.date),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: w.late ? Ember.accent : Ember.muted),
      );
      final row = Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(child: text),
        if (w.open != null) ...[
          const SizedBox(width: 3),
          Icon(Icons.arrow_outward_rounded,
              size: 12, color: w.late ? Ember.accent : Ember.muted),
        ],
      ]);
      if (w.open == null) return row;
      return InkWell(
        key: const Key('tileWhenDoor'),
        onTap: w.open,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2), child: row),
      );
    }

    final titleRow = Row(children: [
      Icon(icon, size: 15, color: Ember.accent),
      const SizedBox(width: 6),
      Expanded(
        child: Text(title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Ember.muted)),
      ),
    ]);
    Widget valueText(TextStyle st, {int? maxLines}) => data.number != null
        ? CountUpText(value: data.number!, format: data.formatter!, style: st)
        : Text(data.value,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: st);
    final valueStyle = TextStyle(
        fontSize: size == HomeSize.l ? 22 : 16,
        fontWeight: FontWeight.w900,
        color: data.valueColor);
    Widget body;
    if (size == HomeSize.m) {
      body = Row(children: [
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleRow,
                const SizedBox(height: 6),
                // Two facts share this line ("owed to you · you owe"), so it
                // wraps to a second line rather than cutting the second one
                // off on a 360pt screen.
                Text(data.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: muted)),
                if (data.when != null) ...[
                  const SizedBox(height: 3),
                  whenLine(data.when!),
                ],
              ]),
        ),
        const SizedBox(width: 10),
        valueText(valueStyle),
      ]);
    } else {
      body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            titleRow,
            const SizedBox(height: 8),
            valueText(valueStyle, maxLines: 1),
            const SizedBox(height: 2),
            Text(data.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: muted)),
            if (data.when != null) ...[
              const SizedBox(height: 2),
              whenLine(data.when!),
            ],
            if (size == HomeSize.l && data.lines.isNotEmpty) ...[
              const SizedBox(height: 10),
              Divider(
                  height: 1, color: Ember.line),
              const SizedBox(height: 8),
              for (final l in data.lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(l,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Ember.muted)),
                ),
            ],
          ]);
    }
    return PressLift(
        child: Material(
      color: Ember.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border:
                Border.all(color: Ember.line),
          ),
          child: body,
        ),
      ),
    ));
  }
}

/// The comparison line under the month tile.
///
/// It compares this month with the same stretch of last month. When last month
/// has nothing to compare against, it says that; it never claims this month is
/// quiet while the figure above it is not.
({String text, int? pct}) monthCompareLine({
  required double thisMonth,
  required double lastSame,
}) {
  if (thisMonth <= 0) {
    return (text: 'No spending yet this month', pct: null);
  }
  if (lastSame <= 0) {
    return (text: 'No spending last month', pct: null);
  }
  final pct = ((thisMonth - lastSame) / lastSame * 100).round();
  return (text: '${Numerals.percent(pct, showPlus: true)} vs same days last month', pct: pct);
}

String _dateLabel(BuildContext context, DateTime d) =>
    AppDate('MMM d', Localizations.localeOf(context).toString()).format(d);

List<_Spec> _buildSpecs() {
  Widget tile(BuildContext c, HomeSize size, IconData icon, String title,
      _TileData Function(AppProvider app, String Function(double) fmt) data,
      Widget screen) {
    final app = c.watch<AppProvider>();
    final hide = app.settings.hideBalance;
    double? first;
    String plain(double v) => formatAmount(v, app.settings.currency);
    String fmt(double v) {
      first ??= v;
      return hide ? kHiddenAmount : plain(v);
    }

    var d = data(app, fmt);
    if (!hide && first != null && d.value == plain(first!)) {
      d = _TileData(d.value, d.subtitle,
          lines: d.lines,
          valueColor: d.valueColor,
          number: first,
          formatter: plain);
    }
    return _DataTile(
        icon: icon,
        title: title,
        size: size,
        data: d,
        onTap: () => _open(c, screen));
  }

  return [
    _Spec('netWorth', 'Net worth', Icons.account_balance_outlined, _fullOnly,
        HomeSize.l, (c, s) => const NetWorthCard()),
    _Spec('safeToSpend', 'Daily budget', Icons.shield_outlined, _fullOnly,
        HomeSize.l, (c, s) => const SafeToSpendCard()),
    _Spec('accounts', 'Accounts', Icons.account_balance_wallet_outlined,
        _fullOnly, HomeSize.l, (c, s) => const AccountsOverview()),
    _Spec('debts', 'Debts & Loans', Icons.handshake_outlined, _allSizes,
        HomeSize.m, (c, size) {
      final l10n = AppLocalizations.of(c)!;
      return tile(c, size, Icons.handshake_outlined, l10n.home_personalDebtsLoans,
          (app, fmt) {
        final owed = app.totalLentMoneyValue;
        final owe = app.totalBorrowedMoneyValue + app.totalOutstandingLoanDebt;
        // One short fact, not a sentence: this tile is half a screen wide and
        // two clauses wrapped it across the width with the total floating at
        // the end. Nothing owed says nothing beyond the zero.
        final String line;
        if (owed < 0.005 && owe < 0.005) {
          line = '';
        } else if (owe < 0.005) {
          line = '${l10n.home_owedToYou} ${fmt(owed)}';
        } else if (owed < 0.005) {
          line = '${l10n.home_youOwe} ${fmt(owe)}';
        } else {
          line = '${l10n.home_owedToYou} ${fmt(owed)} · ${l10n.home_youOwe} ${fmt(owe)}';
        }
        // What falls due next in this module, loans first because a loan has a
        // schedule and a lent record only has a date he chose.
        _TileWhen? when;
        // The same date the loans list shows: the first month that is not
        // answered, on the day the loan actually falls due. Loan.nextDueDate
        // clamps to the 28th and never looks at settled months, so Home and
        // the list disagreed about the same loan.
        final dated = <(Loan, DateTime)>[];
        for (final l in app.loans) {
          if (l.isSettled) continue;
          final when = app.loanEarliestUnsettledDay(l) ?? app.loanNextDue(l);
          if (when != null) dated.add((l, when));
        }
        dated.sort((a, b) => a.$2.compareTo(b.$2));
        if (dated.isNotEmpty) {
          final loan = dated.first.$1;
          when = _whenFor(c, dated.first.$2,
              (plan) => LoanDetailScreen(loan: loan), loan);
        }
        return _TileData(
          fmt(owed - owe),
          line,
          lines: [
            '${l10n.home_owedToYou}: ${fmt(owed)}',
            '${l10n.home_youOwe}: ${fmt(owe)}',
          ],
          valueColor: owed - owe >= 0 ? kSuccessColor : kDangerColor,
          when: when,
        );
      }, const DebtsLoansScreen());
    }),
    _Spec('instalments', 'Instalment plans', Icons.credit_score_outlined,
        _allSizes, HomeSize.s, (c, size) {
      final l10n = AppLocalizations.of(c)!;
      return tile(c, size, Icons.credit_score_outlined, l10n.card_instalments,
          (app, fmt) {
        final plans = app.recurring
            .where((r) =>
                r.recurringType == 'installment' &&
                r.paymentType == 'expense' &&
                !r.isInstallmentEnded)
            .toList()
          ..sort((a, b) => a.nextDate.compareTo(b.nextDate));
        final total = plans.fold<double>(0, (s, r) => s + _monthlyOf(r));
        return _TileData(
          fmt(total),
          '${l10n.home_perMonth} · ${l10n.home_activeCount(plans.length, Numerals.count(plans.length))}',
          lines: [
            for (final r in plans.take(3))
              '${r.name} · ${fmt(r.amount)} · ${_dateLabel(c, r.nextDate)}'
          ],
          when: plans.isEmpty ? null : _whenFor(c, plans.first.nextDate,
              (plan) => RecurringDetailScreen(recurring: plan, fmt: fmt), plans.first),
        );
      }, const CardInstalmentsScreen());
    }),
    _Spec('gam3ya', 'Gam3ya', Icons.groups_2_outlined, _allSizes, HomeSize.s,
        (c, size) {
      final l10n = AppLocalizations.of(c)!;
      return tile(c, size, Icons.groups_2_outlined, l10n.gam3ya_title,
          (app, fmt) {
        final now = DateTime.now();
        final active = app.gam3yas
            .where((g) =>
                !g.payoutReceived ||
                g.remainingMonths(now, tracked: app.gam3yaTrackedPaid(g.id)) >
                    0)
            .toList();
        final total = active.fold<double>(0, (s, g) => s + g.monthlyAmount);
        return _TileData(
          fmt(total),
          '${l10n.home_perMonth} · ${l10n.home_activeCount(active.length, Numerals.count(active.length))}',
          lines: [
            for (final g in active.take(3)) '${g.name} · ${fmt(g.monthlyAmount)}'
          ],
        );
      }, const Gam3yaScreen());
    }),
    _Spec('recurring', 'Recurring', Icons.repeat_rounded, _allSizes,
        HomeSize.s, (c, size) {
      final l10n = AppLocalizations.of(c)!;
      return tile(c, size, Icons.repeat_rounded, l10n.main_recurring,
          (app, fmt) {
        final subs = app.recurring
            .where((r) => r.recurringType != 'installment')
            .toList()
          ..sort((a, b) => a.nextDate.compareTo(b.nextDate));
        final total = subs.fold<double>(0, (s, r) => s + _monthlyOf(r));
        return _TileData(
          fmt(total),
          '${l10n.home_perMonth} · ${l10n.home_activeCount(subs.length, Numerals.count(subs.length))}',
          lines: [
            for (final r in subs.take(3))
              '${r.name} · ${fmt(r.amount)} · ${_dateLabel(c, r.nextDate)}'
          ],
          when: subs.isEmpty ? null : _whenFor(c, subs.first.nextDate,
              (plan) => RecurringDetailScreen(recurring: plan, fmt: fmt), subs.first),
        );
      }, const RecurringScreen());
    }),
    _Spec('monthSpend', 'This month', Icons.trending_up_rounded, _allSizes,
        HomeSize.s, (c, size) {
      return tile(c, size, Icons.trending_up_rounded, 'Spent this month',
          (app, fmt) {
        final now = DateTime.now();
        final start = DateTime(now.year, now.month, 1);
        final lastStart = DateTime(now.year, now.month - 1, 1);
        double expense(DateTime a, DateTime b) =>
            FinancialAggregations.periodTotals(app.transactions,
                    start: a,
                    end: b,
                    resolveCurrency: app.txCurrency,
                    convert: app.convertToMain)
                .expense;
        final thisM = expense(start, DateTime(now.year, now.month + 1, 1));
        // Same stretch of last month, so the comparison is fair mid-month.
        final lastEnd = lastStart.add(Duration(days: now.day));
        final cap = start;
        final lastSame = expense(lastStart, lastEnd.isAfter(cap) ? cap : lastEnd);
        final lastAll = expense(lastStart, start);
        final line = monthCompareLine(thisMonth: thisM, lastSame: lastSame);
        final vs = line.text;
        final color = line.pct == null
            ? null
            : (line.pct! <= 0 ? kSuccessColor : kDangerColor);
        return _TileData(fmt(thisM), vs, valueColor: color, lines: [
          'Last month so far: ${fmt(lastSame)}',
          'Last month total: ${fmt(lastAll)}',
          'Daily average: ${fmt(now.day > 0 ? thisM / now.day : 0)}',
        ]);
      }, const PositionScreen(open: PositionOpen.past));
    }),
    _Spec('upcoming', 'Upcoming payments', Icons.event_outlined,
        _allSizes, HomeSize.m, (c, size) {
      return tile(c, size, Icons.event_outlined, 'Cash due in 7 days',
          (app, fmt) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final soon = app.recurring
            .where((r) =>
                r.paymentType == 'expense' &&
                !r.nextDate.isBefore(today) &&
                r.nextDate.isBefore(today.add(const Duration(days: 8))))
            .toList()
          ..sort((a, b) => a.nextDate.compareTo(b.nextDate));
        final total = soon.fold<double>(0, (s, r) => s + r.amount);
        return _TileData(
          fmt(total),
          soon.isEmpty
              ? 'Nothing due in 7 days'
              // The count is a figure like any other: it goes through the
              // numeral set, so an Arabic tile does not read "1 دفعة".
              : '${Numerals.count(soon.length)} '
                  'payment${soon.length == 1 ? '' : 's'}'
                  ' · next ${soon.first.name}',
          lines: [
            for (final r in soon.take(4))
              '${_dateLabel(c, r.nextDate)} · ${r.name} · ${fmt(r.amount)}'
          ],
        );
      }, const RecurringScreen());
    }),
    _Spec('budgets', 'Budgets', Icons.pie_chart_outline_rounded, _allSizes,
        HomeSize.m, (c, size) {
      return tile(c, size, Icons.pie_chart_outline_rounded, 'Budgets',
          (app, fmt) {
        final rows = <MapEntry<String, double>>[];
        for (final b in app.nonOverlappingBudgets) {
          if (b.amount <= 0) continue;
          final name = app.categoryById(b.categoryId)?.name ?? 'Budget';
          // The same allowance the Budgets screen divides by, rollover
          // included, so one budget cannot read two percentages.
          final allowance = app.budgetEffectiveAllowance(b);
          final spent = app.budgetSpent(b);
          rows.add(MapEntry(
              name,
              allowance <= 0
                  ? (spent > 0 ? 1.0 : 0.0)
                  : spent / allowance));
        }
        rows.sort((a, b) => b.value.compareTo(a.value));
        if (rows.isEmpty) {
          return const _TileData('None', 'Tap to set a budget');
        }
        final over = rows.where((r) => r.value >= 1).length;
        return _TileData(
          '${Numerals.percent(rows.first.value * 100)}',
          over > 0
              ? '$over over budget · highest ${rows.first.key}'
              : 'Highest: ${rows.first.key}',
          valueColor: rows.first.value >= 1
              ? kDangerColor
              : (rows.first.value >= 0.8 ? Colors.orange : kSuccessColor),
          lines: [
            for (final r in rows.take(4))
              '${r.key} · ${Numerals.percent(r.value * 100)}'
          ],
        );
      }, const BudgetScreen());
    }),
    _Spec('cards', 'Cards (available credit)', Icons.credit_card_outlined,
        _allSizes, HomeSize.s, (c, size) {
      return tile(c, size, Icons.credit_card_outlined, 'Cards available',
          (app, fmt) {
        // Only a card that really carries a limit: a paylater account is not a
        // credit card, and a card with no limit has no figure to add.
        final cards =
            app.accounts.where((a) => a.showsCreditAvailable).toList();
        // Limit less what each card owes, which for a paylater card is what its
        // instalment plans will still bill. 1.22.11.6.160.
        final avail = cards.fold<double>(
            0, (s, a) => s + (app.cardAvailable(a) ?? 0));
        return _TileData(fmt(avail), 'Available · ${cards.length} cards',
            lines: [
              for (final a in cards.take(4))
                '${a.name} · ${fmt(app.getCreditCardStatement(a).availableCredit)}'
            ]);
      }, const AccountsScreen());
    }),
    _Spec('goals', 'Savings goals', Icons.flag_outlined, _allSizes, HomeSize.s,
        (c, size) {
      return tile(c, size, Icons.flag_outlined, 'Savings goals', (app, fmt) {
        final goals = app.savingsGoals;
        final saved = goals.fold<double>(0, (s, g) => s + g.currentAmount);
        final target = goals.fold<double>(0, (s, g) => s + g.targetAmount);
        return _TileData(
          fmt(saved),
          goals.isEmpty
              ? 'No goals yet'
              // No preposition here: the title above is the saved figure, so
              // the pair reads "12,000" over "50,000 · 3 goals". The Arabic
              // table cannot carry a bare "of" without rewriting a name.
              : '${fmt(target)} · ${goals.length} goal${goals.length == 1 ? '' : 's'}',
          lines: [
            for (final g in goals.take(3))
              '${g.name} · ${Numerals.percent(g.targetAmount > 0 ? g.currentAmount / g.targetAmount * 100 : 0)}'
          ],
        );
      }, const WishlistScreen());
    }),
    _Spec('insights', 'Insights', Icons.insights_rounded, _allSizes,
        HomeSize.s, (c, size) {
      return tile(c, size, Icons.insights_rounded, 'Insights', (app, fmt) {
        return const _TileData('Open', 'Charts and trends');
      }, const PositionScreen(open: PositionOpen.past));
    }),
    _Spec('netWorthTrend', 'Net worth history', Icons.show_chart_rounded,
        _allSizes, HomeSize.s, (c, size) {
      return tile(c, size, Icons.show_chart_rounded, 'Net worth history',
          (app, fmt) {
        return const _TileData('Open', 'Trend over time');
      }, const PositionScreen(open: PositionOpen.worth));
    }),
    _Spec('quickLog', 'Quick log', Icons.bolt_rounded, _fullOnly, HomeSize.l,
        (c, s) => const PresetsCarousel()),
  ];
}

final List<_Spec> _specs = _buildSpecs();
_Spec? _specOf(String id) {
  for (final s in _specs) {
    if (s.id == id) return s;
  }
  return null;
}

const List<String> kDefaultHomeLayout = [
  'netWorth:l',
  'safeToSpend:l',
  'accounts:l',
  'debts:m',
  'instalments:s',
  'gam3ya:s',
  'monthSpend:s',
  'recurring:s',
  'upcoming:m',
  'budgets:m',
  'quickLog:l',
];

/// Parses saved tokens, dropping unknown ids, duplicates and illegal sizes.
List<HomeLayoutEntry> parseHomeLayout(List<String> tokens) {
  final src = tokens.isEmpty ? kDefaultHomeLayout : tokens;
  final out = <HomeLayoutEntry>[];
  final seen = <String>{};
  for (final t in src) {
    final parts = t.split(':');
    final spec = _specOf(parts.first);
    if (spec == null || !seen.add(spec.id)) continue;
    var size = spec.defaultSize;
    if (parts.length > 1) {
      for (final s in spec.sizes) {
        if (s.token == parts[1]) size = s;
      }
    }
    out.add(HomeLayoutEntry(spec.id, size));
  }
  return out;
}

class HomeDashboard extends StatelessWidget {
  final bool editing;
  const HomeDashboard({super.key, required this.editing});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final layout = parseHomeLayout(app.settings.homeLayout);
    if (editing) return _Editor(layout: layout);

    final rows = <Widget>[];
    var i = 0;
    var anim = 0;
    while (i < layout.length) {
      final e = layout[i];
      final spec = _specOf(e.id)!;
      Widget wrap(Widget w) => FadeSlideIn(index: anim++, child: w);
      if (e.size == HomeSize.s) {
        final next = i + 1 < layout.length && layout[i + 1].size == HomeSize.s
            ? layout[i + 1]
            : null;
        final left = spec.builder(context, HomeSize.s);
        final right =
            next != null ? _specOf(next.id)!.builder(context, HomeSize.s) : null;
        rows.add(wrap(Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: left),
                const SizedBox(width: 10),
                Expanded(child: right ?? const SizedBox()),
              ],
            ),
          ),
        )));
        i += next != null ? 2 : 1;
      } else {
        final w = spec.builder(context, e.size);
        final isLegacy = spec.sizes.length == 1;
        rows.add(wrap(isLegacy
            ? w
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0), child: w)));
        i++;
      }
    }
    return Column(children: rows);
  }
}

class _Editor extends StatelessWidget {
  final List<HomeLayoutEntry> layout;
  const _Editor({required this.layout});

  void _save(BuildContext c, List<HomeLayoutEntry> l) =>
      c.read<AppProvider>().updateSetting('homeLayout',
          l.isEmpty ? <String>['none:l'] : l.map((e) => e.token).toList());

  @override
  Widget build(BuildContext context) {
    final used = layout.map((e) => e.id).toSet();
    final hidden = _specs.where((s) => !used.contains(s.id)).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dash(context, 'Drag to reorder. Pick a size, or remove a widget.'),
            style: TextStyle(
                fontSize: 12.5, color: Ember.muted),
          ),
          const SizedBox(height: 8),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorder: (a, b) {
              final l = List.of(layout);
              if (b > a) b--;
              l.insert(b, l.removeAt(a));
              AppHaptics.tap(context, HapticStrength.light);
              _save(context, l);
            },
            children: [
              for (var i = 0; i < layout.length; i++)
                _EditRow(
                  key: ValueKey(layout[i].id),
                  index: i,
                  entry: layout[i],
                  spec: _specOf(layout[i].id)!,
                  onSize: (s) {
                    final l = List.of(layout);
                    l[i] = HomeLayoutEntry(layout[i].id, s);
                    _save(context, l);
                  },
                  onRemove: () {
                    final l = List.of(layout)..removeAt(i);
                    _save(context, l);
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: hidden.isEmpty
                ? null
                : () => _showGallery(context, hidden, layout),
            icon: const Icon(Icons.add_rounded),
            label: Text(dash(context, 'Add widget')),
          ),
          TextButton(
            onPressed: () => context
                .read<AppProvider>()
                .updateSetting('homeLayout', <String>[]),
            child: Text(dash(context, 'Reset to default layout')),
          ),
        ],
      ),
    );
  }

  void _showGallery(
      BuildContext context, List<_Spec> hidden, List<HomeLayoutEntry> layout) {
    showGlassSheet(
      context,
      builder: (ctx) => GlassPane(
        base: Ember.surface,
        child: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(dash(context, 'Add a widget'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            for (final s in hidden)
              PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                leading: Icon(s.icon),
                title: Text(dash(context, s.title)),
                subtitle: Text(dash(
                    context,
                    s.sizes.length == 1
                        ? 'Full width'
                        : 'Small, medium or large')),
                trailing: const Icon(Icons.add_circle_outline_rounded),
                onTap: () {
                  Navigator.pop(ctx);
                  _save(context,
                      [...layout, HomeLayoutEntry(s.id, s.defaultSize)]);
                },
              )),
          ],
        ),
        ),
      ),
    );
  }
}

class _EditRow extends StatelessWidget {
  final int index;
  final HomeLayoutEntry entry;
  final _Spec spec;
  final ValueChanged<HomeSize> onSize;
  final VoidCallback onRemove;
  const _EditRow(
      {super.key,
      required this.index,
      required this.entry,
      required this.spec,
      required this.onSize,
      required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Ember.line),
      ),
      child: Row(children: [
        Icon(spec.icon, size: 20, color: Ember.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dash(context, spec.title),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              if (spec.sizes.length > 1) ...[
                const SizedBox(height: 6),
                Wrap(spacing: 6, children: [
                  for (final s in spec.sizes)
                    ChoiceChip(
                      label: Text(dash(context, s.label), style: const TextStyle(fontSize: 11)),
                      selected: entry.size == s,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => onSize(s),
                    ),
                ]),
              ],
            ],
          ),
        ),
        IconButton(
          tooltip: dash(context, 'Remove'),
          icon: const Icon(Icons.visibility_off_outlined, size: 20),
          onPressed: onRemove,
        ),
        ReorderableDragStartListener(
          index: index,
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.drag_handle_rounded),
          ),
        ),
      ]),
    );
  }
}
