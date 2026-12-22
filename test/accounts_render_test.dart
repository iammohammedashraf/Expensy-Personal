// Draws the Accounts screen at phone size with real accounts and a card, and
// keeps the pixels in build/screenshots.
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
import 'package:expensy/screens/accounts_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/service_localizations.dart';

const Key _shotKey = Key('shot');
const Key _shotAllKey = Key('shotAll');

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

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF43A047));
  await app.addAccount(Account(
      id: 'acc_card',
      name: 'CIB Card',
      type: 'credit',
      balance: -3200,
      currency: 'EGP',
      colorValue: 0xFF8E24AA,
      creditLimit: 60000));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget child, String lang) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
        // A sheet is a route above the navigator, so it is only inside the
        // picture when the boundary sits above the navigator too.
        builder: (context, nav) =>
            RepaintBoundary(key: _shotAllKey, child: nav!),
        home: RepaintBoundary(key: _shotKey, child: child),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _capture(WidgetTester tester, String name,
    {bool withRoutes = false}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(withRoutes ? _shotAllKey : _shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/screenshots').createSync(recursive: true);
    File('build/screenshots/$name.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });
  expect(File('build/screenshots/$name.png').lengthSync(), greaterThan(20000));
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
    testWidgets('Accounts at phone size ($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      await tester.pumpWidget(_app(app, const AccountsScreen(), lang));
      await _settle(tester);
      await _capture(
          tester, lang == 'en' ? 'accounts-1-list' : 'accounts-1-list-$lang');

      // The Cards tab reports what the cards owe, not the accounts total.
      final l10n =
          AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!;
      await tester.tap(find.text(l10n.accounts_tabCards));
      await _settle(tester);
      await _capture(
          tester, lang == 'en' ? 'accounts-2-cards' : 'accounts-2-cards-$lang');

      // The card form's four kinds: Debit and Credit first, as plain words,
      // then Prepaid and Pay later.
      await tester.tap(find.text(l10n.home_add).last);
      await _settle(tester);
      final addCard = find.text(l10n.accounts_addCardBtn);
      expect(addCard, findsWidgets, reason: 'the add button offers a card');
      await tester.tap(addCard.last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _settle(tester);
      await _capture(tester,
          lang == 'en' ? 'card-form-kinds' : 'card-form-kinds-$lang',
          withRoutes: true);
    });
  }
}
