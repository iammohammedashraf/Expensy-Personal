// Draws the entry flow (add/edit transaction) at phone size with the
// mockup's own figures and keeps the pixels in build/screenshots, so the
// layout is looked at rather than trusted.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/screens/lended_person_screen.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Account _acc(String id, String name, String type, double balance, int color) =>
    Account(
      id: id,
      name: name,
      type: type,
      balance: balance,
      currency: 'EGP',
      colorValue: color,
      createdAt: DateTime(2026, 1, 1),
    );

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.accounts = [
    _acc('cib', 'CIB', 'bank', 648.96, 0xFF42A5F5),
    _acc('cash', 'Cash', 'cash', 273.50, 0xFF66BB6A),
    _acc('nbe', 'NBE', 'bank', 2.07, 0xFF26A69A),
  ];
  await app.addCategory(AppCategory(
    id: 'cat_bills',
    name: 'Bills',
    nameAr: 'فواتير',
    type: 'expense',
    colorValue: 0xFFFF7043,
  ));
  await app.addCategory(AppCategory(
    id: 'cat_internet',
    name: 'Internet',
    nameAr: 'الإنترنت',
    type: 'expense',
    colorValue: 0xFFFF6F5E,
    parentId: 'cat_bills',
  ));
  await app.addCategory(AppCategory(
    id: 'cat_food',
    name: 'Food',
    nameAr: 'طعام',
    type: 'expense',
    colorValue: 0xFFFFA726,
  ));
  await app.addCategory(AppCategory(
    id: 'cat_salary',
    name: 'Salary',
    nameAr: 'راتب',
    type: 'income',
    colorValue: 0xFF35D6BE,
  ));
  return app;
}

// The boundary sits outside MaterialApp so a sheet, which lives in the app's
// overlay rather than in the page, is in the picture too: with it inside, the
// split frame drew the form underneath the picker and the guard caught it.
Widget _app(AppProvider app, {bool arabic = false, String initialType = 'expense'}) =>
    RepaintBoundary(
      key: shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(arabic ? 'ar' : 'en'),
          theme: testTheme(surface: TestSurface.light),
          home: AddTransactionScreen(initialType: initialType),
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

  Future<void> open(
    WidgetTester tester, {
    bool arabic = false,
    String initialType = 'expense',
    String amount = '800',
  }) async {
    final app = await _seed();
    // The app decides its numeral set from the language it draws in; the
    // harness stands in for that here.
    Numerals.setLanguageCode(arabic ? 'ar' : 'en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(app, arabic: arabic, initialType: initialType));
    await settle(tester);
    if (amount.isNotEmpty) {
      for (final k in amount.split('')) {
        // The key draws the numeral set of the language the app is in, so the
        // tap goes to the label the keypad actually shows.
        await tester.tap(find.text(Numerals.digits(k)).last);
        await tester.pump(const Duration(milliseconds: 40));
      }
      await settle(tester);
    }
  }

  testWidgets('Entry flow: expense', (tester) async {
    await loadTestFonts();
    await open(tester);
    await captureFrame(tester, 'entry-1-expense');
  });

  testWidgets('Entry flow: income', (tester) async {
    await loadTestFonts();
    await open(tester, initialType: 'income');
    await captureFrame(tester, 'entry-2-income');
  });

  testWidgets('Entry flow: transfer', (tester) async {
    await loadTestFonts();
    await open(tester, initialType: 'transfer');
    await captureFrame(tester, 'entry-3-transfer');
  });

  testWidgets('Entry flow: the figure and the subline open their editors',
      (tester) async {
    await open(tester, amount: '');
    // Keypad away first, so the figure tap is the thing that brings it back.
    await tester.tap(find.byIcon(Icons.keyboard_hide_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('7'), findsNothing);
    await tester.tap(find.byKey(const Key('entryAmountTap')));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget, reason: 'keypad comes back');

    final dateTap =
        tester.widget<GestureDetector>(find.byKey(const Key('entryDateTap')));
    expect(dateTap.onTap, isNotNull,
        reason: 'the date subline is wired to the date and time pickers');
  });

  testWidgets('Entry flow: the whole form card', (tester) async {
    await loadTestFonts();
    await open(tester);
    // Keypad away, so the card and the pills under it are in the picture.
    await tester.tap(find.byIcon(Icons.keyboard_hide_outlined).first);
    await tester.pumpAndSettle();
    await captureFrame(tester, 'entry-7-expense-full');
  });

  testWidgets('Entry flow: the whole form card in Arabic', (tester) async {
    await loadTestFonts();
    await open(tester, arabic: true);
    await tester.tap(find.byIcon(Icons.keyboard_hide_outlined).first);
    await tester.pumpAndSettle();
    await captureFrame(tester, 'entry-8-arabic-full');
  });

  testWidgets('Entry flow: Arabic prints the zeros, and the unit is the target',
      (tester) async {
    // No font loading here: this test only reads the tree, and the render
    // tests that do load fonts are the ones that keep the pictures.
    await open(tester, arabic: true);
    await tester.tap(find.byIcon(Icons.keyboard_hide_outlined).first);
    await tester.pumpAndSettle();
    // Variant 1: an Arabic card shows the whole amount with the dimmed
    // decimals beside it, the same as English.
    expect(find.text(Numerals.figure('.00')), findsOneWidget,
        reason: 'the zeros print in Arabic too, in the Arabic numeral set');
    // The unit carries no arrow of its own: it is a plain tappable word, so
    // the only chevron on the card belongs to the category line.
    expect(
        find.descendant(
            of: find.byKey(const Key('entryCurrencyTap')),
            matching: find.byIcon(Icons.expand_more_rounded)),
        findsNothing,
        reason: 'the currency unit has no dropdown affordance');
    await tester.tap(find.byKey(const Key('entryCurrencyTap')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget,
        reason: 'tapping the unit opens the currency picker');
    // Close it, so the dialog's animation is not left running.
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextButton)));
    await tester.pumpAndSettle();
  });

  testWidgets('Entry flow: split categories', (tester) async {
    await loadTestFonts();
    await open(tester);
    // Put the keypad away so the sheet has the screen.
    await tester.tap(find.byIcon(Icons.keyboard_hide_outlined).first);
    await tester.pumpAndSettle();
    // The split lives inside the category sheet now: Multiple is the way in.
    await tester.tap(find.byIcon(Icons.sell_outlined).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pickerModeMultiple')), findsOneWidget,
        reason: 'the category picker has to be open before its mode is used');
    await tester.tap(find.byKey(const Key('pickerModeMultiple')));
    await tester.pumpAndSettle();
    // Multiple mode is what makes this frame a split: the Done pill only
    // exists there, and the guard proved the frame was otherwise the plain
    // form, so the state is asserted rather than assumed.
    expect(find.byKey(const Key('pickerSplitDone')), findsOneWidget,
        reason: 'the sheet is in Multiple mode, which is what a split is');
    await tester.pumpAndSettle();
    await captureFrame(tester, 'entry-6-split',
        onStage: find.byKey(const Key('pickerSplitDone')));
  });

  testWidgets('Entry flow: debt payment sheet', (tester) async {
    await loadTestFonts();
    final app = await _seed();
    final person = LendedPerson(
      id: 'p1',
      name: 'Mohand',
      colorValue: 0xFF42A5F5,
    );
    app.lendedPeople = [person];
    app.lended = [
      LendedMoney(
        id: 'l1',
        personId: 'p1',
        amount: 100,
        type: 'lent',
        date: DateTime(2026, 12, 19),
        notes: 'Internet bill',
      ),
    ];
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // The RepaintBoundary sits outside MaterialApp so a sheet, which lives in
    // the app's overlay rather than in the page, is in the picture too.
    await tester.pumpWidget(RepaintBoundary(
      key: shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          theme: testTheme(surface: TestSurface.light),
          home: LendedPersonScreen(person: person),
        ),
      ),
    ));
    await settle(tester);
    await tester.tap(find.text('Receive debt payment').first);
    await tester.pumpAndSettle();
    await captureFrame(tester, 'entry-5-debt-payment');
  });

  testWidgets('Entry flow: expense in Arabic', (tester) async {
    await loadTestFonts();
    await open(tester, arabic: true);
    await captureFrame(tester, 'entry-4-arabic');
  });
}
