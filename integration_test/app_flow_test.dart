// Runs the real app on an Android emulator (CI job "Emulator tests").
// Uses a throw-away dataset created here. Nothing personal.
//
// Two conventions this file has to keep. Both were learned the hard way on
// 26 December, and both are about a test that hangs or lies instead of failing.
//
// 1. Never `pumpAndSettle` on a screen that carries VersionIndicator. Its dot
//    repeats forever by design (`_pulse.repeat` in lib/widgets/version_indicator.dart),
//    so the tree never settles: pumpAndSettle waits out its ten-minute timeout
//    and throws. That is exactly how the walk died in 170's run, at boot, on the
//    Home screen. Wait for the widget the next step actually needs, through
//    waitFor() below, which fails by name when it is missing instead of sleeping
//    past it. The dot itself is right; a test that asks a pulsing screen to
//    settle is wrong.
//
// 2. Home is a ListView, and its account rows sit below the net-worth and
//    safe-to-spend cards, so a row can be absent from the tree until it is
//    scrolled into view. revealOnHome() scrolls to it and fails by name when it
//    is not in the list at all, so "below the fold" and "not rendered" stay two
//    different answers.
import 'package:expensy/main.dart' as app;
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/database/db_helper.dart';
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/widgets/home/net_worth_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Pumps until [finder] is in the tree, or fails with the name of the thing
  /// that never came. Never settles the tree: see note 1 at the top of the file.
  Future<void> waitFor(WidgetTester tester, Finder finder, String what,
      {Duration timeout = const Duration(seconds: 40)}) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (finder.evaluate().isNotEmpty) return;
      await tester.pump(const Duration(milliseconds: 200));
    }
    fail('$what did not appear within ${timeout.inSeconds}s');
  }

  /// Scrolls Home to the end of its list until [finder] is in the tree.
  ///
  /// The list is moved by its own position, not by a drag: a drag has to land
  /// on a hit-testable point, and on the second test of a run the point under
  /// the list's centre belongs to something else, so every drag missed and the
  /// list never moved - which reads exactly like a screen that did not render
  /// the row. jumpTo has no such dependency. A row that is still missing when
  /// the list is at its end is a screen that did not render it, and that is
  /// said out loud rather than left to look like a flick that fell short.
  Future<void> revealOnHome(WidgetTester tester, Finder finder, String what) async {
    if (finder.evaluate().isNotEmpty) return;
    final vertical = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    expect(vertical, findsWidgets,
        reason: 'the home screen has no vertical list to scroll');
    final position = tester.state<ScrollableState>(vertical.first).position;
    for (var i = 0; i < 12; i++) {
      if (position.pixels >= position.maxScrollExtent) break;
      final next = position.pixels + 300;
      position.jumpTo(
          next > position.maxScrollExtent ? position.maxScrollExtent : next);
      await tester.pump(const Duration(milliseconds: 150));
      if (finder.evaluate().isNotEmpty) return;
    }
    if (finder.evaluate().isEmpty) {
      fail('$what is not on the home screen even with its list scrolled to the '
          'end (${position.maxScrollExtent.round()}px of content)');
    }
  }

  // Whether the current surface has been converted for screenshots.
  var converted = false;

  Future<AppProvider> boot(WidgetTester tester) async {
    // Each test runs on its own surface, and a surface that has been converted
    // for screenshots does not stay converted across tests: the second test's
    // first capture threw "Call convertFlutterSurfaceToImage() before taking a
    // screenshot". The flag follows the surface, so it is reset with it.
    converted = false;
    // A fresh install starts on the language screen, and this test drives the
    // provider rather than the screens, so every capture used to be that one
    // onboarding frame. The app is put in the state a person is in after
    // onboarding - before it starts, not by tapping through it - so the screen
    // under each capture is the screen its name claims.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('settings',
        jsonEncode({'onboarded': true, 'languageCode': 'en', 'currency': 'EGP'}));
    app.main();
    // A single pumpAndSettle can return before runApp has happened (no frames
    // scheduled yet), so pump until the app widget is actually in the tree.
    final deadline = DateTime.now().add(const Duration(minutes: 2));
    while (find.byType(app.ExpensyApp).evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) {
        fail('ExpensyApp did not appear within 2 minutes of launch');
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
    // The app is up when Home's first card is: that is the screen the walk
    // starts on, and waiting for it is waiting for the thing the next line uses.
    await waitFor(tester, find.byType(NetWorthCard), 'the home screen');
    return Provider.of<AppProvider>(tester.element(find.byType(app.ExpensyApp)),
        listen: false);
  }

  // Every capture's bytes, so the test can hold that the three states are three
  // pictures. Identical files were the whole defect: three names over one frame,
  // and a run that passed because nothing compared them.
  final shots = <String, List<int>>{};
  Future<void> shot(WidgetTester tester, String name) async {
    if (!converted) {
      await binding.convertFlutterSurfaceToImage();
      converted = true;
    }
    // One frame, not a settle: the caller has already waited for the content it
    // is about to assert, and a screen carrying the version dot never settles.
    await tester.pump(const Duration(milliseconds: 100));
    final bytes = await binding.takeScreenshot(name);
    shots[name] = bytes;
    expect(bytes, isNotEmpty, reason: '$name came back empty');
  }

  testWidgets('launch, add data, loans, backup round trip', (tester) async {
    final p = await boot(tester);
    await shot(tester, '01_launch');

    await p.addAccount(Account(
        id: 'it_a1', name: 'Test Bank', type: 'bank', balance: 5000,
        colorValue: 0xFF2A9D8F));
    await p.addTransaction(AppTransaction(
        id: 'it_t1', type: 'expense', amount: 250, description: 'Test lunch',
        accountId: 'it_a1', categoryId: 'cw_general_misc',
        date: DateTime.now(), currency: 'EGP'));
    await revealOnHome(tester, find.text('Test Bank'),
        'the account the walk created, on the home screen');
    expect(p.accounts.any((a) => a.id == 'it_a1'), isTrue,
        reason: 'the provider did not take the account the walk added');
    expect(p.accountById('it_a1')!.balance, 4750);
    await shot(tester, '02_home_with_data');

    // Loan: payment above what is left is refused, exact payment settles.
    await p.addLoan(Loan(
        id: 'it_l1', name: 'Test loan', principal: 300, currency: 'EGP',
        startDate: DateTime(2026, 1, 1), endDate: DateTime(2026, 4, 1),
        accountId: 'it_a1'));
    final loan = p.loans.firstWhere((l) => l.id == 'it_l1');
    await expectLater(p.payLoanInstallment(loan, amount: 999),
        throwsA(isA<LoanOverpaymentException>()));
    await p.payLoanInstallment(loan, amount: 300);
    expect(p.loans.firstWhere((l) => l.id == 'it_l1').isSettled, isTrue);
    expect(p.accountById('it_a1')!.balance, 4450);

    // Full backup round trip through the real on-device database.
    final json = await DBHelper.exportAll();
    final before = p.accountById('it_a1')!.balance;
    await p.addTransaction(AppTransaction(
        id: 'it_t2', type: 'expense', amount: 100, description: 'After backup',
        accountId: 'it_a1', categoryId: 'cw_general_misc',
        date: DateTime.now(), currency: 'EGP'));
    expect(p.accountById('it_a1')!.balance, before - 100);
    await p.restoreBackupData(json);
    await revealOnHome(tester, find.text('Test Bank'),
        'the account the restore brought back, on the home screen');
    expect(p.accountById('it_a1')!.balance, before);
    expect(p.transactions.any((t) => t.id == 'it_t2'), isFalse);
    expect(p.transactions.any((t) => t.id == 'it_t1'), isTrue);
    await shot(tester, '03_after_restore');

    // Open the add-transaction screen from the floating button.
    final fab = find.byType(FloatingActionButton);
    if (fab.evaluate().isNotEmpty) {
      await tester.tap(fab.first);
      await waitFor(tester, find.byType(AddTransactionScreen),
          'the add-transaction screen');
      await shot(tester, '04_add_transaction');
      // Back to Home before this test ends. The next test boots the app again in
      // the same process, and a screen left pushed by this one would sit over
      // Home while the next test asserted about Home.
      Navigator.of(tester.element(find.byType(Scaffold).first)).pop();
      await waitFor(tester, find.byType(NetWorthCard),
          'the home screen after closing the add-transaction screen');
    }

    // The assertion that stops this drifting back: a launch, a home screen with
    // data, and a screen after a restore are three different pictures.
    for (final pair in [
      ['01_launch', '02_home_with_data'],
      ['02_home_with_data', '03_after_restore'],
      ['01_launch', '03_after_restore'],
    ]) {
      final a = shots[pair[0]], b = shots[pair[1]];
      if (a == null || b == null) continue;
      expect(a, isNot(equals(b)),
          reason: '${pair[0]} and ${pair[1]} are the same picture: the capture '
              'is not showing the state its name claims');
    }
  });


  // The screens, on the device. The widget tests mount screens directly in a
  // harness with test fonts; this walks the real app the way a person does, so
  // a fault in startup, routing or the provider's load shows up here and
  // nowhere else. The assertions are about content, not pixels: a blank screen
  // has bytes and differs from another blank screen, so "something was drawn"
  // is not evidence that the right screen was drawn.
  testWidgets('home and the account page render with their data, both languages',
      (tester) async {
    final p = await boot(tester);
    await p.addAccount(Account(
        id: 'walk_a1', name: 'Walk Bank', type: 'bank', balance: 5000,
        colorValue: 0xFF2A9D8F));
    await p.addTransaction(AppTransaction(
        id: 'walk_t1', type: 'expense', amount: 250, description: 'Walk lunch',
        accountId: 'walk_a1', categoryId: 'cw_general_misc',
        date: DateTime.now(), currency: 'EGP'));
    await revealOnHome(tester, find.text('Walk Bank'),
        'the account the walk created, on the home screen');
    expect(p.accounts.any((a) => a.id == 'walk_a1'), isTrue,
        reason: 'the provider did not take the account the walk added');

    expect(find.text('Walk Bank'), findsWidgets,
        reason: 'the home screen did not render the account it was given');
    await shot(tester, 'walk_home_en');

    // The row itself opens the account page; the keyed card lives on the
    // Accounts tab, which is not the screen this test is walking.
    final row = find.text('Walk Bank').first;
    await tester.ensureVisible(row);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(row);
    await waitFor(tester, find.textContaining('Walk lunch'),
        'the account page\'s transaction');
    expect(find.text('Walk Bank'), findsWidgets,
        reason: 'the account page did not render the account name');
    await shot(tester, 'walk_account_en');

    Navigator.of(tester.element(find.byType(Scaffold).first)).pop();
    await waitFor(tester, find.byType(NetWorthCard),
        'the home screen after going back from the account page');

    p.updateSetting('languageCode', 'ar');
    await revealOnHome(tester, find.text('Walk Bank'),
        'the account on the Arabic home screen');
    expect(find.text('Walk Bank'), findsWidgets,
        reason: 'the Arabic home screen did not render the account');
    await shot(tester, 'walk_home_ar');
    expect(shots['walk_home_ar'], isNot(equals(shots['walk_home_en'])),
        reason: 'the Arabic home screen is the English picture: the language '
            'never applied, and a screenshot here would be a lie');
  });
}
