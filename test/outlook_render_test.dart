// Draws the Outlook screen at phone size with a real cash-flow plan, and keeps
// the pixels in build/screenshots.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/outlook_screen.dart';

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
      balance: 18500,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addCategory(AppCategory(
      id: 'cat_salary', name: 'Salary', type: 'income', colorValue: 0xFF2E7D32));
  await app.addCategory(AppCategory(
      id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A));
  await app.addCategory(AppCategory(
      id: 'cat_fun', name: 'Fun', type: 'expense', colorValue: 0xFF00838F));

  final now = DateTime.now();
  DateTime next(int day) => DateTime(now.year, now.month, day).isBefore(now)
      ? DateTime(now.year, now.month + 1, day)
      : DateTime(now.year, now.month, day);

  await app.addRecurring(RecurringPayment(
    id: 'rec_salary',
    name: 'Salary',
    accountId: 'acc_cib',
    categoryId: 'cat_salary',
    amount: 14500,
    paymentType: 'income',
    freqVal: 1,
    freqUnit: 'months',
    startDate: next(25),
    nextDate: next(25),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_rent',
    name: 'إيجار الشقة',
    accountId: 'acc_cib',
    categoryId: 'cat_home',
    amount: 4200,
    freqVal: 1,
    freqUnit: 'months',
    startDate: next(2),
    nextDate: next(2),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_net',
    name: 'Internet',
    accountId: 'acc_cib',
    categoryId: 'cat_fun',
    amount: 350,
    freqVal: 1,
    freqUnit: 'months',
    startDate: next(12),
    nextDate: next(12),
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

  testWidgets('Outlook at phone size', (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    await tester.pumpWidget(_app(app, const OutlookScreen()));
    await settle(tester);
    await captureFrame(tester, 'outlook-1-plan');
  });
}
