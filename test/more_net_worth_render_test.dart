// The More screen's net-worth headline: the figure takes the size the theme
// gives the headline and is drawn as money like every other figure. The frame
// is the point - this is the last site the sweep touches, and it is checked by
// eye before it ships, not after.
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
import 'package:expensy/screens/more_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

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

Widget _app(AppProvider app, Widget child, String lang) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
        home: RepaintBoundary(key: _shotKey, child: child),
      ),
    );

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

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  await app.addAccount(Account(
      id: 'cib',
      name: 'CIB',
      type: 'bank',
      balance: 128400.50,
      currency: 'EGP',
      colorValue: 0xFF42A5F5));
  await app.addAccount(Account(
    id: 'card',
    name: 'CIB Credit',
    type: 'credit',
    balance: -18420.75,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    creditLimit: 60000,
    dueDay: 10,
  ));
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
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
    testWidgets('the More screen draws its net worth ($lang)', (tester) async {
      await _loadFonts();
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

      final app = await _seed();
      await tester.pumpWidget(_app(app, const MoreScreen(), lang));
      await _settle(tester);

      // The headline is money, and it is drawn by the one widget that draws
      // money: a figure at the theme's headline size, not a size of its own.
      final money = find.byType(EmberMoney);
      expect(money, findsWidgets);
      final hero = tester
          .widgetList<EmberMoney>(money)
          .where((m) => m.size > 20)
          .toList();
      expect(hero, isNotEmpty);
      // The unit is the app's own word for the currency, which in Arabic is
      // ج.م - the figure beside it is in Arabic-Indic digits there.
      expect(hero.first.text, contains(Numerals.currency('EGP')));
      await _capture(tester, 'more-net-worth-$lang');
    });
  }
}
