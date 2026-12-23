// Renders the screens the README shows that no other render test covers: the
// transactions ledger, and two Arabic screens (the app ships Arabic, and the
// README says so). Same width, theme and data as the rest of the set.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/analysis_screen.dart';
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF43A047));
  await app.addAccount(Account(
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    balance: -7420.5,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    creditLimit: 60000,
  ));
  await app.addAccount(Account(
      id: 'acc_savings',
      name: 'Savings',
      type: 'bank',
      balance: 10000,
      currency: 'EGP',
      colorValue: 0xFF6D4C41));

  // A real expense category, not the system ones: the transfer-fee category is
  // typed expense, and using it drew every row as a transfer.
  final catId = app.categories
      .firstWhere((c) => c.type == 'expense' && !c.id.startsWith('sys_'),
          orElse: () => app.categories.firstWhere((c) => c.type == 'expense',
              orElse: () => app.categories.first))
      .id;
  final incomeCat = app.categories
      .firstWhere((c) => c.type == 'income' && !c.id.startsWith('sys_'),
          orElse: () => app.categories.firstWhere((c) => c.type == 'income',
              orElse: () => app.categories.first))
      .id;
  final today = DateTime.now();
  // One category per row, so the ledger reads like a real one instead of seven
  // rows filed under the same heading.
  String cat(String id, String type) => app.categories
          .where((c) => c.id == id)
          .map((c) => c.id)
          .firstOrNull ??
      (type == 'income' ? incomeCat : catId);
  Future<void> row(String id, String type, double amount, String note, int days,
          String categoryId) =>
      app.addTransaction(AppTransaction(
        id: id,
        type: type,
        amount: amount,
        description: note,
        accountId: 'acc_cib',
        categoryId: cat(categoryId, type),
        date: today.subtract(Duration(days: days)),
      ));
  await row('tx_1', 'expense', 320.5, 'Groceries', 1, 'cw_food_grocery');
  await row('tx_2', 'income', 21000, 'Salary', 6, 'cw_income');
  await row('tx_3', 'expense', 150, 'Fuel', 0, 'cw_transport');
  await row('tx_4', 'expense', 89.75, 'Pharmacy', 2, 'cw_health_pharmacy');
  await row('tx_5', 'expense', 640, 'Electricity', 4, 'cw_bills_utilities');
  await row('tx_6', 'expense', 210, 'Internet', 6, 'cw_bills_telecom');
  await row('tx_7', 'expense', 1200, 'Instalment', 8, 'cw_fin_taqseet');

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';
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
        theme: testTheme(),
        home: RepaintBoundary(key: shotKey, child: child),
      ),
    );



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

  testWidgets('the ledger and two Arabic screens at 390', (tester) async {
    await loadTestFonts();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);

    final app = await _seed();

    await tester.pumpWidget(_app(app, const TransactionsScreen()));
    await settle(tester);
    await captureFrame(tester, 'repo-transactions');

    await tester.pumpWidget(_app(app, const HomeScreen(), locale: 'ar'));
    await settle(tester);
    await captureFrame(tester, 'repo-home-ar');

    await tester.pumpWidget(_app(app, const AnalysisScreen(), locale: 'ar'));
    await settle(tester);
    await captureFrame(tester, 'repo-analysis-ar');
  });
}
