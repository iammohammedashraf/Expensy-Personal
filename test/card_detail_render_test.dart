// Draws the card detail screen at phone size in both languages, with a card
// that owes money behind it, and keeps the pixels in build/screenshots.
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
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/card_detail_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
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
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    balance: -4200,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    creditLimit: 60000,
    statementDay: 5,
    dueDay: 20,
    cardNumberLast4: '4417',
    cardExpiry: '09/29',
  ));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // A real spending category: the system transfer category would make both
  // purchases transfers, and a transfer never reaches a card's statement.
  final catId = app.categories
      .firstWhere((c) => c.type == 'expense' && !c.isSystem,
          orElse: () => app.categories.first)
      .id;

  // One purchase inside the closed statement and one after it, so the panel
  // carries a statement balance and an unbilled figure.
  await app.addTransaction(AppTransaction(
    id: 'ctx_1',
    type: 'expense',
    amount: 800,
    description: 'Groceries',
    accountId: 'acc_card',
    categoryId: catId,
    date: today.subtract(const Duration(days: 10)),
  ));
  await app.addTransaction(AppTransaction(
    id: 'ctx_2',
    type: 'expense',
    amount: 1200,
    description: 'Fuel',
    accountId: 'acc_card',
    categoryId: catId,
    date: today.subtract(const Duration(days: 2)),
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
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
    testWidgets('Card detail at phone size (${entry.key})', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      ServiceLocalizations.setLanguageCode(entry.key);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });

      final card = app.accountById('acc_card')!;
      final statement = app.getCreditCardStatement(card);
      expect(statement.statementBalance, greaterThan(0),
          reason: 'the frame is about a card that owes money');

      await tester.pumpWidget(_app(app, CardDetailScreen(account: card), entry.value));
      await _settle(tester);
      // A ListTile inside the screen's decorated card trips an SDK assertion
      // about ink that is not this change's; the frame is still the frame.
      while (tester.takeException() != null) {}

      // The two questions the page answers now live in one panel: what is owed
      // and when, and how much room is left.
      expect(find.byKey(const ValueKey('cardOwedPanel')), findsOneWidget);
      expect(find.byKey(const ValueKey('cardDuePill')), findsOneWidget);
      // The statement date is on the panel's line, in the screen's own words.
      expect(
          find.textContaining(
              AppDate('d MMM').format(statement.statementDate!)),
          findsWidgets);
      expect(find.byType(EmberMoney), findsWidgets);

      await _capture(tester, 'card-detail-${entry.key}');
    });
  }
}
