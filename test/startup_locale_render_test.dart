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
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/certificate_detail_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')
    ..addFont(_fontBytes('assets/fonts/Inter.ttf'));
  await inter.load();
  final tajawal = FontLoader(kArabicFontFamily);
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    tajawal.addFont(_fontBytes('assets/fonts/Tajawal-$weight.ttf'));
  }
  await tajawal.load();
  final marks = FontLoader(kArabicMarksFontFamily)
    ..addFont(_fontBytes('assets/fonts/NotoSansArabic.ttf'));
  await marks.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
      await loader.load();
    }
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/screenshots').createSync(recursive: true);
    File('build/screenshots/$name.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });
  expect(File('build/screenshots/$name.png').lengthSync(), greaterThan(20000));
}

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
      await _loadFonts();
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
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: RepaintBoundary(
            key: _shotKey,
            child: CertificateDetailScreen(certificate: cert),
          ),
        ),
      ));
      await _settle(tester);
      await _capture(tester, 'real-start-certificate-$lang');
    });
  }
}
