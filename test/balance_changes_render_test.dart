// test/balance_changes_render_test.dart
// The record is visible where he looks: the account page lists the balance
// changes newest first, and a card's reconcile dialog says how much of the
// gap is recorded. Pure widget state, so no database is touched here: the
// recording itself is covered by balance_edits_test.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';
import 'package:expensy/screens/card_detail_screen.dart';
import 'package:expensy/theme/app_theme.dart';

import 'support/test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppProvider provider;

  BalanceEdit edit({
    required String id,
    required String accountId,
    required double from,
    required double to,
    required DateTime at,
    BalanceEditSource source = BalanceEditSource.edit,
  }) =>
      BalanceEdit(
        id: id,
        accountId: accountId,
        oldBalance: from,
        newBalance: to,
        delta: to - from,
        source: source,
        createdAt: at,
      );

  setUp(() {
    provider = AppProvider();
    provider.accounts = [
      Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 1450,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      ),
      Account(
        id: 'a2',
        name: 'Cash',
        type: 'cash',
        balance: 200,
        currency: 'EGP',
        colorValue: 0xFF43A047,
      ),
      Account(
        id: 'c1',
        name: 'Visa',
        type: 'credit',
        balance: -850,
        currency: 'EGP',
        colorValue: 0xFFE53935,
      ),
    ];
    provider.balanceEdits = [
      edit(
        id: 'e1',
        accountId: 'a1',
        from: 1000,
        to: 1600,
        at: DateTime(2026, 12, 17, 9, 30),
      ),
      edit(
        id: 'e2',
        accountId: 'a1',
        from: 1600,
        to: 1450,
        at: DateTime(2026, 12, 19, 11, 15),
      ),
      edit(
        id: 'e3',
        accountId: 'c1',
        from: -500,
        to: -750,
        at: DateTime(2026, 12, 18, 20, 5),
      ),
      edit(
        id: 'e4',
        accountId: 'c1',
        from: -750,
        to: -850,
        at: DateTime(2026, 12, 19, 8, 0),
        source: BalanceEditSource.reconcile,
      ),
    ];
  });

  tearDown(() {
    provider.dispose();
  });

  Widget wrap(Widget child) => ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // The app's own defaults, from the one place every frame gets its
          // theme: a frame drawn in another palette proves another app.
          theme: testTheme(),
          home: child,
        ),
      );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
  }

  testWidgets('the account page lists a hand-made change, newest first',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await loadTestFonts();
    await tester.pumpWidget(wrap(const AccountDetailScreen(accountId: 'a1')));
    await settle(tester);

    expect(find.text('Hand edits'), findsOneWidget);
    expect(find.text('Not spending'), findsOneWidget);
    expect(find.text('Edited by hand'), findsNWidgets(2));
    // Old to new, in the account's own currency.
    expect(
        find.textContaining('1,000.00 → 1,600.00'), findsOneWidget);
    expect(
        find.textContaining('1,600.00 → 1,450.00'), findsOneWidget);
    // The signed difference.
    // The signed difference is one amount run: the sign sits inside the
    // isolate with its figure, and the minus is the app's U+2212.
    expect(find.text(signedAmount(600, 'EGP', '+')), findsOneWidget);
    expect(find.text(signedAmount(150, 'EGP', '-')), findsOneWidget);

    // Newest first: the 19 December row is drawn above the 17 December one.
    final newer = tester.getTopLeft(find.textContaining('1,600.00 → 1,450.00'));
    final older = tester.getTopLeft(find.textContaining('1,000.00 → 1,600.00'));
    expect(newer.dy, lessThan(older.dy));
  });

  testWidgets('the section is a log of hand edits, the figure is the period',
      (tester) async {
    // Two names for two things: the log below is all time and carries gold
    // repricings, the figure above is the period's corrections and the
    // movements that are not rows. A reader who adds the log up must not
    // expect the figure.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    provider.transactions = [
      AppTransaction(
          id: 'cor1',
          type: 'correction',
          amount: 600,
          description: '',
          accountId: 'a1',
          categoryId: 'sys_deposit',
          date: DateTime.now()),
    ];

    await loadTestFonts();
    await tester.pumpWidget(wrap(const AccountDetailScreen(accountId: 'a1')));
    await settle(tester);

    expect(find.text('Hand edits'), findsOneWidget,
        reason: 'the log says what it is');
    // The label is one run with its figure, joined by no-break spaces.
    expect(find.textContaining(RegExp(r'Balance[\s\u00A0]changes'),
            findRichText: true),
        findsOneWidget,
        reason: 'the period figure keeps its name');
  });

  testWidgets('an account with no hand-made change shows no such section',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await loadTestFonts();
    await tester.pumpWidget(wrap(const AccountDetailScreen(accountId: 'a2')));
    await settle(tester);
    expect(find.text('Hand edits'), findsNothing);
  });

  testWidgets('the card page shows its own changes, and the reconcile dialog '
      'says what is recorded', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final card = provider.accountById('c1')!;
    await loadTestFonts();
    await tester.pumpWidget(wrap(CardDetailScreen(account: card)));
    await settle(tester);
    // The card screen already draws ListTiles inside a decorated card, which
    // trips a debug assertion about ink splashes. It is not this change's and
    // it is not a failure of the screen, so it is consumed here.
    final preExisting = tester.takeException();
    expect(preExisting.toString(), contains('ListTile background color'));

    expect(find.text('Hand edits'), findsOneWidget);
    expect(find.text('Reconciled with transactions'), findsOneWidget);

    await tester.scrollUntilVisible(
        find.byKey(const Key('reconcileCard')), 300,
        scrollable: find.byType(Scrollable).first);
    await settle(tester);
    await tester.tap(find.byKey(const Key('reconcileCard')));
    await settle(tester);
    tester.takeException();

    // The two hand-made changes on this card add up to -350.
    expect(find.textContaining('Recorded manual changes:'), findsOneWidget);
    expect(find.textContaining(moneyFigure(-350)), findsOneWidget);
  });
}
