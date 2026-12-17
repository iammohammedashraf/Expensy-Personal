// note: One Analysis screen for the whole app: this month, trends, year by
// year, and Expensy Wrapped as a fourth tab. It replaces the three separate
// screens (Statistics, Insights, Yearly Analysis) and the permanent Wrapped
// card, so no figure is reported twice and there is one header and one empty
// state for every question the screen answers.
// lib/screens/analysis_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../widgets/shared_widgets.dart';
import 'insights_screen.dart';
import 'statistics_screen.dart';
import 'wrapped_screen.dart';
import 'yearly_analysis_screen.dart';

class AnalysisScreen extends StatefulWidget {
  /// Opens on a given tab, so a shortcut elsewhere can land on the question it
  /// answers instead of always on the first tab.
  final int initialTab;

  const AnalysisScreen({super.key, this.initialTab = monthTab});

  static const int monthTab = 0;
  static const int trendsTab = 1;
  static const int yearTab = 2;
  static const int wrappedTab = 3;
  static const int tabCount = 4;

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: AnalysisScreen.tabCount,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, AnalysisScreen.tabCount - 1).toInt(),
  );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();

    // One empty state for the whole screen: every tab answers a question about
    // recorded transactions, so with none recorded there is nothing to split
    // between four different "no data" messages.
    final hasData = app.transactions.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.analysis_title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: false,
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurface.withValues(alpha: 0.6),
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          tabs: [
            Tab(text: l10n.analysis_tabMonth),
            Tab(text: l10n.analysis_tabTrends),
            Tab(text: l10n.analysis_tabYear),
            Tab(text: l10n.analysis_tabWrapped),
          ],
        ),
      ),
      body: !hasData
          ? EmptyState(
              icon: Icons.analytics_outlined,
              message: l10n.analysis_empty,
              subMessage: l10n.analysis_emptySub,
            )
          : TabBarView(
              controller: _tabs,
              children: const [
                StatisticsScreen(embedded: true),
                InsightsScreen(embedded: true),
                YearlyAnalysisScreen(embedded: true),
                WrappedScreen(embedded: true),
              ],
            ),
    );
  }
}
