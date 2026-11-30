import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/accounts_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Widget harness() {
    return ChangeNotifierProvider<AppProvider>.value(
      value: provider,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (ctx) => Scaffold(
            body: TextButton(
              onPressed: () => AccountsScreen.openSheet(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(harness());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Add account offers Cash, Bank, E-Wallet, Savings in order, no Paylater or Gold',
      (tester) async {
    await openSheet(tester);
    final cash = tester.getTopLeft(find.text('Cash'));
    final bank = tester.getTopLeft(find.text('Bank'));
    final wallet = tester.getTopLeft(find.text('E-Wallet'));
    final savings = tester.getTopLeft(find.text('Savings'));
    expect(cash.dx, lessThan(bank.dx));
    expect(bank.dx, lessThan(wallet.dx));
    expect(wallet.dx, lessThan(savings.dx));
    expect(find.text('Paylater card'), findsNothing);
    expect(find.text('Gold'), findsNothing);
  });

  testWidgets('Bank account with a linked debit card creates both',
      (tester) async {
    await openSheet(tester);

    await tester.enterText(
        find.widgetWithText(TextField, 'Account Name'), 'CIB');
    // Toggle the linked card switch (Debit is the default).
    await tester.ensureVisible(find.text('Linked card'));
    await tester.tap(find.text('Linked card'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Last 4 Digits'), '4321');
    await tester.enterText(
        find.widgetWithText(TextField, 'Expiry Date (MM/YY)'), '09/28');

    await tester.ensureVisible(find.text('Add New Account').last);
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Add New Account'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    final bank = provider.accounts.where((a) => a.type == 'bank');
    final card = provider.accounts.where((a) => a.type == 'debit');
    expect(bank.length, 1);
    expect(card.length, 1);
    expect(card.single.linkedAccountId, bank.single.id);
    expect(card.single.cardNumberLast4, '4321');
    expect(card.single.cardExpiry, '09/28');
  });

  testWidgets('Linked credit card stores limit and statement/due days',
      (tester) async {
    await openSheet(tester);

    await tester.enterText(
        find.widgetWithText(TextField, 'Account Name'), 'QNB');
    await tester.ensureVisible(find.text('Linked card'));
    await tester.tap(find.text('Linked card'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Credit Card'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Credit Limit (Optional)'), '50000');
    await tester.enterText(
        find.widgetWithText(TextField, 'Statement Day (Optional)'), '12');
    await tester.enterText(
        find.widgetWithText(TextField, 'Due Day (Optional)'), '27');

    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Add New Account'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    final card = provider.accounts.where((a) => a.type == 'credit');
    expect(card.length, 1);
    expect(card.single.creditLimit, 50000);
    expect(card.single.statementDay, 12);
    expect(card.single.dueDay, 27);
    expect(card.single.linkedAccountId, isNotNull);
  });
}
