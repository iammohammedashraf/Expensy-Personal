// The Cards tab has to answer one question honestly: how much room is left on
// each card. That figure is the limit minus what the card carries, printed as
// the app prints money, and the header's total is the sum of those figures -
// not a second, separate calculation. Rendered in English and Arabic.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/accounts_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Widget _app(AppProvider app, Widget child, String lang) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: testTheme(),
        home: RepaintBoundary(key: shotKey, child: child),
      ),
    );



// The three cards this test reads. The numbers are distinct on purpose: a
// figure that lands on the wrong card cannot hide behind an equal one.
const double kLimitA = 60000;
const double kOwedA = 7420.50;
const double kAvailableA = kLimitA - kOwedA; // 52,579.50
const double kLimitB = 5000;
const double kOwedB = 5600; // over the limit, so the room is none
const double kLimitC = 15000;
const double kOwedC = 1890;
const double kAvailableC = kLimitC - kOwedC; // 13,110.00
const double kOwedAll = kOwedA + kOwedB + kOwedC; // 14,910.50
const double kAvailableAll = kAvailableA + 0 + kAvailableC; // 65,689.50

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 20000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
    id: 'acc_a',
    name: 'CIB Credit',
    type: 'credit',
    balance: -kOwedA,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    cardHolderName: 'MOHAMED ASHRAF',
    cardNumberLast4: '4821',
    cardExpiry: '09/29',
    statementDay: 25,
    dueDay: 10,
    creditLimit: kLimitA,
  ));
  await app.addAccount(Account(
    id: 'acc_b',
    name: 'Visa Over',
    type: 'credit',
    balance: -kOwedB,
    currency: 'EGP',
    colorValue: 0xFFD81B60,
    creditLimit: kLimitB,
    dueDay: 12,
  ));
  await app.addAccount(Account(
    id: 'acc_c',
    name: 'Valu',
    type: 'paylater',
    balance: -kOwedC,
    currency: 'EGP',
    colorValue: 0xFF3949AB,
    creditLimit: kLimitC,
    dueDay: 20,
  ));
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Account _paylaterNoLimit() => Account(
    id: 'acc_paylater_no_limit',
    name: 'Fawry',
    type: 'paylater',
    balance: -300,
    currency: 'EGP',
    colorValue: 0xFF000000);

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

  // The arithmetic first, away from the screen: room is the limit minus what
  // the card carries, never below nothing, and a card with no limit says what
  // it carries instead of inventing room.
  test('available credit is the limit minus what the card carries', () {
    final a = Account(
        id: 'a',
        name: 'A',
        type: 'credit',
        balance: -kOwedA,
        colorValue: 0xFF000000,
        creditLimit: kLimitA);
    final b = Account(
        id: 'b',
        name: 'B',
        type: 'credit',
        balance: -kOwedB,
        colorValue: 0xFF000000,
        creditLimit: kLimitB);
    final paid = Account(
        id: 'p',
        name: 'P',
        type: 'credit',
        balance: 0,
        colorValue: 0xFF000000,
        creditLimit: 3000);
    final noLimit = Account(
        id: 'n',
        name: 'N',
        type: 'credit',
        balance: -300,
        colorValue: 0xFF000000);
    final paylater = Account(
        id: 'l',
        name: 'L',
        type: 'paylater',
        balance: -kOwedC,
        colorValue: 0xFF000000,
        creditLimit: kLimitC);

    expect(a.availableCredit, kAvailableA);
    expect(a.availableCredit! + kOwedA, kLimitA);
    expect(b.availableCredit, 0.0); // over the limit is none, not a negative
    expect(paid.availableCredit, 3000.0);
    // A card with no limit has no credit figure at all. It used to answer its
    // balance here, and the card page printed that under "Credit available" -
    // a number about money that meant nothing. 1.22.11.5.159.
    expect(noLimit.availableCredit, isNull);
    expect(noLimit.showsCreditAvailable, isFalse);
    // A paylater account is a credit facility here - limit, statement day, due
    // day, and its balance counts as owed - so with a limit it keeps its
    // figure. Without one it has none, like any other card.
    expect(paylater.availableCredit, kAvailableC);
    expect(paylater.showsCreditAvailable, isTrue);
    expect(_paylaterNoLimit().showsCreditAvailable, isFalse);
    expect(paylater.isCreditLike, isTrue);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('the Cards tab reads limit, owed and room ($lang)',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      Numerals.setLanguageCode(lang);
      addTearDown(() => Numerals.setLanguageCode('en'));
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await tester.pumpWidget(_app(app, const AccountsScreen(), lang));
      await settle(tester);

      final l10n =
          AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!;
      await tester.tap(find.text(l10n.accounts_tabCards));
      await settle(tester);

      // The provider's totals are the sum of the cards' own figures, so the
      // header cannot drift from the faces it summarises.
      expect(app.totalCardsOwed, closeTo(kOwedAll, 0.001));
      expect(app.totalCardsAvailable, closeTo(kAvailableAll, 0.001));

      // The header pair, exactly as money is printed.
      final available = tester
          .widget<EmberMoney>(find.byKey(const Key('cardsAvailableFigure')))
          .text;
      final owed = tester
          .widget<EmberMoney>(find.byKey(const Key('cardsOwedFigure')))
          .text;
      expect(available, formatAmount(kAvailableAll, 'EGP'));
      expect(owed, formatAmount(kOwedAll, 'EGP'));

      // Fanned out, every face is on screen at once; a deck that keeps one
      // card in front would hide the figures this test is about.
      final toggle = find.byKey(const ValueKey('deckToggle'));
      if (toggle.evaluate().isNotEmpty) {
        await tester.tap(toggle);
        await settle(tester);
      }

      // Each card's own face carries the three figures, and the room it prints
      // is its limit less what it carries.
      expect(find.text(formatAmount(kLimitA, 'EGP')), findsWidgets);
      expect(find.text(formatAmount(kOwedA, 'EGP')), findsWidgets);
      expect(find.text(formatAmount(kAvailableA, 'EGP')), findsWidgets);
      expect(find.text(formatAmount(kAvailableC, 'EGP')), findsWidgets);
      // Over the limit: the room reads a plain zero, never a minus.
      expect(find.text(formatAmount(0, 'EGP')), findsWidgets);
      // The word above those figures, on the cards that have a limit.
      expect(find.text(l10n.creditCard_availableCredit.toUpperCase()),
          findsWidgets);

      await captureFrame(tester, 'cards-available-credit-$lang');
    });
  }

  group('a card with no limit shows no credit figure', () {
    for (final lang in ['en', 'ar']) {
      testWidgets('the Cards tab says nothing about credit ($lang)',
          (tester) async {
        await loadTestFonts();
        await initializeDateFormatting(lang);
        Numerals.setLanguageCode(lang);
        ServiceLocalizations.setLanguageCode(lang);
        addTearDown(() => Numerals.setLanguageCode('en'));
        addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': lang}),
        });
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final app = AppProvider();
        await app.load();
        app.settings.currency = 'EGP';
        app.settings.appFont = 'inter';
        // The card he photographed: a card with a balance and no limit typed
        // against it. It used to print that balance under "Credit available".
        await app.addAccount(Account(
          id: 'acc_nolimit',
          name: 'Fawry',
          type: 'paylater',
          balance: -1200,
          currency: 'EGP',
          colorValue: 0xFF3949AB,
        ));
        await app.load();
        app.settings.currency = 'EGP';
        app.settings.appFont = 'inter';

        await tester.pumpWidget(_app(app, const AccountsScreen(), lang));
        await settle(tester);
        final l10n =
            AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!;
        await tester.tap(find.text(l10n.accounts_tabCards));
        await settle(tester);

        // The figure under it on the card is gone, and so is the label that
        // stood above that figure: a card with no limit has nothing to report.
        // The header keeps a figure, and it names it Available rather than
        // Credit available, because the only card here is a paylater one.
        expect(find.text(l10n.accounts_availableLabel.toUpperCase()),
            findsOneWidget,
            reason: 'the header names the room left, without calling it credit');
        expect(find.text(l10n.creditCard_availableCredit.toUpperCase()),
            findsNothing,
            reason: 'nothing in this deck is a credit card');
        // The figure itself cannot be told apart by its text here: a card with
        // no limit owes its balance, so "1,200.00 EGP" is also the owed line.
        // The label above the figure is the proof - it appears once, in the
        // tab's header, and not on the card.
        await captureFrame(tester, 'cards-no-limit-$lang');
      });
    }
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('an empty deck says nothing about credit ($lang)',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      Numerals.setLanguageCode(lang);
      addTearDown(() => Numerals.setLanguageCode('en'));
      ServiceLocalizations.setLanguageCode(lang);
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = AppProvider();
      await app.load();
      app.settings.currency = 'EGP';
      app.settings.appFont = 'inter';
      // "Every card the deck counts is a credit card" is vacuously true with
      // no cards, so the answer has to be no on its own.
      expect(app.countedCardsAreAllCredit, isFalse);

      await tester.pumpWidget(_app(app, const AccountsScreen(), lang));
      await settle(tester);
      final l10n =
          AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!;
      await tester.tap(find.text(l10n.accounts_tabCards));
      await settle(tester);
      expect(find.text(l10n.creditCard_availableCredit.toUpperCase()),
          findsNothing);
      expect(find.text(l10n.accounts_availableLabel.toUpperCase()),
          findsNothing);
    });
  }
}
