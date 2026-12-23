// The More hub's cards: a short rectangle with the icon, the name and its
// detail on one line, and the entry arrow at the trailing edge. Two frames at
// 360dp, English and Arabic, because the card mirrors and the long names are
// what break it.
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
    testWidgets('the hub cards are one short row each ($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      Numerals.setLanguageCode(lang);
      addTearDown(() => Numerals.setLanguageCode('en'));
      ServiceLocalizations.setLanguageCode(lang);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      // A 360dp phone: the width the card has to work in.
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const MoreScreen(), lang));
      await _settle(tester);

      // The grid's row height is fixed, not an aspect ratio: that is what
      // stops one card growing and pushing its neighbour down.
      final grid = tester.widget<SliverGrid>(find.byType(SliverGrid).first);
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);
      expect(delegate.mainAxisExtent, 58);

      // A card whose count is zero draws no subtitle: the card already says
      // what it is, and "0 plans" reads like a typo. In Arabic the leading
      // zero also draws as a dot at 10.5px, so it reads as stray punctuation.
      // Only the card's own detail line: the card's sub is the one Text on the
      // hub drawn at 10.5, so the settings rows below cannot make this pass or
      // fail by accident.
      final subs = tester
          .widgetList<Text>(find.byType(Text))
          .where((t) => t.style?.fontSize == 10.5)
          .map((t) => t.data ?? '')
          .toList();
      expect(subs.any((t) => t.startsWith('0 ') || t.startsWith('٠')),
          isFalse,
          reason: 'a zero count drew a subtitle: '
              '${subs.where((t) => t.startsWith('0 ') || t.startsWith('٠')).toList()}');
      // The counts that are not zero still draw theirs.
      expect(subs.any((t) => t.contains(lang == 'en' ? '2 accounts' : 'حسابات')),
          isTrue);

      await _capture(tester, 'more-hub-cards-$lang');
    });
  }
}
