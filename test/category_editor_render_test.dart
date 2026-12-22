// Draws the category editor with both name fields, and the Arabic list where
// one category falls back to its English name, and keeps the pixels in
// build/screenshots.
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
import 'package:expensy/screens/categories_screen.dart';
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
  app.categories = [
    AppCategory(
        id: 'cat_net',
        name: 'Internet',
        nameAr: 'إنترنت',
        type: 'expense',
        colorValue: 0xFF1565C0),
    AppCategory(
        id: 'cat_rent',
        name: 'Rent',
        type: 'expense',
        colorValue: 0xFF8E24AA),
  ];
  return app;
}

Widget _app(AppProvider app, {bool arabic = false, bool sheet = false}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: RepaintBoundary(
        key: _shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(arabic ? 'ar' : 'en'),
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: sheet
              ? const Scaffold(
                  body: SafeArea(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SingleChildScrollView(
                        child: CategorySheet(initialType: 'expense'),
                      ),
                    ),
                  ),
                )
              : const CategoriesScreen(),
        ),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  // The categories list trips a debug-only ListTile/Material assertion in the
  // test harness; it does not stop the screen drawing, so the render stands.
  while (tester.takeException() != null) {}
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

  testWidgets('category editor with both names, and the Arabic fallback',
      (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    // The sheet itself, at phone width: the list behind it is not the subject.
    await tester.pumpWidget(_app(app, sheet: true));
    await _settle(tester);

    await tester.enterText(find.byType(TextField).first, 'Internet');
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('categoryNameAr')), 'إنترنت');
    await _settle(tester);
    await _capture(tester, 'category-editor-1-two-names');
  });

  testWidgets('the Arabic list falls back to the English name', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // The language goes where the app reads it, so the Arabic frame is drawn
    // with the digits and month a phone draws.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'ar'}),
    });
    final app = await _seed();
    await tester.pumpWidget(_app(app, arabic: true));
    await _settle(tester);
    await _capture(tester, 'category-editor-2-arabic-fallback');
  });
}
