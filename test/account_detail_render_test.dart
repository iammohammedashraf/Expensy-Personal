// Draws the account detail screen at phone size in both languages, with real
// transactions behind it, and keeps the pixels in build/screenshots.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';

import 'support/publish_ledger.dart';
import 'package:expensy/screens/account_detail_screen.dart';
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
  final app = await seedPublishLedger();
  // The panel answers "what did this period do to the account", so the frame
  // is drawn on a period that has a real one behind it: five days back holds
  // the groceries, and the five before those hold the salary.
  app.settings.periodType = 'pastDays';
  app.settings.periodPastDays = 5;
  // A hand edit inside the period, so the frame carries the period's third
  // figure and not only income and spending: a balance change is not income,
  // and a frame without one cannot show that.
  final cib = app.accounts.firstWhere((a) => a.name == 'CIB');
  await app.updateAccount(cib.copyWith(balance: cib.balance + 250));
  return app;
}

Widget _app(AppProvider app, Widget child, Locale locale) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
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

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('Account detail at phone size (${entry.key})', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      // 45,560 from the ledger, plus the 250 hand edit the frame needs in
      // order to carry the period's third figure.
      expect(app.accountById('acc_cib')!.balance, 45810);
      // After the load: the provider aligns the language from settings.
      ServiceLocalizations.setLanguageCode(entry.key);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      await tester.pumpWidget(
          _app(app, const AccountDetailScreen(accountId: 'acc_cib'), entry.value));
      await _settle(tester);
      await _capture(tester, 'account-detail-${entry.key}');
      final deposits = find.byKey(const ValueKey('accFilter_dw'));
      await Scrollable.ensureVisible(tester.element(deposits), alignment: 0.65);
      await _settle(tester);
      final chipRect = tester.getRect(deposits);
      expect(chipRect.left, greaterThanOrEqualTo(0));
      expect(chipRect.right, lessThanOrEqualTo(390));
      expect(deposits.hitTestable(), findsOneWidget);
      await _capture(tester, 'account-detail-filters-${entry.key}');
    });
  }
}
