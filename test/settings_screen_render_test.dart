// Draws the settings screen in both languages, top and scrolled, so every
// section that places something on a side is in the picture.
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
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/app_version.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/screens/settings_screen.dart';

// The settings rows live on the More screen now. This wraps them in a scroll so
// a test can still render them on their own, without a second screen class.
Widget _settingsPage() => Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
        child: const SettingsBody(),
      ),
    );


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

/// Accounts, categories and the shipped settings, enough for every section.
Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  const names = ['CIB', 'Cash', 'NBE', 'QNB', 'Vodafone Cash', 'CIB Credit',
    'Savings', 'Gold', 'Etisalat Cash', 'Travel'];
  for (var i = 0; i < names.length; i++) {
    await app.addAccount(Account(
      id: 'acc_$i',
      name: names[i],
      type: i == 5 ? 'credit' : (i == 1 ? 'cash' : 'bank'),
      balance: 1200.0 * (i + 1),
      currency: 'EGP',
      colorValue: 0xFF1E88E5 + i * 0x00123456,
    ));
  }
  await app.addCategory(AppCategory(
      id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A));
  for (final sub in ['Rent', 'Utilities', 'Internet']) {
    await app.addCategory(AppCategory(
      id: 'cat_${sub.toLowerCase()}',
      name: sub,
      type: 'expense',
      colorValue: 0xFF8E24AA,
      parentId: 'cat_home',
    ));
  }
  // The shipped defaults, seeded with the ids and names the app localizes, so
  // the Arabic sheet shows Arabic labels the way it does for a real user.
  const defaults = [
    ['food_exp', 'Food & Dining'],
    ['transport', 'Transport'],
    ['shopping', 'Shopping'],
    ['bills', 'Bills & Utilities'],
    ['health', 'Health'],
    ['kids', 'Kids'],
  ];
  for (final d in defaults) {
    await app.addCategory(AppCategory(
        id: d[0], name: d[1], type: 'expense', colorValue: 0xFF2E7D32));
  }
  return app;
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    // The About row reads the real package info; give it this build's.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/package_info'),
      (call) async => <String, dynamic>{
        'appName': 'Qirsh',
        'packageName': 'com.ma.expensy',
        'version': '1.18.0.2.93',
        'buildNumber': '93',
      },
    );
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
    Numerals.setArabicIndic(false);
  });

  for (final locale in const ['en', 'ar']) {
    testWidgets('the settings screen draws in $locale', (tester) async {
      _mockPackageInfo();
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      Numerals.setArabicIndic(locale == 'ar');
      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(locale),
          theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
          builder: (context, child) =>
              RepaintBoundary(key: _shotKey, child: child!),
          home: _settingsPage(),
        ),
      ));
      await _settle(tester);
      await _capture(tester, 'settings-$locale');
      // Down the page, so the sections below the fold are drawn too.
      final scrollable = find.byType(Scrollable).first;
      await tester.drag(scrollable, const Offset(0, -900));
      await _settle(tester);
      await _capture(tester, 'settings-$locale-lower');
    });
  }
}
