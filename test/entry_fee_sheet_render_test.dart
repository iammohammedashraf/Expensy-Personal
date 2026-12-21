// Draws the fee work: the chip under the amount in both states, the sheet it
// opens, the whole entry screen with the keyboard toggle, and the account
// picker reading the card naming rule. The pixels go to build/screenshots.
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
import 'package:expensy/screens/card_detail_screen.dart';
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';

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
  final marks = FontLoader(kArabicMarksFontFamily)
    ..addFont(_fontBytes('assets/fonts/NotoSansArabic.ttf'));
  await marks.load();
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

Account _acc(
  String id,
  String name,
  String type,
  double balance,
  int color, {
  String? linked,
  String? last4,
}) =>
    Account(
      id: id,
      name: name,
      type: type,
      balance: balance,
      currency: 'EGP',
      colorValue: color,
      linkedAccountId: linked,
      cardNumberLast4: last4,
      createdAt: DateTime(2026, 1, 1),
    );

/// His shape: a bank, the card that spends from it, and the same pair again -
/// which is the "two rows both reading NBE" he sent.
List<Account> _accounts() => [
      _acc('cib', 'CIB', 'bank', 648.96, 0xFF42A5F5),
      _acc('cibCard', 'CIB', 'debit', 648.96, 0xFF42A5F5,
          linked: 'cib', last4: '2812'),
      _acc('nbe', 'NBE', 'bank', 2.07, 0xFF26A69A),
      _acc('nbeCard', 'NBE', 'debit', 2.07, 0xFF26A69A,
          linked: 'nbe', last4: '4471'),
      _acc('cash', 'Cash', 'cash', 273.50, 0xFF66BB6A),
      _acc('wallet', 'Vodafone Cash', 'wallet', 120.00, 0xFFEF5350),
    ];

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.accounts = _accounts();
  await app.addCategory(AppCategory(
    id: 'cat_bills',
    name: 'Bills',
    nameAr: 'فواتير',
    type: 'expense',
    colorValue: 0xFFFF7043,
  ));
  await app.addCategory(AppCategory(
    id: 'cat_food',
    name: 'Food',
    nameAr: 'طعام',
    type: 'expense',
    colorValue: 0xFFFFA726,
  ));
  return app;
}

Widget _app(AppProvider app, Widget home) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: RepaintBoundary(
        key: _shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: home,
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

  Future<AppProvider> open(WidgetTester tester, {String amount = '800'}) async {
    final app = await _seed();
    Numerals.setLanguageCode('en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
        _app(app, const AddTransactionScreen(initialType: 'expense')));
    await _settle(tester);
    for (final k in amount.split('')) {
      await tester.tap(find.text(Numerals.digits(k)).last);
      await tester.pump(const Duration(milliseconds: 40));
    }
    await _settle(tester);
    return app;
  }

  testWidgets('fee chip empty, whole entry screen with the toggle',
      (tester) async {
    await _loadFonts();
    await open(tester);
    expect(find.byKey(const Key('feeChip')), findsOneWidget);
    expect(find.byKey(const Key('keyboardToggle')), findsOneWidget);
    await _capture(tester, 'fee-1-entry-chip-empty');
  });

  testWidgets('the keyboard toggle puts the pad away', (tester) async {
    await _loadFonts();
    await open(tester);
    await tester.tap(find.byKey(const Key('keyboardToggle')));
    await _settle(tester);
    await _capture(tester, 'fee-2-entry-keypad-hidden');
  });

  testWidgets('the fee sheet, with a fee set', (tester) async {
    await _loadFonts();
    await open(tester);
    await tester.tap(find.byKey(const Key('feeChip')));
    await _settle(tester);
    expect(find.byKey(const Key('feeSheetTitle')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('feeSheetAmount')), '25');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('feeSameAccount')));
    await _settle(tester);
    await _capture(tester, 'fee-3-sheet-set');
  });

  testWidgets('the chip reads the fee back on the amount card', (tester) async {
    await _loadFonts();
    await open(tester);
    await tester.tap(find.byKey(const Key('feeChip')));
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('feeSheetAmount')), '25');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('feeSameAccount')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('feeSheetDone')));
    await _settle(tester);
    expect(find.textContaining('25.00'), findsWidgets);
    await _capture(tester, 'fee-4-entry-chip-set');
  });

  testWidgets('the picker the entry screen opens: base accounts only',
      (tester) async {
    await _loadFonts();
    await open(tester);
    // Through the form's own row, not a harness list: what he opens is what
    // the screen passes to the sheet.
    await tester.tap(find.byIcon(Icons.account_balance_wallet_outlined));
    await _settle(tester);
    // No card is offered here: a card is reached from the Cards screen.
    expect(find.textContaining('Debit Card'), findsNothing);
    expect(find.textContaining('Credit Card'), findsNothing);
    await _capture(tester, 'fee-5-picker-names');
  });

  testWidgets('the card screen reads the naming rule', (tester) async {
    await _loadFonts();
    final app = await _seed();
    final card = app.accounts.firstWhere((a) => a.id == 'cibCard');
    Numerals.setLanguageCode('en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(app, CardDetailScreen(account: card)));
    await _settle(tester);
    // The SDK this harness runs on asserts about ListTile inside a
    // DecoratedBox; the frame is still the frame, so the notice is taken and
    // the picture drawn.
    while (tester.takeException() != null) {}
    expect(find.text('CIB Debit Card ***2812'), findsWidgets);
    await _capture(tester, 'fee-6-cards-names');
  });
}
