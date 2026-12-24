// The two surfaces the money round also touched, framed in both languages.
//
// The activity log printed a label frozen in the language of the moment, so an
// Arabic log showed Latin digits and "EGP". The budgets card printed an English
// month in its due line and a Latin day count beside it. Neither had a frame,
// and both were claimed fixed on tests alone.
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
import 'package:expensy/screens/activity_log_screen.dart';
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/widgets/home/safe_to_spend_card.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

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

  Widget host(AppProvider app, Locale locale, Widget child) =>
      RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(),
            home: child,
          ),
        ),
      );

  Future<AppProvider> seed(String tag) async {
    // The language arrives in the app's own settings, before it loads.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': tag}),
    });
    final app = await seedPublishLedger();
    final now = DateTime.now();
    // A monthly budget with a bill still due this month is what makes the card
    // draw both lines: the day count and the due date.
    await app.addBudget(Budget(
      id: 'b_overall',
      categoryId: '',
      amount: 6000,
      period: 'monthly',
      createdAt: DateTime(now.year, now.month, 1),
    ));
    await app.addRecurring(RecurringPayment(
      id: 'r_bill',
      name: 'Internet',
      accountId: app.accounts.first.id,
      categoryId: app.categories.first.id,
      amount: 450,
      paymentType: 'expense',
      freqVal: 1,
      freqUnit: 'months',
      startDate: DateTime(now.year, now.month, 1),
      nextDate: DateTime(now.year, now.month + 1, 0),
    ));
    await app.load();
    return app;
  }

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('the activity log in one frame ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 1600);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed(tag);
      await tester.pumpWidget(host(app, locale, const ActivityLogScreen()));
      await settle(tester, steps: 12);
      // The log's rows are the surface: each one carries its figure and its
      // currency in the screen's own words.
      final row = find.textContaining(tag == 'ar' ? 'ج.م' : 'EGP').first;
      await captureFrame(tester, 'money-log-$tag', onStage: row);
    });

    testWidgets('the budgets card in one frame ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed(tag);
      await tester.pumpWidget(host(app, locale, const HomeScreen()));
      await settle(tester, steps: 14);
      final card = find.byType(SafeToSpendCard);
      expect(card, findsOneWidget,
          reason: 'the budgets card is the surface this frame is for');
      await captureFrame(tester, 'money-card-$tag', onStage: card);
    });
  }
}
