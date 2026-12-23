// The certificates screens draw their principal and their collected total
// through EmberMoney now, so the fraction sits where every other figure in the
// app puts it. These frames are how that change is seen before it ships: the
// question is whether the figures still line up in their columns without the
// tabular treatment they used to carry. English and Arabic.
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
import 'package:expensy/screens/certificates_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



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



const double kPrincipal = 250000;
const double kCollected = 61250.75;

Future<(AppProvider, Certificate)> _seed() async {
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
    totalCollectedAmount: kCollected,
  );
  await app.addCertificate(cert);
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return (app, cert);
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
    testWidgets('the certificates screens draw their figures ($lang)',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      Numerals.setLanguageCode(lang);
      addTearDown(() => Numerals.setLanguageCode('en'));
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // The provider re-applies the saved language when it loads, so the
      // language is set after the seed, as the app does it at startup.
      final (app, cert) = await _seed();
      Numerals.setLanguageCode(lang);
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      await tester.pumpWidget(_app(app, const CertificatesScreen(), lang));
      await settle(tester);

      // The principal is on the card, drawn as money.
      expect(find.text(formatAmount(kPrincipal, 'EGP')), findsWidgets);
      await captureFrame(tester, 'certificates-list-$lang');

      // The list's maturity date is spelled in the language of the page: the
      // month is named in Arabic, not left Latin, and the day stays in front.
      expect(find.textContaining(emberDateLong(cert.endDate, lang)),
          findsWidgets);

      // What the detail card prints as collected is the certificate's stored
      // total, and that total is the seed plus every yield the app posted for
      // it: creating a certificate that started in the past collects the
      // months that have already come due, one income row each.
      final postedYields = app.transactions
          .where((t) => t.certificateId == cert.id && t.type == 'income')
          .fold<double>(0, (sum, t) => sum + t.amount);
      expect(postedYields, greaterThan(0));
      final collectedOnCard = kCollected + postedYields;

      await tester.pumpWidget(
          _app(app, CertificateDetailScreen(certificate: cert), lang));
      await settle(tester);
      expect(find.text(formatAmount(kPrincipal, 'EGP')), findsWidgets);
      // The card prints that stored total, to the cent, and not a figure it
      // recomputes for itself.
      expect(find.text(formatAmount(collectedOnCard, 'EGP')), findsWidgets);
      expect(find.textContaining(emberDateLong(cert.startDate, lang)),
          findsWidgets);
      await captureFrame(tester, 'certificates-detail-$lang');
    });
  }
}
