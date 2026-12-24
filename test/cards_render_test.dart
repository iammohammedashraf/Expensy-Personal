// Draws the Cards tab at phone size with two cards, and keeps the pixels in
// build/screenshots.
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
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    balance: -7420.5,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    cardHolderName: 'MOHAMED ASHRAF',
    cardNumberLast4: '4821',
    cardExpiry: '09/29',
    statementDay: 25,
    dueDay: 10,
    creditLimit: 60000,
  ));
  await app.addAccount(Account(
    id: 'acc_card2',
    name: 'Valu',
    type: 'paylater',
    balance: -1890,
    currency: 'EGP',
    colorValue: 0xFF3949AB,
    creditLimit: 15000,
    dueDay: 20,
  ));
  await app.addAccount(Account(
    id: 'acc_fawry',
    name: 'Fawry+',
    type: 'paylater',
    balance: -640.75,
    currency: 'EGP',
    colorValue: 0xFF00897B,
    creditLimit: 5000,
    dueDay: 28,
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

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

  for (final lang in ['en', 'ar']) {
    testWidgets('Cards at phone size ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // The provider re-applies the saved language when it loads, so the
      // language goes into the preferences the app reads, not into a setter
      // that load() would overwrite. This is the phone's own order.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      await tester.pumpWidget(_app(app, const AccountsScreen(), lang));
      await settle(tester);

      final l10n =
          AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!;
      await tester.tap(find.text(l10n.accounts_tabCards));
      await settle(tester);
      await captureFrame(
          tester, lang == 'en' ? 'cards-1-deck-top' : 'cards-1-deck-top-$lang');
      final pay = find.widgetWithText(FilledButton, l10n.creditCard_payBill);
      // A real drag, not ensureVisible: when the button is already on screen
      // ensureVisible moves nothing, and the frame it produced was byte for
      // byte the one above it - the guard was right that it drew nothing new.
      await tester.drag(find.byKey(const ValueKey('cards_list')), const Offset(0, -160));
      await settle(tester);
      final list = find.byKey(const ValueKey('cards_list'));
      expect(tester.getRect(pay).bottom,
          lessThanOrEqualTo(tester.getRect(list).bottom + 0.01));
      expect(pay.hitTestable(), findsOneWidget);
      await captureFrame(
          tester, lang == 'en' ? 'cards-1-deck' : 'cards-1-deck-$lang');

      // Fanned out and scrolled to its end, with the Add button in place: the
      // last card's last row has to sit clear of the button.
      await tester.tap(find.byKey(const ValueKey('deckToggle')));
      await settle(tester);
      await tester.drag(
          find.byKey(const ValueKey('cards_list')), const Offset(0, -1400));
      await settle(tester);
      await captureFrame(
          tester, lang == 'en' ? 'cards-2-bottom' : 'cards-2-bottom-$lang');
      expect(find.text('Fawry+'), findsOneWidget);
      expect(tester.getRect(find.text('Fawry+')).bottom,
          lessThan(tester.getRect(find.byKey(const ValueKey('cards_list'))).bottom));
    });

    // A debit card on its own: its face carries the balance and nothing else.
    testWidgets('A debit card face ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      final app = AppProvider();
      await app.load();
      app.settings.currency = 'EGP';
      app.settings.appFont = 'inter';
      await app.addAccount(Account(
          id: 'acc_bank2',
          name: 'CIB',
          type: 'bank',
          balance: 8200,
          currency: 'EGP',
          colorValue: 0xFF1E88E5));
      await app.addAccount(Account(
        id: 'acc_debit',
        name: 'CIB Debit',
        type: 'debit',
        balance: 3150.4,
        currency: 'EGP',
        colorValue: 0xFF2E7D32,
        cardHolderName: 'MOHAMED ASHRAF',
        cardNumberLast4: '7712',
        cardExpiry: '04/28',
      ));
      await app.load();
      app.settings.currency = 'EGP';
      app.settings.appFont = 'inter';

      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      await tester.pumpWidget(_app(app, const AccountsScreen(), lang));
      await settle(tester);

      final l10n =
          AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!;
      await tester.tap(find.text(l10n.accounts_tabCards));
      await settle(tester);
      await captureFrame(
          tester, lang == 'en' ? 'cards-3-debit' : 'cards-3-debit-$lang');
      // The face answers one question: the balance, with no limit strip. The
      // hero carries the word AVAILABLE for its own figure, so the strip is
      // pinned by its limit and by the due line, which a debit never has.
      expect(find.byKey(const Key('cardDue_acc_debit')), findsNothing);
      if (lang == 'en') expect(find.text('LIMIT'), findsNothing);
      // The kind chip is the app's word, not the stored token. Before this
      // round the switch had no debit case and the card printed "DEBIT" in
      // Latin on an Arabic screen, where the app already had خصم مباشر.
      expect(find.text(l10n.card_kindDebit.toUpperCase()), findsOneWidget);
      if (lang != 'en') expect(find.text('DEBIT'), findsNothing);
    });
  }
}
