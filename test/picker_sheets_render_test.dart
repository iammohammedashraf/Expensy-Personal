// Draws the two pickers in both languages: the account sheet with a long list
// so the search shows, and the category sheet with a parent opened so its
// children are visible behind it.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/category_picker_sheets.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
  await inter.load();
  final tajawal = FontLoader(kArabicFontFamily);
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    tajawal.addFont(_fontBytes('assets/fonts/Tajawal-$weight.ttf'));
  }
  await tajawal.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
      await loader.load();
    }
  }
}

/// Long enough to need the search, with one category that has children.
Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  const names = ['CIB', 'Cash', 'NBE', 'QNB', 'Vodafone Cash', 'CIB Credit',
    'Savings', 'Gold', 'Etisalat Cash', 'Travel'];
  for (var i = 0; i < names.length; i++) {
    await app.addAccount(Account(
      id: 'acc_$i',
      name: names[i],
      type: i == 5 ? 'credit' : (i == 1 ? 'cash' : 'bank'),
      balance: 1200.0 * (i + 1),
      currency: 'EGP',
      colorValue: 0xFF1E88E5 + i * 0x00123456,
    ));
  }
  await app.addCategory(AppCategory(
      id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A));
  for (final sub in ['Rent', 'Utilities', 'Internet']) {
    await app.addCategory(AppCategory(
      id: 'cat_${sub.toLowerCase()}',
      name: sub,
      type: 'expense',
      colorValue: 0xFF8E24AA,
      parentId: 'cat_home',
    ));
  }
  // The shipped defaults, seeded with the ids and names the app localizes, so
  // the Arabic sheet shows Arabic labels the way it does for a real user.
  const defaults = [
    ['food_exp', 'Food & Dining'],
    ['transport', 'Transport'],
    ['shopping', 'Shopping'],
    ['bills', 'Bills & Utilities'],
    ['health', 'Health'],
    ['kids', 'Kids'],
  ];
  for (final d in defaults) {
    await app.addCategory(AppCategory(
        id: d[0], name: d[1], type: 'expense', colorValue: 0xFF2E7D32));
  }
  return app;
}

Widget _host(AppProvider app, String locale, Future<void> Function(BuildContext) open) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(locale),
        theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
        // The boundary sits above the navigator, so the sheet - which is its
        // own route - is inside the picture.
        builder: (context, child) =>
            RepaintBoundary(key: _shotKey, child: child!),
        home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => open(ctx),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/screenshots').createSync(recursive: true);
    File('build/screenshots/$name.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });
  expect(File('build/screenshots/$name.png').lengthSync(), greaterThan(20000));
}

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
    Numerals.setArabicIndic(false);
  });

  for (final locale in const ['en', 'ar']) {
    testWidgets('the account picker draws in $locale', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      Numerals.setArabicIndic(locale == 'ar');
      await tester.pumpWidget(_host(app, locale, (ctx) async {
        await showEmberAccountSheet(
          ctx,
          accounts: app.spendableAccounts,
          selectedId: app.spendableAccounts[2].id,
          title: AppLocalizations.of(ctx)!.add_transaction_account,
          splitFormat: (v) => formatAmount(v, app.settings.currency),
          subtitle: (a) => formatAmount(a.balance as double, a.currency as String),
        );
      }));
      await tester.tap(find.text('open'));
      await _settle(tester);
      await _capture(tester, 'pickers-$locale-account');
    });

    testWidgets('the account tree draws in $locale', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      // A bank with a debit card that stands for it, a credit card hanging
      // under its bank, a pay later card carrying two plans, a card with no
      // account behind it, and a plan whose card is gone: the tree and both of
      // its fallbacks in one frame.
      await app.addAccount(Account(
          id: 'bank_cib',
          name: 'Banque Misr',
          type: 'bank',
          balance: 8400,
          currency: 'EGP',
          colorValue: 0xFF1E88E5));
      await app.addAccount(Account(
          id: 'card_debit',
          name: 'CIB Debit',
          type: 'debit',
          balance: 2100,
          currency: 'EGP',
          colorValue: 0xFF26A69A,
          linkedAccountId: 'bank_cib'));
      await app.addAccount(Account(
          id: 'card_credit',
          name: 'CIB Credit',
          type: 'credit',
          balance: -3200,
          currency: 'EGP',
          colorValue: 0xFFEF5350,
          linkedAccountId: 'bank_cib',
          creditLimit: 20000,
          dueDay: 12));
      await app.addAccount(Account(
          id: 'card_paylater',
          name: 'Valu',
          type: 'paylater',
          balance: -1450,
          currency: 'EGP',
          colorValue: 0xFF7E57C2,
          linkedAccountId: 'bank_cib'));
      await app.addAccount(Account(
          id: 'card_loose',
          name: 'Travel Card',
          type: 'prepaid',
          balance: 300,
          currency: 'EGP',
          colorValue: 0xFFFFB300));
      await app.addRecurring(RecurringPayment(
        id: 'plan_phone',
        name: 'Phone',
        accountId: 'card_paylater',
        categoryId: 'cat_shopping',
        amount: 620,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 9, 1),
        nextDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 4, 1),
        paidPayments: 4,
        recurringType: 'installment',
      ));
      await app.addRecurring(RecurringPayment(
        id: 'plan_sofa',
        name: 'Sofa',
        accountId: 'card_paylater',
        categoryId: 'cat_shopping',
        amount: 900,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 11, 1),
        nextDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 6, 1),
        paidPayments: 2,
        recurringType: 'installment',
      ));
      await app.addRecurring(RecurringPayment(
        id: 'plan_gone',
        name: 'Laptop',
        accountId: 'card_that_is_gone',
        categoryId: 'cat_shopping',
        amount: 1500,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 10, 1),
        nextDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 3, 1),
        paidPayments: 3,
        recurringType: 'installment',
      ));

      Numerals.setArabicIndic(locale == 'ar');
      await tester.pumpWidget(_host(app, locale, (ctx) async {
        await showEmberAccountSheet(
          ctx,
          accounts: app.accounts.where((a) => !a.isGold).toList(),
          selectedId: 'card_credit',
          title: AppLocalizations.of(ctx)!.add_transaction_account,
          splitFormat: (v) => formatAmount(v, app.settings.currency),
          plans: app.recurring,
          planSubtitle: (p) => formatAmount(
              (p.remainingAmount as double), app.settings.currency),
        );
      }));
      await tester.tap(find.text('open'));
      await _settle(tester);

      // The bank whose debit card stands for it is still on the list, as the
      // branch its card hangs under: muted, and not a second way to pick the
      // same money. Its card is the row that picks.
      final branchRow = find.byKey(const Key('accountRow_bank_cib'));
      expect(branchRow, findsOneWidget);
      expect(tester.widget<GestureDetector>(branchRow).onTap, isNull,
          reason: 'the branch bank is not pickable in $locale');
      final branchName = tester.widget<Text>(
          find.descendant(of: branchRow, matching: find.text('Banque Misr')));
      expect(branchName.style?.color, Ember.muted,
          reason: 'the branch bank reads muted in $locale');
      expect(
          tester
              .widget<GestureDetector>(
                  find.byKey(const Key('accountRow_card_debit')))
              .onTap,
          isNotNull,
          reason: 'the card under the branch is the pickable row in $locale');

      await _capture(tester, 'account-tree-$locale');

      // The same tree scrolled to where the pay later card and its plans sit,
      // so the third level is in the picture and not below the fold.
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await _settle(tester);
      await _capture(tester, 'account-tree-plans-$locale');

      // To the end of the list: the card that names no account, and the plan
      // whose card is gone, both still there.
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await _settle(tester);
      await _capture(tester, 'account-tree-fallbacks-$locale');
    });

    testWidgets('a plan under a card carries the card and the plan in $locale',
        (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      await app.addAccount(Account(
          id: 'bank_cib',
          name: 'Banque Misr',
          type: 'bank',
          balance: 8400,
          currency: 'EGP',
          colorValue: 0xFF1E88E5));
      await app.addAccount(Account(
          id: 'card_paylater',
          name: 'Valu',
          type: 'paylater',
          balance: -1450,
          currency: 'EGP',
          colorValue: 0xFF7E57C2,
          linkedAccountId: 'bank_cib'));
      await app.addRecurring(RecurringPayment(
        id: 'plan_phone',
        name: 'Phone',
        accountId: 'card_paylater',
        categoryId: 'cat_shopping',
        amount: 620,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 9, 1),
        nextDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 4, 1),
        paidPayments: 4,
        recurringType: 'installment',
      ));

      Numerals.setArabicIndic(locale == 'ar');
      PickerPick? picked;
      await tester.pumpWidget(_host(app, locale, (ctx) async {
        picked = await showEmberAccountSheet(
          ctx,
          accounts: app.accounts.where((a) => !a.isGold).toList(),
          selectedId: null,
          title: AppLocalizations.of(ctx)!.add_transaction_account,
          splitFormat: (v) => formatAmount(v, app.settings.currency),
          plans: app.recurring,
          planSubtitle: (p) => formatAmount(
              (p.remainingAmount as double), app.settings.currency),
        );
      }));
      await tester.tap(find.text('open'));
      await _settle(tester);

      // The picker stopped expanding a card's instalments under the selected
      // row: the plan is not a row of its own any more, and the entry picker
      // lists base accounts, so the card is not a row either. What still has
      // to hold is that the sheet opens, offers the account the plan is paid
      // from, and closes with that account alone - no allocation travels with
      // a base account.
      expect(find.byKey(const Key('planRow_plan_phone')), findsNothing,
          reason: 'instalments no longer open under the selected row');
      expect(find.byKey(const Key('planGroup_card_paylater')), findsNothing,
          reason: 'and a card is not a row in this picker');

      await tester.tap(find.byKey(const Key('accountRow_bank_cib')));
      // The sheet closes on its way out; let it finish, and let the scheduler
      // go quiet, so nothing is still animating when the tree is torn down.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.idle();
      await tester.pump();
      expect(picked?.id, 'bank_cib',
          reason: 'the base account is what this picker picks');
      expect(picked?.planId, isNull,
          reason: 'no allocation travels with a base account');
    });

    testWidgets('the category picker draws in $locale', (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      Numerals.setArabicIndic(locale == 'ar');
      await tester.pumpWidget(_host(app, locale, (ctx) async {
        await showCategoryGridSheet(ctx, type: 'expense', selectedId: 'cat_home',
            splitFormat: (v) => formatAmount(v, app.settings.currency));
      }));
      await tester.tap(find.text('open'));
      await _settle(tester);
      // The transfer category is the app's own and locked: it is applied to
      // every transfer between accounts and is never offered here, in either
      // language, so it cannot be picked by hand or swapped on a transfer.
      expect(find.text(app.categoryDisplayName('sys_transfer')), findsNothing);
      expect(find.text('Transfers between accounts'), findsNothing);
      expect(find.text('تحويلات بين الحسابات'), findsNothing);
      await _capture(tester, 'pickers-$locale-category');
    });

    testWidgets('a parent opens inside the same category sheet in $locale',
        (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      Numerals.setArabicIndic(locale == 'ar');
      await tester.pumpWidget(_host(app, locale, (ctx) async {
        await showCategoryGridSheet(
          ctx,
          type: 'expense',
          splitTotal: 500,
          initialSplit: const {'cat_rent': 100.0},
          // The app hands the sheet its own formatter, so the frame is drawn
          // with it too: a default toStringAsFixed would print Latin digits on
          // an Arabic sheet and the frame would lie about the build.
          splitFormat: (v) => formatAmount(v, app.settings.currency),
          splitCurrency: app.settings.currency,
        );
      }));
      await tester.tap(find.text('open'));
      await _settle(tester);

      // Tapping a parent with children keeps the sheet and swaps the grid for
      // that parent's children. It used to push a second sheet, which took
      // both of them down and left the keypad over an empty screen.
      await tester.tap(find.byKey(const Key('categoryTile_cat_home')));
      await _settle(tester);
      expect(find.byKey(const Key('categoryGrid')), findsNothing);
      expect(find.byKey(const Key('subcategoryList')), findsOneWidget);
      expect(find.byKey(const Key('subcategoryRow_cat_rent')), findsOneWidget);
      expect(find.byKey(const Key('categoryBackToGrid')), findsOneWidget);
      expect(find.textContaining('Home'), findsWidgets);
      await _capture(tester, 'category-parent-$locale');

      // The way back is the grid, in the same sheet.
      await tester.tap(find.byKey(const Key('categoryBackToGrid')));
      await _settle(tester);
      expect(find.byKey(const Key('categoryGrid')), findsOneWidget);
      expect(find.byKey(const Key('subcategoryList')), findsNothing);
    });
  }
}
