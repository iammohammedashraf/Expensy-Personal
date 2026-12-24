// Two complaints from the home screen, proved with fixtures:
//   1. the month tile printed "No spending yet this month" under 2,812.68,
//   2. the net worth card printed -77.00 for a window that is one day long
//      while the tile below it covered the whole month.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/aggregations.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/home/net_worth_card.dart';
import 'package:expensy/widgets/home/home_dashboard.dart';
import 'package:expensy/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  /// His screen: a cycle that starts today, 2,812.68 spent earlier this month,
  /// and today one income and one bigger expense.
  Future<AppProvider> seed() async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'acc_bank',
        name: 'Bank',
        type: 'bank',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    final expenseCat = app.categories.firstWhere((c) => c.type == 'expense').id;
    final incomeCat = app.categories.firstWhere((c) => c.type == 'income').id;
    final now = DateTime.now();
    Future<void> tx(String id, String type, double amount, DateTime date) =>
        app.addTransaction(AppTransaction(
          id: id,
          type: type,
          amount: amount,
          description: id,
          accountId: 'acc_bank',
          categoryId: type == 'income' ? incomeCat : expenseCat,
          date: date,
        ));
    await tx('earlier', 'expense', 2812.68, DateTime(now.year, now.month, 5));
    await tx('in', 'income', 423.0, DateTime(now.year, now.month, now.day));
    await tx('out', 'expense', 500.0, DateTime(now.year, now.month, now.day));
    await app.load();
    app.settings.currency = 'EGP';
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    await app.setPeriod(
        type: 'cycle',
        cycleVal: 1,
        cycleUnit: 'months',
        cycleStart: '${now.year}-$month-$day');
    return app;
  }

  double netOf(AppProvider app) {
    final range = app.periodRange;
    return FinancialAggregations.periodTotals(
      app.transactions,
      start: range.from,
      end: range.to?.add(const Duration(days: 1)),
      resolveCurrency: app.txCurrency,
      convert: app.convertToMain,
    ).net;
  }

  test('the card line is the net of the selected window, not spending',
      () async {
    final app = await seed();
    final range = app.periodRange;
    expect(range.from, isNotNull);
    // The cycle starts today, so the window the card speaks for is one day.
    final to = range.to!;
    expect(range.from, DateTime(to.year, to.month, to.day));
    // Income 423 less spending 500 today: the -77.00 he saw.
    expect(netOf(app), closeTo(-77.0, 0.005));
  });

  test('the tile below it covers the whole month, so the two never match',
      () async {
    final app = await seed();
    final now = DateTime.now();
    final monthSpend = FinancialAggregations.periodTotals(
      app.transactions,
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month + 1, 1),
      resolveCurrency: app.txCurrency,
      convert: app.convertToMain,
    ).expense;
    // 2,812.68 earlier this month plus 500 today.
    expect(monthSpend, closeTo(3312.68, 0.005));
    // The card says -77.00 at the same instant. Both are right; they answer
    // different questions over different windows.
    expect(netOf(app), closeTo(-77.0, 0.005));
  });

  test('a quiet line is printed only when this month is actually quiet', () {
    // His screen: 2,812.68 spent this month, nothing last month to compare.
    final line = monthCompareLine(thisMonth: 2812.68, lastSame: 0);
    // The trailing words were dropped with the Arabic table: " to compare"
    // is not in it, so on an Arabic screen the sentence kept them in English.
    // The line is complete without them in both languages.
    expect(line.text, 'No spending last month');
    expect(line.pct, isNull);

    // Nothing spent this month: now the quiet line is the true one.
    final quiet = monthCompareLine(thisMonth: 0, lastSame: 900);
    expect(quiet.text, 'No spending yet this month');

    // Both months have spending: the percentage, signed.
    expect(monthCompareLine(thisMonth: 300, lastSame: 200).text,
        '+50% vs same days last month');
    expect(monthCompareLine(thisMonth: 200, lastSame: 300).text,
        '-33% vs same days last month');
  });

  testWidgets('the card names its window: today for a one-day cycle',
      (tester) async {
    final app = await seed();
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: NetWorthCard()),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 900));
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((w) => w.data ?? '')
        .toList();
    // The window is one day, so the line says today, not "in this period".
    // The card writes the amount through the one builder, so the expectation
    // is that builder's string and not a copy of what it happens to emit: an
    // outer isolate, the figure in its own, the unit in its own.
    expect(texts, contains('${formatAmount(-77, 'EGP')} today'));
  });

  testWidgets('a quiet day says so in the same window', (tester) async {
    final app = await seed();
    final now = DateTime.now();
    // The seed leaves the day at -77.00; this income squares it to nothing.
    await app.addTransaction(AppTransaction(
      id: 'square',
      type: 'income',
      amount: 77,
      description: 'square',
      accountId: 'acc_bank',
      categoryId: app.categories.firstWhere((c) => c.type == 'income').id,
      date: DateTime(now.year, now.month, now.day),
    ));
    await app.load();
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: NetWorthCard()),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 900));
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((w) => w.data ?? '')
        .toList();
    expect(texts, contains('No change in net worth today'));
  });
}
