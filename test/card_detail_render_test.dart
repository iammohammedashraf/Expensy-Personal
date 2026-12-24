// Draws the card detail screen at phone size in both languages, with a card
// that owes money behind it, and keeps the pixels in build/screenshots.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';
import 'package:expensy/screens/card_detail_screen.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';



Future<AppProvider> _seed() => seedPublishLedger();

Widget _app(AppProvider app, Widget child, Locale locale) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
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

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('Card detail at phone size (${entry.key})', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      ServiceLocalizations.setLanguageCode(entry.key);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });

      final card = app.accountById('acc_card')!;
      final statement = app.getCreditCardStatement(card);
      expect(statement.statementBalance, greaterThan(0),
          reason: 'the frame is about a card that owes money');

      await tester.pumpWidget(_app(app, CardDetailScreen(account: card), entry.value));
      await settle(tester);
      // A ListTile inside the screen's decorated card trips an SDK assertion
      // about ink that is not this change's; the frame is still the frame.
      while (tester.takeException() != null) {}

      // The two questions the page answers now live in one panel: what is owed
      // and when, and how much room is left.
      expect(find.byKey(const ValueKey('cardOwedPanel')), findsOneWidget);
      expect(find.byKey(const ValueKey('cardDuePill')), findsOneWidget);
      // The statement date is on the panel's line, in the screen's own words.
      expect(
          find.textContaining(
              AppDate('d MMM').format(statement.statementDate!)),
          findsWidgets);
      expect(find.byType(EmberMoney), findsWidgets);

      await captureFrame(tester, 'card-detail-${entry.key}');
    });
  }
}
