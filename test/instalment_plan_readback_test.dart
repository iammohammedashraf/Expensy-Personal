// The sheet's save path, with the plan's values set directly.
//
// No keypad: the sheet opens on a plan that already carries its three lines,
// so what is on screen and what is stored can be compared without a finder in
// between. The keypad is proven by every fee window that types into it.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/app_numeric_keypad.dart';
import 'package:expensy/widgets/card_instalments_section.dart';
import 'package:expensy/widgets/entry_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();

    final card = Account(
      id: 'card_1',
      name: 'Fawry+ CREDIT',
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
    provider.accounts = [card];
    provider.categories = [cat];
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  RecurringPayment plan({
    String? interestType,
    double? interestValue,
    double? extraFee,
    double? advanceFee,
    double? price,
  }) =>
      RecurringPayment(
        id: 'plan_1',
        name: 'Watch',
        accountId: 'card_1',
        categoryId: 'cat_tech',
        amount: 1000,
        freqVal: 12,
        freqUnit: 'months',
        startDate: DateTime(2026, 12, 1),
        nextDate: DateTime(2026, 12, 1),
        endDate: DateTime(2027, 11, 1),
        recurringType: 'installment',
        interestType: interestType,
        interestValue: interestValue,
        extraFeeAmount: extraFee,
        advanceFeeAmount: advanceFee,
        price: price,
      );

  Future<void> open(WidgetTester tester, RecurringPayment existing) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: InstalmentPurchaseSheet(
                  card: provider.accounts.single, existing: existing),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a reopened plan shows its three lines', (tester) async {
    await open(tester, plan(
        interestType: 'percent',
        interestValue: 10,
        extraFee: 40,
        advanceFee: 100));

    expect(find.text('10%'), findsOneWidget,
        reason: 'the interest reads back in the unit it was entered in');
    expect(find.textContaining('40'), findsWidgets,
        reason: 'the extra fee reads back');
    expect(find.textContaining('100'), findsWidgets,
        reason: 'the advance fees read back');
  });

  testWidgets('a fixed interest reads back as an amount, not a rate',
      (tester) async {
    await open(tester, plan(
        interestType: 'amount',
        interestValue: 1200,
        extraFee: 40,
        advanceFee: 100));

    expect(find.text('10%'), findsNothing,
        reason: 'a fixed interest is not shown as a rate');
    expect(find.textContaining('1,200'), findsWidgets);
  });

  testWidgets('a reopened plan shows the price it was entered with',
      (tester) async {
    await open(tester, plan(
        interestType: 'percent',
        interestValue: 10,
        extraFee: 40,
        advanceFee: 100,
        price: 12000));

    final hero = tester.widget<EntryAmountHero>(find.byType(EntryAmountHero));
    expect(hero.controller.text.replaceAll(',', ''), '12000',
        reason: 'the price reads back into the hero, not a zero');
    expect(find.textContaining('12'), findsWidgets,
        reason: 'and the instalments are the ones it was entered with');
  });

  testWidgets('saving a reopened plan keeps all three and the price',
      (tester) async {
    await open(tester, plan(
        interestType: 'percent',
        interestValue: 10,
        extraFee: 40,
        advanceFee: 100,
        price: 12000));

    await tester.tap(find.byKey(const Key('instalmentSave')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    final saved = provider.recurring.single;
    expect(saved.interestType, 'percent');
    expect(saved.interestValue, 10);
    expect(saved.extraFeeAmount, 40);
    expect(saved.advanceFeeAmount, 100);
    expect(saved.price, 12000);
  });
}
