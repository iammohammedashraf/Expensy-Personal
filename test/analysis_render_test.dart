// Draws the four Analysis tabs and Net Worth at a normal phone size with real
// seeded transactions, and keeps the pixels in build/screenshots for the build
// to publish. The fonts are the ones the app ships (Inter for Latin, Tajawal
// for Arabic), so what the screenshots show is what a phone draws.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/analysis_screen.dart';
import 'package:expensy/screens/more_screen.dart';
import 'package:expensy/screens/net_worth_screen.dart';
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
}

AppProvider _seed() {
  final app = AppProvider();
  final now = DateTime.now();

  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  app.accounts.clear();
  app.accounts.addAll([
    Account(
        id: 'acc_cash',
        name: 'Cash',
        type: 'cash',
        balance: 4850,
        currency: 'EGP',
        colorValue: 0xFF43A047),
    Account(
        id: 'acc_cib',
        name: 'CIB',
        type: 'bank',
        balance: 26400,
        currency: 'EGP',
        colorValue: 0xFF1E88E5),
    Account(
        id: 'acc_card',
        name: 'CIB Card',
        type: 'credit',
        balance: -3200,
        currency: 'EGP',
        colorValue: 0xFF8E24AA),
  ]);

  app.categories.clear();
  app.categories.addAll([
    AppCategory(
        id: 'cat_salary', name: 'Salary', type: 'income', colorValue: 0xFF2E7D32),
    AppCategory(
        id: 'cat_free', name: 'Freelance', type: 'income', colorValue: 0xFF00897B),
    AppCategory(
        id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0xFFE65100),
    AppCategory(
        id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A),
    AppCategory(
        id: 'cat_transport',
        name: 'Transport',
        type: 'expense',
        colorValue: 0xFF1976D2),
    AppCategory(
        id: 'cat_health', name: 'Health', type: 'expense', colorValue: 0xFFC62828),
  ]);

  final tx = <AppTransaction>[];
  var id = 0;
  void add(String type, double amount, String desc, String account,
      String category, DateTime date) {
    tx.add(AppTransaction(
      id: 'tx_${id++}',
      type: type,
      amount: amount,
      description: desc,
      accountId: account,
      categoryId: category,
      date: date,
      currency: 'EGP',
    ));
  }

  // Eight months of history, so the trend tabs have something to compare.
  for (var back = 7; back >= 0; back--) {
    final m = DateTime(now.year, now.month - back, 1);
    add('income', 14500 + back * 250, 'الراتب', 'acc_cib', 'cat_salary',
        DateTime(m.year, m.month, 1, 9));
    if (back % 2 == 0) {
      add('income', 3200, 'Freelance project', 'acc_cib', 'cat_free',
          DateTime(m.year, m.month, 12, 16));
    }
    add('expense', 2100 + back * 40, 'إيجار الشقة', 'acc_cib', 'cat_home',
        DateTime(m.year, m.month, 2, 10));
    add('expense', 1450 + back * 60, 'بقالة الشهر', 'acc_cash', 'cat_food',
        DateTime(m.year, m.month, 6, 19));
    add('expense', 640, 'بنزين ومواصلات', 'acc_cash', 'cat_transport',
        DateTime(m.year, m.month, 9, 8));
    if (back % 3 == 0) {
      add('expense', 820, 'صيدلية', 'acc_card', 'cat_health',
          DateTime(m.year, m.month, 15, 13));
    }
    add('expense', 390, 'Coffee and lunch', 'acc_cash', 'cat_food',
        DateTime(m.year, m.month, 21, 14));
  }
  // This month, still running.
  add('expense', 275, 'Supermarket run', 'acc_cash', 'cat_food',
      DateTime(now.year, now.month, now.day, 11));
  app.transactions.clear();
  app.transactions.addAll(tx);

  app.assets.clear();
  app.assets.addAll([
    AssetItem(id: 'as_car', name: 'Car', value: 240000, currency: 'EGP'),
    AssetItem(id: 'as_laptop', name: 'Laptop', value: 38000, currency: 'EGP'),
  ]);

  return app;
}

Widget _app(AppProvider app, Widget child) => ChangeNotifierProvider<AppProvider>.value(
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

/// Pumps in fixed steps. The insights tab computes off the main isolate and
/// shows a spinner while it waits, so pumpAndSettle would never settle there.
Future<void> _settle(WidgetTester tester, {bool waitForIsolate = false}) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (waitForIsolate) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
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
    expect(image.width, greaterThan(1000));
    expect(image.height, greaterThan(2000));
  });
  expect(File('build/screenshots/$name.png').lengthSync(), greaterThan(20000));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('Analysis, its four tabs, and Net Worth at phone size',
      (tester) async {
    await _loadFonts();
    // A normal phone: 390 x 844 logical points at 3x.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = _seed();
    await tester.pumpWidget(_app(app, const AnalysisScreen()));
    await _settle(tester);
    await _capture(tester, 'analysis-1-this-month');

    await tester.tap(find.text('Trends'));
    await _settle(tester, waitForIsolate: true);
    await _capture(tester, 'analysis-2-trends');

    await tester.tap(find.text('Year by year'));
    await _settle(tester);
    await _capture(tester, 'analysis-3-year-by-year');

    await tester.tap(find.text('Wrapped'));
    await _settle(tester);
    await _capture(tester, 'analysis-4-wrapped');

    // Net Worth, with the add-asset entry point that came back from the hub:
    // once at the top (the app bar action) and once scrolled to the quick-nav
    // row, so the labelled button is visible too.
    await tester.pumpWidget(_app(app, const NetWorthScreen()));
    await _settle(tester);
    await _capture(tester, 'net-worth-with-add-asset');
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await _settle(tester);
    await _capture(tester, 'net-worth-add-asset-button');

    // The hub itself, to show the four old cards are one now.
    await tester.pumpWidget(_app(app, const MoreScreen()));
    await _settle(tester);
    await _capture(tester, 'more-hub');
  });
}
