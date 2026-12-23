// Draws the ledger at three phone widths in both languages, and the three
// surfaces it opens: a split payment's breakdown, a transfer's dialog and the
// advanced filters. Every figure the frames show is asserted here first, so a
// day's total that does not add up fails the test rather than the review.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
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
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/widgets/transfer_pair_tile.dart';
import 'package:expensy/widgets/transactions/transaction_row.dart';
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

/// A seeded category by the word in its name or id, so the frames show the
/// category each entry would really carry rather than whatever sits first in
/// the list.
String _catNamed(AppProvider app, String needle, {String type = 'expense'}) {
  final ofType = app.categories
      .where((c) => c.type == type && !c.isSubcategory)
      .toList();
  final match = ofType.where((c) =>
      c.id.toLowerCase().contains(needle.toLowerCase()) ||
      c.name.toLowerCase().contains(needle.toLowerCase()));
  if (match.isNotEmpty) return match.first.id;
  return ofType.isNotEmpty ? ofType.first.id : app.categories.first.id;
}

/// A week of real entries: three today, three yesterday (one of them a split
/// payment and one a transfer with a fee), money lent three days ago and a
/// repeating bill six days back.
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

  // A certificate, so the ledger has the investment row that opens the
  // certificate dialog. Its principal is not spending, so the day's net does
  // not move when it is added.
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

Widget _wrap(AppProvider app, String lang, Widget home) =>
    RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
          home: home,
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
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('Ledger at 360, 390 and 400 ($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      for (final entry in const [
        [1080, 2400, 'ledger-1-360'],
        [1170, 2532, 'ledger-2-390'],
        [1200, 2600, 'ledger-3-400'],
      ]) {
        tester.view.physicalSize =
            Size((entry[0] as int).toDouble(), (entry[1] as int).toDouble());
        await tester.pumpWidget(
            _wrap(app, lang, const TransactionsScreen()));
        await _settle(tester);

        final l10n = AppLocalizations.of(
            tester.element(find.byType(TransactionsScreen)))!;
        // The header counts every row, on screen or not: nine of them, the
        // certificate's principal included.
        expect(
            find.text(l10n.transactions_entriesCount(9, Numerals.count(9))),
            findsOneWidget);
        // The two days a phone shows at rest.
        expect(find.text(l10n.transactions_today), findsOneWidget);
        expect(find.text(l10n.transactions_yesterday), findsOneWidget);

        // Today: 21,000.00 in, 65.00 and 1,840.00 out.
        expect(find.text(signedAmount(19095, 'EGP', '+')), findsOneWidget);
        expect(find.text(signedAmount(21000, 'EGP', '+')), findsOneWidget);
        expect(find.text(signedAmount(65, 'EGP', '-')), findsOneWidget);
        expect(find.text(signedAmount(1840, 'EGP', '-')), findsOneWidget);

        // Yesterday: 600.00 split, 1,000.00 moved with a 10.00 fee, 320.00
        // fuel. The transfer itself is not spending; its fee is.
        expect(find.text(signedAmount(930, 'EGP', '-')), findsOneWidget);
        expect(find.text(signedAmount(600, 'EGP', '-')), findsOneWidget);
        // The transfer's figure is one run with its currency, as the row draws it.
        expect(find.text(Numerals.signedRun('', formatAmount(1000, 'EGP'))),
            findsOneWidget);
        expect(
            find.text(l10n.transactions_feeTag(formatAmount(10, 'EGP'))),
            findsOneWidget);
        expect(find.text(signedAmount(320, 'EGP', '-')), findsOneWidget);

        final name = entry[2] as String;
        await _capture(tester, lang == 'en' ? name : '$name-$lang');
      }

      // One tall frame of the whole ledger, so every day card can be read in
      // one picture, and each day's total checked against its own rows.
      tester.view.physicalSize = const Size(1170, 3350);
      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      final l10n = AppLocalizations.of(
          tester.element(find.byType(TransactionsScreen)))!;
      // The restored day header names the day and its net; it does not count
      // the rows the way the rejected card did, so the count is not asserted
      // here. Every day's own net is checked below and in the frames above.
      expect(find.text(l10n.transactions_today), findsOneWidget);
      expect(find.text(l10n.transactions_yesterday), findsOneWidget);
      // The certificate's principal is a row of its own, tagged, and it does
      // not move the day's net because a deposit into a certificate is not
      // spending.
      expect(find.text('شهادة CIB'), findsOneWidget);
      // The restored row draws no separate certificate tag: the certificate is
      // named by its own category pill, whose name is the category's, so what
      // is pinned here is the row itself - its title above and its unsigned
      // figure below.
      // The deposit is a movement, not spending: no sign on the figure, and no
      // signed expense anywhere in the ledger for it.
      expect(find.text(formatAmount(50000, 'EGP')), findsOneWidget);
      expect(find.text(signedAmount(50000, 'EGP', '-')), findsNothing);
      // The lent 500.00 and the 249.99 bill: each is also its day's net.
      // The lent 500 sits alone on its day, and a day with one entry carries
      // no header total, so the figure appears once, on the row itself.
      expect(find.text(signedAmount(500, 'EGP', '-')), findsOneWidget);
      // The bill is alone on its day too, so it also appears once.
      expect(find.text(signedAmount(249.99, 'EGP', '-')), findsOneWidget);
      await _capture(
          tester, lang == 'en' ? 'ledger-full-390' : 'ledger-full-390-$lang');
    });

    testWidgets('Split breakdown ($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      final split = app.transactions.firstWhere((t) => t.id == 'tx_split');
      expect(app.getSplits('tx_split').length, 2);
      await tester.pumpWidget(
          _wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      // Opened the way a person opens it: by tapping the row.
      final row = find.text(split.description);
      // The upcoming card above the ledger can push the row past the fold.
      await Scrollable.ensureVisible(tester.element(row), alignment: 0.65);
      await _settle(tester);
      await tester.tap(row);
      await _settle(tester);

      final l10n = AppLocalizations.of(
          tester.element(find.byType(TransactionsScreen)))!;
      expect(find.text(l10n.split_transactions_breakdown), findsOneWidget);
      expect(find.text(l10n.transactions_splitParts(2, Numerals.count(2))),
          findsOneWidget);
      // Two parts of 600.00: 400.00 is 67%, 200.00 is 33%.
      expect(find.text(formatAmount(400, 'EGP')), findsOneWidget);
      expect(find.text(formatAmount(200, 'EGP')), findsOneWidget);
      expect(find.text(Numerals.percent(400 / 600 * 100)), findsOneWidget);
      expect(find.text(Numerals.percent(200 / 600 * 100)), findsOneWidget);

      await _capture(
          tester, lang == 'en' ? 'ledger-split-390' : 'ledger-split-390-$lang');
    });

    testWidgets('Transfer detail card ($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      final l10n = AppLocalizations.of(
          tester.element(find.byType(TransactionsScreen)))!;
      // Opened the way a person opens it: by tapping the transfer row, which
      // the restored ledger titles with the two accounts and an arrow.
      final row = find.textContaining('\u2192').first;
      await tester.ensureVisible(row);
      await tester.tap(row);
      await _settle(tester);

      // The card every entry opens, not a delete-only dialog: the transfer is
      // read first, and edit and delete sit where they sit on a payment.
      expect(find.byKey(const Key('transactionDetailCard')), findsOneWidget);
      expect(find.byKey(const Key('transactionDetailEdit')), findsOneWidget);
      expect(find.byKey(const Key('transactionDetailDelete')), findsOneWidget);
      // The card names its own locked category once; the ledger row behind it
      // carries the same two account names, so those are findsWidgets.
      expect(find.text(app.categoryDisplayName('sys_transfer')), findsOneWidget);
      // The two ends and the fee it carried.
      expect(find.text('CIB \u2192 Cash'), findsWidgets);
      expect(find.text(formatAmount(10, 'EGP')), findsWidgets);
      // The old dialog's only action is gone from the build.
      expect(find.text(l10n.transactions_deleteTransfer), findsNothing);

      await _capture(
          tester,
          lang == 'en'
              ? 'ledger-transfer-detail-390'
              : 'ledger-transfer-detail-390-$lang');
    });

    testWidgets('Transfer row is the height of a payment row ($lang)',
        (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);

      // The transfer row sits at the height of the payment rows beside it: a
      // fee inside the row must not make its row taller than its neighbours.
      final transfer =
          tester.getSize(find.byType(TransferPairTile).first).height;
      final paymentRow = find
          .ancestor(
              of: find.text(signedAmount(320, 'EGP', '-')),
              matching: find.byType(TransactionRow))
          .first;
      final payment = tester.getSize(paymentRow).height;
      expect(transfer, closeTo(payment, 0.5),
          reason: 'a transfer row must sit at the height of a payment row');

      await _capture(
          tester,
          lang == 'en'
              ? 'ledger-transfer-row-390'
              : 'ledger-transfer-row-390-$lang');
    });

    testWidgets('Certificate dialog ($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(
          _wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      final l10n = AppLocalizations.of(
          tester.element(find.byType(TransactionsScreen)))!;
      // Opened from the certificate's own row.
      final row = find.text('شهادة CIB');
      await tester.ensureVisible(row);
      await tester.tap(row);
      await _settle(tester);

      expect(find.text(l10n.transactions_certTitle), findsOneWidget);
      expect(find.text(l10n.transactions_viewCertificate), findsOneWidget);

      await _capture(
          tester,
          lang == 'en'
              ? 'ledger-certificate-390'
              : 'ledger-certificate-390-$lang');
    });

    testWidgets('Advanced filters ($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(1170, 2532);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(
          _wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.filter_alt_outlined));
      await _settle(tester);

      final l10n = AppLocalizations.of(
          tester.element(find.byType(TransactionsScreen)))!;
      expect(find.text(l10n.transactions_advancedFilters), findsOneWidget);
      expect(find.text(l10n.transactions_applyFilters), findsOneWidget);

      await _capture(
          tester,
          lang == 'en'
              ? 'ledger-filters-390'
              : 'ledger-filters-390-$lang');
    });
  }
}
