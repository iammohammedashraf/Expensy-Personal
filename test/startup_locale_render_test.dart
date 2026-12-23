// What does a real Arabic build print?
//
// Two kinds of frame came out of this round: ones with Western digits and ones
// with Arabic-Indic digits, for the same app in the same language. The
// difference was the harness, not the app: every test that called
// ServiceLocalizations.setLanguageCode('ar') and then created AppProvider had
// that setting overwritten by the provider's own load(), which re-applies the
// saved language. This test does what the app does at startup instead - the
// saved language is in preferences before the provider exists - so its frames
// show what a phone set to Arabic actually draws, for the principal and for
// the dates.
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
import 'package:expensy/screens/certificate_detail_screen.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';





const double kPrincipal = 250000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
    Numerals.setLanguageCode('en');
  });

  for (final lang in ['ar', 'en']) {
    testWidgets('what a build saved as $lang draws ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // The app's own startup order: the saved language is already there when
      // the provider loads, so the provider is the thing that sets it.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang, 'currency': 'EGP'}),
      });

      final app = AppProvider();
      await app.load();
      app.settings.currency = 'EGP';
      app.settings.appFont = 'inter';
      await app.addAccount(Account(
          id: 'cib',
          name: 'CIB',
          type: 'bank',
          balance: 400000,
          currency: 'EGP',
          colorValue: 0xFF42A5F5));
      final cert = Certificate(
        id: 'cert1',
        name: 'CIB Certificate',
        amount: kPrincipal,
        currency: 'EGP',
        startDate: DateTime(2026, 3, 1),
        endDate: DateTime(2027, 3, 1),
        interestRate: 22,
        collectionType: 'monthly',
        collectionDay: 1,
        accountId: 'cib',
      );
      await app.addCertificate(cert);

      // The provider has spoken: this is the numeral set a phone saved as
      // Arabic is in when the certificates screen draws.
      expect(Numerals.arabicIndic, lang == 'ar');

      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          theme: testTheme(),
          home: RepaintBoundary(
            key: shotKey,
            child: CertificateDetailScreen(certificate: cert),
          ),
        ),
      ));
      await settle(tester);
      await captureFrame(tester, 'real-start-certificate-$lang');
    });
  }
}
