// One Analysis screen, four tabs, one header and one empty state: this test
// checks the merge itself (the old screens are gone from the hub, the tabs
// render the real bodies, the figures come from recorded transactions) and the
// new entry points that came with it.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/analysis_screen.dart';
import 'package:expensy/screens/insights_screen.dart';
import 'package:expensy/screens/position_screen.dart';
import 'package:expensy/screens/more_screen.dart';
import 'package:expensy/screens/net_worth_screen.dart';
import 'package:expensy/widgets/entry_card.dart';
import 'package:expensy/screens/statistics_screen.dart';
import 'package:expensy/screens/wrapped_screen.dart';
import 'package:expensy/screens/yearly_analysis_screen.dart';

import 'support/test_theme.dart';

AppProvider _seededProvider({bool withTransactions = true}) {
  final app = AppProvider();
  final now = DateTime.now();

  app.accounts.clear();
  app.accounts.addAll([
    Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4200,
      currency: 'EGP',
      colorValue: 0xFF43A047,
    ),
    Account(
      id: 'acc_bank',
      name: 'CIB',
      type: 'bank',
      balance: 18250,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
    ),
  ]);

  app.categories.clear();
  app.categories.addAll([
    AppCategory(
        id: 'cat_salary', name: 'Salary', type: 'income', colorValue: 0xFF2E7D32),
    AppCategory(
        id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0xFFE65100),
    AppCategory(
        id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A),
  ]);

  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  app.transactions.clear();
  if (withTransactions) {
    // This month: 10,000 in, 2,500 out, so the savings rate is 75%.
    app.transactions.addAll([
      AppTransaction(
        id: 'tx_salary',
        type: 'income',
        amount: 10000,
        description: 'Salary',
        accountId: 'acc_bank',
        categoryId: 'cat_salary',
        date: DateTime(now.year, now.month, 1, 9),
        currency: 'EGP',
      ),
      AppTransaction(
        id: 'tx_food',
        type: 'expense',
        amount: 1500,
        description: 'Groceries',
        accountId: 'acc_cash',
        categoryId: 'cat_food',
        date: DateTime(now.year, now.month, 3, 13),
        currency: 'EGP',
      ),
      AppTransaction(
        id: 'tx_home',
        type: 'expense',
        amount: 1000,
        description: 'Rent top-up',
        accountId: 'acc_bank',
        categoryId: 'cat_home',
        date: DateTime(now.year, now.month, 5, 18),
        currency: 'EGP',
      ),
      // Last month, so the trend tabs have a second window to compare against.
      AppTransaction(
        id: 'tx_food_prev',
        type: 'expense',
        amount: 900,
        description: 'Groceries',
        accountId: 'acc_cash',
        categoryId: 'cat_food',
        date: DateTime(now.year, now.month - 1, 12, 11),
        currency: 'EGP',
      ),
    ]);
  }

  app.assets.clear();
  app.assets.add(AssetItem(
      id: 'asset_car', name: 'Car', value: 220000, currency: 'EGP'));

  return app;
}

Widget _wrap(AppProvider app, Widget child) => ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: child,
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('the screen carries three of the four questions as tabs',
      (tester) async {
    final app = _seededProvider();
    await tester.pumpWidget(_wrap(app, const AnalysisScreen()));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Analysis'), findsOneWidget);
    final bar = tester.widget<TabBar>(find.byType(TabBar));
    expect(bar.tabs.length, 3);
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('Year by year'), findsOneWidget);
    expect(find.text('Wrapped'), findsOneWidget);
    // Trends is the Past band's now, so the tab is gone from here.
    expect(find.text('Trends'), findsNothing);

    // The first tab is the month view, and it is the real Statistics body
    // drawn without a second header of its own.
    expect(find.byType(StatisticsScreen), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });

  testWidgets('this month shows income, spend, savings rate and the split',
      (tester) async {
    final app = _seededProvider();
    await tester.pumpWidget(_wrap(app, const AnalysisScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Income'), findsWidgets);
    expect(find.text('Expenses'), findsWidgets);
    expect(find.text('Savings rate'), findsOneWidget);
    // 10,000 in, 2,500 out, recorded in this month only.
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Expenses by Category'), findsOneWidget);
  });

  testWidgets('trends moved to the Past band and still draws what it drew',
      (tester) async {
    // Tall enough that the Past band is built and its row is findable.
    tester.view.physicalSize = const Size(1200, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = _seededProvider();
    await tester.pumpWidget(_wrap(app, const PositionScreen()));
    // The Past band runs the same engine Insights ran, through compute() off
    // the main isolate, so pump in steps instead of settling.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // The band carries the row, and it is the only door to the old tab's body.
    expect(find.text('Trends'), findsOneWidget);
    // The row is built but sits below the fold: a tap at its centre would land
    // outside the screen and open nothing.
    await tester.ensureVisible(find.text('Trends'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Trends'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // The sheet draws the body Trends drew: the same screen, on the same
    // engine, opening on the shared period control.
    expect(find.byType(InsightsScreen), findsOneWidget);
    expect(find.text('Select Period'), findsOneWidget);
  });

  testWidgets('year tab and wrapped tab are the real screens, embedded',
      (tester) async {
    final app = _seededProvider();
    await tester.pumpWidget(_wrap(app, const AnalysisScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Year by year'));
    await tester.pumpAndSettle();
    expect(find.byType(YearlyAnalysisScreen), findsOneWidget);

    await tester.tap(find.text('Wrapped'));
    await tester.pumpAndSettle();
    expect(find.byType(WrappedScreen), findsOneWidget);
    // Embedded, the story has no close button of its own: the tab is the way out.
    expect(find.byIcon(Icons.close_rounded), findsNothing);
  });

  testWidgets('one empty state covers every tab when nothing is recorded',
      (tester) async {
    final app = _seededProvider(withTransactions: false);
    await tester.pumpWidget(_wrap(app, const AnalysisScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Nothing to analyse yet'), findsOneWidget);
    expect(find.byType(TabBarView), findsNothing);
  });

  testWidgets('the More hub lists one Analysis card and nothing that reports it twice',
      (tester) async {
    // Tall enough for every card to be built: the hub is a lazy sliver grid.
    tester.view.physicalSize = const Size(1200, 5400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = _seededProvider();
    await tester.pumpWidget(_wrap(app, const MoreScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Analysis'), findsOneWidget);
    expect(find.text('Statistics'), findsNothing);
    expect(find.text('Insights'), findsNothing);
    expect(find.text('Yearly Analysis'), findsNothing);
    expect(find.text('Expensy Wrapped'), findsNothing);
    // The hub carries no counter any more: the header that read "N financial
    // tools & preferences" is gone with the gear, so the four names above and
    // the one Analysis card are the whole proof that nothing reports twice.
  });

  testWidgets('Net Worth offers the add-asset entry point', (tester) async {
    final app = _seededProvider();
    await tester.pumpWidget(_wrap(app, const NetWorthScreen()));
    await tester.pumpAndSettle();

    // One in the app bar, one in the quick-nav row, both opening the sheet.
    expect(find.byTooltip('Add Asset'), findsOneWidget);
    await tester.tap(find.byTooltip('Add Asset'));
    await tester.pumpAndSettle();
    // The asset sheet opens in place, on the same entry card the Assets
    // screen uses, instead of sending the user to another screen to add one.
    // The card has no bare text box: the value is the hero and each field is a
    // row that opens its own editor.
    expect(find.byType(EntryCard), findsOneWidget);
    expect(find.text('Value'), findsWidgets);
  });
}
