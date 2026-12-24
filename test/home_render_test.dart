// Draws Home at three phone widths, so a tile that overflows or truncates at
// 360 or 400 shows up next to the 390 it was designed at.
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
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/service_localizations.dart';



Future<AppProvider> _seed() =>
    seedPublishLedger(homeExtras: true);

Widget _app(AppProvider app, Widget child, String lang) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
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

  for (final lang in ['en', 'ar']) {
    testWidgets('Home at 360, 390 and 400 ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;

      final app = await _seed();
      expect(app.accountById('acc_cib')!.balance, 45560);
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      for (final entry in const [
        [1080, 2400, 'home-1-360'],
        [1170, 2532, 'home-2-390'],
        [1200, 2600, 'home-3-400'],
      ]) {
        tester.view.physicalSize =
            Size((entry[0] as int).toDouble(), (entry[1] as int).toDouble());
        await tester.pumpWidget(_app(app, const HomeScreen(), lang));
        await settle(tester);
        expect(app.totalWealthAssets - app.totalSaved, 50410);
        expect(app.totalSaved, 3200);
        expect(app.totalWealthLiabilities, 7420.50);
        expect(app.liveNetWorth, 46189.50);
        final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)))!;
        expect(find.text(l10n.home_netComposition(
            formatAmount(50410, 'EGP'), formatAmount(3200, 'EGP'),
            l10n.home_cardBalancesCaption, formatAmount(7420.50, 'EGP'))), findsOneWidget);
        final name = entry[2] as String;
        await captureFrame(tester, lang == 'en' ? name : '$name-$lang');
      }
    });
  }
}
