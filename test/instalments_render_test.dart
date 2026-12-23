// Draws the instalment plans screen at phone size with real plans written
// through AppProvider, and keeps the pixels in build/screenshots.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/card_instalments_screen.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/theme/app_theme.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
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

Future<AppProvider> _seed({String lang = 'en'}) async {
  // The language goes where the app reads it, before the provider loads.
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'languageCode': lang}),
  });
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  await app.addAccount(Account(
      id: 'acc_card',
      name: 'CIB Card',
      type: 'credit',
      balance: -42000,
      currency: 'EGP',
      colorValue: 0xFF8E24AA,
      creditLimit: 80000));
  await app.addAccount(Account(
      id: 'acc_card2',
      name: 'Valu Card',
      type: 'credit',
      balance: -12000,
      currency: 'EGP',
      colorValue: 0xFF00838F,
      creditLimit: 40000));
  await app.addCategory(AppCategory(
      id: 'cat_tech', name: 'Electronics', type: 'expense', colorValue: 0xFF1976D2));
  await app.addCategory(AppCategory(
      id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A));

  final now = DateTime.now();
  await app.addRecurring(RecurringPayment(
    id: 'plan_phone',
    name: 'iPhone 17',
    accountId: 'acc_card',
    categoryId: 'cat_tech',
    amount: 2100,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(now.year, now.month - 2, 5),
    nextDate: DateTime(now.year, now.month, 5),
    endDate: DateTime(now.year, now.month + 9, 5),
    paidPayments: 2,
    recurringType: 'installment',
  ));
  await app.addRecurring(RecurringPayment(
    id: 'plan_sofa',
    name: 'Living room sofa',
    accountId: 'acc_card2',
    categoryId: 'cat_home',
    amount: 1250,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(now.year, now.month - 1, 20),
    nextDate: DateTime(now.year, now.month, 20),
    endDate: DateTime(now.year, now.month + 5, 20),
    paidPayments: 1,
    recurringType: 'installment',
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget child, {String lang = 'en'}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        // The app is AMOLED black. A frame drawn light shows a screen the
        // app never shows, which is worse than no frame at all.
        theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
        home: RepaintBoundary(key: _shotKey, child: child),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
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

  for (final lang in const ['en', 'ar']) {
    testWidgets('Instalment plans at phone size ($lang)', (tester) async {
      await _loadFonts();
      // 360dp, the width the centred header has to hold at.
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed(lang: lang);
      await tester.pumpWidget(_app(app, const CardInstalmentsScreen(), lang: lang));
      await _settle(tester);

      // The title sits on the screen's axis, not on the axis of the space left
      // between the back arrow and anything on the trailing edge. Asserted
      // rather than eyeballed, because a one-pixel shift is invisible in a
      // frame and obvious on a phone.
      final title = find
          .descendant(
              of: find.byType(EmberHeader), matching: find.byType(Text))
          .first;
      expect((tester.getCenter(title).dx - 180).abs(), lessThan(1.0));

      // The two remaining figures: the header's, across every plan, and the
      // card's, against what its plans started at. Both come from planTotals.
      expect(find.byKey(const Key('instHeaderRemaining')), findsOneWidget);
      expect(find.byKey(const Key('instCardRemaining')), findsWidgets);

      await _capture(
          tester, lang == 'en' ? 'instalments-1-plans' : 'instalments-2-plans-ar');
    });
  }
}
