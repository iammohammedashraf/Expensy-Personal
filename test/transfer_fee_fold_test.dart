// A transfer fee (and any extra fee charged on a single payment) must never be
// a row of its own, on any surface: the ledger, an account's history, the
// filter views and search. The payment that carried it shows a coloured tab
// instead. These tests pin the folding rules and the surfaces.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/transactions/transaction_row.dart';
import 'package:expensy/widgets/transfer_pair_tile.dart';
import 'package:expensy/utils/transfer_pairs.dart';
import 'package:expensy/widgets/shared_widgets.dart';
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
        id: 'cash', name: 'Cash', type: 'cash', balance: 500, colorValue: 0xFF1565C0));
    await app.addAccount(Account(
        id: 'cib', name: 'CIB', type: 'bank', balance: 20000, colorValue: 0xFF2A9D8F));
    await app.addAccount(Account(
        id: 'sav', name: 'Savings', type: 'bank', balance: 9000, colorValue: 0xFF8E24AA));
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Widget host(Widget child) => ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: child),
        ),
      );

  /// The shape he photographed on 11 December: a payment split across Cash and
  /// CIB, with a 1.00 fee charged on CIB.
  Future<AppTransaction> seedSplitPaymentWithFee({DateTime? date}) async {
    final tx = AppTransaction(
      id: 'food11',
      type: 'expense',
      amount: 40,
      description: 'Fast food',
      accountId: 'cash',
      categoryId: 'sys_other',
      date: date ?? DateTime(2026, 12, 11, 14, 30),
      currency: 'EGP',
    );
    await app.addTransaction(
      tx,
      accountSplits: [
        AccountSplit(
            id: 'sp1', transactionId: tx.id, accountId: 'cash', amount: 20),
        AccountSplit(
            id: 'sp2', transactionId: tx.id, accountId: 'cib', amount: 20),
      ],
      feeAmount: 1,
      feeAccountId: 'cib',
    );
    return tx;
  }

  group('folding rules', () {
    test('a transfer fee folds into its transfer whatever account it hit',
        () async {
      // The fee is booked to the destination account here: the pairing must not
      // depend on which account the fee was charged to.
      await app.addTransfer(
          fromId: 'cib',
          toId: 'cash',
          fromAmount: 100,
          feeAmount: 5.5,
          feeAccountId: 'cash');
      expect(app.transactions.length, 3, reason: 'storage is unchanged');
      final p = pairTransfers(app.transactions).values.single;
      expect(p.fees.length, 1);
      expect(p.feeAmount, 5.5);
      expect(p.ids.length, 3);
      expect(feeTotal(p.fees), 5.5);
    });

    test('a fee row that also carries the group id is never counted as a leg',
        () {
      AppTransaction row(String id, String type, {String? group, String? fee}) =>
          AppTransaction(
              id: id,
              type: type,
              amount: 10,
              description: 'x',
              accountId: 'cib',
              categoryId: fee == null ? 'sys_transfer' : 'sys_transfer_fee',
              date: DateTime(2026, 1, 1),
              transferGroupId: group,
              feeGroupId: fee);
      final pairs = pairTransfers([
        row('out', 'expense', group: 'g1'),
        row('in', 'income', group: 'g1'),
        // Both ids set: still a fee, still folded, never a third leg.
        row('fee', 'expense', group: 'g1', fee: 'g1'),
      ]);
      expect(pairs.length, 1);
      expect(pairs['g1']!.fees.length, 1);
    });

    test('an extra fee on one payment is found by its parent id', () {
      final fee = AppTransaction(
          id: 'f',
          type: 'expense',
          amount: 1,
          description: '',
          accountId: 'cib',
          categoryId: 'sys_transfer_fee',
          date: DateTime(2026, 12, 11),
          feeGroupId: AppProvider.xfeeGroupIdFor('food11'));
      expect(isFeeRow(fee), isTrue);
      expect(feeParentTxId(fee), 'food11');
      final map = feesByParentTx([fee]);
      expect(map['food11']!.length, 1);
      expect(
          feeIsFolded(fee,
              transactionIds: {'food11'}, transferGroupIds: const {}),
          isTrue);
      // An orphan fee is not hidden, so no money disappears from a list.
      expect(
          feeIsFolded(fee, transactionIds: const {}, transferGroupIds: const {}),
          isFalse);
    });
  });

  group('the ledger', () {
    testWidgets('shows the split payment with a fee tab and no fee row',
        (tester) async {
      await tester.runAsync(() async {
        await seedSplitPaymentWithFee();
      });
      await tester.pumpWidget(host(const TransactionsScreen()));
      await tester.pump();
      await tester.pump();

      // The row is named by its category now, and this seed files it under no
      // seeded category, so it is named by its type. What is pinned is the
      // payment's own row: the one that carries the fee tab.
      expect(find.text('Fast food'), findsNothing,
          reason: 'the description is not a title any more');
      final paymentRow = find.byWidgetPredicate(
          (w) => w is TransactionRow && w.data.title == 'Expense');
      expect(paymentRow, findsOneWidget);
      // Both accounts are named on the row, one pill each, with no amounts
      // split between them.
      // One blended tab names both accounts, in whatever order they were
      // drawn from.
      expect(find.textContaining('Cash'), findsOneWidget);
      expect(find.textContaining('CIB'), findsWidgets);
      // The fee is a tag on that row, not a row of its own.
      expect(find.text('Transfer fee'), findsNothing);
      expect(find.textContaining('Fee ${formatAmount(1.00, 'EGP')}'), findsOneWidget);
    });

    testWidgets('a transfer shows its fee inside the transfer row',
        (tester) async {
      await tester.runAsync(() async {
        await app.addTransfer(
            fromId: 'cib', toId: 'cash', fromAmount: 100, feeAmount: 5.5);
      });
      await tester.pumpWidget(host(const TransactionsScreen()));
      await tester.pump();
      await tester.pump();

      // The row is titled by its type now, and the two ends are the tab under
      // it, in one blended pill.
      expect(find.text('CIB → Cash'), findsNothing);
      expect(find.byType(AccountBlendPill), findsOneWidget);
      expect(find.text('Transfer fee'), findsNothing);
      expect(find.byType(TransferPairTile), findsOneWidget);
      expect(find.textContaining('Fee ${formatAmount(5.50, 'EGP')}'), findsOneWidget);
    });
  });

  group('an account history', () {
    testWidgets('folds the fee into the payment in every filter and in search',
        (tester) async {
      await tester.runAsync(() async {
        // Inside the account screen's current period, so the row is listed.
        await seedSplitPaymentWithFee(date: DateTime.now());
      });
      await tester.pumpWidget(host(const AccountDetailScreen(accountId: 'cib')));
      await tester.pump();
      await tester.pump();

      // The history is a lazy ListView, so scroll to the row first.
      final paymentRow = find.byWidgetPredicate(
          (w) => w is TransactionRow && w.data.title == 'Expense');
      await tester.scrollUntilVisible(paymentRow, 300,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
      // All: the payment itself is listed, and the fee is a tab on it.
      expect(paymentRow, findsOneWidget);
      expect(find.text('Transfer fee'), findsNothing);
      expect(find.textContaining('Fee ${formatAmount(1.00, 'EGP')}'), findsOneWidget);

      // Expense filter.
      await tester.ensureVisible(find.byKey(const ValueKey('accFilter_expense')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('accFilter_expense')));
      await tester.pump();
      expect(find.text('Transfer fee'), findsNothing);

      // Search results.
      await tester.ensureVisible(find.byKey(const ValueKey('accFilter_all')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('accFilter_all')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('accSearch')));
      await tester.pump();
      await tester.enterText(
          find.byKey(const ValueKey('accSearch')), 'transfer fee');
      await tester.pump();
      expect(find.text('Transfer fee'), findsNothing);
    });
  });

  testWidgets('the blended tab names the accounts and carries no amounts',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: const Scaffold(
        body: AccountBlendPill(accounts: [
          BlendedAccount('Cash', Color(0xFF1565C0)),
          BlendedAccount('CIB', Color(0xFF2A9D8F)),
        ]),
      ),
    ));
    await tester.pumpAndSettle();
    // The names are separate runs laid out by the reading direction, so the
    // tab mirrors in Arabic instead of only its arrow doing so.
    final pill = find.byType(AccountBlendPill);
    expect(find.descendant(of: pill, matching: find.text('Cash')), findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('CIB')), findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('+')), findsOneWidget);
    expect(find.textContaining('20.00'), findsNothing);
  });
}
