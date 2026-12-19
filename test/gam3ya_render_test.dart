// Draws the Gam3ya screen and one circle's page at phone size with real data
// written through AppProvider, and keeps the pixels in build/screenshots.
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
import 'package:expensy/screens/gam3ya_detail_screen.dart';
import 'package:expensy/screens/gam3ya_screen.dart';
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

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 24000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));

  final now = DateTime.now();
  // One circle that is waiting on this month, one mid-way, one finished.
  await app.addGam3ya(Gam3ya(
    id: 'g1',
    name: 'جمعية الشغل',
    monthlyAmount: 2000,
    durationMonths: 10,
    startDate: DateTime(now.year, now.month, 1),
    monthsPaid: 0,
    turnMonth: 4,
    turnMonthSet: true,
    accountId: 'acc_cib',
    currency: 'EGP',
    memberCount: 10,
    adminFee: 100.0,
  ));
  // No turn set: the card says so instead of the forecast inventing one.
  await app.addGam3ya(Gam3ya(
    id: 'g2',
    name: 'Family circle',
    monthlyAmount: 1500,
    durationMonths: 12,
    startDate: DateTime(now.year, now.month - 5, 1),
    monthsPaid: 5,
    turnMonth: 0,
    accountId: 'acc_cib',
    currency: 'EGP',
    memberCount: 12,
  ));
  // Finished, with the pot recorded: the turn is derived from the day it came.
  await app.addGam3ya(Gam3ya(
    id: 'g3',
    name: 'Old circle',
    monthlyAmount: 1000,
    durationMonths: 6,
    startDate: DateTime(now.year - 1, now.month, 1),
    monthsPaid: 6,
    turnMonth: 0,
    accountId: 'acc_cib',
    currency: 'EGP',
    memberCount: 6,
  ));
  await app.receiveGam3yaPayout(
    app.gam3yas.firstWhere((g) => g.id == 'g3'),
    accountId: 'acc_cib',
    date: DateTime(now.year - 1, now.month + 5, 1),
    amount: 6000,
  );

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget child) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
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

  testWidgets('Gam3ya list and one circle at phone size', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    await tester.pumpWidget(_app(app, const Gam3yaScreen()));
    await _settle(tester);
    await _capture(tester, 'gam3ya-1-circles');

    await tester.pumpWidget(
        _app(app, const Gam3yaDetailScreen(gam3yaId: 'g2')));
    await _settle(tester);
    await _capture(tester, 'gam3ya-2-circle-page');
  });
}
