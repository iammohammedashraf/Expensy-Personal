// Draws the four pop-ups this release changes — the split breakdown, the
// transfer dialog, the certificate dialog and the advanced filters — in both
// languages, once per pop-up direction. The direction is assigned before the
// theme is built, because the theme carries the surface colour and the corner
// radius; the frames are the choice, and the test only guarantees each one
// actually opened.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/settings_screen.dart';
import 'package:expensy/screens/theming_screen.dart';
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/theme_tints.dart';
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
Future<AppProvider> _seed() async {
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
  await app.addAccount(Account(
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    balance: -7420.5,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    creditLimit: 60000,
    statementDay: 25,
    dueDay: 10,
  ));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final food = _catNamed(app, 'food');
  final shopping = _catNamed(app, 'shopping');
  final transport = _catNamed(app, 'transport');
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
  await app.addTransaction(AppTransaction(
    id: 'tx_coffee',
    type: 'expense',
    amount: 65,
    description: 'Starbucks',
    accountId: 'acc_cash',
    categoryId: food,
    date: today.add(const Duration(hours: 9, minutes: 15)),
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_groceries',
    type: 'expense',
    amount: 1840,
    description: 'Carrefour',
    accountId: 'acc_cib',
    categoryId: food,
    date: today.add(const Duration(hours: 19, minutes: 42)),
  ));

  final yesterday = today.subtract(const Duration(days: 1));
  await app.addTransaction(
    AppTransaction(
      id: 'tx_split',
      type: 'expense',
      amount: 600,
      description: 'Metro',
      accountId: 'acc_cib',
      categoryId: food,
      date: yesterday.add(const Duration(hours: 10)),
    ),
    splits: [
      TransactionSplit(
        id: 'sp_1',
        transactionId: 'tx_split',
        categoryId: food,
        amount: 400,
        note: 'مشتريات الأسبوع',
      ),
      TransactionSplit(
        id: 'sp_2',
        transactionId: 'tx_split',
        categoryId: shopping,
        amount: 200,
        note: 'منظفات',
      ),
    ],
  );
  await app.addTransfer(
    fromId: 'acc_cib',
    toId: 'acc_cash',
    fromAmount: 1000,
    feeAmount: 10,
    feeAccountId: 'acc_cib',
    date: yesterday.add(const Duration(hours: 12)),
  );
  await app.addTransaction(AppTransaction(
    id: 'tx_fuel',
    type: 'expense',
    amount: 320,
    description: 'Total',
    accountId: 'acc_cib',
    categoryId: transport,
    date: yesterday.add(const Duration(hours: 17, minutes: 20)),
  ));

  await app.addLendedPerson(
      LendedPerson(id: 'p_ahmed', name: 'أحمد', colorValue: 0xFF2E7D32));
  await app.addLended(LendedMoney(
    id: 'l_1',
    personId: 'p_ahmed',
    amount: 500,
    type: 'lent',
    accountId: 'acc_cib',
    date: today.subtract(const Duration(days: 3)).add(const Duration(hours: 14)),
    dueDate: today.add(const Duration(days: 5)),
    currency: 'EGP',
  ));

  await app.addRecurring(RecurringPayment(
    id: 'rec_net',
    name: 'Internet',
    accountId: 'acc_cib',
    categoryId: bills,
    amount: 249.99,
    freqVal: 1,
    freqUnit: 'months',
    startDate: today.subtract(const Duration(days: 200)),
    nextDate: today,
    paidPayments: 6,
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_net',
    type: 'expense',
    amount: 249.99,
    description: 'Vodafone',
    accountId: 'acc_cib',
    categoryId: bills,
    recurringId: 'rec_net',
    date: today.subtract(const Duration(days: 6)).add(const Duration(hours: 9)),
  ));

  await app.addCertificate(Certificate(
    id: 'cert_1',
    name: 'شهادة CIB',
    amount: 50000,
    currency: 'EGP',
    startDate: today.subtract(const Duration(days: 30)),
    endDate: today.add(const Duration(days: 335)),
    interestRate: 0,
    collectionType: 'monthly',
    collectionDay: 12,
    accountId: 'acc_cib',
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';
  return app;
}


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
      Numerals.setLanguageCode(lang);
      addTearDown(() {
        ServiceLocalizations.setLanguageCode('en');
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
      final hide = find.byTooltip('Hide keypad');
      if (hide.evaluate().isNotEmpty) {
        await tester.tap(hide.first);
        await _settle(tester);
      }
      final pill = find.byKey(const Key('billSplitPill'));
      await tester.ensureVisible(pill);
      await _settle(tester);
      await tester.tap(pill);
      await _settle(tester);
      await _capture(tester, 'bill-add-$lang');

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
      final editHide = find.byTooltip('Hide keypad');
      if (editHide.evaluate().isNotEmpty) {
        await tester.tap(editHide.first);
        await _settle(tester);
      }
      await tester.ensureVisible(find.byKey(const Key('billOwnShare')));
      await _settle(tester);
      final editHide2 = find.byTooltip('Hide keypad');
      if (editHide2.evaluate().isNotEmpty) {
        await tester.tap(editHide2.first);
        await _settle(tester);
      }
      await tester.ensureVisible(find.byKey(const Key('billOwnShare')));
      await _settle(tester);
      await _capture(tester, 'bill-edit-$lang');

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

  }
}
