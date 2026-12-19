// Draws the entry flow (add/edit transaction) at phone size with the
// mockup's own figures and keeps the pixels in build/screenshots, so the
// layout is looked at rather than trusted.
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
import 'package:expensy/screens/add_transaction_screen.dart';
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

Account _acc(String id, String name, String type, double balance, int color) =>
    Account(
      id: id,
      name: name,
      type: type,
      balance: balance,
      currency: 'EGP',
      colorValue: color,
      createdAt: DateTime(2026, 1, 1),
    );

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.accounts = [
    _acc('cib', 'CIB', 'bank', 648.96, 0xFF42A5F5),
    _acc('cash', 'Cash', 'cash', 273.50, 0xFF66BB6A),
    _acc('nbe', 'NBE', 'bank', 2.07, 0xFF26A69A),
  ];
  await app.addCategory(AppCategory(
    id: 'cat_bills',
    name: 'Bills',
    nameAr: 'فواتير',
    type: 'expense',
    colorValue: 0xFFFF7043,
  ));
  await app.addCategory(AppCategory(
    id: 'cat_internet',
    name: 'Internet',
    nameAr: 'الإنترنت',
    type: 'expense',
    colorValue: 0xFFFF6F5E,
    parentId: 'cat_bills',
  ));
  await app.addCategory(AppCategory(
    id: 'cat_food',
    name: 'Food',
    nameAr: 'طعام',
    type: 'expense',
    colorValue: 0xFFFFA726,
  ));
  await app.addCategory(AppCategory(
    id: 'cat_salary',
    name: 'Salary',
    nameAr: 'راتب',
    type: 'income',
    colorValue: 0xFF35D6BE,
  ));
  return app;
}

Widget _app(AppProvider app, {bool arabic = false, String initialType = 'expense'}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(arabic ? 'ar' : 'en'),
        theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
        home: RepaintBoundary(
          key: _shotKey,
          child: AddTransactionScreen(initialType: initialType),
        ),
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

  Future<void> open(
    WidgetTester tester, {
    bool arabic = false,
    String initialType = 'expense',
    String amount = '800',
  }) async {
    final app = await _seed();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(app, arabic: arabic, initialType: initialType));
    await _settle(tester);
    if (amount.isNotEmpty) {
      for (final k in amount.split('')) {
        await tester.tap(find.text(k).last);
        await tester.pump(const Duration(milliseconds: 40));
      }
      await _settle(tester);
    }
  }

  testWidgets('Entry flow: expense', (tester) async {
    await _loadFonts();
    await open(tester);
    await _capture(tester, 'entry-1-expense');
  });

  testWidgets('Entry flow: income', (tester) async {
    await _loadFonts();
    await open(tester, initialType: 'income');
    await _capture(tester, 'entry-2-income');
  });

  testWidgets('Entry flow: transfer', (tester) async {
    await _loadFonts();
    await open(tester, initialType: 'transfer');
    await _capture(tester, 'entry-3-transfer');
  });

  testWidgets('Entry flow: expense in Arabic', (tester) async {
    await _loadFonts();
    await open(tester, arabic: true);
    await _capture(tester, 'entry-4-arabic');
  });
}
