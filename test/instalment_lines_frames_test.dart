// The instalment sheet's three lines, in both languages.
//
// Interest with its unit switch inside the row, the extra fee charged today,
// the advance fees paid today with the down payment - read back from a plan
// that carries all three, so the frame shows what he would see on reopening.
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
import 'package:expensy/widgets/app_numeric_keypad.dart';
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

    testWidgets('the three fee lines ($tag)', (tester) async {
      // The interface language follows the frame - layout, labels, mirroring -
      // and the digits are Western in both, which is the setting he has and
      // the only one this harness can draw: its Arabic face has no
      // Arabic-Indic zero or separators, so those came out as boxes.
      ServiceLocalizations.setLanguageCode(tag);
      Numerals.setStyle('latin');
      await loadTestFonts();
      expect(Numerals.arabicIndic, isFalse);
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 1.5;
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
      );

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
            home: Scaffold(
              body: SingleChildScrollView(
                child: InstalmentPurchaseSheet(card: card, existing: plan),
              ),
            ),
          ),
        ),
      ));
      await settle(tester, steps: 24);

      // The price is typed, because a plan does not store it: without one the
      // hero reads 0.00 and the frame would show a broken screen rather than
      // the lines under test.
      await tester.tap(find.byType(EntryAmountHero));
      await settle(tester, steps: 8);
      final pad = find.byType(AppNumericKeypad);
      for (final d in '12000'.split('')) {
        await tester.tap(
            find.descendant(of: pad, matching: find.text(d)).first);
        await settle(tester, steps: 3);
      }

      await captureFrame(tester, 'instalment-lines-$tag',
          onStage: find.byKey(const Key('instalmentInterest')));

      app.dispose();
    });
  }
}
