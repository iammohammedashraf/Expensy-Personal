// Runs the real app on an Android emulator (CI job "Emulator tests") and asks
// the launcher to pin the Accounts widget, the way a person does, so the
// harness can photograph the widget itself drawing real data.
//
// A test that says the code was called is not a frame. The account created
// here is the data the frame is shot at: the widget on the home screen has to
// carry its name and balance.
import 'package:expensy/main.dart' as app;
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/services/home_widget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the accounts widget is pinned and draws the seeded account',
      (tester) async {
    app.main();
    // A single pumpAndSettle can return before runApp has happened, so pump
    // until the app widget is actually in the tree.
    final deadline = DateTime.now().add(const Duration(minutes: 2));
    while (find.byType(app.ExpensyApp).evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) {
        fail('ExpensyApp did not appear within 2 minutes of launch');
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.pumpAndSettle();

    final provider = Provider.of<AppProvider>(
        tester.element(find.byType(app.ExpensyApp)),
        listen: false);

    // The account and the budget the frames are shot at. Throw-away, on the
    // emulator only.
    const seededId = 'emu_widget_1';
    if (provider.accountById(seededId) == null) {
      await provider.addAccount(Account(
        id: seededId,
        name: 'Emulator Widget Account',
        type: 'bank',
        balance: 1234,
        currency: 'EGP',
        colorValue: 0xFF2A9D8F,
      ));
    }
    const seededBudgetId = 'emu_widget_budget_1';
    if (!provider.budgets.any((b) => b.id == seededBudgetId)) {
      await provider.addBudget(Budget(
        id: seededBudgetId,
        categoryId: 'cw_general_misc',
        amount: 3000,
        period: 'monthly',
        createdAt: DateTime.now(),
      ));
    }
    // The widget data is written on a short debounce after a change.
    await tester.pump(const Duration(seconds: 3));

    final supported = await HomeWidget.isRequestPinWidgetSupported();
    debugPrint('QIRSH_WIDGET_PIN_SUPPORTED $supported');

    await HomeWidget.requestPinWidget(
      qualifiedAndroidName: widgetProviderClassName(kAccountsWidgetProvider),
    );
    debugPrint('QIRSH_WIDGET_PIN_REQUESTED accounts');

    // The harness answers this dialog before the next request goes out: two
    // pin dialogs at once would stack on each other.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 5));
    }

    await HomeWidget.requestPinWidget(
      qualifiedAndroidName: widgetProviderClassName(kBudgetWidgetProvider),
    );
    debugPrint('QIRSH_WIDGET_PIN_REQUESTED budgets');

    // The harness answers the launcher's dialog and photographs the home
    // screen while this runs, so the app stays up for that window.
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(seconds: 5));
      debugPrint('QIRSH_WIDGET_PIN_WAITING $i');
    }
    debugPrint('QIRSH_WIDGET_PIN_DONE');
  });
}
