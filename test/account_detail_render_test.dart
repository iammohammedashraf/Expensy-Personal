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
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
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
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF43A047));
  await app.addAccount(Account(
      id: 'acc_card',
      name: 'CIB Card',
      type: 'credit',
      balance: -3200,
      currency: 'EGP',
      colorValue: 0xFF8E24AA,
      creditLimit: 60000));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // A real spending category: the first one in the list is the system
  // transfer category, and every row seeded with it would draw as a transfer.
  final catId = app.categories
      .firstWhere((c) => c.type == 'expense' && !c.isSystem,
          orElse: () => app.categories.first)
      .id;
  final salaryCat = app.categories
      .firstWhere((c) => c.type == 'income',
          orElse: () => app.categories.first)
      .id;

  await app.addTransaction(AppTransaction(
    id: 'tx_1',
    type: 'expense',
    amount: 1840,
    description: 'Groceries',
    accountId: 'acc_cib',
    categoryId: catId,
    date: today.subtract(const Duration(days: 2)),
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_2',
    type: 'income',
    amount: 21000,
    description: 'Salary',
    accountId: 'acc_cib',
    categoryId: salaryCat,
    date: today.subtract(const Duration(days: 6)),
  ));
  // Match the Home review fixture: it has only the salary and groceries.
  // One expense in the window before, so the figure on the panel has the
  // period before it to sit beside instead of a row of zeros.
  await app.addTransaction(AppTransaction(
    id: 'tx_0',
    type: 'expense',
    amount: 900,
    description: 'Phone bill',
    accountId: 'acc_cib',
    categoryId: catId,
    date: today.subtract(const Duration(days: 45)),
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  // The panel answers "what did this period do to the account", so the frame
  // is drawn on a period that has one behind it.
  app.settings.periodType = 'pastDays';
  app.settings.periodPastDays = 30;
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
      expect(app.accountById('acc_cib')!.balance, 44660);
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
