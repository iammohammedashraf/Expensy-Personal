// The split sheet as it stands, before anything is moved onto the entry card.
//
// It is the one form left that draws its own shape - a page with a
// per-category list - and whether it wants the card at all is a decision the
// user makes from a frame, not from a description. So this test only draws it:
// one transaction, split across the categories it really has, in both
// languages, and it asserts nothing about the shape beyond that the sheet is
// on screen.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/split_transaction_sheet.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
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

  for (final tag in const ['en', 'ar']) {
    testWidgets('the split sheet as it is ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      final app = await seedPublishLedger();
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final monthEnd = DateTime(now.year, now.month + 1, 1);
      // The biggest expense this month, split across two real categories: a
      // split sheet with one row says nothing about how it handles a list.
      final expense = app.transactions
          .where((t) =>
              t.type == 'expense' &&
              !t.date.isBefore(monthStart) &&
              t.date.isBefore(monthEnd))
          .reduce((a, b) => a.amount >= b.amount ? a : b);
      final cats = app.categories
          .where((c) => c.id != expense.categoryId && c.parentId == null)
          .take(1)
          .toList();
      final splits = <TransactionSplit>[
        TransactionSplit(
          id: 'sp_one',
          transactionId: expense.id,
          categoryId: expense.categoryId,
          amount: expense.amount * 0.6,
          note: '',
        ),
        if (cats.isNotEmpty)
          TransactionSplit(
            id: 'sp_two',
            transactionId: expense.id,
            categoryId: cats.first.id,
            amount: expense.amount * 0.4,
            note: '',
          ),
      ];
      await app.load();

      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        // The boundary wraps the whole app: a glass sheet is a route in the
        // navigator's overlay, so a boundary around `home` photographs the
        // screen underneath and nothing else.
        child: RepaintBoundary(
          key: shotKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale(tag),
            theme: testTheme(),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => Center(
                  child: TextButton(
                    onPressed: () => SplitTransactionSheet.show(
                      ctx,
                      transaction: expense,
                      splits: splits,
                      app: app,
                    ),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ));
      await settle(tester, steps: 6);
      await tester.tap(find.text('open'));
      await settle(tester, steps: 16);

      final title = find.text(tag == 'ar' ? 'تفاصيل التقسيم' : 'Split Breakdown');
      expect(title, findsWidgets,
          reason: 'the split sheet is the thing this frame is for');
      await captureFrame(tester, 'split-sheet-$tag', onStage: title.first);
    });
  }
}
