// Draws the four Analysis tabs, the More hub and Net Worth at a normal phone
// size, with data written through the provider's own write and load path so
// categories, balances and totals are the ones the app would compute. The fonts
// are the ones the app ships (Inter for Latin, Tajawal for Arabic) plus the
// Material icon font, so the render shows real icons rather than empty squares.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/analysis_screen.dart';
import 'package:expensy/screens/position_screen.dart';
import 'package:expensy/screens/more_screen.dart';
import 'package:expensy/screens/net_worth_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/app_version.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

/// The version chip reads PackageInfo, which no widget test can answer, so the
/// frame used to show the placeholder "v..." instead of the app's version. The
/// mock is filled from the app's own constants and the build number in
/// pubspec.yaml, so it cannot go stale the way a hardcoded one does.
void _mockPackageInfo() {
  final line = File('pubspec.yaml')
      .readAsLinesSync()
      .firstWhere((l) => l.startsWith('version:'));
  PackageInfo.setMockInitialValues(
    appName: 'Qirsh',
    packageName: 'com.egyqirsh',
    version: kAppVersion,
    buildNumber: line.split('+').last.trim(),
    buildSignature: '',
  );
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
  await inter.load();

  final tajawal = FontLoader(kArabicFontFamily);
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    tajawal.addFont(_fontBytes('assets/fonts/Tajawal-$weight.ttf'));
  }
  await tajawal.load();

  // Icons are glyphs like any other: without their font they draw as squares.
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

/// Writes real rows through AppProvider, then reads them back through the same
/// load path the app uses on start, so every cache and derived figure is the
/// one the app would show.
Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();

  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 0,
      currency: 'EGP',
      colorValue: 0xFF43A047));
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 0,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_card',
      name: 'CIB Card',
      type: 'credit',
      balance: 0,
      currency: 'EGP',
      colorValue: 0xFF8E24AA,
      creditLimit: 40000));

  await app.addCategory(AppCategory(
      id: 'cat_salary', name: 'Salary', type: 'income', colorValue: 0xFF2E7D32));
  await app.addCategory(AppCategory(
      id: 'cat_free', name: 'Freelance', type: 'income', colorValue: 0xFF00897B));
  await app.addCategory(AppCategory(
      id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0xFFE65100));
  await app.addCategory(AppCategory(
      id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A));
  await app.addCategory(AppCategory(
      id: 'cat_transport',
      name: 'Transport',
      type: 'expense',
      colorValue: 0xFF1976D2));
  await app.addCategory(AppCategory(
      id: 'cat_health', name: 'Health', type: 'expense', colorValue: 0xFFC62828));
  await app.addCategory(AppCategory(
      id: 'cat_fun', name: 'Fun', type: 'expense', colorValue: 0xFF00838F));

  final now = DateTime.now();
  var id = 0;
  Future<void> add(String type, double amount, String desc, String account,
      String category, DateTime date) async {
    await app.addTransaction(AppTransaction(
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

  // Eight months of history, so the trends tab has a comparison window.
  for (var back = 7; back >= 0; back--) {
    final m = DateTime(now.year, now.month - back, 1);
    await add('income', 14500 + back * 250, 'الراتب', 'acc_cib', 'cat_salary',
        DateTime(m.year, m.month, 1, 9));
    if (back % 2 == 0) {
      await add('income', 3200, 'Freelance project', 'acc_cib', 'cat_free',
          DateTime(m.year, m.month, 12, 16));
    }
    await add('expense', 2100 + back * 40, 'إيجار الشقة', 'acc_cib', 'cat_home',
        DateTime(m.year, m.month, 2, 10));
    await add('expense', 1450 + back * 60, 'بقالة الشهر', 'acc_cash', 'cat_food',
        DateTime(m.year, m.month, 6, 19));
    await add('expense', 640, 'بنزين ومواصلات', 'acc_cash', 'cat_transport',
        DateTime(m.year, m.month, 9, 8));
    await add('expense', 380, 'Cinema and dinner', 'acc_card', 'cat_fun',
        DateTime(m.year, m.month, 18, 21));
    if (back % 3 == 0) {
      await add('expense', 820, 'صيدلية', 'acc_card', 'cat_health',
          DateTime(m.year, m.month, 15, 13));
    }
    await add('expense', 390, 'Coffee and lunch', 'acc_cash', 'cat_food',
        DateTime(m.year, m.month, 21, 14));
  }

  // This month, still running: a few more expenses spread over the categories.
  await add('expense', 275, 'Supermarket run', 'acc_cash', 'cat_food',
      DateTime(now.year, now.month, now.day, 11));
  await add('expense', 120, 'Taxi home', 'acc_cash', 'cat_transport',
      DateTime(now.year, now.month, now.day, 22));
  await add('expense', 240, 'Pharmacy', 'acc_card', 'cat_health',
      DateTime(now.year, now.month, now.day - 2, 18));

  await app.addAsset(
      AssetItem(id: 'as_car', name: 'Car', value: 240000, currency: 'EGP'));
  await app.addAsset(
      AssetItem(id: 'as_laptop', name: 'Laptop', value: 38000, currency: 'EGP'));

  // Read everything back through the real load path.
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

/// The boundary sits above the app, not around the home route: a sheet is a
/// route of its own, drawn in the navigator's overlay beside the home route,
/// and a boundary around home alone captures a picture the reader would never
/// see - the screen with no sheet over it.
Widget _app(AppProvider app, Widget child) => RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
          home: child,
        ),
      ),
    );

/// The same app on a dark page. A sheet is a dark pane either way, so the body
/// it hosts has to read the same in both themes, and a frame is the only way to
/// see that it does.
Widget _appDark(AppProvider app, Widget child) => RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: child,
        ),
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
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  testWidgets('Analysis, its four tabs, Net Worth and the hub at phone size',
      (tester) async {
    _mockPackageInfo();
    await _loadFonts();
    // A normal phone: 390 x 844 logical points at 3x.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    await tester.pumpWidget(_app(app, const AnalysisScreen()));
    await _settle(tester);
    await _capture(tester, 'analysis-1-this-month');

    // Trends is not a tab any more: it is the row in المركز's Past band and
    // the sheet that row opens.
    await tester.pumpWidget(_app(app, const PositionScreen()));
    await _settle(tester, waitForIsolate: true);
    await _capture(tester, 'position-now-band');
    // The Worth sheet: the four rows net worth subtracts, the two subtotals,
    // and the circles group that sits outside the sum. The tree is torn down
    // between the sheet and the band below it, so the sheet's route cannot
    // outlive the frame it belongs to.
    await tester.tap(find.text('Net worth').first);
    await _settle(tester, waitForIsolate: true);
    // The sheet has to be on the stage before the picture is taken: two frames
    // of the same screen is how a sheet that never opened ships.
    expect(find.text('Total assets'), findsOneWidget,
        reason: 'the Worth sheet did not open');
    expect(find.text('Total liabilities'), findsOneWidget);
    await _capture(tester, 'position-worth-sheet');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(app, const PositionScreen()));
    await _settle(tester, waitForIsolate: true);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await _settle(tester, waitForIsolate: true);
    await _capture(tester, 'position-past-band');
    await tester.tap(find.text('Trends'));
    await _settle(tester, waitForIsolate: true);
    expect(find.text('Select Period'), findsOneWidget,
        reason: 'the Trends sheet did not open');
    await _capture(tester, 'position-trends-sheet');

    // The same sheet over a dark page: the pane does not change with the theme,
    // so neither should the body inside it.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_appDark(app, const PositionScreen()));
    await _settle(tester, waitForIsolate: true);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await _settle(tester, waitForIsolate: true);
    await tester.tap(find.text('Trends'));
    await _settle(tester, waitForIsolate: true);
    expect(find.text('Select Period'), findsOneWidget,
        reason: 'the Trends sheet did not open over a dark page');
    await _capture(tester, 'position-trends-sheet-dark');

    // The Trends sheet was drawn over the Position screen: the tabs below
    // belong to Analysis, so tear the tree down and draw it rather than tap
    // into a tree that is no longer on the stage.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(app, const AnalysisScreen()));
    await _settle(tester);
    await tester.tap(find.text('Year by year'));
    await _settle(tester);
    await _capture(tester, 'analysis-3-year-by-year');

    await tester.tap(find.text('Wrapped'));
    await _settle(tester);
    await _capture(tester, 'analysis-4-wrapped');

    // The hub: the four old cards are one Analysis card now, in the analytics
    // section, so capture the top and then the section itself.
    await tester.pumpWidget(_app(app, const MoreScreen()));
    await _settle(tester);
    await _capture(tester, 'more-hub');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -640));
    await _settle(tester);
    await _capture(tester, 'more-hub-analytics');

    // Net Worth, with the add-asset entry: the app bar action at the top, then
    // the labelled button in the quick-nav row.
    await tester.pumpWidget(_app(app, const NetWorthScreen()));
    await _settle(tester);
    await _capture(tester, 'net-worth-with-add-asset');
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await _settle(tester);
    await _capture(tester, 'net-worth-add-asset-button');
  });
}
