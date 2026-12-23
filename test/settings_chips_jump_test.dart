// test/settings_chips_jump_test.dart
// The three chips at the top of the merged Settings are shortcuts to rows that
// sit several screens down one scroll. A shortcut that lands somewhere else is
// worse than no shortcut: he taps Currency and reads the language row.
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
import 'package:expensy/screens/more_screen.dart';
import 'package:expensy/screens/settings_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/publish_ledger.dart';

Widget _app(AppProvider app, Locale locale) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
        home: const MoreScreen(),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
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

  for (final lang in ['en', 'ar']) {
    testWidgets('a chip lands on its own row ($lang)', (tester) async {
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      ServiceLocalizations.setLanguageCode(lang);
      addTearDown(() {
        Numerals.setLanguageCode('en');
        ServiceLocalizations.setLanguageCode('en');
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
      });

      final app = await seedPublishLedger();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      Numerals.setLanguageCode(lang);
      await tester.pumpWidget(_app(app, Locale(lang)));
      await _settle(tester);

      final l10n = AppLocalizations.of(tester.element(find.byType(MoreScreen)))!;
      final viewport = tester.getRect(find.byType(CustomScrollView));
      final scrollable = find
          .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable))
          .first;
      // The chips live in the settings body; the tools grid above it uses the
      // same icons, so the chip has to be found inside the body.
      final currencyChip = find
          .descendant(
              of: find.byType(SettingsBody),
              matching: find.byIcon(Icons.payments_outlined))
          .first;
      final themeChip = find
          .descendant(
              of: find.byType(SettingsBody),
              matching: find.byIcon(Icons.brightness_6_outlined))
          .first;
      final currencyRow = find.text(l10n.settings_defaultCurrency);
      final themeRow = find.text(l10n.settings_theme);

      // Bring the chips into view, and only the chips: the rows they name are
      // further down the same scroll.
      await tester.scrollUntilVisible(currencyChip, 200, scrollable: scrollable);
      await _settle(tester);
      expect(currencyRow.hitTestable(), findsNothing,
          reason: 'the currency row has to be out of sight before the chip is '
              'tapped, or this test is not testing a jump');

      // Down: the currency chip.
      await tester.tap(currencyChip);
      await _settle(tester);
      expect(currencyRow.hitTestable(), findsOneWidget,
          reason: 'the currency chip did not bring its row into the viewport');
      final landed = tester.getRect(currencyRow);
      expect(landed.top, greaterThanOrEqualTo(viewport.top - 1),
          reason: 'the row landed above the viewport');
      expect(landed.bottom, lessThanOrEqualTo(viewport.bottom),
          reason: 'the row landed below the viewport');
      // And it is the currency row that landed, not the language row beside it.
      expect((landed.top - viewport.top).abs(), lessThan(viewport.height / 2),
          reason: 'the jump stopped half a screen away from the row it names');

      // Back up: the theme chip, from where the currency jump left the page.
      await tester.scrollUntilVisible(themeChip, -200, scrollable: scrollable);
      await _settle(tester);
      await tester.tap(themeChip);
      await _settle(tester);
      expect(themeRow.hitTestable(), findsOneWidget,
          reason: 'the theme chip did not bring its row into the viewport');
      final back = tester.getRect(themeRow);
      expect(back.top, greaterThanOrEqualTo(viewport.top - 1),
          reason: 'the jump back up left the row above the viewport');
      expect(back.bottom, lessThanOrEqualTo(viewport.bottom),
          reason: 'the jump back up left the row below the viewport');
    });
  }
}
