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

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<AppProvider> boot(WidgetTester tester) async {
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
  Future<void> shot(WidgetTester tester, String name) async {
    if (!converted) {
      await binding.convertFlutterSurfaceToImage();
      converted = true;
    }
    await tester.pumpAndSettle();
    await binding.takeScreenshot(name);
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
  });
}
