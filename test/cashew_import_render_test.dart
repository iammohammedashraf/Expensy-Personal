// Draws the import review screen with a Cashew-shaped export in it, so the
// screen he will trust with years of data can be read before it ships: rows the
// matcher is sure of, rows that need his call, an account that does not exist
// yet, a currency that is not the main one, and the Import button disabled
// because two lines still have no category.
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
import 'package:expensy/import/cashew_csv.dart';
import 'package:expensy/import/import_draft.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/import_review_screen.dart';
import 'package:expensy/theme/app_theme.dart';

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

const _header = 'account,amount,currency,title,note,date,income,type,'
    'category name,subcategory name,color,icon,emoji,budget,objective';

/// A small Cashew export shaped like the real one: two lines the matcher knows,
/// one it does not, one in another currency, and a second account.
const _sample = '''
$_header
CIB,250.5,EGP,Groceries,"milk, bread and tea",2025-03-04 18:22:00.000,false,null,Food & Drinks,Grocery & Supermarkets,#1E5E3A,grocery.png,,,
CIB,1200,EGP,Salary March,,2025-03-01 09:00:00.000,true,null,Salary,,#2E7D32,,,,,
Cash,45,EGP,قهوة الصبح,,2025-03-05 08:30:00.000,false,null,Other,,#000000,,,,,
CIB,15.99,USD,Netflix,,2025-03-06 21:00:00.000,false,null,Other,,#000000,,,,
''';

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 12480,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  const cats = [
    ['cw_food', 'Food & Drinks', 'الطعام والمطاعم', 'expense', ''],
    ['cw_food_grocery', 'Grocery & Supermarkets', 'البقالة والسوبرماركت',
      'expense', 'cw_food'],
    ['cw_transport', 'Transportation', 'المواصلات', 'expense', ''],
    ['cw_salary', 'Salary', 'الراتب', 'income', ''],
  ];
  for (final c in cats) {
    await app.addCategory(AppCategory(
      id: c[0],
      name: c[1],
      nameAr: c[2],
      type: c[3],
      colorValue: 0xFF1E5E3A,
      parentId: c[4].isEmpty ? null : c[4],
    ));
  }
  return app;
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
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('The import review screen, a Cashew export in it ($lang)',
        (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      final draft = CashewDraftBuilder.build(
        export: parseCashewCsv(_sample),
        accounts: app.accounts,
        categories: app.categories,
        history: const [],
        mainCurrency: 'EGP',
      );
      // Two lines the matcher could not place, so Import is not offered yet.
      expect(draft.needsYou, hasLength(2));
      expect(draft.canImport, isFalse);

      await tester.pumpWidget(MultiProvider(
        providers: [ChangeNotifierProvider<AppProvider>.value(value: app)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: RepaintBoundary(
            key: _shotKey,
            child: ImportReviewScreen(draft: draft),
          ),
        ),
      ));
      await _settle(tester);
      await _capture(tester,
          lang == 'en' ? 'cashew-review-en' : 'cashew-review-ar');

      final button = tester.widget<FilledButton>(
          find.byKey(const Key('cashewImport')));
      expect(button.onPressed, isNull,
          reason: 'two lines have no category, so Import must not be offered');
      expect(find.textContaining('2'), findsWidgets);
    });
  }
}
