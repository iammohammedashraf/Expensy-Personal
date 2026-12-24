// Draws every page of the entry flow in both languages: language, welcome,
// name, currency, first account, debit card and the notification ask.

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
import 'package:expensy/screens/onboarding_screen.dart';
import 'package:expensy/theme/ember.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';
import 'support/frame_locale.dart';



/// Accounts, categories and the shipped settings, enough for every section.
Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  const names = ['CIB', 'Cash', 'NBE', 'QNB', 'Vodafone Cash', 'CIB Credit',
    'Savings', 'Gold', 'Etisalat Cash', 'Travel'];
  for (var i = 0; i < names.length; i++) {
    await app.addAccount(Account(
      id: 'acc_$i',
      name: names[i],
      type: i == 5 ? 'credit' : (i == 1 ? 'cash' : 'bank'),
      balance: 1200.0 * (i + 1),
      currency: 'EGP',
      colorValue: 0xFF1E88E5 + i * 0x00123456,
    ));
  }
  await app.addCategory(AppCategory(
      id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A));
  for (final sub in ['Rent', 'Utilities', 'Internet']) {
    await app.addCategory(AppCategory(
      id: 'cat_${sub.toLowerCase()}',
      name: sub,
      type: 'expense',
      colorValue: 0xFF8E24AA,
      parentId: 'cat_home',
    ));
  }
  // The shipped defaults, seeded with the ids and names the app localizes, so
  // the Arabic sheet shows Arabic labels the way it does for a real user.
  const defaults = [
    ['food_exp', 'Food & Dining'],
    ['transport', 'Transport'],
    ['shopping', 'Shopping'],
    ['bills', 'Bills & Utilities'],
    ['health', 'Health'],
    ['kids', 'Kids'],
  ];
  for (final d in defaults) {
    await app.addCategory(AppCategory(
        id: d[0], name: d[1], type: 'expense', colorValue: 0xFF2E7D32));
  }
  return app;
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
    clearFrameLocale();
  });

  Future<void> tapContinue(WidgetTester tester) async {
    await tester.tap(find.byType(EmberSaveButton).last);
    await settle(tester);
  }

  for (final locale in const ['en', 'ar']) {
    testWidgets('the entry flow draws in $locale', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      useFrameLocale(locale);
      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(locale),
          theme: testTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: shotKey, child: child!),
          home: const OnboardingScreen(),
        ),
      ));
      await settle(tester);
      await captureFrame(tester, 'onb-$locale-0-language');

      await tapContinue(tester);                       // -> welcome
      await captureFrame(tester, 'onb-$locale-1-welcome');

      await tapContinue(tester);                       // -> name
      await tester.enterText(find.byType(TextField).first, 'Mohamed');
      await settle(tester);
      await captureFrame(tester, 'onb-$locale-2-name');

      await tapContinue(tester);                       // -> currency
      await captureFrame(tester, 'onb-$locale-3-currency');

      await tapContinue(tester);                       // -> first account
      await captureFrame(tester, 'onb-$locale-4-account');

      await tapContinue(tester);                       // -> debit card
      await captureFrame(tester, 'onb-$locale-5-card');

      await tapContinue(tester);                       // -> notifications
      await captureFrame(tester, 'onb-$locale-6-notification');
    });
  }
}
