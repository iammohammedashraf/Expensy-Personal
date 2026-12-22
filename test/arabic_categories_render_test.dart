// Draws the transaction row for a payment the app wrote for a recurring plan,
// next to an ordinary one, in both languages: the chip carries the fact now,
// so the title is the plan's own name.
import 'dart:convert';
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
import 'package:expensy/database/cashew_categories.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';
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

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  await app.addAccount(Account(
    id: 'acc_1',
    name: 'CIB',
    type: 'bank',
    balance: 12000,
    currency: 'EGP',
    colorValue: 0xFF1E88E5,
  ));
  // The real seeds, inserted the way the app inserts them: English name in
  // the row, Arabic living with the seed.
  for (final c in [
    ...kCashewCategories.where((c) => !c.id.contains('_', 3)),
    ...kSystemCategories,
  ]) {
    await app.addCategory(AppCategory(
      id: c.id,
      name: c.name,
      nameAr: c.nameAr,
      type: c.type,
      colorValue: c.color,
    ));
  }
  await app.addRecurring(RecurringPayment(
    id: 'rec_1',
    name: 'Netflix',
    accountId: 'acc_1',
    categoryId: 'cat_bills',
    amount: 220,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(2026, 10, 1),
    nextDate: DateTime(2027, 1, 1),
  ));
  const rows = [
    ['tx_1', 'deposit', 3000.0, 'ATM', 'sys_deposit', 3, 0],
    ['tx_2', 'expense', 500.0, 'ATM', 'sys_withdraw', 5, 12],
    ['tx_3', 'income', 1200.0, 'Gam3ya', 'sys_gam3ya_contribution', 9, 40],
    ['tx_4', 'expense', 750.0, 'Loan', 'sys_loan_instalment', 12, 5],
    ['tx_5', 'expense', 210.0, 'Netflix', 'cw_bills_subs', 15, 20],
    ['tx_6', 'expense', 165.0, 'Groceries', 'cw_food_grocery', 17, 18],
  ];
  for (final r in rows) {
    await app.addTransaction(AppTransaction(
      id: r[0] as String,
      type: r[1] as String,
      amount: r[2] as double,
      description: r[3] as String,
      accountId: 'acc_1',
      categoryId: r[4] as String,
      date: DateTime(2026, 12, r[5] as int, r[6] as int, 30),
    ));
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
  expect(File('build/screenshots/$name.png').lengthSync(), greaterThan(5000));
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
    Numerals.setArabicIndic(false);
  });

  for (final locale in const ['ar', 'en']) {
    testWidgets('the seeded categories read in $locale',
        (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 1500);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      // The app sets the service locale from settings at startup; a widget
      // test has to do the same or every category name resolves to English.
      ServiceLocalizations.setLanguageCode(locale);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': locale}),
      });
      Numerals.setArabicIndic(locale == 'ar');
      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(locale),
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          builder: (context, child) =>
              RepaintBoundary(key: _shotKey, child: child!),
          home: Builder(builder: (context) {
            final rows = app.transactions.toList()
              ..sort((a, b) => a.date.compareTo(b.date));
            return Scaffold(
              backgroundColor: Ember.bg,
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final t in rows)
                        TransactionRow(
                          data: transactionRowData(app, t),
                          onTap: () {},
                          onLongPress: () {},
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ));
      await _settle(tester);
      await _capture(tester, 'categories-$locale');
    });
  }
}
