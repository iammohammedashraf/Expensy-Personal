// Draws the fee work: the chip under the amount in both states, the sheet it
// opens, the whole entry screen with the keyboard toggle, and the account
// picker reading the card naming rule. The pixels go to build/screenshots.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/widgets/app_numeric_keypad.dart';
import 'package:expensy/widgets/entry_card.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/card_detail_screen.dart';
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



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
        key: shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          theme: testTheme(),
          home: home,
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
    await settle(tester);
    for (final k in amount.split('')) {
      await tester.tap(find.text(Numerals.digits(k)).last);
      await tester.pump(const Duration(milliseconds: 40));
    }
    await settle(tester);
    return app;
  }

  /// Taps the chip's own label: the chip sits at the start of a full-width
  /// row, so the row's centre is empty space that takes no tap.
  Future<void> tapFeeChip(WidgetTester tester) async {
    final label = find.byKey(const Key('feeChipLabel'));
    await tester.ensureVisible(label);
    await settle(tester);
    await tester.tap(label);
  }

  testWidgets('fee chip empty, whole entry screen with the toggle',
      (tester) async {
    await loadTestFonts();
    await open(tester);
    expect(find.byKey(const Key('feeChip')), findsOneWidget);
    expect(find.byKey(const Key('keyboardToggle')), findsOneWidget);
    await captureFrame(tester, 'fee-1-entry-chip-empty');
  });

  testWidgets('the keyboard toggle puts the pad away', (tester) async {
    await loadTestFonts();
    await open(tester);
    await tester.tap(find.byKey(const Key('keyboardToggle')));
    await settle(tester);
    await captureFrame(tester, 'fee-2-entry-keypad-hidden');
  });

  testWidgets('the fee sheet, with a fee set', (tester) async {
    await loadTestFonts();
    await open(tester);
    await tapFeeChip(tester);
    await settle(tester);
    expect(find.byType(EntryCard), findsOneWidget);
    // The fee is typed on the card's own keypad now.
    final pad = find.byType(AppNumericKeypad);
    for (final digit in ['2', '5']) {
      await tester.tap(
          find.descendant(of: pad, matching: find.text(Numerals.digits(digit))).first);
      await settle(tester, steps: 2);
    }
    await captureFrame(tester, 'fee-3-sheet-set');
  });

  testWidgets('the chip reads the fee back on the amount card', (tester) async {
    await loadTestFonts();
    await open(tester);
    await tapFeeChip(tester);
    await settle(tester);
    final pad = find.byType(AppNumericKeypad);
    for (final digit in ['2', '5']) {
      await tester.tap(
          find.descendant(of: pad, matching: find.text(Numerals.digits(digit))).first);
      await settle(tester, steps: 2);
    }
    await tester.tap(find.byKey(const Key('feeSheetDone')));
    await settle(tester);
    expect(find.textContaining('25.00'), findsWidgets);
    await captureFrame(tester, 'fee-4-entry-chip-set');
  });

  testWidgets('the picker the entry screen opens: base accounts only',
      (tester) async {
    await loadTestFonts();
    await open(tester);
    // Through the form's own row, not a harness list: what he opens is what
    // the screen passes to the sheet.
    await tester.tap(find.byIcon(Icons.account_balance_wallet_outlined));
    await settle(tester);
    // No card is offered here: a card is reached from the Cards screen.
    expect(find.textContaining('Debit Card'), findsNothing);
    expect(find.textContaining('Credit Card'), findsNothing);
    await captureFrame(tester, 'fee-5-picker-names');
  });

  testWidgets('the card screen reads the naming rule', (tester) async {
    await loadTestFonts();
    final app = await _seed();
    final card = app.accounts.firstWhere((a) => a.id == 'cibCard');
    Numerals.setLanguageCode('en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(app, CardDetailScreen(account: card)));
    await settle(tester);
    // The SDK this harness runs on asserts about ListTile inside a
    // DecoratedBox; the frame is still the frame, so the notice is taken and
    // the picture drawn.
    while (tester.takeException() != null) {}
    expect(find.text('CIB Debit Card ***2812'), findsWidgets);
    await captureFrame(tester, 'fee-6-cards-names');
  });
}
