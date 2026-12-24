// One transaction row for the whole app. These tests pin the shared shape: the
// same title, time, coloured amount and chips everywhere, the blended tab for a
// multi-account payment, the fee tab for a folded fee, and the checkbox in
// selection mode.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/transfer_pairs.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:expensy/widgets/transactions/transaction_row.dart';
import 'package:expensy/theme/ember.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget host(Widget child) => MaterialApp(
        theme: ThemeData.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: child),
      );

  testWidgets('the row draws the title, the time, the amount and its chips',
      (tester) async {
    await tester.pumpWidget(host(TransactionRow(
      data: TransactionRowData(
        title: 'Fast food',
        timeText: '11 Dec · 2:30 PM',
        amountText: '-40.00 EGP',
        isIncome: false,
        isExpense: true,
        chips: const [
          AccountBlendPill(accounts: [
            BlendedAccount('Cash', Color(0xFF1565C0)),
            BlendedAccount('CIB', Color(0xFF2A9D8F)),
          ]),
          FeeTab(label: 'Fee 1.00 EGP'),
        ],
        hasNote: true,
      ),
      onTap: () {},
      onLongPress: () {},
    )));
    await tester.pumpAndSettle();
    expect(find.text('Fast food'), findsOneWidget);
    expect(find.text('11 Dec · 2:30 PM'), findsOneWidget);
    expect(find.text('-40.00 EGP'), findsOneWidget);
    // The names are separate runs laid out by the reading direction, so the
    // tab mirrors in Arabic instead of only its arrow doing so.
    final pill = find.byType(AccountBlendPill);
    expect(find.descendant(of: pill, matching: find.text('Cash')), findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('CIB')), findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('+')), findsOneWidget);
    expect(find.text('Fee 1.00 EGP'), findsOneWidget);
    final amount = tester.widget<EmberMoney>(find.byType(EmberMoney));
    expect(amount.text, '-40.00 EGP');
    // Spending is the Ember accent red, the same red the rest of the app uses
    // for money leaving.
    expect(amount.color, Ember.accent);
  });

  testWidgets('selection mode shows a checkbox instead of the category dot',
      (tester) async {
    var tapped = 0;
    await tester.pumpWidget(host(TransactionRow(
      data: const TransactionRowData(
        title: 'Rent',
        timeText: '1 Dec · 9:00 AM',
        amountText: '-500.00 EGP',
        isIncome: false,
        isExpense: true,
      ),
      selectionMode: true,
      isSelected: true,
      onTap: () => tapped++,
      onLongPress: () {},
    )));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.tap(find.byType(Checkbox));
    expect(tapped, 1);
  });

  testWidgets('the selection bar counts, clears, edits and deletes',
      (tester) async {
    var cleared = 0, edited = 0, deleted = 0;
    await tester.pumpWidget(host(TransactionSelectionBar(
      count: 3,
      accent: kSuccessColor,
      onClear: () => cleared++,
      onEdit: () => edited++,
      onDelete: () => deleted++,
    )));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.tap(find.byIcon(Icons.close_rounded));
    expect([edited, deleted, cleared], [1, 1, 1]);
  });

  testWidgets('row data folds a fee into the payment and hides the amounts of a '
      'multi-account payment', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    final app = AppProvider();
    addTearDown(() async {
      app.dispose();
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });
    await tester.runAsync(() async {
      await app.addAccount(Account(
          id: 'cash', name: 'Cash', type: 'cash', balance: 500, colorValue: 0xFF1565C0));
      await app.addAccount(Account(
          id: 'cib', name: 'CIB', type: 'bank', balance: 2000, colorValue: 0xFF2A9D8F));
      final tx = AppTransaction(
        id: 'food',
        type: 'expense',
        amount: 40,
        description: 'Fast food',
        accountId: 'cash',
        categoryId: 'sys_other',
        date: DateTime(2026, 12, 11, 14, 30),
        currency: 'EGP',
      );
      await app.addTransaction(tx, accountSplits: [
        AccountSplit(
            id: 's1', transactionId: tx.id, accountId: 'cash', amount: 20),
        AccountSplit(
            id: 's2', transactionId: tx.id, accountId: 'cib', amount: 20),
      ], feeAmount: 1, feeAccountId: 'cib');
    });

    final data = transactionRowData(app, app.transactions.first,
        fees: feesByParentTx(app.transactions)['food'] ?? const []);
    await tester.pumpWidget(host(TransactionRow(
      data: data,
      onTap: () {},
      onLongPress: () {},
    )));
    await tester.pumpAndSettle();
    // The names are separate runs laid out by the reading direction, so the
    // tab mirrors in Arabic instead of only its arrow doing so.
    final pill = find.byType(AccountBlendPill);
    expect(find.descendant(of: pill, matching: find.text('Cash')), findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('CIB')), findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('+')), findsOneWidget);
    expect(find.text('Fee ${formatAmount(1.00, 'EGP')}'), findsOneWidget);
    // No per-account amounts in the tab.
    expect(find.textContaining('20.00'), findsNothing);
  });
}
