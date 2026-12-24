// Draws the category editor with both name fields, and the Arabic list where
// one category falls back to its English name, and keeps the pixels in
// build/screenshots.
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
import 'package:expensy/screens/categories_screen.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.categories = [
    AppCategory(
        id: 'cat_net',
        name: 'Internet',
        nameAr: 'إنترنت',
        type: 'expense',
        colorValue: 0xFF1565C0),
    AppCategory(
        id: 'cat_rent',
        name: 'Rent',
        type: 'expense',
        colorValue: 0xFF8E24AA),
  ];
  return app;
}

Widget _app(AppProvider app, {bool arabic = false, bool sheet = false}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: RepaintBoundary(
        key: shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(arabic ? 'ar' : 'en'),
          theme: testTheme(),
          home: sheet
              ? const Scaffold(
                  body: SafeArea(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SingleChildScrollView(
                        child: CategorySheet(initialType: 'expense'),
                      ),
                    ),
                  ),
                )
              : const CategoriesScreen(),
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

  testWidgets('category editor with both names, and the Arabic fallback',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    // The sheet itself, at phone width: the list behind it is not the subject.
    await tester.pumpWidget(_app(app, sheet: true));
    await settle(tester);

    // The card's fields are rows that open the one-line sheet, so the text is
    // typed where the caret is: in that sheet.
    await tester.tap(find.byKey(const Key('categoryName')));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'Internet');
    await tester.tap(find.text('OK'));
    await settle(tester);

    await tester.tap(find.byKey(const Key('categoryNameAr')));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'إنترنت');
    await tester.tap(find.text('OK'));
    await settle(tester);
    await captureFrame(tester, 'category-editor-1-two-names');
  });

  testWidgets('the Arabic list falls back to the English name', (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // The language goes where the app reads it, so the Arabic frame is drawn
    // with the digits and month a phone draws.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'ar'}),
    });
    final app = await _seed();
    await tester.pumpWidget(_app(app, arabic: true));
    await settle(tester);
    await captureFrame(tester, 'category-editor-2-arabic-fallback');
  });
}
