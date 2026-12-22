// Draws the account and card sheets with the keyboard up, in both languages:
// the state a form actually breaks in, and the one a render without focus
// never shows.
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

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter =
      FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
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

Widget _app(AppProvider app, Widget child, Locale locale) =>
    RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
        home: child,
      ),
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

  Future<void> shootSheet(
    WidgetTester tester, {
    required String lang,
    required Locale locale,
    required bool isCard,
  }) async {
    await _loadFonts();
    await initializeDateFormatting(lang);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final app = await _seed();
    ServiceLocalizations.setLanguageCode(lang);
    // The provider re-applies the saved language when it loads, so the
    // language goes where the app reads it, not only into the setter.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': lang}),
    });
    await tester.pumpWidget(_app(app, const AccountsScreen(), locale));
    await _settle(tester);

    // Open the sheet through the app's own entry point.
    AccountsScreen.openSheet(tester.element(find.byType(AccountsScreen)),
        isCard: isCard);
    await _settle(tester);

    // The keyboard, as the phone reports it: 336 logical pixels.
    tester.view.viewInsets = const FakeViewPadding(bottom: 1008);
    await _settle(tester);
    await tester.tap(find.byType(TextField).first);
    await _settle(tester);

    await _capture(tester, 'sheet-${isCard ? 'card' : 'account'}-$lang');

    if (isCard) {
      // Scrolled to the end: proof that every field, including the ones the
      // keyboard covers at rest, can be brought fully above the pinned bar.
      await tester.drag(
          find.byType(SingleChildScrollView).first, const Offset(0, -2000));
      await _settle(tester);
      await _capture(tester, 'sheet-card-$lang-scrolled');
    }
  }

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('Account sheet with the keyboard up (${entry.key})',
        (tester) async {
      await shootSheet(tester,
          lang: entry.key, locale: entry.value, isCard: false);
    });

    testWidgets('Card sheet with the keyboard up (${entry.key})',
        (tester) async {
      await shootSheet(tester,
          lang: entry.key, locale: entry.value, isCard: true);
    });
  }
}
