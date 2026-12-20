// Pass 1 + Pass 2 of the handoff spec:
//  - Insights metrics follow the selected period (comparison window, daily
//    average divisor, forecast gating) instead of hardcoded calendar months.
//  - Account bubbles open details & history, not the edit sheet.
//  - Home carries three obligation buckets (Debts & Loans, Instalment, Gam3ya)
//    plus Cards and Recurring.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';
import 'package:expensy/screens/insights_screen.dart';
import 'package:expensy/widgets/home/accounts_overview.dart';
import 'package:expensy/widgets/home/home_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

AppTransaction tx({
  required String id,
  required String type,
  required double amount,
  required DateTime date,
  String accountId = 'acc-1',
  String categoryId = 'cat_food',
  String description = 'x',
}) =>
    AppTransaction(
      id: id,
      type: type,
      amount: amount,
      description: description,
      accountId: accountId,
      categoryId: categoryId,
      date: date,
    );

InsightsData run({
  required List<AppTransaction> txs,
  required DateTime now,
  DateTime? from,
  DateTime? to,
}) =>
    computeInsights(InsightsPayload(
      txs: txs,
      splitsByTxId: const {},
      mainCurrency: 'EGP',
      rates: const {},
      accountCurrencies: const {'acc-1': 'EGP'},
      now: now,
      parentByCatId: const {},
      periodFrom: from,
      periodTo: to,
    ));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Widget harness(Widget child) => ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: child),
        ),
      );

  group('Insights follow the selected period', () {
    test('custom historical range compares against the equal window before it',
        () {
      final now = DateTime(2026, 11, 30);
      final from = DateTime(2026, 9, 1);
      final to = DateTime(2026, 10, 31);
      final data = run(
        now: now,
        from: from,
        to: to,
        txs: [
          tx(id: 'a', type: 'expense', amount: 100, date: DateTime(2026, 9, 15)),
          tx(id: 'b', type: 'income', amount: 500, date: DateTime(2026, 10, 5)),
          // Previous equal window: 2 Jul - 31 Aug.
          tx(id: 'c', type: 'expense', amount: 300, date: DateTime(2026, 7, 15)),
          // Outside both windows.
          tx(id: 'd', type: 'expense', amount: 900, date: DateTime(2026, 11, 20)),
        ],
      );

      expect(data.periodTxs.length, 2);
      expect(data.prevTxs.length, 1);
      expect(data.thisExp, 100);
      expect(data.lastExp, 300);
      expect(data.thisInc, 500);
      expect(data.periodDays, 61);
      expect(data.daysElapsed, 61);
      expect(data.isCurrentPeriod, isFalse);
      expect(data.periodStart, DateTime(2026, 9, 1));
      expect(data.periodEnd, DateTime(2026, 10, 31));
      expect(data.prevStart, DateTime(2026, 7, 2));
      expect(data.prevEnd, DateTime(2026, 8, 31));
      expect(data.dailyAverage, closeTo(100 / 61, 1e-9));
      expect(data.pctChange, closeTo(-66.666, 0.01));
      // Top categories and biggest expense come from the period only.
      expect(data.biggestTx!.id, 'a');
      expect(data.thisCatMap['cat_food'], 100);
    });

    test('a period that runs to today keeps the forecast and counts elapsed days',
        () {
      final now = DateTime(2026, 11, 30);
      final data = run(
        now: now,
        from: DateTime(2026, 11, 21),
        to: null,
        txs: [
          tx(id: 'a', type: 'expense', amount: 200, date: DateTime(2026, 11, 25)),
        ],
      );
      expect(data.periodDays, 10);
      expect(data.daysElapsed, 10);
      expect(data.isCurrentPeriod, isTrue);
      expect(data.dailyAverage, 20);
    });

    test('all-time period starts at the first transaction', () {
      final now = DateTime(2026, 11, 30);
      final data = run(
        now: now,
        txs: [
          tx(id: 'a', type: 'expense', amount: 50, date: DateTime(2026, 3, 4)),
          tx(id: 'b', type: 'expense', amount: 70, date: DateTime(2026, 11, 2)),
        ],
      );
      expect(data.periodStart, DateTime(2026, 3, 4));
      expect(data.periodEnd, DateTime(2026, 11, 30));
      expect(data.thisExp, 120);
      expect(data.isCurrentPeriod, isTrue);
    });
  });

  group('Account bubbles', () {
    testWidgets('tapping a bubble opens account details and history',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      provider.settings = AppSettings(periodType: 'all');
      provider.accounts = [
        Account(
          id: 'acc-1',
          name: 'CIB',
          type: 'bank',
          balance: 5000,
          colorValue: 0xFF2A9D8F,
        ),
        Account(
          id: 'acc-2',
          name: 'Cash',
          type: 'cash',
          balance: 400,
          colorValue: 0xFFE9C46A,
        ),
      ];
      provider.transactions = [
        tx(id: 't1', type: 'expense', amount: 100, date: DateTime(2026, 11, 2)),
      ];

      await tester.pumpWidget(harness(const AccountsOverview()));
      await tester.pumpAndSettle();

      expect(find.text('CIB'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);

      await tester.tap(find.text('CIB'));
      await tester.pumpAndSettle();

      expect(find.byType(AccountDetailScreen), findsOneWidget);
      // Edit lives in the detail screen's top bar.
      expect(find.byIcon(Icons.edit_outlined), findsWidgets);
    });
  });

  group('Home obligation buckets', () {
    testWidgets('three buckets plus Cards and Recurring, Debts & Loans merged',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      provider.settings = AppSettings(periodType: 'all');
      provider.accounts = [
        Account(
          id: 'acc-1',
          name: 'CIB',
          type: 'bank',
          balance: 5000,
          colorValue: 0xFF2A9D8F,
        ),
      ];

      await tester.pumpWidget(harness(const SingleChildScrollView(
        child: HomeDashboard(editing: false),
      )));
      await tester.pumpAndSettle();

      // Debts & Loans appears once (no separate Loans card).
      expect(find.text(l10n.home_personalDebtsLoans), findsOneWidget);
      expect(find.text(l10n.more_loans), findsNothing);
      expect(find.text(l10n.card_instalments), findsOneWidget);
      expect(find.text(l10n.gam3ya_title), findsOneWidget);
      // Cards tile was replaced by month spending and upcoming payments.
      expect(find.text(l10n.more_cards), findsNothing);
      expect(find.text('Spent this month'), findsOneWidget);
      expect(find.text(l10n.main_recurring), findsOneWidget);
    });
  });
}
