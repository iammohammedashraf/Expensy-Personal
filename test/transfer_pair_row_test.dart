// Merged transfer rows (1.10.2.2): a transfer shows as ONE row in the ledger.
// These tests also pin that nothing underneath changed: two stored legs, the
// same balances, transfers still out of income/expense totals, fee still a
// real expense, and delete removes the whole transfer and restores balances.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/aggregations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:expensy/widgets/transfer_pair_tile.dart';
import 'package:expensy/utils/transfer_pairs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.addAccount(Account(
        id: 'sav', name: 'Savings', type: 'bank', balance: 20000, colorValue: 0xFF2A9D8F));
    await app.addAccount(Account(
        id: 'cash', name: 'Cash', type: 'cash', balance: 500, colorValue: 0xFF1565C0));
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  double bal(String id) => app.accountById(id)!.balance;

  Widget host(Widget child) => ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: child),
        ),
      );

  group('pairing logic', () {
    test('a transfer is two stored legs but one pair, with no fee', () async {
      await app.addTransfer(fromId: 'sav', toId: 'cash', fromAmount: 5000);
      expect(app.transactions.length, 2, reason: 'storage is unchanged');
      final pairs = pairTransfers(app.transactions);
      expect(pairs.length, 1);
      final p = pairs.values.single;
      expect(p.out.type, 'expense');
      expect(p.out.accountId, 'sav');
      expect(p.inn.type, 'income');
      expect(p.inn.accountId, 'cash');
      expect(p.fee, isNull);
      expect(bal('sav'), 15000);
      expect(bal('cash'), 5500);
    });

    test('a fee row joins the pair and stays a real expense', () async {
      await app.addTransfer(
          fromId: 'sav', toId: 'cash', fromAmount: 8000, feeAmount: 10);
      expect(app.transactions.length, 3);
      final p = pairTransfers(app.transactions).values.single;
      expect(p.fee, isNotNull);
      expect(p.fee!.amount, 10);
      expect(p.ids.length, 3);
      expect(bal('sav'), 20000 - 8000 - 10);
      // Transfers stay out of totals; the fee is the only expense.
      final totals = FinancialAggregations.periodTotals(app.transactions);
      expect(totals.income, 0);
      expect(totals.expense, 10);
    });

    test('a lone leg or an odd group is never paired (nothing is hidden)', () {
      AppTransaction leg(String id, String type, String g) => AppTransaction(
          id: id, type: type, amount: 1, description: 'x', accountId: 'sav',
          categoryId: 'sys_transfer', date: DateTime(2026, 1, 1), transferGroupId: g);
      expect(pairTransfers([leg('a', 'expense', 'g1')]), isEmpty);
      expect(
          pairTransfers([
            leg('a', 'expense', 'g2'),
            leg('b', 'expense', 'g2'),
          ]),
          isEmpty);
      expect(
          pairTransfers([
            leg('a', 'expense', 'g3'),
            leg('b', 'income', 'g3'),
            leg('c', 'income', 'g3'),
          ]),
          isEmpty);
    });

    test('user title is recovered from the leg description', () async {
      await app.addTransfer(
          fromId: 'sav', toId: 'cash', fromAmount: 100, title: 'Rent cash');
      final p = pairTransfers(app.transactions).values.single;
      expect(transferUserTitle(p.out), 'Rent cash');
      expect(transferUserTitle(p.inn), 'Rent cash');
      await app.addTransfer(fromId: 'sav', toId: 'cash', fromAmount: 100);
      final untitled = pairTransfers(app.transactions)
          .values
          .where((x) => transferUserTitle(x.out).isEmpty);
      expect(untitled.length, 1);
    });

    test('deleting from the merged row removes every row and restores balances',
        () async {
      await app.addTransfer(
          fromId: 'sav', toId: 'cash', fromAmount: 8000, feeAmount: 10);
      final p = pairTransfers(app.transactions).values.single;
      await app.deleteTransaction(p.out.id);
      expect(app.transactions, isEmpty);
      expect(bal('sav'), 20000);
      expect(bal('cash'), 500);
    });
  });

  group('ledger screen', () {
    testWidgets('one merged row replaces the two legs and the fee row',
        (tester) async {
      await tester.runAsync(() async {
        await app.addTransfer(
            fromId: 'sav', toId: 'cash', fromAmount: 8000, feeAmount: 10,
            title: 'Cash top up');
      });
      await tester.pumpWidget(host(const TransactionsScreen()));
      await tester.pump();
      await tester.pump();

      expect(find.byType(TransferPairTile), findsOneWidget);
      // The type is the row's name; the two accounts it moved between are the
      // blended tab under it, and the title he gave it follows the type on the
      // same line.
      expect(find.text('Savings → Cash'), findsNothing);
      expect(find.byType(AccountBlendPill), findsOneWidget);
      expect(find.text('Cash top up'), findsOneWidget);
      expect(find.textContaining('Fee '), findsOneWidget);
      expect(find.textContaining('Transfer out'), findsNothing);
      expect(find.textContaining('Transfer in'), findsNothing);
      // The 10.00 fee is a tab inside the row, not a second row.
      expect(find.text('Fee ${formatAmount(10.00, 'EGP')}'), findsOneWidget);
    });

    testWidgets('different amounts out and in show both figures',
        (tester) async {
      await tester.runAsync(() async {
        await app.addAccount(Account(
            id: 'usd', name: 'Dollars', type: 'cash', balance: 0,
            currency: 'USD', colorValue: 0xFF1565C0));
        await app.addTransfer(
            fromId: 'sav', toId: 'usd', fromAmount: 5000, toAmount: 100);
      });
      await tester.pumpWidget(host(const TransactionsScreen()));
      await tester.pump();
      await tester.pump();
      // The money out is the row's figure; the money in is its own line on the
      // same row, so neither amount is lost when the two differ.
      final row = tester.widget<TransferPairTile>(find.byType(TransferPairTile));
      expect(row.outText, contains('5,000.00'));
      expect(row.inText, isNotNull);
      expect(row.inText!, contains('100.00'));
      expect(find.textContaining('5,000.00'), findsWidgets);
      expect(find.textContaining('100.00'), findsWidgets);
    });

    testWidgets('equal amounts show a single figure', (tester) async {
      await tester.runAsync(() async {
        await app.addTransfer(fromId: 'sav', toId: 'cash', fromAmount: 5000);
      });
      await tester.pumpWidget(host(const TransactionsScreen()));
      await tester.pump();
      await tester.pump();
      final row = tester.widget<TransferPairTile>(find.byType(TransferPairTile));
      // Equal amounts and no fee: one figure, and nothing else to name.
      expect(row.outText, contains('5,000.00'));
      expect(row.inText, isNull);
      expect(row.feeText, isNull);
    });

    testWidgets('long-press selects the merged transfer row',
        (tester) async {
      await tester.runAsync(() async {
        await app.addTransfer(
            fromId: 'sav', toId: 'cash', fromAmount: 1000, feeAmount: 5);
      });
      await tester.pumpWidget(host(const TransactionsScreen()));
      await tester.pump();
      await tester.pump();
      await tester.longPress(find.byType(TransferPairTile));
      await tester.pump();
      expect(
          tester.widget<TransferPairTile>(find.byType(TransferPairTile)).isSelected,
          isTrue);
    });
  });
}
