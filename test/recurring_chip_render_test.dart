// Draws the transaction row for a payment the app wrote for a recurring plan,
// next to an ordinary one, in both languages: the chip carries the fact now,
// so the title is the plan's own name.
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
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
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
  await app.addCategory(AppCategory(
      id: 'cat_bills', name: 'Bills & Utilities', type: 'expense', colorValue: 0xFF2E7D32));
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
  await app.addTransaction(AppTransaction(
    id: 'tx_rec',
    type: 'expense',
    amount: 220,
    description: 'Netflix',
    accountId: 'acc_1',
    categoryId: 'cat_bills',
    date: DateTime(2026, 12, 1, 9, 30),
    recurringId: 'rec_1',
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_plain',
    type: 'expense',
    amount: 85,
    description: 'Coffee',
    accountId: 'acc_1',
    categoryId: 'cat_bills',
    date: DateTime(2026, 12, 19, 8, 15),
  ));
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

  for (final locale in const ['en', 'ar']) {
    testWidgets('a recurring payment row draws its chip in $locale',
        (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 700);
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
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          builder: (context, child) =>
              RepaintBoundary(key: _shotKey, child: child!),
          home: Builder(builder: (context) {
            final rows = [
              for (final id in ['tx_rec', 'tx_plain'])
                if (app.transactions.where((t) => t.id == id).firstOrNull != null)
                  app.transactions.firstWhere((t) => t.id == id),
            ];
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
      await _capture(tester, 'recurring-chip-$locale');
    });
  }
}
