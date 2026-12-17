import re, sys

p = 'lib/screens/statistics_screen.dart'
s = open(p, encoding='utf-8').read()
orig = s

def sub(old, new, count=1):
    global s
    if old not in s:
        sys.exit('MISSING ANCHOR:\n' + old[:200])
    s = s.replace(old, new, count)

# R1 import
sub("import '../utils/haptics.dart';\n",
    "import '../utils/haptics.dart';\nimport 'transactions_screen.dart';\n")

# R2 widget class
sub("""class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});
""",
"""class StatisticsScreen extends StatefulWidget {
  /// True when this is drawn as the first tab of AnalysisScreen: the screen
  /// then owns the header and the empty state, so the body is returned bare.
  final bool embedded;
  const StatisticsScreen({super.key, this.embedded = false});
""")

# R3 fields
sub("  List<BarChartGroupData> _barGroups = [];\n", "")
sub("  List<DateTime> _months = [];\n", "")

# R4 computation of the 6-month chart (moved to the trends tab)
start = s.index("    final now = DateTime.now();\n    _months = List.generate")
end = s.index("          barsSpace: 2);\n    }).toList();\n", start)
end += len("          barsSpace: 2);\n    }).toList();\n")
s = s[:start] + s[end:]

# R5 the 6-month bar chart card
start = s.index("          // ── 6-month bar chart ─")
end = s.index("          // ── Expense pie ─", start)
s = s[:start] + s[end:]

# R6 summary cards
sub("""          // ── Summary cards ─────────────────────────────────────────────
          Row(children: [
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_income,
                    value: fmt(_income),
                    color: kSuccessColor,
                    isDark: isDark)),
            const SizedBox(width: 8),
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_expenses,
                    value: fmt(_expense),
                    color: kDangerColor,
                    isDark: isDark)),
            const SizedBox(width: 8),
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_net,
                    value: fmt(_income - _expense),
                    color: _income >= _expense ? kAssetsColor : kWarningColor,
                    isDark: isDark)),
          ]),
          const SizedBox(height: 16),
""",
"""          // ── Summary cards ─────────────────────────────────────────────
          // Four figures for the chosen month. Each one opens the transactions
          // behind it, so no number is a dead end.
          Row(children: [
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_income,
                    value: fmt(_income),
                    color: kSuccessColor,
                    isDark: isDark,
                    onTap: () => _openLedger(type: 'income'))),
            const SizedBox(width: 8),
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_expenses,
                    value: fmt(_expense),
                    color: kDangerColor,
                    isDark: isDark,
                    onTap: () => _openLedger(type: 'expense'))),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: _StatCard(
                    label: l10n.analysis_savingsRate,
                    value: _savingsRateLabel(),
                    color: kWarningColor,
                    isDark: isDark,
                    onTap: () => _openLedger(type: 'all'))),
            const SizedBox(width: 8),
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_net,
                    value: fmt(_income - _expense),
                    color: _income >= _expense ? kAssetsColor : kWarningColor,
                    isDark: isDark,
                    onTap: () => _openLedger(type: 'all'))),
          ]),
          const SizedBox(height: 16),
""")

# R9 legend rows become a way into the category's transactions
sub("""                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [""",
"""                          final catId = _expBycatId[e.value.key];
                          return InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: catId == null
                                ? null
                                : () {
                                    AppHaptics.tap(
                                        context, HapticStrength.selection);
                                    Navigator.push(
                                      context,
                                      ExpensyRoute(
                                        builder: (_) => TransactionsScreen(
                                          initialCategoryId: catId,
                                          initialAccountId: _filterAccountId,
                                        ),
                                      ),
                                    );
                                  },
                            child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [""")

sub("""                                ]),
                          );
                        }),
                      ]),""",
"""                                ]),
                          ),
                          );
                        }),
                      ]),""")

# R7 _StatCard gets a tap target
sub("""class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final bool isDark;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.isDark});
  @override
  Widget build(BuildContext context) => Container(
""",
"""class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final bool isDark;
  final VoidCallback? onTap;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.isDark,
      this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
""")

sub("""        ]),
      );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ]);
}
""",
"""        ]),
      ));
}
""")

# R10 body without a Scaffold when embedded
sub("""    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statistics_statistics,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
""",
"""    final content = SingleChildScrollView(
""")

sub("""          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}
""",
"""          const SizedBox(height: 40),
        ]),
      );

    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statistics_statistics,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: content,
    );
  }

  /// Share of the month's income that was not spent. Nothing is shown when no
  /// income was recorded, because a rate against zero would be invented.
  String _savingsRateLabel() {
    if (_income <= 0) return '—';
    return '${((_income - _expense) / _income * 100).toStringAsFixed(0)}%';
  }

  /// Opens the ledger on the transactions behind a figure.
  void _openLedger({required String type}) {
    AppHaptics.tap(context, HapticStrength.selection);
    Navigator.push(
      context,
      ExpensyRoute(
        builder: (_) => TransactionsScreen(
          initialType: type,
          initialAccountId: _filterAccountId,
        ),
      ),
    );
  }
}
""")

open(p, 'w', encoding='utf-8').write(s)
print('ok', len(orig), '->', len(s))
