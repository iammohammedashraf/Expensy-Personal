// Draws the recurring payments screen in both languages, with cards whose next
// due date is in the future, so the Add button in the top bar and the next-due
// line are both in the picture.
import 'dart:convert';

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
import 'package:expensy/screens/recurring_screen.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';
import 'support/frame_locale.dart';



/// Long enough to need the search, with one category that has children.
Future<AppProvider> _seed({String lang = 'en'}) async {
  // The language goes where the app reads it, before the provider loads.
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'languageCode': lang}),
  });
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
  final today = DateTime.now();
  final items = [
    ['rec_1', 'Netflix', 'acc_0', 'cat_shopping', 220.0, 1, 'months', 4],
    ['rec_2', 'Rent', 'acc_0', 'cat_rent', 6500.0, 1, 'months', 12],
    ['rec_3', 'Internet', 'acc_1', 'cat_internet', 350.0, 1, 'months', 7],
    ['rec_4', 'Gym', 'acc_0', 'cat_health', 900.0, 3, 'months', 2],
  ];
  for (final i in items) {
    final start = DateTime(today.year, today.month - 2, 12);
    await app.addRecurring(RecurringPayment(
      id: i[0] as String,
      name: i[1] as String,
      accountId: i[2] as String,
      categoryId: i[3] as String,
      amount: i[4] as double,
      freqVal: i[5] as int,
      freqUnit: i[6] as String,
      startDate: start,
      nextDate: DateTime(today.year, today.month + (i[7] as int), 12),
    ));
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

  for (final locale in const ['en', 'ar']) {
    testWidgets('the recurring screen draws in $locale', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed(lang: locale);
      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(locale),
          // The app is AMOLED black; a light frame is a screen it never shows.
          theme: testTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: shotKey, child: child!),
          home: const RecurringScreen(),
        ),
      ));
      await settle(tester);
      await captureFrame(tester, 'recurring-$locale');
    });
  }
}
