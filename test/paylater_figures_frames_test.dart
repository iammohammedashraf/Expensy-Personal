// The frames for the paylater round, in both languages, seeded with his own
// numbers: a Fawry card with a 5,000 limit and an instalment plan that will
// still bill 3,000, so the face has to read owed 3,000 and available 2,000.
// Beside it a credit card, unchanged, and one over its limit, which reads 0.00
// in the danger colour with its owed beside it.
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
import 'package:expensy/screens/card_detail_screen.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

Widget _app(AppProvider app, String lang,
        [Widget home = const AccountsScreen()]) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: testTheme(),
        home: RepaintBoundary(key: shotKey, child: home),
      ),
    );

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  // His card: 5,000 limit, a plan that will still bill 3,000.
  await app.addAccount(Account(
    id: 'acc_fawry',
    name: 'Fawry',
    type: 'paylater',
    balance: 0,
    currency: 'EGP',
    colorValue: 0xFF3949AB,
    creditLimit: 5000,
    dueDay: 20,
  ));
  await app.addRecurring(RecurringPayment(
    id: 'plan_1',
    name: 'TNT H7 Mirror',
    accountId: 'acc_fawry',
    categoryId: 'cat_vehicle',
    amount: 1000,
    paymentType: 'expense',
    freqVal: 1,
    freqUnit: 'month',
    startDate: DateTime(2027, 1, 1),
    nextDate: DateTime(2027, 1, 1),
    endDate: DateTime(2027, 3, 1),
    recurringType: 'installment',
  ));
  // A credit card, whose purchases are its balance, so it is unchanged.
  await app.addAccount(Account(
    id: 'acc_credit',
    name: 'CIB Credit',
    type: 'credit',
    balance: -2000,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    statementDay: 25,
    dueDay: 10,
    creditLimit: 10000,
  ));
  // One over its limit: 5,600 owed against 5,000.
  await app.addAccount(Account(
    id: 'acc_over',
    name: 'Visa Over',
    type: 'credit',
    balance: -5600,
    currency: 'EGP',
    colorValue: 0xFFD81B60,
    creditLimit: 5000,
    dueDay: 12,
  ));
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });
  tearDown(() async {
    AppDatabase.setInstanceForTesting(null);
    await db.close();
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('the paylater card reads owed 3,000 and available 2,000 ($lang)',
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

      final app = await _seed();
      final fawry = app.accounts.firstWhere((a) => a.id == 'acc_fawry');
      final credit = app.accounts.firstWhere((a) => a.id == 'acc_credit');
      final over = app.accounts.firstWhere((a) => a.id == 'acc_over');

      // The figures the frames are meant to prove, before any drawing.
      expect(app.cardOwed(fawry), closeTo(3000, 0.01));
      expect(app.cardAvailable(fawry), closeTo(2000, 0.01));
      expect(app.cardOwed(credit), closeTo(2000, 0.01));
      expect(app.cardAvailable(credit), closeTo(8000, 0.01));
      expect(app.cardOwed(over), closeTo(5600, 0.01));
      expect(app.cardAvailable(over), 0);

      await tester.pumpWidget(_app(app, lang));
      await settle(tester);
      final l10n =
          AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!;
      await tester.tap(find.text(l10n.accounts_tabCards));
      await settle(tester);
      final toggle = find.byKey(const ValueKey('deckToggle'));
      if (toggle.evaluate().isNotEmpty) {
        await tester.tap(toggle);
        await settle(tester);
      }
      await captureFrame(tester, 'paylater-figures-$lang');

      // The header and the face must call the same figure the same thing: the
      // deck holds a paylater card, so its room is not credit in either place.
      // The header and the paylater tile name the room left; the two credit
      // cards keep their own word. Before this the header called the whole sum
      // credit because a shop's facility was part of it.
      expect(find.text(l10n.accounts_availableLabel.toUpperCase()),
          findsNWidgets(2),
          reason: 'the header and the Fawry tile');
      // Both labels are the same word in English, so the count is the proof:
      // two credit tiles say it, and the header is not a third.
      expect(find.text(l10n.creditCard_availableCredit.toUpperCase()),
          findsNWidgets(2),
          reason: 'the two credit cards keep their own label');

      await tester.pumpWidget(_app(app, lang, CardDetailScreen(account: fawry)));
      await settle(tester);
      expect(find.text(l10n.accounts_availableLabel), findsOneWidget,
          reason: 'the card face agrees with the deck that opens it');
      expect(find.text(l10n.creditCard_availableCredit), findsNothing);
      await captureFrame(tester, 'paylater-face-$lang');
    });
  }
}
