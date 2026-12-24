// Draws the account and card sheets with the keyboard up, in both languages:
// the state a form actually breaks in, and the one a render without focus
// never shows.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';
import 'package:expensy/screens/accounts_screen.dart';
import 'package:expensy/widgets/entry_card.dart';
import 'package:expensy/utils/service_localizations.dart';



Future<AppProvider> _seed() =>
    seedPublishLedger(homeExtras: false);

Widget _app(AppProvider app, Widget child, Locale locale) =>
    RepaintBoundary(
      key: shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: testTheme(surface: TestSurface.light),
        home: child,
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

  Future<void> shootSheet(
    WidgetTester tester, {
    required String lang,
    required Locale locale,
    required bool isCard,
  }) async {
    await loadTestFonts();
    await initializeDateFormatting(lang);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final app = await _seed();
    ServiceLocalizations.setLanguageCode(lang);
    // The provider re-applies the saved language when it loads, so the
    // language goes where the app reads it, not only into the setter.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': lang}),
    });
    await tester.pumpWidget(_app(app, const AccountsScreen(), locale));
    await settle(tester);

    // Open the sheet through the app's own entry point.
    AccountsScreen.openSheet(tester.element(find.byType(AccountsScreen)),
        isCard: isCard);
    await settle(tester);

    // The keyboard, as the phone reports it: 336 logical pixels.
    tester.view.viewInsets = const FakeViewPadding(bottom: 1008);
    await settle(tester);

    // The sheet is a route pushed over the list: prove it is on stage, or the
    // frame would show the list underneath and still pass. The entry card
    // carries the save itself, so the card above the keyboard is the proof.
    await captureFrame(tester, 'sheet-${isCard ? 'card' : 'account'}-$lang',
        onStage: find.byType(EntryCard));

    if (isCard) {
      // Scrolled to the end: proof that every field, including the ones the
      // keyboard covers at rest, can be brought fully above the pinned bar.
      await tester.drag(
          find.byType(SingleChildScrollView).first, const Offset(0, -2000));
      await settle(tester);
      await captureFrame(tester, 'sheet-card-$lang-scrolled',
          onStage: find.byType(EntryCard));
    }

    // A text row opens the shared text sheet; that sheet is where the caret
    // lives now, so the typing frame is the one worth looking at.
    // The scrolled frame above left the first row out of view; bring it back
    // before tapping it, or the tap lands on nothing.
    await tester.ensureVisible(find.byType(EntryTextRow).first);
    await settle(tester);
    await tester.tap(find.byType(EntryTextRow).first);
    await settle(tester);
    await captureFrame(tester, 'sheet-${isCard ? 'card' : 'account'}-$lang-typing',
        onStage: find.byType(TextField).first);
  }

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('Account sheet with the keyboard up (${entry.key})',
        (tester) async {
      await shootSheet(tester,
          lang: entry.key, locale: entry.value, isCard: false);
    });

    testWidgets('Card sheet with the keyboard up (${entry.key})',
        (tester) async {
      await shootSheet(tester,
          lang: entry.key, locale: entry.value, isCard: true);
    });
  }
}
