// The README's screenshots, all of them, from one data set.
//
// Every image the README shows is drawn here from the same provider: the same
// accounts with the same balances, the same card, the same transactions, the
// same budgets, subscriptions, plans, circles and goals. One seed, one width
// (390 dp), one theme (light), so two screens can never disagree about a
// balance or a month's spending.
//
// The test also checks the figures it draws add up, and prints them as one JSON
// line tagged CANONICAL_FIGURES, so the numbers in the images can be checked
// against the seed without reading the pixels.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/aggregations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/accounts_screen.dart';
import 'package:expensy/screens/analysis_screen.dart';
import 'package:expensy/screens/budget_screen.dart';
import 'package:expensy/screens/card_instalments_screen.dart';
import 'package:expensy/screens/financial_calendar_screen.dart';
import 'package:expensy/screens/gam3ya_screen.dart';
import 'package:expensy/screens/goals_screen.dart';
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/screens/more_screen.dart';
import 'package:expensy/screens/recurring_screen.dart';
import 'package:expensy/screens/settings_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
  await inter.load();
  final tajawal = FontLoader(kArabicFontFamily);
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    tajawal.addFont(_fontBytes('assets/fonts/Tajawal-$weight.ttf'));
  }
  await tajawal.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
      await loader.load();
    }
  }
}

/// The one data set. Everything below is written through the provider's own
/// write paths and then read back through the same load() the app runs on
/// start, so every cache and derived figure is the one the app would show.
Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';

  // ── Accounts ────────────────────────────────────────────────────────────
  // Opening balances. Every balance the screens show is these plus the
  // transactions below, worked out by the app itself, so an account's balance
  // and its income and expense always tell the same story.
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 12000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 10000,
      currency: 'EGP',
      colorValue: 0xFF43A047));
  await app.addAccount(Account(
      id: 'acc_savings',
      name: 'Savings',
      type: 'savings',
      balance: 25000,
      currency: 'EGP',
      colorValue: 0xFF6D4C41));
  await app.addAccount(Account(
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    balance: 0,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    creditLimit: 60000,
    statementDay: 25,
    dueDay: 10,
  ));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // A day of this month, never in the future: the run date moves, the month's
  // shape does not.
  DateTime thisMonth(int d) =>
      DateTime(now.year, now.month, d > today.day ? today.day : d, 12);
  DateTime monthsAgo(int back, int d) =>
      DateTime(now.year, now.month - back, d > 28 ? 28 : d, 12);

  Future<void> tx(String id, String type, double amount, String note,
          String accountId, String categoryId, DateTime date) =>
      app.addTransaction(AppTransaction(
        id: id,
        type: type,
        amount: amount,
        description: note,
        accountId: accountId,
        categoryId: categoryId,
        date: date,
        currency: 'EGP',
      ));

  // ── This month, the month every screen reports ──────────────────────────
  await tx('tx_01', 'income', 24000, 'Salary', 'acc_cib', 'cw_inc_salary',
      thisMonth(1));
  await tx('tx_02', 'expense', 6500, 'Rent', 'acc_cib', 'cw_home',
      thisMonth(2));
  await tx('tx_03', 'expense', 1240, 'Carrefour', 'acc_cash',
      'cw_food_grocery', thisMonth(3));
  await tx('tx_04', 'expense', 620, 'Fuel', 'acc_cash', 'cw_vehicle_fuel',
      thisMonth(5));
  await tx('tx_05', 'expense', 480, 'Electricity', 'acc_cib',
      'cw_bills_utilities', thisMonth(6));
  await tx('tx_06', 'expense', 450, 'Home internet', 'acc_cib',
      'cw_bills_telecom', thisMonth(7));
  await tx('tx_07', 'expense', 260, 'Pharmacy', 'acc_cash',
      'cw_health_pharmacy', thisMonth(9));
  await tx('tx_08', 'income', 6500, 'Freelance project', 'acc_cib',
      'cw_inc_commission', thisMonth(10));
  await tx('tx_09', 'expense', 890, 'Spinneys', 'acc_cash', 'cw_food_grocery',
      thisMonth(11));
  await tx('tx_10', 'expense', 145, 'Café', 'acc_cash', 'cw_food_cafes',
      thisMonth(12));
  await tx('tx_11', 'expense', 380, 'Cinema', 'acc_cib', 'cw_lifestyle_dating',
      thisMonth(13));
  await tx('tx_12', 'expense', 350, 'Mobile bill', 'acc_cib', 'cw_bills_mobile',
      thisMonth(14));
  await tx('tx_13', 'expense', 180, 'Taxi', 'acc_cash', 'cw_transport_public',
      thisMonth(15));
  await tx('tx_14', 'expense', 640, 'Metro Market', 'acc_cash',
      'cw_food_grocery', thisMonth(16));
  await tx('tx_15', 'expense', 700, 'Gym', 'acc_cib', 'cw_health_fitness',
      thisMonth(17));
  await tx('tx_16', 'expense', 1150, 'Winter jacket', 'acc_cib',
      'cw_shopping_clothes', thisMonth(18));
  await tx('tx_17', 'expense', 420, 'Dinner out', 'acc_cib',
      'cw_food_restaurants', thisMonth(19));

  // ── Six months of history, so Trends has something to compare ───────────
  for (var back = 1; back <= 6; back++) {
    await tx('h_${back}_salary', 'income', 24000, 'Salary', 'acc_cib',
        'cw_inc_salary', monthsAgo(back, 1));
    if (back % 2 == 0) {
      await tx('h_${back}_free', 'income', 6500, 'Freelance project', 'acc_cib',
          'cw_inc_commission', monthsAgo(back, 10));
    }
    await tx('h_${back}_rent', 'expense', 6500, 'Rent', 'acc_cib', 'cw_home',
        monthsAgo(back, 2));
    await tx('h_${back}_groc', 'expense', 2400 + back * 120, 'Groceries',
        'acc_cib', 'cw_food_grocery', monthsAgo(back, 6));
    await tx('h_${back}_fuel', 'expense', 580, 'Fuel', 'acc_cib',
        'cw_vehicle_fuel', monthsAgo(back, 9));
    await tx('h_${back}_bills', 'expense', 1180, 'Bills', 'acc_cib',
        'cw_bills_utilities', monthsAgo(back, 12));
    await tx('h_${back}_health', 'expense', 400, 'Pharmacy', 'acc_cib',
        'cw_health_pharmacy', monthsAgo(back, 15));
    await tx('h_${back}_fun', 'expense', 350, 'Outing', 'acc_cib',
        'cw_lifestyle_dating', monthsAgo(back, 18));
    await tx('h_${back}_shop', 'expense', 900, 'Shopping', 'acc_cib',
        'cw_shopping', monthsAgo(back, 22));
    await tx('h_${back}_food', 'expense', 300, 'Restaurant', 'acc_cib',
        'cw_food_restaurants', monthsAgo(back, 25));
  }

  // ── Budgets, on the categories the month actually spends in ─────────────
  await app.addBudget(Budget(
      id: 'b_home',
      categoryId: 'cw_home',
      amount: 7000,
      period: 'monthly',
      createdAt: monthsAgo(6, 1)));
  await app.addBudget(Budget(
      id: 'b_food',
      categoryId: 'cw_food',
      amount: 6000,
      period: 'monthly',
      createdAt: monthsAgo(6, 1),
      allowRollover: true));
  await app.addBudget(Budget(
      id: 'b_bills',
      categoryId: 'cw_bills',
      amount: 2500,
      period: 'monthly',
      createdAt: monthsAgo(6, 1)));
  await app.addBudget(Budget(
      id: 'b_shopping',
      categoryId: 'cw_shopping',
      amount: 2000,
      period: 'monthly',
      createdAt: monthsAgo(6, 1)));
  await app.addBudget(Budget(
      id: 'b_vehicle',
      categoryId: 'cw_vehicle',
      amount: 1500,
      period: 'monthly',
      createdAt: monthsAgo(6, 1)));
  await app.addBudget(Budget(
      id: 'b_health',
      categoryId: 'cw_health',
      amount: 1500,
      period: 'monthly',
      createdAt: monthsAgo(6, 1)));
  await app.addBudget(Budget(
      id: 'b_lifestyle',
      categoryId: 'cw_lifestyle',
      amount: 1000,
      period: 'monthly',
      createdAt: monthsAgo(6, 1)));
  await app.addBudget(Budget(
      id: 'b_transport',
      categoryId: 'cw_transport',
      amount: 600,
      period: 'monthly',
      createdAt: monthsAgo(6, 1)));

  // ── Subscriptions ───────────────────────────────────────────────────────
  await app.addRecurring(RecurringPayment(
    id: 'rec_internet',
    name: 'Home internet',
    accountId: 'acc_cib',
    categoryId: 'cw_bills_telecom',
    amount: 450,
    freqVal: 1,
    freqUnit: 'months',
    startDate: monthsAgo(8, 7),
    nextDate: today.add(const Duration(days: 3)),
    paidPayments: 8,
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_mobile',
    name: 'Mobile line',
    accountId: 'acc_cib',
    categoryId: 'cw_bills_mobile',
    amount: 250,
    freqVal: 1,
    freqUnit: 'months',
    startDate: monthsAgo(8, 14),
    nextDate: today.add(const Duration(days: 6)),
    paidPayments: 8,
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_spotify',
    name: 'Spotify',
    accountId: 'acc_cib',
    categoryId: 'cw_bills_subs',
    amount: 79,
    freqVal: 1,
    freqUnit: 'months',
    startDate: monthsAgo(8, 30),
    nextDate: today.add(const Duration(days: 11)),
    paidPayments: 8,
  ));

  // ── Instalment plans, both on the card, paid down part way ──────────────
  await app.addRecurring(RecurringPayment(
    id: 'plan_phone',
    name: 'iPhone 17',
    accountId: 'acc_card',
    categoryId: 'cw_shopping_electronics',
    amount: 2100,
    freqVal: 1,
    freqUnit: 'months',
    startDate: monthsAgo(8, 5),
    nextDate: today.add(const Duration(days: 6)),
    endDate: monthsAgo(-3, 5),
    paidPayments: 8,
    recurringType: 'installment',
  ));
  await app.addRecurring(RecurringPayment(
    id: 'plan_sofa',
    name: 'Living room sofa',
    accountId: 'acc_card',
    categoryId: 'cw_home_supplies',
    amount: 1250,
    freqVal: 1,
    freqUnit: 'months',
    startDate: monthsAgo(4, 20),
    nextDate: today.add(const Duration(days: 1)),
    endDate: monthsAgo(-1, 20),
    paidPayments: 4,
    recurringType: 'installment',
  ));

  // ── Circles ─────────────────────────────────────────────────────────────
  await app.addGam3ya(Gam3ya(
    id: 'g_office',
    name: 'Office circle',
    monthlyAmount: 2000,
    durationMonths: 10,
    startDate: monthsAgo(2, 25),
    monthsPaid: 2,
    turnMonth: 4,
    accountId: 'acc_cib',
    currency: 'EGP',
    memberCount: 10,
  ));
  await app.addGam3ya(Gam3ya(
    id: 'g_family',
    name: 'Family circle',
    monthlyAmount: 1500,
    durationMonths: 12,
    startDate: monthsAgo(5, 25),
    monthsPaid: 5,
    turnMonth: 7,
    accountId: 'acc_cib',
    currency: 'EGP',
    memberCount: 12,
  ));

  // ── Goals: targets set, nothing saved into them yet. Money moved into a
  // goal leaves the accounts but stays in net worth, so an unfunded goal is
  // the one state where Home's net worth is exactly the accounts minus what
  // Home states is owed. ───────────────────────────────────────────────────
  await app.addSavingsGoal(SavingsGoal(
    id: 'goal_laptop',
    name: 'MacBook',
    targetAmount: 65000,
    currency: 'EGP',
    colorValue: 0xFF6A1B9A,
    monthlyTarget: 5000,
    targetDate: DateTime(now.year, now.month + 10, 1),
    createdAt: monthsAgo(1, 10),
  ));
  await app.addSavingsGoal(SavingsGoal(
    id: 'goal_trip',
    name: 'Alexandria weekend',
    targetAmount: 6000,
    currency: 'EGP',
    colorValue: 0xFF2E7D32,
    monthlyTarget: 1000,
    targetDate: DateTime(now.year, now.month + 4, 1),
    createdAt: monthsAgo(1, 12),
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';
  app.settings.homeLayout = const [
    'netWorth:l',
    'safeToSpend:l',
    'accounts:l',
    'monthSpend:s',
    'recurring:s',
    'debts:m',
    'instalments:s',
    'gam3ya:s',
    'upcoming:m',
    'budgets:m',
    'quickLog:l',
  ];
  return app;
}

Widget _app(AppProvider app, Widget child, {String locale = 'en'}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(locale),
        theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
        home: RepaintBoundary(key: _shotKey, child: child),
      ),
    );

/// Pumps in fixed steps. Count-up figures and the trends maths (which runs off
/// the main isolate) never settle, so pumpAndSettle is not an option.
Future<void> _settle(WidgetTester tester, {bool waitForIsolate = false}) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (waitForIsolate) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/screenshots').createSync(recursive: true);
    File('build/screenshots/$name.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });
  expect(File('build/screenshots/$name.png').lengthSync(), greaterThan(20000));
}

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

  testWidgets('every README screen, one seed, 390 dp, light', (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'Expensy',
      packageName: 'com.ma.expensy',
      version: '1.10.22',
      buildNumber: '73',
      buildSignature: '',
    );
    await _loadFonts();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);

    final app = await _seed();

    // ── The figures the images must agree on ──────────────────────────────
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 1);
    final month = FinancialAggregations.periodTotals(
      app.transactions,
      start: monthStart,
      end: monthEnd,
      resolveCurrency: app.txCurrency,
      convert: app.convertToMain,
    );
    final byCategory = FinancialAggregations.categoryTotals(
      app.transactions,
      start: monthStart,
      end: monthEnd,
      type: 'expense',
      resolveCurrency: app.txCurrency,
      convert: app.convertToMain,
      resolveCategoryBucket: app.rootCategoryIdOf,
    );
    final categorySum =
        byCategory.values.fold<double>(0, (sum, v) => sum + v);
    final balances =
        app.accounts.fold<double>(0, (sum, a) => sum + a.balance);
    final positive =
        app.accounts.where((a) => a.balance > 0).fold<double>(0, (s, a) => s + a.balance);

    final monthCategories = <String, double>{};
    for (final entry in byCategory.entries) {
      final name = app.categoryById(entry.key)?.name ?? entry.key;
      monthCategories[name] = (monthCategories[name] ?? 0) + entry.value;
    }

    final figures = <String, Object?>{
      'accounts': {
        for (final a in app.accounts) a.name: a.balance,
      },
      'accountsTotal': app.totalBalance,
      'accountsSum': balances,
      'cardsOwed': app.totalCardsOwed,
      'assets': app.totalWealthAssets,
      'liabilities': app.totalWealthLiabilities,
      'instalmentCommitments': app.totalInstalmentCommitments,
      'goalSavings': app.totalSaved,
      'netWorth': app.liveNetWorth,
      'monthIncome': month.income,
      'monthExpense': month.expense,
      'monthNet': month.net,
      'monthCategories': monthCategories,
      'categorySum': categorySum,
      'savingsRatePct': month.income > 0
          ? ((month.income - month.expense) / month.income * 100)
          : null,
    };
    // ignore: avoid_print
    print('CANONICAL_FIGURES ${jsonEncode(figures)}');

    // The equations the images are read against.
    expect(app.totalBalance, closeTo(balances, 0.001),
        reason: 'the accounts total is the sum of the account balances');
    expect(app.totalWealthAssets, closeTo(positive, 0.001),
        reason: 'net worth assets are the positive account balances');
    expect(app.liveNetWorth,
        closeTo(app.totalWealthAssets - app.totalWealthLiabilities, 0.001),
        reason: 'net worth is assets minus liabilities');
    expect(app.liveNetWorth, closeTo(app.totalBalance - app.totalWealthLiabilities, 0.001),
        reason: 'with no card debt, net worth is the accounts total minus what Home states is owed');
    expect(categorySum, closeTo(month.expense, 0.001),
        reason: 'the category donut adds up to the month expenses');
    expect(app.totalSaved, closeTo(0, 0.001),
        reason: 'no goal money is held outside the accounts in this set');

    // ── The images ────────────────────────────────────────────────────────
    await tester.pumpWidget(_app(app, const HomeScreen()));
    await _settle(tester);
    await _capture(tester, 'home');

    await tester.pumpWidget(_app(app, const AccountsScreen()));
    await _settle(tester);
    await _capture(tester, 'accounts');

    await tester.pumpWidget(_app(app, const TransactionsScreen()));
    await _settle(tester);
    await _capture(tester, 'transactions');

    await tester.pumpWidget(_app(
        app, const AnalysisScreen(key: ValueKey('analysis-month'))));
    await _settle(tester, waitForIsolate: true);
    await _capture(tester, 'analysis');

    await tester.pumpWidget(_app(
        app,
        const AnalysisScreen(
            key: ValueKey('analysis-trends'),
            initialTab: AnalysisScreen.trendsTab)));
    await _settle(tester, waitForIsolate: true);
    await _capture(tester, 'analysis-trends');

    await tester.pumpWidget(_app(app, const BudgetScreen()));
    await _settle(tester);
    await _capture(tester, 'budgets');

    await tester.pumpWidget(_app(app, const FinancialCalendarScreen()));
    await _settle(tester);
    await _capture(tester, 'calendar');

    await tester.pumpWidget(_app(app, const RecurringScreen()));
    await _settle(tester);
    await _capture(tester, 'recurring');

    await tester.pumpWidget(_app(app, const GoalsScreen()));
    await _settle(tester);
    await _capture(tester, 'goals');

    await tester.pumpWidget(_app(app, const Gam3yaScreen()));
    await _settle(tester);
    await _capture(tester, 'circles');

    await tester.pumpWidget(_app(app, const CardInstalmentsScreen()));
    await _settle(tester);
    await _capture(tester, 'instalments');

    await tester.pumpWidget(_app(app, const MoreScreen()));
    await _settle(tester);
    await _capture(tester, 'more');

    await tester.pumpWidget(_app(app, const SettingsScreen()));
    await _settle(tester);
    await _capture(tester, 'settings');

    await tester.pumpWidget(_app(app, const HomeScreen(), locale: 'ar'));
    await _settle(tester);
    await _capture(tester, 'home-ar');

    await tester.pumpWidget(_app(
        app,
        const AnalysisScreen(key: ValueKey('analysis-ar')),
        locale: 'ar'));
    await _settle(tester, waitForIsolate: true);
    await _capture(tester, 'analysis-ar');
  });
}
