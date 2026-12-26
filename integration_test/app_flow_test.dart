// Runs the real app on an Android emulator (CI job "Emulator tests").
// Uses a throw-away dataset created here. Nothing personal.
import 'package:expensy/main.dart' as app;
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/database/db_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<AppProvider> boot(WidgetTester tester) async {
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
    await tester.pumpAndSettle();
    return Provider.of<AppProvider>(tester.element(find.byType(app.ExpensyApp)),
        listen: false);
  }

  var converted = false;
  // Every capture's bytes, so the test can hold that the three states are three
  // pictures. Identical files were the whole defect: three names over one frame,
  // and a run that passed because nothing compared them.
  final shots = <String, List<int>>{};
  Future<void> shot(WidgetTester tester, String name) async {
    if (!converted) {
      await binding.convertFlutterSurfaceToImage();
      converted = true;
    }
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
    expect(p.accountById('it_a1')!.balance, before);
    expect(p.transactions.any((t) => t.id == 'it_t2'), isFalse);
    expect(p.transactions.any((t) => t.id == 'it_t1'), isTrue);
    await shot(tester, '03_after_restore');

    // Open the add-transaction screen from the floating button.
    final fab = find.byType(FloatingActionButton);
    if (fab.evaluate().isNotEmpty) {
      await tester.tap(fab.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await shot(tester, '04_add_transaction');
    }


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
    await tester.pumpAndSettle();

    expect(find.text('Walk Bank'), findsWidgets,
        reason: 'the home screen did not render the account it was given');
    await shot(tester, 'walk_home_en');

    await tester.tap(find.byKey(const ValueKey('accountCard_walk_a1')).first);
    await tester.pumpAndSettle();
    expect(find.text('Walk Bank'), findsWidgets,
        reason: 'the account page did not render the account name');
    expect(find.textContaining('Walk lunch'), findsWidgets,
        reason: 'the account page did not render the transaction');
    await shot(tester, 'walk_account_en');

    Navigator.of(tester.element(find.byType(Scaffold).first)).pop();
    await tester.pumpAndSettle();

    p.updateSetting('languageCode', 'ar');
    await tester.pumpAndSettle();
    expect(find.text('Walk Bank'), findsWidgets,
        reason: 'the Arabic home screen did not render the account');
    await shot(tester, 'walk_home_ar');
    expect(shots['walk_home_ar'], isNot(equals(shots['walk_home_en'])),
        reason: 'the Arabic home screen is the English picture: the language '
            'never applied, and a screenshot here would be a lie');
  });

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
}
