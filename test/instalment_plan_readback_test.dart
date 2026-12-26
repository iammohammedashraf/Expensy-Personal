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
import 'package:expensy/database/db_helper.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/recurring_detail_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/card_instalments_section.dart';
import 'package:expensy/widgets/app_numeric_keypad.dart';
import 'package:expensy/widgets/entry_fee_sheet.dart';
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
    int freqVal = 12,
  }) =>
      RecurringPayment(
        id: 'plan_1',
        name: 'Watch',
        accountId: 'card_1',
        categoryId: 'cat_tech',
        amount: 1000,
        freqVal: freqVal,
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

  /// The widget tree only, for a test that has already put its rows in the
  /// database itself.
  Future<void> pump(WidgetTester tester, RecurringPayment existing) async {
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

  /// Opens the sheet on a plan that is really in the database. The helper used
  /// to hand the sheet a plan it never stored, so the save's assertion was
  /// reading back the second plan the save had just added - green, and proving
  /// nothing.
  Future<void> open(WidgetTester tester, RecurringPayment existing) async {
    await db.insertRecurring(existing);
    provider.recurring = await DBHelper.getRecurring();
    await pump(tester, existing);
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

    expect(provider.recurring, hasLength(1),
        reason: 'a reopened plan is edited, not added a second time');
    final saved = provider.recurring.single;
    expect(saved.id, 'plan_1', reason: 'the plan keeps its own id');
    expect(saved.interestType, 'percent');
    expect(saved.interestValue, 10);
    expect(saved.extraFeeAmount, 40);
    expect(saved.advanceFeeAmount, 100);
    expect(saved.price, 12000);
  });

  testWidgets('a reopened plan reads its down payment back, charges and all',
      (tester) async {
    final p = plan(
        interestType: 'percent',
        interestValue: 10,
        extraFee: 40,
        advanceFee: 100,
        price: 12000);
    await db.insertRecurring(p);
    // The down payment posted when the plan was first entered, carrying both
    // charges: the extra fee and the advance fees.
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
    provider.transactions = [down, extra, advance];
    provider.recurring = await DBHelper.getRecurring();

    await pump(tester, p);

    final downField = tester.widget<EntryTextRow>(find.byWidgetPredicate(
        (w) => w is EntryTextRow && w.rowKey == const Key('instalmentDown')));
    expect(downField.controller.text.replaceAll(',', ''), '2000',
        reason: 'the down payment reads back, so the charges below it are '
            'written rather than only shown');

    await tester.tap(find.byKey(const Key('instalmentSave')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    expect(provider.recurring, hasLength(1));
    final rows = await DBHelper.getTransactions();
    // The charges carry the down payment's note (a fee row is built from its
    // parent), so the down payment is the tagged row that is not a charge.
    final downs = rows
        .where((t) =>
            t.note.contains('[instalment:plan_1]') &&
            (t.feeGroupId == null || t.feeGroupId!.isEmpty))
        .toList();
    expect(downs, hasLength(1),
        reason: 'a second save must not post a second down payment');
    expect(downs.single.amount, 2000);
    final fees = rows
        .where((t) => t.feeGroupId != null && t.feeGroupId!.isNotEmpty)
        .toList();
    expect(fees, hasLength(2), reason: 'both charges, once each');
    expect(
        fees.firstWhere((t) => t.feeGroupId == 'xfee:down_1').amount, 40);
    expect(
        fees.firstWhere((t) => t.feeGroupId == 'xadvance:down_1').amount, 100);

    // The save schedules a widget refresh and a net-worth snapshot; let both
    // fire before the tree goes away.
    await tester.pump(const Duration(seconds: 2));
  });

  // The gate's point about #76, as a test: the reviewer never opened this
  // file, so only the suite could see that the row the sheet staged on had
  // been deleted. The plan here is built the way the app builds one - through
  // the sheet's own create path - so the month count and the end date are the
  // app's and not a fixture's.
  Future<void> pumpFresh(WidgetTester tester) async {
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
              child: InstalmentPurchaseSheet(card: provider.accounts.single),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typeRow(WidgetTester tester, String key, String value) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('emberTextField')), value);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  Future<void> typeTotal(WidgetTester tester, String digits) async {
    await tester.tap(find.byType(EntryAmountHero));
    await tester.pumpAndSettle();
    final pad = find.byType(AppNumericKeypad);
    for (final d in digits.split('')) {
      await tester.tap(
          find.descendant(of: pad, matching: find.text(d)).first);
      await tester.pumpAndSettle();
    }
  }

  testWidgets('a fee typed through the chip survives the save and the reopen',
      (tester) async {
    await pumpFresh(tester);
    await typeRow(tester, 'instalmentName', 'Watch');
    await typeTotal(tester, '12000');
    await typeRow(tester, 'instalmentMonths', '12');
    await tester.pump();

    await tester.tap(find.byKey(const Key('instalmentSave')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    expect(provider.recurring, hasLength(1));
    final created = provider.recurring.single;
    expect(created.totalPayments, 12,
        reason: 'a plan made here carries its own month count');
    expect(created.amount, 1000, reason: '12,000 over twelve months');

    // Reopen it and give it a fee the way he does: through the chip. The
    // save popped the sheet's route, so the tree is torn down before the next
    // one is built, or the Navigator keeps its empty route stack.
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, created);
    final chip = find.descendant(
        of: find.byKey(const Key('instalmentFeeChip')),
        matching: find.byType(GestureDetector));
    await tester.tap(chip.first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('feeSheetHero')), findsOneWidget,
        reason: 'the chip opens the fee sheet, so a fee can be given a value');
    await tester.tap(find.byKey(const Key('feeSheetHero')));
    await tester.pumpAndSettle();
    final keypad = find.byKey(const Key('feeSheetKeypad'));
    expect(keypad, findsOneWidget);
    for (final digit in <String>['2', '5', '0']) {
      await tester.tap(find.descendant(of: keypad, matching: find.text(digit)));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('feeSheetDone')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('instalmentSave')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    expect(provider.recurring, hasLength(1));
    final saved = provider.recurring.single;
    expect(saved.extraFeeAmount, 250,
        reason: "the fee typed through the chip is the plan's fee");
    // A fee is taken today from an account; it is not financed, so the
    // instalment itself does not move. What moves is what leaves the account
    // today, which the sheet calls cash today.
    expect(saved.amount, created.amount,
        reason: 'an extra fee is paid today, so the instalment is unchanged');

    // And it is still there when the plan is opened again: a fee that survives
    // the save but not the reopen is the same class of defect as the row that
    // vanished in the first place.
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, saved);
    expect(find.textContaining('250'), findsWidgets,
        reason: 'the reopened plan shows the fee it kept');

    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a plan whose only extra cost is a fee still shows the total',
      (tester) async {
    // No interest and no down payment: before this the total-cost line was
    // gated on those two and the fee he is paying was left off the screen.
    await open(tester, plan(extraFee: 40, price: 12000));

    expect(find.textContaining('Total cost'), findsOneWidget,
        reason: 'the total cost belongs on a plan that carries a fee');
  });

  testWidgets('clearing a posted down payment is refused before the plan is '
      'written', (tester) async {
    final p = plan(interestType: 'percent', interestValue: 10, price: 12000);
    await db.insertRecurring(p);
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
    await db.insertTransaction(down);
    provider.transactions = [down];
    provider.recurring = await DBHelper.getRecurring();
    final before = provider.recurring.single.amount;

    await pump(tester, p);

    // The field is emptied directly: this is about the save path, not about
    // typing.
    tester
        .widget<EntryTextRow>(find.byWidgetPredicate(
            (w) => w is EntryTextRow && w.rowKey == const Key('instalmentDown')))
        .controller
        .text = '';
    await tester.pump();

    await tester.tap(find.byKey(const Key('instalmentSave')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    expect(provider.recurring.single.amount, before,
        reason: 'a refused save must not have rewritten the plan with the '
            'monthly it computed without the down payment');
    expect(provider.recurring, hasLength(1));
    final rows = await DBHelper.getTransactions();
    expect(
        rows.where((t) =>
            t.note.contains('[instalment:plan_1]') &&
            (t.feeGroupId == null || t.feeGroupId!.isEmpty)),
        hasLength(1),
        reason: 'and the posted down payment is still on the card');

    // The refusal is a snackbar with its own timer; let it run out.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the pencil on a plan opens it under its own name',
      (tester) async {
    final p = plan(interestType: 'percent', interestValue: 10, extraFee: 40);
    await open(tester, p);

    // The screen, not the sheet: what he taps is the pencil on the plan's page.
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: provider,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: RecurringDetailScreen(
            recurring: p, fmt: (v) => formatAmount(v, 'EGP')),
      ),
    ));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Edit instalment plan'), findsOneWidget,
        reason: 'a plan opened from its own page says so');
    expect(find.text('New instalment purchase'), findsNothing,
        reason: 'and it does not announce itself as a new purchase');
    expect(find.text('Save plan'), findsOneWidget,
        reason: 'the button says what it will do to the plan he opened');
    expect(find.text('Create plan'), findsNothing);
    expect(find.textContaining('40'), findsWidgets,
        reason: 'the plan it opened is the plan: its extra fee is on the sheet');
  });

  testWidgets('the fee chips are on the sheet before they carry a value',
      (tester) async {
    // Nothing set: no down payment, no fee. The chips must still be there, and
    // tapping one must open its sheet - a control you can only reach once it
    // has a value is a control nobody can reach.
    await pump(tester, plan());
    expect(find.byKey(const Key('instalmentFeeChip')), findsOneWidget);
    expect(find.byKey(const Key('instalmentAdvanceChip')), findsOneWidget);

    // The callback the chip is wired to, invoked directly: the frame proves
    // the chip is on screen and tappable, this proves the tap opens the sheet.
    tester
        .widget<EntryFeeChip>(find.byKey(const Key('instalmentFeeChip')))
        .onTap!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byKey(const Key('feeSheetHero')), findsOneWidget,
        reason: 'the chip opens the fee sheet');
  });

  testWidgets('the keypad is the dark one the entry screens draw',
      (tester) async {
    await pump(tester, plan());
    await tester.ensureVisible(find.byType(EntryAmountHero));
    await tester.tap(find.byType(EntryAmountHero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final keypad = tester.widget<AppNumericKeypad>(find.byType(AppNumericKeypad));
    expect(keypad.ember, isTrue,
        reason: 'the sheet draws the transaction screen\'s keypad, not the '
            'coloured one it had');
  });
}
