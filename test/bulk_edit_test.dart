import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/transactions/bulk_edit_sheet.dart';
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
    provider.accounts = [
      Account(
          id: 'acc_a',
          name: 'Main',
          type: 'cash',
          balance: 1000,
          currency: 'USD',
          colorValue: 0xFF1976D2,
          createdAt: DateTime(2026, 1, 1)),
      Account(
          id: 'acc_b',
          name: 'Wallet',
          type: 'wallet',
          balance: 500,
          currency: 'USD',
          colorValue: 0xFF388E3C,
          createdAt: DateTime(2026, 1, 1)),
    ];
    provider.categories = [
      AppCategory(
          id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0),
      AppCategory(
          id: 'cat_taxi', name: 'Taxi', type: 'expense', colorValue: 0),
    ];
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  AppTransaction mkTx(String id, {double amount = 10}) => AppTransaction(
        id: id,
        type: 'expense',
        amount: amount,
        description: 'Test $id',
        accountId: 'acc_a',
        categoryId: 'cat_food',
        date: DateTime(2026, 3, 10),
      );

  test('bulk edit changes date, category, title and note together eligible',
      () async {
    provider.transactions = [mkTx('t1'), mkTx('t2')];
    final newDate = DateTime(2026, 9, 1);
    var n = await provider.bulkEditTransactions(['t1', 't2'], date: newDate);
    expect(n, 2);
    expect(provider.transactions.every((t) => t.date == newDate), isTrue);

    n = await provider.bulkEditTransactions(['t1', 't2'],
        categoryId: 'cat_taxi', title: 'Ride', note: 'work');
    expect(n, 2);
    final t1 = provider.transactions.firstWhere((t) => t.id == 't1');
    expect(t1.categoryId, 'cat_taxi');
    expect(t1.description, 'Ride');
    expect(t1.note, 'work');
  });

  test('bulk edit amount and account move the balance', () async {
    provider.transactions = [mkTx('t1', amount: 100)];
    // Reflect the original expense in the balance, as a real log would.
    provider.accounts = [
      for (final a in provider.accounts)
        a.id == 'acc_a' ? (a..balance = 900) : a,
    ];
    final n = await provider
        .bulkEditTransactions(['t1'], amount: 40, accountId: 'acc_b');
    expect(n, 1);
    // 100 expense removed from acc_a, 40 expense applied to acc_b.
    expect(provider.accounts.firstWhere((a) => a.id == 'acc_a').balance, 1000);
    expect(provider.accounts.firstWhere((a) => a.id == 'acc_b').balance, 460);
  });

  test('transfers and fee rows are skipped', () async {
    provider.transactions = [
      AppTransaction(
          id: 'tr1',
          type: 'transfer',
          amount: 10,
          description: 'tr1',
          accountId: 'acc_a',
          categoryId: '',
          date: DateTime(2026, 3, 10)),
      AppTransaction(
          id: 'fee1',
          type: 'expense',
          amount: 5,
          description: 'fee1',
          accountId: 'acc_a',
          categoryId: 'sys_transfer_fee',
          feeGroupId: 'xfee:tr1',
          date: DateTime(2026, 3, 10)),
    ];
    final n = await provider.bulkEditTransactions(['tr1', 'fee1'],
        title: 'Nope');
    expect(n, 0);
  });

  testWidgets('Bulk Edit sheet shows applies-to and applies category',
      (tester) async {
    provider.transactions = [mkTx('t1'), mkTx('t2')];
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(
            builder: (ctx) => Scaffold(
              body: TextButton(
                onPressed: () => showBulkEditSheet(ctx, ['t1', 't2']),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Change one thing for all selected'), findsOneWidget);
    expect(find.text('Applies to 2 of 2 selected'), findsOneWidget);

    // Switch to Title and apply.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Title'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Groceries run');
    await tester.pumpAndSettle();
    // The provider mutation hits the real DB, which needs real async.
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Apply'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(
        provider.transactions
            .where((t) => t.id == 't1' || t.id == 't2')
            .every((t) => t.description == 'Groceries run'),
        isTrue);
  });
}
