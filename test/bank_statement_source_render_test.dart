// The card page with the statement figure he typed, so the row that says where
// the figure came from is on stage in both languages.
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
import 'package:expensy/utils/service_localizations.dart';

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

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('the statement figure names its source (${entry.key})',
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

      // The number he typed off the statement that arrived in his email: the
      // two purchases before the statement date, and the one after it left
      // unbilled. A real statement is this, not the whole balance.
      await app.setCardStatement(
        account: card,
        amount: 5000.00,
        closedOn: statement.statementDate,
        source: StatementSource.typed,
      );
      final stored = app.accountById('acc_card')!;
      final after = app.getCreditCardStatement(stored);
      expect(after.statementBalance, 5000.00);
      expect(after.statementSource, StatementSource.typed);
      // The three figures reconcile: statement + unbilled is the balance, and
      // available credit is the limit less that same balance.
      expect(after.unbilledBalance, 2420.50);
      expect(after.statementBalance + after.unbilledBalance, 7420.50);
      expect(after.availableCredit, 60000.00 - 7420.50);

      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: entry.value,
          theme: testTheme(),
          home: RepaintBoundary(
              key: shotKey, child: CardDetailScreen(account: stored)),
        ),
      ));
      await settle(tester);
      while (tester.takeException() != null) {}

      final l10n = AppLocalizations.of(
          tester.element(find.byType(CardDetailScreen)))!;
      expect(find.byKey(const Key('statementSource')), findsOneWidget);
      expect(find.text(l10n.bank_statementSourceTyped), findsOneWidget);

      await captureFrame(tester, 'bank-10-statement-source-${entry.key}');
    });
  }
}
