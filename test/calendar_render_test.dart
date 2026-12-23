// Draws the Financial Calendar at phone size with a month of activity and a
// bill due, and keeps the pixels in build/screenshots.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/financial_calendar_screen.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // A loan and money he owes somebody, so the forward figure on the frame is
  // a real one: a total of three parts, not three zeroes.
  await app.addLoan(Loan(
    id: 'loan_car',
    name: 'Car loan',
    principal: 24000,
    currency: 'EGP',
    startDate: today,
    endDate: DateTime(today.year + 2, today.month, today.day),
    accountId: 'acc_cib',
    reminderDay: 5,
  ));
  await app.addLendedPerson(
      LendedPerson(id: 'p_omar', name: 'Omar', colorValue: 0xFFE76F51));
  await app.addLended(LendedMoney(
    id: 'l_omar',
    personId: 'p_omar',
    amount: 1200,
    type: 'borrowed',
    accountId: 'acc_cib',
    date: today,
    dueDate: today.add(const Duration(days: 12)),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_net',
    name: 'Internet',
    accountId: 'acc_cib',
    categoryId: 'sys_other',
    amount: 450,
    freqVal: 1,
    freqUnit: 'months',
    startDate: today,
    nextDate: today,
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_1',
    type: 'expense',
    amount: 180,
    description: 'Groceries',
    accountId: 'acc_cib',
    categoryId: 'sys_other',
    date: today.subtract(const Duration(days: 2)),
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_2',
    type: 'expense',
    amount: 92.5,
    description: 'Coffee',
    accountId: 'acc_cib',
    categoryId: 'sys_other',
    date: today.subtract(const Duration(days: 5)),
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget child) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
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

  testWidgets('Financial Calendar at phone size', (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    await tester.pumpWidget(_app(app, const FinancialCalendarScreen()));
    await settle(tester);
    await captureFrame(tester, 'calendar-1-month');
  });
}
