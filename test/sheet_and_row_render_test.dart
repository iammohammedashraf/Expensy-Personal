// Draws the two things this release changes that cannot be checked in words:
// the fee under the amount inside a transaction row, at the narrowest width
// the row is drawn at, and the date sheet's time step with its period.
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
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/ember_date_sheet.dart';
import 'package:expensy/widgets/transactions/transaction_row.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  await initializeDateFormatting('en', null);
  await initializeDateFormatting('ar', null);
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

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.accounts = [
    Account(
      id: 'cib',
      name: 'CIB',
      type: 'bank',
      balance: 648.96,
      currency: 'EGP',
      colorValue: 0xFF42A5F5,
      createdAt: DateTime(2026, 1, 1),
    ),
  ];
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

  void size(WidgetTester tester, double w, double h) {
    tester.view.physicalSize = Size(w * 3, h * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('the fee sits under the amount in the shared row', (tester) async {
    await _loadFonts();
    final app = await _seed();
    Numerals.setLanguageCode('en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    // The narrowest phone the row is drawn on: 360 wide.
    size(tester, 360, 640);
    final tx = AppTransaction(
      id: 'tx1',
      type: 'expense',
      amount: 800,
      description: 'Groceries',
      accountId: 'cib',
      categoryId: 'cat_food',
      date: DateTime(2026, 12, 22, 14, 30),
    );
    final fee = AppTransaction(
      id: 'fee1',
      type: 'expense',
      amount: 25,
      description: 'Transfer fee',
      accountId: 'cib',
      categoryId: 'cat_food',
      date: DateTime(2026, 12, 22, 14, 30),
      feeGroupId: 'xfee:tx1',
    );
    final data = transactionRowData(app, tx, fees: [fee]);
    expect(data.feeTab, isNotNull);
    expect(
        data.chips.whereType<Text>().where((t) => t.data!.contains('Fee')),
        isEmpty,
        reason: 'the fee is not a chip under the title any more');
    await tester.pumpWidget(_app(
      app,
      Scaffold(
        backgroundColor: Ember.bg,
        body: Padding(
          padding: const EdgeInsets.all(8),
          child: TransactionRow(
            data: data,
            onTap: () {},
            onLongPress: () {},
          ),
        ),
      ),
    ));
    await _settle(tester);
    await _capture(tester, 'row-fee-under-amount');
  });

  Future<void> openTimeStep(WidgetTester tester, AppProvider app) async {
    await tester.pumpWidget(_app(
      app,
      Scaffold(
        backgroundColor: Ember.bg,
        body: Center(
          child: Builder(
            builder: (ctx) => ElevatedButton(
              key: const Key('openDateSheet'),
              onPressed: () => showEmberDateTimeSheet(ctx,
                  initial: DateTime(2026, 12, 22, 19, 45)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('openDateSheet')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('dateTimeNext')));
    await _settle(tester);
  }

  testWidgets('the time step hands the time to the framework picker',
      (tester) async {
    await _loadFonts();
    final app = await _seed();
    Numerals.setLanguageCode('en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    size(tester, 390, 844);
    await openTimeStep(tester, app);
    // The sheet's own dial is gone: the time line is a field that opens the
    // framework's picker, themed by the app.
    expect(find.byKey(const Key('dateTimeTimeField')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeDial')), findsNothing);
    await _capture(tester, 'date-time-time-step');
    await tester.tap(find.byKey(const Key('dateTimeTimeField')));
    await _settle(tester);
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await _capture(tester, 'date-time-picker');
  });
}
