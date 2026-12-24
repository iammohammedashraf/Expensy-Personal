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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider provider;
  late Account card;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
    card = Account(
      id: 'card_1',
      name: 'Visa',
      type: 'credit',
      balance: 0,
      currency: 'USD',
      colorValue: 0xFF1976D2,
      createdAt: DateTime(2026, 1, 1),
    );
    provider.accounts = [card];
    provider.categories = [
      AppCategory(
          id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0),
    ];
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
      'Instalment plan keeps the picked first payment date (regression: 1 Sep picked, 29 Nov scheduled)',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: InstalmentPurchaseSheet(card: card)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The card's rows open their own sheet, and the total is typed on the
    // card's keypad.
    await typeRow(tester, 'instalmentName', 'Laptop');
    await typeTotal(tester, '12000');
    await typeRow(tester, 'instalmentMonths', '12');

    // Open the first-payment date picker and choose 1 Sep 2026.
    // ignore: avoid_print
    await tester.tap(find.textContaining('First payment'), warnIfMissed: false);
    await tester.pumpAndSettle();
    // ignore: avoid_print
    // Walk back to September (picker opens on the current month).
    final now = DateTime.now();
    var stepsBack = (now.year - 2026) * 12 + now.month - 9;
    while (stepsBack > 0) {
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();
      stepsBack--;
    }
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('1')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Save the plan (real async DB write).
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('instalmentSave')));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pumpAndSettle();

    expect(provider.recurring.length, 1);
    final plan = provider.recurring.single;
    expect(plan.startDate.year, 2026);
    expect(plan.startDate.month, 9);
    expect(plan.startDate.day, 1);
    expect(plan.nextDate.year, 2026);
    expect(plan.nextDate.month, 9);
    expect(plan.nextDate.day, 1);
  });
}
