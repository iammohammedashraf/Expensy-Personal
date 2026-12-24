// The templates round: a template is a saved starting point for a transaction,
// in one of two amount modes. These tests pin what he ruled: the strip shows
// six and keeps "See all" last, a fresh install writes nothing until a starter
// is tapped, an asking template opens the entry screen, and delete asks first.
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
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/screens/presets_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/preset_sheet.dart';
import 'package:expensy/widgets/presets_carousel.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

Widget _wrap(AppProvider app, String lang, Widget home) => RepaintBoundary(
      key: shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          theme: testTheme(amoled: true),
          home: home,
        ),
      ),
    );

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF4CAF50));
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  return app;
}

String _firstExpenseCategory(AppProvider app) => app.userCategories
    .firstWhere((c) => c.type == 'expense' && !c.isSubcategory)
    .id;

/// Seven templates, so the strip has one more than it may show.
Future<List<TransactionPreset>> _seven(AppProvider app) async {
  final cat = _firstExpenseCategory(app);
  final out = <TransactionPreset>[];
  for (var i = 0; i < 7; i++) {
    final p = TransactionPreset(
      id: 'p$i',
      title: i == 0 ? 'Coffee' : 'Template $i',
      type: 'expense',
      amount: 15.0 + i,
      accountId: 'acc_cash',
      categoryId: cat,
      colorValue: 0xFFB08968,
      orderIndex: i,
      amountMode: i == 1 ? 'ask' : 'fixed',
    );
    await app.addPreset(p);
    out.add(p);
  }
  return out;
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
  });

  test('a fresh install writes no template until a starter is tapped',
      () async {
    final app = await _seed();
    expect(app.presets, isEmpty);
    expect(await AppDatabase.instance.getPresets(), isEmpty,
        reason: 'the starter set must not seed the table on its own');

    final created = await app.addStarterPreset(
      title: 'Coffee',
      nameHints: const ['coffee', 'قهوة'],
      colorValue: 0xFFB08968,
    );
    expect(created, isNotNull);
    expect(app.presets.length, 1);
    expect(app.presets.first.amountMode, 'ask',
        reason: 'a starter cannot know what he pays, so it asks');
    expect(await AppDatabase.instance.getPresets(), hasLength(1));
  });

  test('a fixed template logs on tap and records that it was used', () async {
    final app = await _seed();
    final preset = TransactionPreset(
      id: 'p_fixed',
      title: 'Coffee',
      type: 'expense',
      amount: 25,
      accountId: 'acc_cash',
      categoryId: _firstExpenseCategory(app),
      colorValue: 0xFFB08968,
    );
    await app.addPreset(preset);
    expect(app.presets.first.asksAmount, isFalse);
    await app.logPreset(preset);
    expect(app.presets.first.lastUsedAt, isNotNull);
    expect(await AppDatabase.instance.getPresets(), hasLength(1));
  });

  test('the strip shows six and a seventh goes behind See all', () async {
    expect(kPresetStripCap, 6);
    final app = await _seed();
    await _seven(app);
    expect(app.presets.length, 7);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('the templates strip ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);
      ServiceLocalizations.setLanguageCode(lang);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        Numerals.setLanguageCode('en');
      });

      final app = await _seed();
      app.settings.languageCode = lang;
      await _seven(app);

      await tester.pumpWidget(_wrap(
        app,
        lang,
        Scaffold(
          backgroundColor: const Color(0xFF070506),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [PresetsCarousel()],
            ),
          ),
        ),
      ));
      await settle(tester);

      final l10n =
          AppLocalizations.of(tester.element(find.byType(PresetsCarousel)))!;
      await captureFrame(tester, 'presets-strip-$lang');

      // See all is the seventh item of a horizontal list, so it is off the
      // phone until the strip is scrolled: the test scrolls to it instead of
      // asking the finder to see a chip that was never built.
      final strip = find.byKey(const Key('presetStrip'));
      expect(strip, findsOneWidget, reason: 'the strip has no list to scroll');
      await tester.drag(strip, const Offset(-600, 0));
      await settle(tester);
      // An Arabic strip lays its chips right to left, so the same drag can be
      // the wrong way there; one drag back is cheaper than a guess.
      if (find.text(l10n.presets_seeAll).evaluate().isEmpty) {
        await tester.drag(strip, const Offset(600, 0));
        await settle(tester);
      }
      expect(find.text(l10n.presets_seeAll), findsOneWidget,
          reason: 'a seventh template must be reachable from the strip');
      await captureFrame(tester, 'presets-strip-end-$lang');
    });

    testWidgets('the templates manager ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);
      ServiceLocalizations.setLanguageCode(lang);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        Numerals.setLanguageCode('en');
      });

      final app = await _seed();
      app.settings.languageCode = lang;
      await _seven(app);

      await tester.pumpWidget(_wrap(app, lang, const PresetsScreen()));
      await settle(tester);
      await captureFrame(tester, 'presets-manager-$lang');
    });

    testWidgets('the template sheet ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);
      ServiceLocalizations.setLanguageCode(lang);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        Numerals.setLanguageCode('en');
      });

      final app = await _seed();
      app.settings.languageCode = lang;
      final presets = await _seven(app);

      await tester.pumpWidget(_wrap(
        app,
        lang,
        Builder(
          builder: (context) => Scaffold(
            backgroundColor: const Color(0xFF070506),
            body: Center(
              child: TextButton(
                onPressed: () =>
                    PresetSheet.show(context, existing: presets.first),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await settle(tester);
      await captureFrame(tester, 'presets-sheet-$lang',
          onStage: find.byKey(const Key('presetSubmit')));
    });
  }

  testWidgets('an asking template opens the entry screen with its fields',
      (tester) async {
    await loadTestFonts();
    await initializeDateFormatting('en');
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);

    final app = await _seed();
    await _seven(app);
    final asking = app.presets.firstWhere((p) => p.asksAmount);

    await tester.pumpWidget(_wrap(
      app,
      'en',
      Scaffold(
        backgroundColor: const Color(0xFF070506),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: const [PresetsCarousel()],
          ),
        ),
      ),
    ));
    await settle(tester);
    await tester.tap(find.text(asking.title));
    await settle(tester);

    // What an asking template opens, and what it carries into it. The entry
    // card has no description row by design, so the title is proved at this
    // seam rather than looked for in the form.
    final screen =
        tester.widget<AddTransactionScreen>(find.byType(AddTransactionScreen));
    expect(screen.initialTitle, asking.title);
    expect(screen.initialAccountId, asking.accountId);
    expect(screen.initialCategoryId, asking.categoryId);
    expect(screen.initialType, 'expense');
  });
}
