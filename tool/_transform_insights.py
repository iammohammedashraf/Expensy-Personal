import sys

p = 'lib/screens/insights_screen.dart'
s = open(p, encoding='utf-8').read()
orig_len = len(s)

def sub(old, new, count=1):
    global s
    if old not in s:
        sys.exit('MISSING ANCHOR:\n' + old[:300])
    s = s.replace(old, new, count)

def cut(start_marker, end_marker, keep_end=True):
    global s
    i = s.index(start_marker)
    j = s.index(end_marker, i)
    s = s[:i] + (s[j:] if keep_end else s[j + len(end_marker):])

# 1. embedded flag
sub("""class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});
""",
"""class InsightsScreen extends StatefulWidget {
  /// True when this is drawn as the trends tab of AnalysisScreen: the screen
  /// then owns the header and the empty state, so the body is returned bare.
  final bool embedded;
  const InsightsScreen({super.key, this.embedded = false});
""")

# 2. one shell helper for the three returns
sub("""  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;""",
"""  /// The tab owns the header when this screen is drawn inside AnalysisScreen.
  Widget _shell(Widget body) {
    if (widget.embedded) return body;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.insights_insights,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: body,
    );
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;""")

sub("""      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.insights_insights,
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: EmptyState(
          icon: Icons.insights_outlined,
          message: l10n.insights_noDataYet,
          subMessage: l10n.insights_addSomeTransactions,
        ),
      );""",
"""      return _shell(EmptyState(
        icon: Icons.insights_outlined,
        message: l10n.insights_noDataYet,
        subMessage: l10n.insights_addSomeTransactions,
      ));""")

sub("""      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.insights_insights,
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );""",
"""      return _shell(const Center(child: CircularProgressIndicator()));""")

sub("""    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.insights_insights,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: RefreshIndicator(""",
"""    return _shell(RefreshIndicator(""")

sub("""        ]),
      ),
    ));
  }

  // Helper method `_buildTrendRows`""",
"""        ]),
      ),
    ));
  }

  // Helper method `_buildTrendRows`""")

# 3. the Wrapped banner: Wrapped is a tab now, not a card on this screen
cut("          // ── Expensy Wrapped Banner ─",
    "          // ── Selected period vs the equivalent window before it ──────")

# 4. six-month cash flow replaces the banner: same question, the trend over time
sub("          // ── Selected period vs the equivalent window before it ──────",
"""          // ── Cash flow over the last six months ─────────────────────
          // The month tab answers "what happened this month"; this answers
          // "which way is it going", so the two never report one window twice.
          _CashFlowTrendCard(
            app: app,
            cs: cs,
            isDark: isDark,
            l10n: l10n,
            fmt: fmt,
          ),
          const SizedBox(height: 16),

          // ── Selected period vs the equivalent window before it ──────""")

# 5. top three categories: the month tab owns the category split
cut("          // ── Top 3 categories ─",
    "          // ── Biggest single expense ─")

# 6. net worth: Net Worth has its own screen and reports its own figures
cut("          // ── Net Worth ───",
    "          // ── Loans ───")

# 7. locals that only those two blocks used
sub("    final topCats = data.topCats;\n", "")
sub("""    final liveTotalAssets = app.totalWealthAssets;
    final liveTotalLiabilities = app.totalWealthLiabilities;
    final liveNetWorth = app.liveNetWorth;
""", "")

# 8. imports that are no longer used
sub("import 'net_worth_screen.dart';\n", "")
sub("import 'wrapped_screen.dart';\n", "")

# 9. the cash-flow card itself
s += """
// ── class _CashFlowTrendCard ──────────────────────────────────────────────────
/// Income against spending for the last six complete-or-running months. Moved
/// here from the old Statistics screen: the month tab answers one month, this
/// answers which way the months are going, and the whole card opens the
/// transactions behind it.
class _CashFlowTrendCard extends StatelessWidget {
  final AppProvider app;
  final ColorScheme cs;
  final bool isDark;
  final AppLocalizations l10n;
  final String Function(double) fmt;

  const _CashFlowTrendCard({
    required this.app,
    required this.cs,
    required this.isDark,
    required this.l10n,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - 5 + i, 1));
    final income = <double>[];
    final expense = <double>[];
    for (final m in months) {
      final totals = FinancialAggregations.periodTotals(
        app.transactions,
        start: DateTime(m.year, m.month, 1),
        end: DateTime(m.year, m.month + 1, 1),
        resolveCurrency: app.txCurrency,
        convert: app.convertToMain,
      );
      income.add(totals.income);
      expense.add(totals.expense);
    }
    final maxY = [...income, ...expense].fold<double>(0, (a, b) => a > b ? a : b);
    final net = income.last - expense.last;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            AppHaptics.tap(context, HapticStrength.selection);
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => const TransactionsScreen()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(l10n.analysis_cashFlow6m,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        size: 18, color: cs.onSurface.withValues(alpha: 0.4)),
                  ]),
                  const SizedBox(height: 2),
                  Text(
                    l10n.analysis_cashFlow6mSub(fmt(net)),
                    style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.55)),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    _LegendDot(
                        color: kSuccessColor, label: l10n.insights_incomeLabel),
                    const SizedBox(width: 12),
                    _LegendDot(
                        color: kDangerColor,
                        label: l10n.insights_expensesLabel),
                  ]),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 150,
                    child: maxY <= 0
                        ? Center(
                            child: Text(
                              l10n.insights_noDataYet,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurface.withValues(alpha: 0.5)),
                            ),
                          )
                        : BarChart(BarChartData(
                            maxY: maxY * 1.15,
                            barGroups: [
                              for (var i = 0; i < months.length; i++)
                                BarChartGroupData(
                                  x: i,
                                  barsSpace: 2,
                                  barRods: [
                                    BarChartRodData(
                                        toY: income[i],
                                        color: kSuccessColor,
                                        width: 9,
                                        borderRadius: BorderRadius.circular(4)),
                                    BarChartRodData(
                                        toY: expense[i],
                                        color: kDangerColor,
                                        width: 9,
                                        borderRadius: BorderRadius.circular(4)),
                                  ],
                                ),
                            ],
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 22,
                                  getTitlesWidget: (val, _) {
                                    final idx = val.toInt();
                                    if (idx < 0 || idx >= months.length) {
                                      return const SizedBox();
                                    }
                                    return Text(
                                      DateFormat('MMM').format(months[idx]),
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  },
                                ),
                              ),
                            ),
                          )),
                  ),
                ]),
          ),
        ),
      ),
    );
  }
}

// ── class _LegendDot ──────────────────────────────────────────────────────────
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      );
}
"""

open(p, 'w', encoding='utf-8').write(s)
print('ok', orig_len, '->', len(s))
