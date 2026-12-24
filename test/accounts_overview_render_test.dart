// Draws the Accounts section at phone size with the mockup's own figures and
// keeps the pixels in build/screenshots, so the layout is looked at rather
// than trusted.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/home/accounts_overview.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Account _acc(String id, String name, String type, double balance, int color,
        {bool excluded = false}) =>
    Account(
      id: id,
      name: name,
      type: type,
      balance: balance,
      currency: 'EGP',
      colorValue: color,
      excludeFromTotal: excluded,
      createdAt: DateTime(2026, 1, 1),
    );

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.accounts = [
    _acc('cib', 'CIB', 'bank', 648.96, 0xFF42A5F5, excluded: true),
    _acc('cash', 'Cash', 'cash', 273.50, 0xFF66BB6A),
    _acc('nbe', 'NBE', 'bank', 2.07, 0xFF26A69A),
    _acc('vf', 'VF Cash', 'wallet', 0.93, 0xFFEF5350),
    _acc('fawry', 'Fawry', 'paylater', 0.26, 0xFFFFA726),
    _acc('sav', 'Savings', 'savings', 10000, 0xFF8D6E63),
  ];
  return app;
}

Widget _app(AppProvider app, {bool arabic = false}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(arabic ? 'ar' : 'en'),
        theme: testTheme(),
        home: RepaintBoundary(
          key: shotKey,
          child: const Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: AccountsOverview(),
              ),
            ),
          ),
        ),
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

  Future<void> open(WidgetTester tester, {bool arabic = false}) async {
    final app = await _seed();
    Numerals.setLanguageCode(arabic ? 'ar' : 'en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(app, arabic: arabic));
    await settle(tester);
  }

  testWidgets('Accounts section at phone size', (tester) async {
    await loadTestFonts();
    await open(tester);
    await captureFrame(tester, 'accounts-overview-1-en');
  });

  testWidgets('Accounts section in Arabic', (tester) async {
    await loadTestFonts();
    await open(tester, arabic: true);
    await captureFrame(tester, 'accounts-overview-2-ar');
  });
}
