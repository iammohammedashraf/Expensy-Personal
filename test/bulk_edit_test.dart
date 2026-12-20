import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/utils/transfer_pairs.dart';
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
    final main = Account(
        id: 'acc_a',
        name: 'Main',
        type: 'cash',
        balance: 1000,
        currency: 'USD',
        colorValue: 0xFF1976D2,
        createdAt: DateTime(2026, 1, 1));
    final wallet = Account(
        id: 'acc_b',
        name: 'Wallet',
        type: 'wallet',
        balance: 500,
        currency: 'USD',
        colorValue: 0xFF388E3C,
        createdAt: DateTime(2026, 1, 1));
    await db.insertAccount(main);
    await db.insertAccount(wallet);
    provider.accounts = [main, wallet];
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

  AppTransaction mkTx(String id,
          {double amount = 10, DateTime? date, String? note}) =>
      AppTransaction(
        id: id,
        type: 'expense',
        amount: amount,
        description: 'Test $id',
        accountId: 'acc_a',
        categoryId: 'cat_food',
        date: date ?? DateTime(2026, 3, 10),
        note: note ?? '',
      );

  AppTransaction mkTransferLeg(String id,
          {String description = 'Transfer out', String accountId = 'acc_a'}) =>
      AppTransaction(
        id: id,
        type: 'transfer',
        amount: 40,
        description: description,
        accountId: accountId,
        categoryId: '',
        date: DateTime(2026, 3, 10, 12),
        transferGroupId: 'grp_1',
      );

  test('one call changes date, time, category, title and note together',
      () async {
    provider.transactions = [mkTx('t1'), mkTx('t2')];

    final n = await provider.bulkEditTransactions(
      ['t1', 't2'],
      date: DateTime(2026, 9, 1),
      hour: 18,
      minute: 45,
      categoryId: 'cat_taxi',
      title: 'Ride',
      note: 'work',
    );

    expect(n, 2);
    for (final t in provider.transactions) {
      expect(t.date, DateTime(2026, 9, 1, 18, 45));
      expect(t.categoryId, 'cat_taxi');
      expect(t.description, 'Ride');
      expect(t.note, 'work');
    }
  });

  test('a new date keeps each transaction own time unless a time is given',
      () async {
    provider.transactions = [
      mkTx('morning', date: DateTime(2026, 3, 10, 8, 15)),
      mkTx('evening', date: DateTime(2026, 3, 10, 21, 40)),
    ];

    await provider.bulkEditTransactions(
        ['morning', 'evening'], date: DateTime(2026, 4, 2));
    expect(provider.transactions.firstWhere((t) => t.id == 'morning').date,
        DateTime(2026, 4, 2, 8, 15));
    expect(provider.transactions.firstWhere((t) => t.id == 'evening').date,
        DateTime(2026, 4, 2, 21, 40));

    await provider.bulkEditTransactions(
        ['morning', 'evening'], hour: 7, minute: 5);
    expect(
        provider.transactions
            .every((t) => t.date == DateTime(2026, 4, 2, 7, 5)),
        isTrue);
  });

  test('a split transaction still takes the date when its category cannot change',
      () async {
    provider.transactions = [mkTx('split'), mkTx('plain')];
    provider.splits = [
      const TransactionSplit(
          id: 's1',
          transactionId: 'split',
          categoryId: 'cat_food',
          amount: 10),
    ];
    provider.rebuildSplitsCache();

    final n = await provider.bulkEditTransactions(
      ['split', 'plain'],
      date: DateTime(2026, 6, 5),
      categoryId: 'cat_taxi',
    );

    expect(n, 2);
    final split = provider.transactions.firstWhere((t) => t.id == 'split');
    expect(split.date, DateTime(2026, 6, 5));
    expect(split.categoryId, 'cat_food');
    final plain = provider.transactions.firstWhere((t) => t.id == 'plain');
    expect(plain.date, DateTime(2026, 6, 5));
    expect(plain.categoryId, 'cat_taxi');
  });

  test('a transfer takes the day, the title, the amount it moved - not the rest',
      () async {
    provider.transactions = [
      mkTransferLeg('out'),
      mkTransferLeg('in', description: 'Transfer in', accountId: 'acc_b'),
    ];

    final n = await provider.bulkEditTransactions(
      ['out'],
      date: DateTime(2026, 4, 10),
      hour: 9,
      minute: 30,
      title: 'Rent',
      note: 'March rent',
      categoryId: 'cat_taxi',
      amount: 999,
      accountId: 'acc_b',
    );

    expect(n, 1, reason: 'a transfer is one row on screen, so it counts once');
    expect(provider.transactions.length, 2);
    for (final t in provider.transactions) {
      expect(t.date, DateTime(2026, 4, 10, 9, 30));
      expect(transferUserTitle(t), 'Rent');
      expect(t.note, 'March rent');
      // Both legs take the amount the transfer moved, so the pair stays one
      // movement of one figure.
      expect(t.amount, 999);
      expect(t.accountId, t.id == 'out' ? 'acc_a' : 'acc_b');
      expect(t.categoryId, '');
    }
  });

  test('a transfer fee moves to the day its transfer moved to', () async {
    provider.transactions = [
      mkTransferLeg('out'),
      mkTransferLeg('in', description: 'Transfer in', accountId: 'acc_b'),
      AppTransaction(
          id: 'fee',
          type: 'expense',
          amount: 5,
          description: 'Transfer fee',
          accountId: 'acc_a',
          categoryId: 'sys_transfer_fee',
          date: DateTime(2026, 3, 10, 12),
          feeGroupId: 'grp_1'),
    ];

    await provider.bulkEditTransactions(['out'], date: DateTime(2026, 5, 1));

    expect(provider.transactions.firstWhere((t) => t.id == 'fee').date,
        DateTime(2026, 5, 1, 12));
  });

  test('bulkChangeTransactionDate still moves a whole transfer', () async {
    final debit = await provider.addTransfer(
      fromId: 'acc_a',
      toId: 'acc_b',
      fromAmount: 300,
      date: DateTime(2026, 3, 5),
    );
    final newDate = DateTime(2026, 4, 10, 12);
    await provider.bulkChangeTransactionDate([debit!.id], newDate);

    final dates = provider.transactions.map((t) => t.date).toList();
    expect(dates.length, 2);
    expect(dates.every((d) => d == newDate), isTrue);
    expect(provider.accountById('acc_a')!.balance, 700);
    expect(provider.accountById('acc_b')!.balance, 800);
  });

  Future<void> pumpSheet(WidgetTester tester, List<String> ids) async {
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
                onPressed: () => showBulkEditSheet(ctx, ids),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the sheet changes more than one field in a single apply',
      (tester) async {
    provider.transactions = [mkTx('t1'), mkTx('t2')];
    await pumpSheet(tester, ['t1', 't2']);

    expect(find.text('Turn on what you want to change. The rest stays as it is.'),
        findsOneWidget);
    expect(find.text('Date & time'), findsOneWidget);
    expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('bulkEdit_apply')))
            .onPressed,
        isNull,
        reason: 'nothing is turned on yet');

    await tester.tap(find.byKey(const Key('bulkEdit_title')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('bulkEdit_titleField')), 'Groceries run');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('bulkEdit_note')));
    await tester.tap(find.byKey(const Key('bulkEdit_note')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('bulkEdit_noteField')), 'weekend');
    await tester.pumpAndSettle();

    expect(find.text('2 changes'), findsOneWidget);
    expect(find.text('Applies to 2 of 2 selected'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('bulkEdit_apply')));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(
        provider.transactions.every(
            (t) => t.description == 'Groceries run' && t.note == 'weekend'),
        isTrue);
  });

  testWidgets('a transfer can be edited for what it is', (tester) async {
    provider.transactions = [mkTransferLeg('out')];
    await pumpSheet(tester, ['out']);

    expect(find.text('None of the selected transactions can change this'),
        findsNothing);
    expect(find.text('A transfer has no category'), findsOneWidget);
    expect(find.text('A transfer moves one amount between its two accounts'),
        findsOneWidget,
        reason: 'the account is the one thing a transfer cannot hand over');
    // A transfer that carried no fee offers no fee field: nothing to change.
    expect(find.text('This transfer carried no fee'), findsNWidgets(2),
        reason: 'the fee amount and the fee account both say so');

    await tester.tap(find.byKey(const Key('bulkEdit_dateTime')));
    await tester.pumpAndSettle();
    expect(find.text('Keep each date'), findsOneWidget);
    expect(find.text('Keep each time'), findsOneWidget);
  });

  testWidgets('picking a time sets the clock and leaves the day alone',
      (tester) async {
    provider.transactions = [mkTx('t1', date: DateTime(2026, 3, 10, 8, 15))];
    await pumpSheet(tester, ['t1']);

    await tester.tap(find.byKey(const Key('bulkEdit_dateTime')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bulkEdit_pickTime')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Keep each date'), findsOneWidget);
    expect(find.text('9:00 AM'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('bulkEdit_apply')));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(provider.transactions.single.date, DateTime(2026, 3, 10, 9, 0));
  });
}
