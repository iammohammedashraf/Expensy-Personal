// Draws the import review screen at phone size with a synthetic Cashew export
// - invented values, the real column names - and keeps the pixels in
// build/screenshots. The selection bar and the bulk edit sheet are drawn too,
// because those are the parts a still frame has to prove.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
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
import 'package:expensy/utils/numerals.dart';
import 'package:intl/intl.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



/// A Cashew export as Cashew writes one: the real header, invented rows.
const _csv = '''account,amount,currency,title,note,date,income,type,category name,subcategory name,color,icon,emoji,budget,objective
CIB,250.5,EGP,Groceries,"milk, bread",2025-03-04 18:22:00.000,false,null,Food & Drinks,Grocery & Supermarkets,#1e5e3a,grocery.png,,,
CIB,75,EGP,Uber to work,,2025-03-05 08:10:00.000,false,null,Transportation,,#008b8b,taxi.png,,,
Cash,40,EGP,قهوة,,2025-03-05 17:40:00.000,false,null,Other,,#000000,,,,,
CIB,12000,EGP,March salary,,2025-03-01 09:00:00.000,true,null,Salary,,#2e7d32,money.png,,,
CIB,500,EGP,CIB Transfer Out,transferred balance,2025-03-06 10:00:00.000,false,null,Balance Correction,,#000000,,,,,
Cash,500,EGP,Cash Transfer In,transferred balance,2025-03-06 10:00:01.000,true,null,Balance Correction,,#000000,,,,,
CIB,1200,EGP,حاجة مش معروفة,,2025-03-07 13:00:00.000,false,null,Other,,#000000,,,,,
CIB,180,EGP,Pharmacy run,,2025-03-08 10:00:00.000,false,null,Kvitteringer,,#000000,,,,,
CIB,95,EGP,Broadband,,2025-03-09 09:00:00.000,false,null,Hushåll & Räkningar,"El, Vatten & Värme",#000000,,,,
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
        key: shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: testTheme(amoled: true),
          home: child,
        ),
      ),
    );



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
    await settle(tester);
    return built;
  }

  testWidgets('the draft as it arrives, nothing filed', (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final built = await draft(tester);
    // The transfer is one movement, not two rows of income and spending; the
    // two rows Cashew had filed under "Other" carry a guess that he confirms.
    expect(built.lines, hasLength(9));
    expect(built.lines.where((l) => l.isTransfer), hasLength(2));
    expect(built.needsYou, isEmpty);
    // A name the file used that is not one of ours is kept as imported: two
    // names, plus the parent the subcategory hangs under.
    expect(built.keptCategories, hasLength(3));
    expect(built.unsure, isEmpty);
    expect(built.included, hasLength(9));
    // The three buckets the chips show are disjoint and add up to the whole:
    // every line is confident, waiting on him, or left out - never two of them
    // and never none.
    final confident = built.confident.length;
    final attention = built.needsAttention.length;
    final skipped = built.skipped.length;
    // ignore: avoid_print
    print('BUCKETS drafted: lines=${built.lines.length} confident=$confident '
        'needsYou=${built.needsYou.length} unsure=${built.unsure.length} '
        'kept=${built.kept.length} skipped=$skipped');
    // ignore: avoid_print
    print('COUNTS all=${built.lines.length} matched=$confident '
        'needsYou=$attention leftOut=$skipped included=${built.included.length}');
    expect(confident + attention + skipped, built.lines.length);
    expect(built.lines.every((l) =>
        [l.isConfident, built.needsAttention.contains(l), l.skipReason != null]
            .where((x) => x)
            .length ==
        1), isTrue);
    await captureFrame(tester, 'import-review-1-draft');
  });

  testWidgets('a selection and its edit bar', (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await draft(tester);
    await tester.tap(find.text('Select all'));
    await settle(tester);
    expect(find.textContaining('selected'), findsWidgets);
    await captureFrame(tester, 'import-review-2-selected');

    await tester.tap(find.text('Edit'));
    await settle(tester);
    await captureFrame(tester, 'import-review-3-bulk-sheet');
  });

  testWidgets('the same screen in Arabic', (tester) async {
    await loadTestFonts();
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
    await settle(tester);
    await captureFrame(tester, 'import-review-4-arabic');

    // The one interactive thing on the section: he taps a name the file used
    // and picks one of his own. Every line filed under the imported name
    // follows, and the row turns into a mapped one with the Arabic name.
    await tester.tap(find.text('Kvitteringer'));
    await settle(tester);
    await captureFrame(tester, 'import-review-5-map-sheet',
        onStage: find.text('اختر تصنيفًا'));

    // The line's own chip carries the same words, so the pick is scoped to the
    // sheet that just opened.
    final pick = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('البقالة والسوبرماركت'));
    await tester.ensureVisible(pick);
    await settle(tester);
    await tester.tap(pick);
    await settle(tester);
    await captureFrame(tester, 'import-review-6-mapped');

    // Two rows now read as mapped onto that category: the one the file named
    // with our own words, and the one he just placed.
    expect(find.textContaining('مطابَق مع البقالة والسوبرماركت'), findsNWidgets(2));
    // The kept parent and its kept child.
    expect(find.textContaining('متروك كما استُورد'), findsNWidgets(2));

    // The counts the screen is showing after he has changed the draft by hand:
    // they still account for every line.
    final chips = _chips(tester);
    // ignore: avoid_print
    print('CHIPS after the hand map: $chips');
    expect(chips['الكل'], built.lines.length);
    expect(
        (chips['مطابق'] ?? 0) +
            (chips['يحتاج مراجعة'] ?? 0) +
            (chips['مستبعد'] ?? 0),
        chips['الكل']);

    // The lines themselves, drawn the way the ledger draws a row: the same
    // date shape, the same signed figure.
    await tester.drag(find.byType(ListView).first, const Offset(0, -560));
    await settle(tester);
    await captureFrame(tester, 'import-review-7-lines');
  });
}

/// The counts the filter chips are showing, read off the screen itself:
/// label -> the number in its brackets, in Latin digits.
Map<String, int> _chips(WidgetTester tester) {
  final out = <String, int>{};
  final pattern = RegExp(r'^(الكل|مطابق|يحتاج مراجعة|مستبعد) \(([٠-٩]+)\)$');
  for (final w in tester.widgetList<Text>(find.byType(Text))) {
    final data = w.data;
    if (data == null) continue;
    final m = pattern.firstMatch(data.trim());
    if (m == null) continue;
    out[m.group(1)!] = int.parse(Numerals.toLatin(m.group(2)!));
  }
  return out;
}
