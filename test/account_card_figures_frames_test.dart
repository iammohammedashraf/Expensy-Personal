// The figures under the account's answer, framed in both languages: the line
// they sit on is the surface he pointed at, and a frame is the only proof that
// they still read as one line and that the Arabic carries its own words.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AppProvider seed() {
    final app = AppProvider();
    app.accounts = [
      Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 1450,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      ),
    ];
    app.transactions = [
      AppTransaction(
        id: 't1',
        type: 'income',
        amount: 2000,
        description: 'Salary',
        accountId: 'a1',
        categoryId: 'salary',
        date: DateTime(2026, 12, 20),
      ),
      AppTransaction(
        id: 't2',
        type: 'expense',
        amount: 300,
        description: 'Groceries',
        accountId: 'a1',
        categoryId: 'food',
        date: DateTime(2026, 12, 19),
      ),
      AppTransaction(
        id: 't3',
        type: 'expense',
        amount: 500,
        description: 'Transfer out',
        accountId: 'a1',
        categoryId: 'sys_transfer',
        date: DateTime(2026, 12, 18),
        transferGroupId: 'grp1',
      ),
    ];
    return app;
  }


  /// Every figure the line can carry, so the longest label is on it: an income,
  /// a spending, a transfer that moved the balance and a change made by hand.
  AppProvider seedFour() {
    final app = seed();
    app.transactions = [
      ...app.transactions,
      AppTransaction(
        id: 't4',
        type: 'correction',
        amount: 250,
        description: 'Edited by hand',
        accountId: 'a1',
        categoryId: 'sys_deposit',
        date: DateTime(2026, 12, 17),
      ),
    ];
    return app;
  }

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('the account card figures in one frame ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2000);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = seed();
      addTearDown(app.dispose);
      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(),
            home: const AccountDetailScreen(accountId: 'a1'),
          ),
        ),
      ));
      await settle(tester, steps: 12);
      expect(find.byKey(const Key('accFigures')), findsOneWidget);
      await captureFrame(tester, 'account-figures-$tag',
          onStage: find.byKey(const Key('accFigures')));
      expectScriptsFitLocale(tester, locale);
    });
  }

  // The same line at the narrowest width a phone still uses, with every figure
  // on it. At 320 a label used to end a line with its figure on the next one,
  // and the dot between two figures could be the last thing on a line. The pair
  // is one run now and the dot starts the unit it belongs to, so this frame is
  // the proof that the block reads as pairs and not as a paragraph of pieces.
  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('the figures at 320 wide, every one of them ($tag)',
        (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(960, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = seedFour();
      addTearDown(app.dispose);
      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(),
            home: const AccountDetailScreen(accountId: 'a1'),
          ),
        ),
      ));
      await settle(tester, steps: 12);
      await captureFrame(tester, 'account-figures-320-$tag',
          onStage: find.byKey(const Key('accFigures')));
      expectScriptsFitLocale(tester, locale);
    });
  }

  // Five chips now: the fourth figure got the fourth figure's tap, so Balance
  // changes is a chip beside the other four. Four chips were tuned to fit one
  // line in both languages; this frame is the proof that the fifth still does,
  // at the width the other frames use and at the narrow one.
  for (final entry in const [
    ('en', Locale('en'), Size(1170, 2000)),
    ('ar', Locale('ar'), Size(1170, 2000)),
    ('en320', Locale('en'), Size(960, 2400)),
    ('ar320', Locale('ar'), Size(960, 2400)),
  ]) {
    final tag = entry.$1;
    final locale = entry.$2;
    final size = entry.$3;

    testWidgets('the chip row with five chips ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = seedFour();
      addTearDown(app.dispose);
      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(),
            home: const AccountDetailScreen(accountId: 'a1'),
          ),
        ),
      ));
      await settle(tester, steps: 12);
      expect(find.byKey(const ValueKey('accFilter_bc')), findsOneWidget,
          reason: 'the Balance changes chip is not in the row at all');
      // The row sits under the figures, which are under the card: at the
      // narrow width it is below the fold, so it is brought into view before
      // the frame or the picture would be the figures' picture again. The
      // first chip is the one asked for, so the row is left at its own start
      // and the frame shows what he sees before he swipes it, not where a
      // scroller happened to leave it.
      await tester.ensureVisible(find.byKey(const ValueKey('accFilter_all')));
      await settle(tester, steps: 4);
      await captureFrame(tester, 'account-chips-$tag',
          onStage: find.byKey(const ValueKey('accFilter_bc')));
      expectScriptsFitLocale(tester, locale);
    });
  }
}
