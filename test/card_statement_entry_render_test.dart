// Draws the screen where the statement figure is typed, and the card page it
// feeds, in both languages. His statement arrives by email, so this is the
// only way the figure gets there.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/card_detail_screen.dart';
import 'package:expensy/screens/card_statement_screen.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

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
    testWidgets('the screen that types the statement (${entry.key})',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      ServiceLocalizations.setLanguageCode(entry.key);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      final app = await seedPublishLedger();
      final card = app.accountById('acc_card')!;

      await tester.pumpWidget(
          _app(app, CardStatementScreen(account: card), entry.value));
      await settle(tester);
      while (tester.takeException() != null) {}

      final l10n = AppLocalizations.of(
          tester.element(find.byType(CardStatementScreen)))!;
      // What the screen promises: the statement comes by email, and this is
      // where the figure is written.
      expect(find.text(l10n.bank_statementEntryIntro), findsOneWidget);
      expect(find.byKey(const Key('card_statement_amount')), findsOneWidget);
      expect(find.byKey(const Key('card_statement_date')), findsOneWidget);
      await captureFrame(tester, 'bank-11-statement-entry-${entry.key}');
    });

    testWidgets('the card page reads the typed figure (${entry.key})',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      ServiceLocalizations.setLanguageCode(entry.key);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      final app = await seedPublishLedger();
      final card = app.accountById('acc_card')!;
      final statement = app.getCreditCardStatement(card);

      // The figure he typed off the statement that came to his email.
      await app.setCardStatement(
        account: card,
        amount: 5000.00,
        closedOn: statement.statementDate,
        source: StatementSource.typed,
      );
      final stored = app.accountById('acc_card')!;

      await tester.pumpWidget(
          _app(app, CardDetailScreen(account: stored), entry.value));
      await settle(tester);
      while (tester.takeException() != null) {}

      final l10n = AppLocalizations.of(
          tester.element(find.byType(CardDetailScreen)))!;
      expect(find.byKey(const Key('statementEdit')), findsOneWidget);
      expect(find.text(l10n.bank_statementSourceTyped), findsOneWidget);
      await captureFrame(tester, 'bank-12-statement-typed-${entry.key}');
    });
  }
}
