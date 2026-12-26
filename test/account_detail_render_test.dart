// Draws the account detail screen at phone size in both languages, with real
// transactions behind it, and keeps the pixels in build/screenshots.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/screens/account_detail_screen.dart';
import 'package:expensy/utils/service_localizations.dart';



Future<AppProvider> _seed() async {
  final app = await seedPublishLedger();
  // The panel answers "what did this period do to the account", so the frame
  // is drawn on a period that has a real one behind it: five days back holds
  // the groceries, and the five before those hold the salary.
  app.settings.periodType = 'pastDays';
  app.settings.periodPastDays = 5;
  // A hand edit inside the period, so the frame carries the period's third
  // figure and not only income and spending: a balance change is not income,
  // and a frame without one cannot show that.
  final cib = app.accounts.firstWhere((a) => a.name == 'CIB');
  await app.updateAccount(cib.copyWith(balance: cib.balance + 250));
  return app;
}

Widget _app(AppProvider app, Widget child, Locale locale) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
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

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('Account detail at phone size (${entry.key})', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      // 45,560 from the ledger, plus the 250 hand edit the frame needs in
      // order to carry the period's third figure.
      expect(app.accountById('acc_cib')!.balance, 45810);
      // After the load: the provider aligns the language from settings.
      ServiceLocalizations.setLanguageCode(entry.key);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      await tester.pumpWidget(
          _app(app, const AccountDetailScreen(accountId: 'acc_cib'), entry.value));
      await settle(tester);
      await captureFrame(tester, 'account-detail-${entry.key}');
      final deposits = find.byKey(const ValueKey('accFilter_dw'));
      await Scrollable.ensureVisible(tester.element(deposits), alignment: 0.65);
      await settle(tester);
      final chipRect = tester.getRect(deposits);
      expect(chipRect.left, greaterThanOrEqualTo(0));
      expect(chipRect.right, lessThanOrEqualTo(390));
      expect(deposits.hitTestable(), findsOneWidget);
      await captureFrame(tester, 'account-detail-filters-${entry.key}');
    });
  }

  // #62 changed this block with no test behind it: its own heading, and the
  // minus the number carries rather than the string.
  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('the movements block has its own heading (${entry.key})',
        (tester) async {
      await initializeDateFormatting(entry.key);
      Numerals.setLanguageCode(entry.key);
      ServiceLocalizations.setLanguageCode(entry.key);
      addTearDown(() => Numerals.setLanguageCode('en'));
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      // A contribution out of the account is a movement with a minus.
      await app.addSavingsGoal(SavingsGoal(
          id: 'goal_1',
          name: 'Laptop',
          targetAmount: 20000,
          currency: 'EGP',
          colorValue: 0xFF00897B,
          createdAt: DateTime(2026, 1, 1)));
      await app.contributeToGoal(
          goalId: 'goal_1', fromAccountId: 'acc_cib', amount: 5000);
      expect(app.accountMovements('acc_cib'), hasLength(1));

      await tester.pumpWidget(
          _app(app, const AccountDetailScreen(accountId: 'acc_cib'), entry.value));
      await settle(tester);
      final l10n = AppLocalizations.of(
          tester.element(find.byType(AccountDetailScreen)))!;
      expect(find.text(l10n.accountDetail_otherMovements), findsOneWidget);
      expect(find.text(l10n.accountDetail_linkedItems), findsNothing);

      // Figures are drawn through spans, so the words come from the span.
      final expected = moneyAmount(5000, 'EGP', sign: '-');
      final words = <String>[];
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final plain = t.data ?? t.textSpan?.toPlainText() ?? '';
        if (plain.isNotEmpty) words.add(plain);
      }
      expect(words, contains(expected));
      for (final word in words) {
        expect(word.endsWith('-'), isFalse,
            reason: 'a concatenated minus lands at the wrong end: "$word"');
      }
    });
  }

  // The hidden-balance mask, in both languages: the dots carry no-break spaces
  // so the mask is one token - a plain space lets it wrap in a narrow column
  // and, in Arabic, lets bidi pull the dots apart.
  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('the hidden mask is one token (${entry.key})', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      Numerals.setLanguageCode(entry.key);
      ServiceLocalizations.setLanguageCode(entry.key);
      addTearDown(() => Numerals.setLanguageCode('en'));
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      tester.view.physicalSize = const Size(960, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      app.settings.hideBalance = true;
      await tester.pumpWidget(
          _app(app, const AccountDetailScreen(accountId: 'acc_cib'), entry.value));
      await settle(tester);

      // Every mask on the page is the same string, and it is the no-break one.
      final masks = <String>[];
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final plain = t.data ?? t.textSpan?.toPlainText() ?? '';
        if (plain.contains('•')) masks.add(plain);
      }
      expect(masks, isNotEmpty, reason: 'the page is hidden, so it masks');
      for (final mask in masks) {
        // Two dots with plain spaces between them is the defect: that pair can
        // wrap, and in Arabic bidi can pull the dots apart.
        expect(RegExp('• +•').hasMatch(mask), isFalse,
            reason: 'the dots carry a plain space: "$mask"');
      }
      await captureFrame(tester, 'account-detail-hidden-${entry.key}');
    });
  }
}
