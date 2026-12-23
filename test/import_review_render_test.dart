// Draws the import review screen at phone size with a synthetic Cashew export
// - invented values, the real column names - and keeps the pixels in
// build/screenshots. The selection bar and the bulk edit sheet are drawn too,
// because those are the parts a still frame has to prove.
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
import 'package:expensy/utils/numerals.dart';
import 'package:intl/intl.dart';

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

/// A Cashew export as Cashew writes one: the real header, invented rows.
const _csv = '''account,amount,currency,title,note,date,income,type,category name,subcategory name,color,icon,emoji,budget,objective
CIB,250.5,EGP,Groceries,"milk, bread",2025-03-04 18:22:00.000,false,null,Food & Drinks,Grocery & Supermarkets,#1e5e3a,grocery.png,,,
CIB,75,EGP,Uber to work,,2025-03-05 08:10:00.000,false,null,Transportation,,#008b8b,taxi.png,,,
Cash,40,EGP,قهوة,,2025-03-05 17:40:00.000,false,null,Other,,#000000,,,,,
CIB,12000,EGP,March salary,,2025-03-01 09:00:00.000,true,null,Salary,,#2e7d32,money.png,,,
CIB,500,EGP,CIB Transfer Out,transferred balance,2025-03-06 10:00:00.000,false,null,Balance Correction,,#000000,,,,,
Cash,500,EGP,Cash Transfer In,transferred balance,2025-03-06 10:00:01.000,true,null,Balance Correction,,#000000,,,,,
CIB,1200,EGP,حاجة مش معروفة,,2025-03-07 13:00:00.000,false,null,Other,,#000000,,,,,
''';

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';

  app.accounts
    ..clear()
    ..add(Account(
        id: 'acc_cib',
        name: 'CIB',
        type: 'bank',
        balance: 26400,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));

  // One past entry so the matcher has something to have learned from.
  app.transactions
    ..clear()
    ..add(AppTransaction(
      id: 'tx_old_uber',
      type: 'expense',
      amount: 60,
      description: 'Uber to work',
      accountId: 'acc_cib',
      categoryId: 'cw_transport',
      date: DateTime(2025, 1, 4),
    ));
  return app;
}

Widget _app(AppProvider app, Widget child, {Locale locale = const Locale('en')}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: RepaintBoundary(
        key: _shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: buildTheme(seed: 'violet', dark: true, amoled: true, appFont: 'inter'),
          home: child,
        ),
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

  Future<ImportDraft> draft(WidgetTester tester) async {
    final app = await _seed();
    Numerals.setLanguageCode('en');
    Intl.defaultLocale = 'en_US';
    final built = CashewDraftBuilder.build(
      export: parseCashewCsv(_csv),
      accounts: app.accounts,
      categories: app.categories,
      history: app.transactions,
      mainCurrency: 'EGP',
    );
    await tester.pumpWidget(_app(app, ImportReviewScreen(draft: built)));
    await _settle(tester);
    return built;
  }

  testWidgets('the draft as it arrives, nothing filed', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final built = await draft(tester);
    // The transfer is one movement, not two rows of income and spending; the
    // two rows Cashew had filed under "Other" carry a guess that he confirms.
    expect(built.lines, hasLength(7));
    expect(built.lines.where((l) => l.isTransfer), hasLength(2));
    expect(built.needsYou, isEmpty);
    expect(built.unsure, hasLength(2));
    expect(built.included, hasLength(7));
    // The three buckets the chips show are disjoint and add up to the whole:
    // every line is confident, waiting on him, or left out - never two of them
    // and never none.
    final confident = built.confident.length;
    final attention = built.needsAttention.length;
    final skipped = built.skipped.length;
    // ignore: avoid_print
    print('COUNTS all=${built.lines.length} matched=$confident '
        'needsYou=$attention leftOut=$skipped included=${built.included.length}');
    expect(confident + attention + skipped, built.lines.length);
    expect(built.lines.every((l) =>
        [l.isConfident, built.needsAttention.contains(l), l.skipReason != null]
            .where((x) => x)
            .length ==
        1), isTrue);
    await _capture(tester, 'import-review-1-draft');
  });

  testWidgets('a selection and its edit bar', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await draft(tester);
    await tester.tap(find.text('Select all'));
    await _settle(tester);
    expect(find.textContaining('selected'), findsWidgets);
    await _capture(tester, 'import-review-2-selected');

    await tester.tap(find.text('Edit'));
    await _settle(tester);
    await _capture(tester, 'import-review-3-bulk-sheet');
  });

  testWidgets('the same screen in Arabic', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    final built = CashewDraftBuilder.build(
      export: parseCashewCsv(_csv),
      accounts: app.accounts,
      categories: app.categories,
      history: app.transactions,
      mainCurrency: 'EGP',
    );
    // The app sets the numeral set from its language at startup; the test
    // does the same, after the provider has loaded.
    Numerals.setLanguageCode('ar');
    Intl.defaultLocale = 'ar';
    await tester.pumpWidget(
        _app(app, ImportReviewScreen(draft: built), locale: const Locale('ar')));
    await _settle(tester);
    await _capture(tester, 'import-review-4-arabic');
  });
}
