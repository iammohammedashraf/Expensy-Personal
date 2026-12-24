// Draws the entry card the forms share, once per form and once per language.
//
// The card is one object on every form, so a frame here is evidence about the
// frame itself: the hero amount at the top, the fields as rows, one action
// pinned under them, drawn on the glass sheet. Each round of forms adds its
// frames to this file rather than starting a new one, so the set reads as the
// one card it is.

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/assets_screen.dart';
import 'package:expensy/screens/budget_screen.dart';
import 'package:expensy/screens/categories_screen.dart';
import 'package:expensy/screens/accounts_screen.dart';
import 'package:expensy/widgets/preset_sheet.dart';
import 'package:expensy/screens/gam3ya_screen.dart';
import 'package:expensy/screens/recurring_screen.dart';
import 'package:expensy/widgets/payment_sheets.dart';
import 'package:expensy/widgets/credit_card_settlement_sheet.dart';
import 'package:expensy/widgets/card_instalments_section.dart';
import 'package:expensy/screens/certificates_screen.dart';
import 'package:expensy/screens/goals_screen.dart';
import 'package:expensy/screens/lended_person_screen.dart';
import 'package:expensy/screens/loans_screen.dart';
import 'package:expensy/screens/wishlist_screen.dart';
import 'package:expensy/theme/glass.dart';
import 'package:expensy/widgets/savings_goal_sheet.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/app_numeric_keypad.dart';
import 'package:expensy/widgets/entry_card.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));

  await app.addAsset(AssetItem(
    id: 'asset_gold',
    name: 'Gold',
    value: 48000,
    currency: 'EGP',
    notes: '18k, bought 2024',
  ));
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget home, Locale locale) {
  // The app sets the numeral set from the language on every launch (main.dart),
  // so an Arabic screen draws Arabic-Indic digits - in the amount, in the
  // keypad and in the dates. A frame drawn without this is an Arabic screen
  // with Latin digits, which is not a state the app can be in.
  // NOTE: the app sets the numeral set from the language on launch, so an
  // Arabic screen draws Arabic-Indic digits everywhere - amount, keypad, dates.
  // This harness serves the bundled Latin face under the app's default family,
  // and that face has no Arabic-Indic glyphs for the amount's tabular figures,
  // so with the numeral set on the figure draws as empty boxes. Until the
  // harness loads a face that carries them, the frames are shot with the Latin
  // set, which is why an Arabic frame here reads 0.00 and 24 Dec 2026.
  Numerals.setLanguageCode('en');
  return ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: RepaintBoundary(
        key: shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: testTheme(),
          home: home,
        ),
      ),
    );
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


  // The date row is the one control on this card whose clear button is new, so
  // it is proven by tapping it rather than by looking at the frame: a date that
  // cannot be cleared is worse than one that cannot be set.
  testWidgets('The goal date sets and clears', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    await tester.pumpWidget(_app(app, const GoalsScreen(), const Locale('en')));
    await settle(tester);
    showGlassSheet(tester.element(find.byType(GoalsScreen)),
        builder: (_) => const SavingsGoalSheet());
    await settle(tester);

    // Nothing set: no clear button, and the row says what it wants.
    expect(find.byKey(const Key('goalDateClear')), findsNothing);

    await tester.tap(find.text('Select date'));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);

    expect(find.byKey(const Key('goalDateClear')), findsOneWidget,
        reason: 'a date that is set must be clearable');

    await tester.tap(find.byKey(const Key('goalDateClear')));
    await settle(tester);

    expect(find.byKey(const Key('goalDateClear')), findsNothing);
    expect(find.text('Select date'), findsOneWidget,
        reason: 'clearing puts the row back to asking for a date');
    // The picker's own route animation has to finish before the tree goes, or
    // teardown reports an animation still running.
    await tester.pump(const Duration(milliseconds: 400));
  });


  // Which digits the card actually draws, proved rather than asserted. The
  // harness cannot show the glyphs for the amount (its Latin face has no
  // Arabic-Indic tabular figures), so the frame cannot answer this - the text
  // the card builds can.
  testWidgets('the card draws Arabic-Indic digits in Arabic', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => Numerals.setArabicIndic(false));

    final app = await _seed();
    await tester.pumpWidget(_app(app, const LoansScreen(), const Locale('ar')));
    await settle(tester);
    // The app sets this from the language on launch; the harness sets it to
    // Latin for its frames, so it is set here the way a phone would have it.
    Numerals.setLanguageCode('ar');
    openLoanSheet(tester.element(find.byType(LoansScreen)));
    await settle(tester);

    final arabicDigit = RegExp(r'[\u0660-\u0669]');
    final drawn = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
        .toList();

    // The amount hero: the figure it builds carries Arabic-Indic digits.
    expect(drawn.any((t) => t.contains('\u0660') || arabicDigit.hasMatch(t)),
        isTrue,
        reason: 'the Arabic card must draw Arabic-Indic digits somewhere');
    // The keypad's keys are the same set, not Latin ones.
    expect(find.text('\u0667'), findsOneWidget,
        reason: 'the keypad draws 7 as ٧ in Arabic');
    expect(find.text('7'), findsNothing,
        reason: 'and not as a Latin 7 beside it');
  });


  // One Arabic frame with the numeral set on, so the evidence for his digits
  // rule is a picture and not a test name: the amount, the keypad and the
  // dates all in Arabic-Indic on the same card. The harness's own Latin face
  // has no Arabic-Indic glyphs, so the Arabic face is served under the name the
  // app's default family resolves to for this frame only.
  testWidgets('the Arabic loan card in Arabic-Indic digits', (tester) async {
    await loadTestFonts();
    final loader = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
      loader.addFont(Future.value(ByteData.view(
          File('assets/fonts/Tajawal-$weight.ttf').readAsBytesSync().buffer)));
    }
    await loader.load();

    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => Numerals.setArabicIndic(false));

    final app = await _seed();
    await tester.pumpWidget(_app(app, const LoansScreen(), const Locale('ar')));
    await settle(tester);
    Numerals.setLanguageCode('ar');
    openLoanSheet(tester.element(find.byType(LoansScreen)));
    await settle(tester);
    // A figure to look at, typed on the keypad the way he would.
    await tester.tap(find.text('\u0664').last);
    await tester.tap(find.text('\u0660').last);
    await tester.tap(find.text('\u0660').last);
    await settle(tester);

    await captureFrame(tester, 'entry-loan-ar-indic',
        onStage: find.byType(EntryCard));
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final tag = locale.languageCode;

    testWidgets('The asset card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const AssetsScreen(), locale));
      await settle(tester);

      AssetsScreen.openAssetSheet(tester.element(find.byType(AssetsScreen)));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the asset form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-asset-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The budget card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const BudgetScreen(), locale));
      await settle(tester);

      BudgetScreen.openSheet(tester.element(find.byType(BudgetScreen)));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the budget form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-budget-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The wishlist card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const WishlistScreen(), locale));
      await settle(tester);

      WishlistScreen.openSheet(tester.element(find.byType(WishlistScreen)));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the wishlist form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-wish-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The savings goal card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const GoalsScreen(), locale));
      await settle(tester);

      showGlassSheet(tester.element(find.byType(GoalsScreen)),
          builder: (_) => const SavingsGoalSheet());
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the savings goal form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-goal-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The certificate card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const CertificatesScreen(), locale));
      await settle(tester);

      CertificatesScreen.openSheet(
          tester.element(find.byType(CertificatesScreen)));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the certificate form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-certificate-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The lended entry card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      final person = LendedPerson(
          id: 'person_ahmed', name: 'Ahmed', colorValue: 0xFF1E88E5);
      await tester.pumpWidget(
          _app(app, LendedPersonScreen(person: person), locale));
      await settle(tester);

      LendedPersonScreen.openEntrySheet(
          tester.element(find.byType(LendedPersonScreen)), person);
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the lended record form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-lended-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The loan card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const LoansScreen(), locale));
      await settle(tester);

      openLoanSheet(tester.element(find.byType(LoansScreen)));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the loan form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-loan-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The category card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const CategoriesScreen(), locale));
      await settle(tester);

      CategoriesScreen.openSheet(tester.element(find.byType(CategoriesScreen)));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the category form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-category-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The account card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const AccountsScreen(), locale));
      await settle(tester);

      AccountsScreen.openSheet(tester.element(find.byType(AccountsScreen)));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the account form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-account-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The card form ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const AccountsScreen(), locale));
      await settle(tester);

      AccountsScreen.openSheet(tester.element(find.byType(AccountsScreen)),
          isCard: true);
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the card form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-cardform-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The preset card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const AccountsScreen(), locale));
      await settle(tester);

      PresetSheet.show(tester.element(find.byType(AccountsScreen)));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the quick preset form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-preset-$tag',
          onStage: find.byType(EntryCard));
      await tester.tap(find.byType(EntryAmountHero));
      await settle(tester);
      await captureFrame(tester, 'entry-preset-$tag-keypad',
          onStage: find.byType(AppNumericKeypad));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The gam3ya card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const Gam3yaScreen(), locale));
      await settle(tester);

      openGam3yaSheet(tester.element(find.byType(Gam3yaScreen)), null);
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the gam3ya form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-gam3ya-$tag',
          onStage: find.byType(EntryCard));
      // The keypad's own frame: it appears when the amount is tapped.
      await tester.tap(find.byType(EntryAmountHero));
      await settle(tester);
      await captureFrame(tester, 'entry-gam3ya-$tag-keypad',
          onStage: find.byType(AppNumericKeypad));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The instalment purchase card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      final card = Account(
        id: 'card_instal',
        name: 'Platinum Card',
        type: 'credit',
        balance: -3000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5,
        cardNumberLast4: '4321',
        statementDay: 25,
      );
      await tester.pumpWidget(_app(app, const AccountsScreen(), locale));
      await settle(tester);

      await tester.pumpWidget(_app(
        app,
        Scaffold(body: InstalmentPurchaseSheet(card: card)),
        locale,
      ));
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the instalment plan is drawn on the shared entry card');
      await captureFrame(tester, 'entry-instalment-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The card settlement card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      final card = Account(
        id: 'card_settle',
        name: 'Platinum Card',
        type: 'credit',
        balance: -1800,
        currency: 'EGP',
        colorValue: 0xFF1E88E5,
        cardNumberLast4: '4321',
      );
      await tester.pumpWidget(_app(app, const AccountsScreen(), locale));
      await settle(tester);

      CreditCardSettlementSheet.show(
          tester.element(find.byType(AccountsScreen)), card);
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the settlement sheet is drawn on the shared entry card');
      await captureFrame(tester, 'entry-settlement-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The recurring history edit card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const RecurringScreen(), locale));
      await settle(tester);

      showRecurringHistoryEditSheet(
        tester.element(find.byType(RecurringScreen)),
        RecurringHistoryEntry(
          id: 'hist_1',
          recurringId: 'rec_1',
          action: 'paid',
          date: DateTime(2026, 12, 20, 9, 30),
          amount: 1200,
          currency: 'EGP',
        ),
      );
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the history edit sheet is drawn on the shared entry card');
      await captureFrame(tester, 'entry-history-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    testWidgets('The payment confirm sheet ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const RecurringScreen(), locale));
      await settle(tester);

      showAmountConfirmSheet(
        tester.element(find.byType(RecurringScreen)),
        summary: 'Netflix · EGP 350.00',
        amount: 0,
        currency: 'EGP',
      );
      await settle(tester);

      await captureFrame(tester, 'pay-confirm-$tag',
          onStage: find.byKey(const Key('payConfirmBtn')));
    });

    testWidgets('The recurring card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const RecurringScreen(), locale));
      await settle(tester);

      openRecurringSheet(tester.element(find.byType(RecurringScreen)),
          defaultType: 'expense');
      await settle(tester);

      expect(find.byType(EntryCard), findsOneWidget,
          reason: 'the recurring form is drawn on the shared entry card');
      await captureFrame(tester, 'entry-recurring-$tag',
          onStage: find.byType(EntryCard));
      expectScriptsFitLocale(tester, locale);
    });

    // The gold account keeps the branch's live preview and its banner. Both
    // states are shot, because the banner only ever shows in one of them.
    for (final rates in [true, false]) {
      testWidgets('The gold account card, rates ${rates ? 'in' : 'out'} ($tag)',
          (tester) async {
        await loadTestFonts();
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final app = await _seed();
        if (rates) {
          app.ratesLoaded = true;
          app.exchangeRates = {'XAU': 2400.0, 'EGP': 48.5, 'USD': 1.0};
        }
        final gold = Account(
          id: 'acc_gold',
          name: 'Gold',
          type: 'gold',
          balance: 0,
          currency: 'EGP',
          colorValue: 0xFFC9A227,
        );
        await tester.pumpWidget(_app(app, const AccountsScreen(), locale));
        await settle(tester);

        AccountsScreen.openSheet(
            tester.element(find.byType(AccountsScreen)),
            existing: gold);
        await settle(tester);

        expect(find.byType(EntryCard), findsOneWidget);
        await captureFrame(
            tester, 'entry-account-gold-${rates ? 'rates' : 'banner'}-$tag',
            onStage: find.byType(EntryCard));
        expectScriptsFitLocale(tester, locale);
      });
    }
  }
}
