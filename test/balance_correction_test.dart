// A hand-edited balance leaves a correction row in the Transactions list: it
// names the direction as a word, carries no sign, is drawn read-only, and
// deleting it puts the money back. Rendered in English and Arabic.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/aggregations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';





void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('a balance edit leaves a correction row, read-only ($lang)',
        (tester) async {
      await loadTestFonts();
      Numerals.setLanguageCode(lang);
      addTearDown(() => Numerals.setLanguageCode('en'));
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = AppProvider();
      await app.load();
      app.settings.currency = 'EGP';
      app.settings.appFont = 'inter';
      await app.addAccount(Account(
        id: 'cib',
        name: 'CIB',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF42A5F5,
        createdAt: DateTime(2026, 1, 1),
      ));
      await app.addCategory(AppCategory(
        id: 'cat_food',
        name: 'Food',
        nameAr: 'طعام',
        type: 'expense',
        colorValue: 0xFFFFA726,
      ));
      await app.addTransaction(
        AppTransaction(
          id: 'exp1',
          type: 'expense',
          amount: 120,
          description: 'Groceries',
          accountId: 'cib',
          categoryId: 'cat_food',
          date: DateTime(2026, 12, 22, 10, 0),
        ),
      );

      // He changes the figure by hand, twice: down, then up.
      final before = app.accountById('cib')!.balance;
      await app.updateAccount(
          app.accountById('cib')!.copyWith(balance: before - 250));
      await app.updateAccount(
          app.accountById('cib')!.copyWith(balance: before - 250 + 90));

      final corrections =
          app.transactions.where((t) => t.isCorrection).toList();
      expect(corrections, hasLength(2));
      // The order they are listed in is the list's business; which direction
      // each one took is not.
      final byAmount = {for (final c in corrections) c.amount: c};
      expect(byAmount[250]!.categoryId, 'sys_withdraw');
      expect(byAmount[90]!.categoryId, 'sys_deposit');
      expect(byAmount[250]!.isCorrectionDeposit, isFalse);
      expect(byAmount[90]!.isCorrectionDeposit, isTrue);
      // The balance moved once per edit, and no correction counted as income
      // or spending: the totals are the expense alone.
      expect(app.accountById('cib')!.balance, before - 250 + 90);
      final totals = FinancialAggregations.periodTotals(app.transactions);
      expect(totals.income, 0);
      expect(totals.expense, 120);

      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: RepaintBoundary(
          key: shotKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale(lang),
            theme: testTheme(),
            home: const TransactionsScreen(),
          ),
        ),
      ));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final l10n = AppLocalizations.of(
          tester.element(find.byType(TransactionsScreen)))!;
      expect(find.text(l10n.correction_title), findsNWidgets(2));
      expect(find.text(l10n.correction_withdrawal), findsWidgets);
      expect(find.text(l10n.correction_deposit), findsWidgets);
      await captureFrame(tester, 'balance-correction-list-$lang');

      // Its card offers no Edit and no Duplicate.
      await tester.tap(find.text(l10n.correction_title).first);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const Key('transactionDetailEdit')), findsNothing);
      expect(find.byKey(const Key('transactionDetailDuplicate')), findsNothing);
      // The card names the entry the way the row does, says which way the
      // balance moved in his own language, and shows the figure as a size.
      expect(find.text(l10n.correction_title), findsWidgets);
      expect(find.text(l10n.correction_deposit), findsWidgets);
      expect(find.text(formatAmount(90, 'EGP')), findsWidgets);
      expect(find.text(signedAmount(90, 'EGP', '-')), findsNothing);
      await captureFrame(tester, 'balance-correction-card-$lang');

      // Deleting it puts the money back: the withdrawal returns what it took.
      await app.deleteTransaction(byAmount[250]!.id);
      // A delete schedules the home-widget and net-worth writes on timers;
      // let them fire here so the test does not end with them still pending.
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(app.accountById('cib')!.balance, before - 250 + 90 + 250);
    });
  }
}
