// The Arabic gate's repeatable check: the main screens drawn in both languages,
// side by side, so a Latin token inside an Arabic sentence, a figure off the
// reading edge or a number running into الـ shows up as a picture rather than a
// reading. It renders, it does not assert layout: the pictures are the check.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/accounts_screen.dart';
import 'package:expensy/screens/gam3ya_screen.dart';
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/screens/outlook_screen.dart';
import 'package:expensy/screens/recurring_screen.dart';
import 'package:expensy/screens/settings_screen.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

// The settings rows live on the More screen now. This wraps them in a scroll so
// a test can still render them on their own, without a second screen class.
Widget _settingsPage() => Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
        child: const SettingsBody(),
      ),
    );




/// His shape of data, so the pictures are of the app he actually runs.
Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';
  app.settings.minCashReserve = 500;

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_card',
      name: 'CIB Credit',
      type: 'credit',
      balance: -7420.5,
      currency: 'EGP',
      colorValue: 0xFF8E24AA,
      creditLimit: 60000,
      statementDay: 25,
      dueDay: 10));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF43A047));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final catId = app.categories.isNotEmpty
      ? app.categories
          .firstWhere((c) => c.type != 'income',
              orElse: () => app.categories.first)
          .id
      : 'sys_other';
  await app.addTransaction(AppTransaction(
    id: 'tx_1',
    type: 'expense',
    amount: 1840,
    description: 'Groceries',
    accountId: 'acc_cib',
    categoryId: catId,
    date: today.subtract(const Duration(days: 2)),
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_2',
    type: 'income',
    amount: 21000,
    description: 'Salary',
    accountId: 'acc_cib',
    categoryId: catId,
    date: today.subtract(const Duration(days: 6)),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_net',
    name: 'Internet',
    accountId: 'acc_cib',
    categoryId: catId,
    amount: 450,
    freqVal: 1,
    freqUnit: 'months',
    startDate: today.subtract(const Duration(days: 200)),
    nextDate: today,
    paidPayments: 6,
  ));
  await app.addGam3ya(Gam3ya(
    id: 'g50',
    name: '50K Gam3ya',
    monthlyAmount: 5000,
    durationMonths: 10,
    startDate: DateTime(now.year, now.month - 2, 1),
    accountId: 'acc_cib',
  ));
  return app;
}

Widget _app(AppProvider app, Widget child, String locale) =>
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
    // The settings screen asks the platform for the package name; in a test
    // there is no platform, and the answer arrives after the test ends.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/package_info'),
      (call) async => <String, dynamic>{
        'appName': 'Qirsh',
        'packageName': 'com.ma.expensy',
        'version': '1.17.3.0.87',
        'buildNumber': '87',
      },
    );
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
    Numerals.setArabicIndic(false);
  });

  for (final locale in const ['en', 'ar']) {
    testWidgets('the main screens draw in $locale', (tester) async {
      await loadTestFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      final app = await _seed();
      // After the seed: loading the settings sets the numerals from the stored
      // language, so the switch has to come after it.
      Numerals.setArabicIndic(locale == 'ar');
      final screens = <String, Widget>{
        'home': const HomeScreen(),
        'outlook': const OutlookScreen(),
        'recurring': const RecurringScreen(),
        'accounts': const AccountsScreen(),
        'gam3ya': const Gam3yaScreen(),
        'settings': _settingsPage(),
      };
      for (final entry in screens.entries) {
        await tester.pumpWidget(_app(app, entry.value, locale));
        await settle(tester);
        await captureFrame(tester, 'gate-$locale-${entry.key}');
      }
    });
  }
}
