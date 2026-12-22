// Draws the four pop-ups this release changes — the split breakdown, the
// transfer dialog, the certificate dialog and the advanced filters — in both
// languages, once per pop-up direction. The direction is assigned before the
// theme is built, because the theme carries the surface colour and the corner
// radius; the frames are the choice, and the test only guarantees each one
// actually opened.
import 'dart:convert';
import 'dart:io';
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
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/widgets/ember_date_sheet.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter =
      FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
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

String _catNamed(AppProvider app, String needle, {String type = 'expense'}) {
  final ofType =
      app.categories.where((c) => c.type == type && !c.isSubcategory).toList();
  final match = ofType.where((c) =>
      c.id.toLowerCase().contains(needle.toLowerCase()) ||
      c.name.toLowerCase().contains(needle.toLowerCase()));
  if (match.isNotEmpty) return match.first.id;
  return ofType.isNotEmpty ? ofType.first.id : app.categories.first.id;
}

/// The same week of entries the ledger frames use, so a pop-up drawn here can
/// be compared with the frame that shipped it.
Widget _wrap(AppProvider app, String lang, Widget home, {bool dark = false}) =>
    RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          // Dark with AMOLED is what a themed screen sits on in dark mode: the
          // page is black, so a tint has to read against black rather than
          // against a light sheet.
          theme: buildTheme(
              seed: 'violet',
              dark: dark,
              amoled: dark,
              appFont: 'inter'),
          home: home,
        ),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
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

/// A bill someone else was in, written through the same path the app uses:
/// the bill is one expense from CIB, Baba's 200 lands in Cash, and Mohand's
/// 100 becomes a receivable against him.
Future<AppProvider> _seedBill() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF43A047));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final bills = _catNamed(app, 'bills');
  final salary = _catNamed(app, 'income', type: 'income');

  await app.addTransaction(AppTransaction(
    id: 'tx_salary',
    type: 'income',
    amount: 21000,
    description: 'الراتب',
    accountId: 'acc_cib',
    categoryId: salary,
    date: today.add(const Duration(hours: 8, minutes: 5)),
  ));

  await app.addTransaction(
    AppTransaction(
      id: 'tx_bill',
      type: 'expense',
      amount: 800,
      description: 'الإنترنت',
      accountId: 'acc_cib',
      categoryId: bills,
      date: today.add(const Duration(hours: 18, minutes: 20)),
    ),
    shares: [
      const BillShare(
          id: 'bs_baba',
          transactionId: '',
          name: 'بابا',
          amount: 200,
          kind: kBillSharePaid,
          accountId: 'acc_cash'),
      const BillShare(
          id: 'bs_mohand',
          transactionId: '',
          name: 'مهند',
          amount: 100,
          kind: kBillShareOwed),
    ],
  );
  return app;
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
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('Bill funding ($lang)', (tester) async {
      await _loadFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seedBill();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        // The provider re-applies the saved language when it loads, so the
        // language goes where the app reads it, not only into the setter.
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
        Numerals.setLanguageCode('en');
      });

      final bill = app.transactions.firstWhere((t) => t.id == 'tx_bill');
      final lines = app.billSharesFor('tx_bill');

      // The money, exactly as the model says it should land.
      expect(lines.length, 2, reason: 'two lines on the bill');
      expect(app.accountById('acc_cib')!.balance, 26400 + 21000 - 800,
          reason: 'CIB carries the whole bill');
      expect(app.accountById('acc_cash')!.balance, 4850 + 200,
          reason: "Baba's 200 came in as cash");
      expect(app.ownShareOf(bill), 500, reason: 'his own share of the bill');

      final mohandLine = lines.firstWhere((s) => s.name == 'مهند');
      final receivable = app.lended.firstWhere((l) => l.id == mohandLine.lendedId,
          orElse: () => throw StateError('no receivable written'));
      expect(receivable.amount, 100);
      expect(receivable.type, 'lent');
      expect(receivable.dueDate, isNull, reason: 'due date defaults to open');

      // The contribution is money in, but it is not income: the bill is the
      // spending and Baba's part is not a second earning.
      final inflow = app.transactions.firstWhere(
          (t) => t.categoryId == 'sys_bill_share',
          orElse: () => throw StateError('no inflow written'));
      expect(inflow.amount, 200);
      expect(app.isExcludedFromReporting(inflow), isTrue);

      // 1. The bill as it is entered.
      await tester.pumpWidget(_wrap(app, lang, const AddTransactionScreen()));
      await _settle(tester);
      final hide = find.byIcon(Icons.keyboard_hide_outlined);
      if (hide.evaluate().isNotEmpty) {
        await tester.tap(hide.first);
        await _settle(tester);
      }
      // Every row that can be on or off is on the form, whether it is on or
      // not: nothing hides until it is switched on.
      expect(find.byKey(const Key('billSquare')), findsOneWidget);
      expect(find.byKey(const Key('feeChip')), findsOneWidget,
          reason: 'the fee lives inside the amount card now');
      // Repeat and Withdraw left the list: repeat is the icon in the amount
      // card now, and the withdraw row is gone outright.
      expect(find.byKey(const Key('repeatRow')), findsNothing);
      expect(find.byKey(const Key('flowRow')), findsNothing);
      expect(find.byKey(const Key('repeatIcon')), findsOneWidget);
      // A future date is the only way to make an entry upcoming.
      expect(find.byKey(const Key('upcomingRow')), findsNothing);
      await _capture(tester, 'entry-rows-$lang');

      // The Note sheet, with its field focused: the state lives inside the
      // field's own shape and the button takes the sheet's radius.
      await tester.tap(find.byKey(const Key('noteRow')));
      await _settle(tester);
      await _capture(tester, 'note-sheet-after-$lang');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await _settle(tester);

      // The bill is a row now, and its work happens in its own sheet.
      final billRow = find.byKey(const Key('billSquare'));
      await tester.ensureVisible(billRow);
      await _settle(tester);
      await tester.tap(billRow);
      await _settle(tester);
      expect(find.byKey(const Key('billSheet')), findsOneWidget);
      await _capture(tester, 'bill-sheet-$lang');

      // 2. The folded ledger: the bill is the only row it adds.
      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      await _capture(tester, 'bill-ledger-$lang');
      expect(find.text(bill.description), findsOneWidget,
          reason: 'one row for the bill, not three');
      expect(find.text('200.00 EGP'), findsNothing,
          reason: 'the inflow is folded into the bill');

      // 3. The bill opened again: its lines are on the form, ready to correct.
      await tester.pumpWidget(
          _wrap(app, lang, AddTransactionScreen(existing: bill)));
      await _settle(tester);
      // The sheet the step above opened is still on the navigator, and the
      // tap that used to reach the pad now lands on its barrier and dismisses
      // it. Both are cleared here before the form is used again: the sheet is
      // popped, then the one toggle at the bottom left edge puts the pad away.
      while (find.byKey(const Key('billSheet')).evaluate().isNotEmpty) {
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await _settle(tester);
      }
      final editHide = find.byIcon(Icons.keyboard_hide_outlined);
      if (editHide.evaluate().isNotEmpty) {
        await tester.tap(editHide.first, warnIfMissed: false);
        await _settle(tester);
      }
      // The people and their parts live in the bill's own sheet now.
      final editRow = find.byKey(const Key('billSquare'));
      await tester.ensureVisible(editRow);
      await _settle(tester);
      await tester.tap(editRow);
      await _settle(tester);
      expect(find.byKey(const Key('billOwnShare')), findsOneWidget);
      await _capture(tester, 'bill-sheet-edit-$lang');
      await tester.tap(find.byKey(const Key('billDone')));
      await _settle(tester);

      // 4. Correcting a bill replaces its lines, and what the old lines wrote
      // is taken back out first, so nothing is left doubled.
      await app.setBillSharesFor(bill, [
        BillShare(
            id: '',
            transactionId: bill.id,
            name: 'بابا',
            amount: 300,
            kind: kBillSharePaid,
            accountId: 'acc_cash'),
      ]);
      expect(app.billSharesFor(bill.id).length, 1);
      expect(app.accountById('acc_cash')!.balance, 4850 + 300,
          reason: 'the corrected line replaces the old inflow');
      expect(app.lended.where((l) => l.id == mohandLine.lendedId).isEmpty,
          isTrue,
          reason: 'the dropped receivable is gone');
      // The provider schedules a widget refresh and a snapshot; let them land
      // inside the test's clock rather than after it.
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('Detail card ($lang)', (tester) async {
      await _loadFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seedBill();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        // The provider re-applies the saved language when it loads, so the
        // language goes where the app reads it, not only into the setter.
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
        Numerals.setLanguageCode('en');
      });

      final salary = app.transactions.firstWhere((t) => t.id == 'tx_salary');
      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      await tester.tap(find.text(salary.description).first);
      await _settle(tester);
      expect(find.byKey(const Key('transactionDetailCard')), findsOneWidget);
      expect(find.byType(AddTransactionScreen), findsNothing,
          reason: 'the form stays shut until Edit');
      expect(find.byKey(const Key('transactionDetailBill')), findsNothing,
          reason: 'an entry with no people carries no bill section');
      await _capture(tester, 'detail-entry-$lang');
    });

    testWidgets('Bill detail card ($lang)', (tester) async {
      await _loadFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seedBill();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        // The provider re-applies the saved language when it loads, so the
        // language goes where the app reads it, not only into the setter.
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
        Numerals.setLanguageCode('en');
      });

      final bill = app.transactions.firstWhere((t) => t.id == 'tx_bill');
      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      await tester.tap(find.text(bill.description).first);
      await _settle(tester);
      expect(find.byKey(const Key('transactionDetailCard')), findsOneWidget);
      expect(find.byKey(const Key('transactionDetailBill')), findsOneWidget,
          reason: "a bill's people read on the card");
      await _capture(tester, 'detail-bill-$lang');

      // Edit sits on the card, and the editor waits for it.
      expect(find.byKey(const Key('transactionDetailEdit')), findsOneWidget);
      expect(find.byType(AddTransactionScreen), findsNothing,
          reason: 'the editor waits for Edit');
    });

    testWidgets('Edit chips ($lang)', (tester) async {
      await _loadFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seedBill();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        // The provider re-applies the saved language when it loads, so the
        // language goes where the app reads it, not only into the setter.
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
        Numerals.setLanguageCode('en');
      });

      final bill = app.transactions.firstWhere((t) => t.id == 'tx_bill');
      await tester.pumpWidget(
          _wrap(app, lang, AddTransactionScreen(existing: bill)));
      await _settle(tester);
      final hide = find.byIcon(Icons.keyboard_hide_outlined);
      if (hide.evaluate().isNotEmpty) {
        await tester.tap(hide.first);
        await _settle(tester);
      }
      // The controls an existing entry needs are rows on the form, not chips
      // under it.
      expect(find.byKey(const Key('billSquare')), findsOneWidget,
          reason: 'an existing entry can take a bill split');
      expect(find.byKey(const Key('entryReviewBox')), findsOneWidget,
          reason: 'the form ends in one review box');
      await tester.ensureVisible(find.byKey(const Key('entryReviewBox')));
      await _settle(tester);
      await _capture(tester, 'edit-rows-$lang');
    });

    testWidgets('The repeat rule opens from an edited entry ($lang)',
        (tester) async {
      await _loadFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seedBill();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        // The provider re-applies the saved language when it loads, so the
        // language goes where the app reads it, not only into the setter.
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
        Numerals.setLanguageCode('en');
      });

      // An entry that came from a rule, so the mark has a rule to open.
      final today = DateTime.now();
      await app.addRecurring(RecurringPayment(
        id: 'rep_net',
        name: 'Internet',
        accountId: 'acc_cib',
        categoryId: _catNamed(app, 'bills'),
        amount: 800,
        paymentType: 'expense',
        freqVal: 1,
        freqUnit: 'months',
        startDate: today,
        nextDate: today.add(const Duration(days: 30)),
        endDate: null,
      ));
      await app.addTransaction(AppTransaction(
        id: 'tx_net',
        type: 'expense',
        amount: 800,
        description: 'Internet',
        accountId: 'acc_cib',
        categoryId: _catNamed(app, 'bills'),
        date: today,
        recurringId: 'rep_net',
      ));

      final tx = app.transactions.firstWhere((t) => t.id == 'tx_net');
      await tester.pumpWidget(
          _wrap(app, lang, AddTransactionScreen(existing: tx)));
      await _settle(tester);
      final hide = find.byIcon(Icons.keyboard_hide_outlined);
      if (hide.evaluate().isNotEmpty) {
        await tester.tap(hide.first);
        await _settle(tester);
      }

      // The mark is live on an edited entry and opens the rule it belongs to.
      await tester.tap(find.byKey(const Key('repeatIcon')));
      await _settle(tester);
      await _capture(tester, 'repeat-rule-$lang');
      expect(find.byKey(const Key('repeatSheetTitle')), findsOneWidget);
      expect(find.byKey(const Key('repeatSheetSwitch')), findsOneWidget);
    });

    testWidgets('Upcoming rows ($lang)', (tester) async {
      await _loadFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seedBill();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        // The provider re-applies the saved language when it loads, so the
        // language goes where the app reads it, not only into the setter.
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
        Numerals.setLanguageCode('en');
      });

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      // The salary entry sits nine days out, so its day row is a moving key.
      // Built from the fixture, never typed as a date: a literal here only
      // matches on the calendar day it was written.
      final salaryDay = today.add(const Duration(days: 9));
      final salaryKey =
          'comingDate_${salaryDay.year}-${salaryDay.month}-${salaryDay.day}';
      final cats = app.userCategories
          .where((c) => c.type == 'expense' && !c.isSubcategory)
          .toList();
      final incomeCats =
          app.userCategories.where((c) => c.type == 'income').toList();
      // Three ahead of today, one of them income, and one inside two days.
      await app.addTransaction(AppTransaction(
        id: 'tx_up1',
        type: 'expense',
        amount: 800,
        description: 'Internet bill',
        accountId: 'acc_cib',
        categoryId: cats.first.id,
        date: today.add(const Duration(days: 5)),
      ));
      await app.addTransaction(AppTransaction(
        id: 'tx_up2',
        type: 'income',
        amount: 21000,
        description: 'Salary',
        accountId: 'acc_cib',
        categoryId: incomeCats.isEmpty ? cats.first.id : incomeCats.first.id,
        date: today.add(const Duration(days: 9)),
      ));
      await app.addTransaction(AppTransaction(
        id: 'tx_up3',
        type: 'expense',
        amount: 1500,
        description: 'Phone bill',
        accountId: 'acc_cib',
        categoryId: cats.first.id,
        date: today.add(const Duration(days: 1, hours: 6)),
        settled: false,
      ));

      // Ahead of today is what makes them pending; the app sets that itself
      // when the entry is saved, so the seed marks them the same way.
      for (final id in const ['tx_up1', 'tx_up2', 'tx_up3']) {
        final t = app.transactions.firstWhere((x) => x.id == id);
        await app.updateTransaction(t.copyWith(settled: false), t);
      }
      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      // No future entry sits in the list at all. Two quiet lines are the way
      // in: the ones inside 48 hours, and the dates further out.
      expect(find.byKey(const Key('upcomingSection')), findsNothing);
      expect(find.text('Phone bill'), findsNothing);
      expect(find.byKey(const Key('soonLine')), findsOneWidget);
      expect(find.byKey(const Key('comingLine')), findsOneWidget);
      await _capture(tester, 'list-future-$lang');

      // Due soon: one level, straight to the entries.
      await tester.tap(find.byKey(const Key('soonLine')));
      await _settle(tester);
      await _capture(tester, 'coming-soon-$lang');
      await tester.tap(find.text('Phone bill'));
      await _settle(tester);
      expect(find.byKey(const Key('transactionDetailPay')), findsOneWidget);
      await _capture(tester, 'detail-pending-$lang');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await _settle(tester);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await _settle(tester);

      // Further out: the dates first, each with its total, then the day.
      await tester.tap(find.byKey(const Key('comingLine')));
      await _settle(tester);
      await _capture(tester, 'coming-dates-$lang');
      // The card at rest, then the same card dragged up by its header.
      await _capture(tester, 'coming-rest-$lang');
      await tester.fling(find.byKey(const Key('popupHeader')), const Offset(0, -300), 1200);
      await _settle(tester);
      expect(find.byKey(Key(salaryKey)), findsOneWidget);
      await _capture(tester, 'coming-dragged-$lang');
      await tester.tap(find.byKey(Key(salaryKey)));
      await _settle(tester);
      await _capture(tester, 'coming-day-$lang');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await _settle(tester);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await _settle(tester);

      // The gesture: down once brings the tall card back to its content's
      // height, down again past the bottom closes it.
      await tester.tap(find.byKey(const Key('comingLine')));
      await _settle(tester);
      await tester.fling(
          find.byKey(const Key('popupHeader')), const Offset(0, -300), 1200);
      await _settle(tester);
      await tester.fling(
          find.byKey(const Key('popupHeader')), const Offset(0, 300), 1200);
      await _settle(tester);
      expect(find.byKey(Key(salaryKey)), findsOneWidget,
          reason: 'one drag down returns the card, it does not close it');
      await tester.fling(
          find.byKey(const Key('popupHeader')), const Offset(0, 300), 1200);
      await _settle(tester);
      expect(find.byKey(Key(salaryKey)), findsNothing,
          reason: 'the second drag down closes the popup');
    });

    testWidgets('Date and time in one sheet ($lang)', (tester) async {
      await _loadFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seedBill();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        // The provider re-applies the saved language when it loads, so the
        // language goes where the app reads it, not only into the setter.
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
        Numerals.setLanguageCode('en');
      });

      final bill = app.transactions.firstWhere((t) => t.id == 'tx_bill');
      await tester.pumpWidget(
          _wrap(app, lang, AddTransactionScreen(existing: bill)));
      await _settle(tester);
      final hide = find.byIcon(Icons.keyboard_hide_outlined);
      if (hide.evaluate().isNotEmpty) {
        await tester.tap(hide.first);
        await _settle(tester);
      }

      // The date row opens one sheet carrying the calendar, the hour, the
      // minute and the AM/PM marker: the day and the time finish together.
      final ctx = tester.element(find.byType(AddTransactionScreen));
      showEmberDateTimeSheet(ctx, initial: bill.date);
      await _settle(tester);
      expect(find.byKey(const Key('dateTimeCalendar')), findsOneWidget);
      expect(find.byKey(const Key('dateTimeNext')), findsOneWidget);

      // The day numbers go through the numerals layer: Arabic-Indic in
      // Arabic, Latin in English.
      final one = Numerals.digits('1');
      expect(find.descendant(
              of: find.byKey(const Key('day-1')), matching: find.text(one)),
          findsOneWidget,
          reason: 'day 1 is written in the language\'s numerals');

      // 1 December 2026 is a Tuesday, so it shares a column with the 8th and
      // sits in a different one from the 2nd - in both directions.
      final x1 = tester.getCenter(find.byKey(const Key('day-1'))).dx;
      final x2 = tester.getCenter(find.byKey(const Key('day-2'))).dx;
      final x8 = tester.getCenter(find.byKey(const Key('day-8'))).dx;
      expect((x1 - x8).abs() < 0.5, isTrue,
          reason: 'the 1st and the 8th are the same weekday, so the same column');
      expect((x1 - x2).abs() > 1, isTrue,
          reason: 'the 1st and the 2nd are different columns');

      // The number grid and the weekday header have to agree column by column:
      // Tuesday first in English (Sunday-first) and fourth in Arabic
      // (Saturday-first), Monday second and third. A reader in Arabic reads
      // the header as a sentence, so a grid one column off is visible at once.
      final tueCol = lang == 'ar' ? 3 : 2;
      final monCol = lang == 'ar' ? 2 : 1;
      double colX(int i) =>
          tester.getCenter(find.byKey(Key('weekday-$i'))).dx;
      expect((x1 - colX(tueCol)).abs() < 0.5, isTrue,
          reason: 'the 1st sits in the Tuesday column of the header');
      final x21 = tester.getCenter(find.byKey(const Key('day-21'))).dx;
      expect((x21 - colX(monCol)).abs() < 0.5, isTrue,
          reason: 'the 21st sits in the Monday column of the header');
      await _capture(tester, 'date-time-$lang');

      // The flow: the date, then Next, then the time. The sheet draws no dial
      // of its own any more; the time line opens the framework picker, which
      // entry_time_step_test covers in both languages.
      await tester.tap(find.byKey(const Key('dateTimeNext')));
      await _settle(tester);
      await _capture(tester, 'date-time-time-$lang');
      expect(find.byKey(const Key('dateTimeTimeField')), findsOneWidget);
      expect(find.byKey(const Key('dateTimeDial')), findsNothing);
      expect(find.byKey(const Key('dateTimeDone')), findsOneWidget);
    });

    testWidgets('Pickers ($lang)', (tester) async {
      await _loadFonts();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seedBill();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
        // The provider re-applies the saved language when it loads, so the
        // language goes where the app reads it, not only into the setter.
        SharedPreferences.setMockInitialValues({
          'settings': jsonEncode({'languageCode': 'en'}),
        });
        Numerals.setLanguageCode('en');
      });

      final bill = app.transactions.firstWhere((t) => t.id == 'tx_bill');
      await tester.pumpWidget(
          _wrap(app, lang, AddTransactionScreen(existing: bill)));
      await _settle(tester);
      final hide = find.byIcon(Icons.keyboard_hide_outlined);
      if (hide.evaluate().isNotEmpty) {
        await tester.tap(hide.first);
        await _settle(tester);
      }

      // The category sheet: two ways through it at the top, and the parents
      // in a grid rather than a column.
      await tester.tap(find.byIcon(Icons.sell_outlined).first);
      await _settle(tester);
      expect(find.byKey(const Key('pickerModeMultiple')), findsOneWidget);
      expect(find.byKey(const Key('pickerModeSingle')), findsOneWidget);
      expect(find.byKey(const Key('categoryGrid')), findsOneWidget);

      // Multiple: a parent opens its own screen, a subcategory asks for the
      // amount, and the choice comes back with the figure on the tile.
      await tester.tap(find.byKey(const Key('pickerModeMultiple')));
      await _settle(tester);
      final parents = app.userCategories
          .where((c) => c.type == 'expense' && !c.isSubcategory)
          .toList();
      final withKids = parents.firstWhere(
          (p) => app.userCategories.any((c) => c.parentId == p.id),
          orElse: () => parents.first);
      await tester.tap(find.byKey(Key('categoryTile_${withKids.id}')));
      await _settle(tester);
      final kids = app.userCategories
          .where((c) => c.parentId == withKids.id)
          .toList();
      if (kids.isNotEmpty) {
        expect(find.byKey(Key('subcategoryRow_${kids.first.id}')),
            findsOneWidget);
        await _capture(tester, 'picker-subcategory-$lang');
        await tester.tap(find.byKey(Key('subcategoryRow_${kids.first.id}')));
        await _settle(tester);
        expect(find.byKey(const Key('pickerAmountField')), findsOneWidget);
        await _capture(tester, 'picker-amount-$lang');
        await tester.enterText(
            find.byKey(const Key('pickerAmountField')), '400');
        await tester.tap(find.byKey(const Key('pickerAmountDone')));
        await _settle(tester);
      }
      await _capture(tester, 'picker-multiple-$lang');

      // Pick 1 after amounts are in: it says the split goes, and does not
      // block.
      await tester.tap(find.byKey(const Key('pickerModeSingle')));
      await _settle(tester);
      expect(find.byKey(const Key('pickerVoidWarning')), findsOneWidget);
      await _capture(tester, 'picker-single-$lang');
      await tester.tapAt(const Offset(360, 120));
      await _settle(tester);

      // The account sheet carries the same two ways through it.
      await tester.tap(
          find.byIcon(Icons.account_balance_wallet_outlined).first);
      await _settle(tester);
      expect(find.byKey(const Key('pickerModeMultiple')), findsOneWidget);
      await tester.tap(find.byKey(const Key('pickerModeMultiple')));
      await _settle(tester);
      final accs = app.spendableAccounts;
      await tester.tap(find.byKey(Key('accountRow_${accs.first.id}')));
      await _settle(tester);
      if (find.byKey(const Key('pickerAmountField')).evaluate().isNotEmpty) {
        await tester.enterText(
            find.byKey(const Key('pickerAmountField')), '300');
        await tester.tap(find.byKey(const Key('pickerAmountDone')));
        await _settle(tester);
      }
      await _capture(tester, 'picker-account-multiple-$lang');
      await tester.tapAt(const Offset(360, 120));
      await _settle(tester);

      expect(find.byKey(const Key('pickerVoidWarning')), findsNothing);
    });
  }
}
