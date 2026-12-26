import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/widgets/app_numeric_keypad.dart';
import 'package:expensy/widgets/entry_card.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/card_instalments_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// End-to-end guard for the user's exact report: an instalment created in the
// New Instalment sheet must keep the shown first-payment date as both
// startDate and nextDate, never an earlier month, and must not be born
// overdue.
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

  testWidgets(
      'sheet saves the shown first-payment date verbatim (no month shift, not overdue)',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final card = provider.accounts.single;
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: InstalmentPurchaseSheet(card: card),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Fill name, total, months: the card's rows open their own sheet, and the
    // total is typed on the card's keypad.
    await typeRow(tester, 'instalmentName', 'Watch');
    await typeTotal(tester, '6000');
    await typeRow(tester, 'instalmentMonths', '6');
    await tester.pump();

    // The shown first-payment date is what must be saved.
    final now = DateTime.now();
    final shown = DateTime(now.year, now.month, now.day);

    await tester.tap(find.byKey(const Key('instalmentSave')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    expect(provider.recurring.length, 1);
    final plan = provider.recurring.single;
    expect(plan.name, 'Watch');
    expect(plan.recurringType, 'installment');
    expect(plan.startDate.year, shown.year);
    expect(plan.startDate.month, shown.month);
    expect(plan.startDate.day, shown.day);
    expect(plan.nextDate.year, shown.year);
    expect(plan.nextDate.month, shown.month);
    expect(plan.nextDate.day, shown.day);

    // 6 payments, last one 5 months later, same day-of-month (clamped).
    expect(plan.totalPayments, 6);
    final expectedEnd = DateTime(shown.year, shown.month + 5, shown.day);
    expect(plan.endDate!.year, expectedEnd.year);
    expect(plan.endDate!.month, expectedEnd.month);

    // Not overdue on the day it is created.
    final nextDay =
        DateTime(plan.nextDate.year, plan.nextDate.month, plan.nextDate.day);
    expect(nextDay.isBefore(shown), isFalse);
  });

  testWidgets('a fee typed through the chip is kept, and kept on reopen',
      (tester) async {
    Future<void> pumpSheet(RecurringPayment? existing) async {
      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
              body: SingleChildScrollView(
                  child: InstalmentPurchaseSheet(
                      card: provider.accounts.single, existing: existing))),
        ),
      ));
      await tester.pumpAndSettle();
    }

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSheet(null);
    await typeRow(tester, 'instalmentName', 'Watch');
    await typeTotal(tester, '12000');
    await typeRow(tester, 'instalmentMonths', '12');
    await tester.tap(find.byKey(const Key('instalmentSave')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    final created = provider.recurring.single;
    expect(created.amount, 1000);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpSheet(created);
    await tester.tap(find
        .descendant(
            of: find.byKey(const Key('instalmentFeeChip')),
            matching: find.byType(GestureDetector))
        .first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('feeSheetHero')));
    await tester.pumpAndSettle();
    final pad = find.byKey(const Key('feeSheetKeypad'));
    for (final d in <String>['2', '5', '0']) {
      await tester.tap(find.descendant(of: pad, matching: find.text(d)));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('feeSheetDone')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('instalmentSave')));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    final saved = provider.recurring.single;
    expect(saved.extraFeeAmount, 250);
    expect(saved.amount, created.amount, reason: 'a fee is cash today');

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpSheet(saved);
    expect(find.textContaining('250'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
  });
}
