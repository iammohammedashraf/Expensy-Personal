// The revamped instalment sheet, in both languages.
//
// Three sections - what he is buying, what it costs him, the plan - with the
// price and the monthly pinned above the scroll and one schedule line at the
// end. Everything is read back from a stored plan and its posted down payment,
// so the frame shows what reopening a real plan looks like.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/card_instalments_section.dart';
import 'package:expensy/widgets/entry_card.dart';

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
    ServiceLocalizations.setLanguageCode('en');
    Numerals.setStyle(null);
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    for (final tall in const [true, false]) {
    testWidgets(tall
        ? 'the revamped sheet ($tag)'
        : 'the pinned total while the rows scroll ($tag)', (tester) async {
      ServiceLocalizations.setLanguageCode(tag);
      Numerals.setStyle('latin');
      await loadTestFonts();
      // The tall frame shows the whole shape; the phone-height one scrolls to
      // the bottom and proves the price and the monthly stay where they are.
      tester.view.physicalSize =
          tall ? const Size(1170, 1940) : const Size(1170, 2532);
      tester.view.devicePixelRatio = tall ? 1.5 : 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = AppProvider();
      final card = Account(
        id: 'card_1',
        name: 'CIB Credit',
        type: 'credit',
        balance: 0,
        currency: 'EGP',
        colorValue: 0xFF1976D2,
        createdAt: DateTime(2026, 1, 1),
      );
      final cat = AppCategory(
        id: 'cat_tech',
        name: 'Electronics',
        type: 'expense',
        colorValue: 0xFFE53935,
      );
      await db.insertAccount(card);
      await db.insertCategory(cat);
      app.accounts = [card];
      app.categories = [cat];

      final plan = RecurringPayment(
        id: 'plan_1',
        name: 'Watch',
        accountId: 'card_1',
        categoryId: 'cat_tech',
        amount: 1100,
        // Every month; the count comes from the dates.
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 12, 1),
        nextDate: DateTime(2026, 12, 1),
        endDate: DateTime(2027, 11, 1),
        recurringType: 'installment',
        interestType: 'percent',
        interestValue: 10,
        extraFeeAmount: 40,
        advanceFeeAmount: 100,
        price: 12000,
      );
      await db.insertRecurring(plan);
      final down = AppTransaction(
        id: 'down_1',
        type: 'expense',
        amount: 2000,
        description: 'Down payment',
        note: '[instalment:plan_1]',
        accountId: 'card_1',
        categoryId: 'cat_tech',
        date: DateTime(2026, 12, 1),
        currency: 'EGP',
      );
      final extra = AppTransaction(
        id: 'fee_1',
        type: 'expense',
        amount: 40,
        description: 'Extra fee',
        accountId: 'card_1',
        categoryId: 'sys_other',
        date: DateTime(2026, 12, 1),
        currency: 'EGP',
        feeGroupId: AppProvider.xfeeGroupIdFor('down_1'),
      );
      final advance = AppTransaction(
        id: 'fee_2',
        type: 'expense',
        amount: 100,
        description: 'Advance fees',
        accountId: 'card_1',
        categoryId: 'sys_other',
        date: DateTime(2026, 12, 1),
        currency: 'EGP',
        feeGroupId: AppProvider.xadvanceGroupIdFor('down_1'),
      );
      await db.insertTransaction(down);
      await db.insertTransaction(extra);
      await db.insertTransaction(advance);
      app.transactions = [down, extra, advance];
      app.recurring = [plan];

      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(),
            // Drawn where he sees it: a sheet at the bottom of the screen
            // over the dimmed page behind it.
            home: Scaffold(
              backgroundColor: const Color(0xFF0B0B0D),
              body: Align(
                alignment: Alignment.bottomCenter,
                child: InstalmentPurchaseSheet(card: card, existing: plan),
              ),
            ),
          ),
        ),
      ));
      await settle(tester, steps: 24);

      if (!tall) {
        await tester.drag(
            find.byType(SingleChildScrollView).last, const Offset(0, -470));
        await settle(tester, steps: 16);
      }

      await captureFrame(
          tester,
          tall
              ? 'instalment-revamp-$tag'
              : 'instalment-revamp-scrolled-$tag',
          onStage: find.byType(EntryAmountHero));

      app.dispose();
    });
    }
  }
}
