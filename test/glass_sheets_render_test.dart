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
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/glass.dart';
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
Future<AppProvider> _seed([String lang = 'en']) async {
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
  // AppProvider.load() syncs the language from settings, so the numeral set
  // has to be set again here or an Arabic frame renders Latin digits.
  app.settings.languageCode = lang;
  ServiceLocalizations.setLanguageCode(lang);
  // The provider re-applies the saved language when it loads, so the
  // language goes where the app reads it, not only into the setter.
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'languageCode': lang}),
  });
  Numerals.setLanguageCode(lang);
  return app;
}

Widget _wrap(AppProvider app, String lang, Widget home, {Key? key}) =>
    RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          key: key,
          debugShowCheckedModeBanner: false,
          // The app puts the blur under every pop-up from the navigator; the
          // frame has to be drawn with the same wiring or it is not the build.
          navigatorObservers: [GlassScrimObserver()],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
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

  const directions = <String, SheetSkin>{
    'A': SheetSkin.frosted,
  };

  for (final direction in directions.entries) {
    for (final lang in ['en', 'ar']) {
      testWidgets('Pop-ups ${direction.key} ($lang)', (tester) async {
        sheetSkin = direction.value;
        addTearDown(() => sheetSkin = SheetSkin.frosted);
        await _loadFonts();
        await initializeDateFormatting(lang);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        tester.view.devicePixelRatio = 3.0;
        tester.view.physicalSize = const Size(1170, 2532);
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

        final app = await _seed(lang);
        final l10nOf = () => AppLocalizations.of(
            tester.element(find.byType(TransactionsScreen)))!;

        // ── The split breakdown ────────────────────────────────────────
        await tester.pumpWidget(
            _wrap(app, lang, const TransactionsScreen(), key: const Key('s1')));
        await _settle(tester);
        final splitRow = find.text('Metro');
        // The upcoming card above the ledger can push the row past the fold.
        await Scrollable.ensureVisible(tester.element(splitRow),
            alignment: 0.65);
        await _settle(tester);
        await tester.tap(splitRow);
        await _settle(tester);
        expect(find.text(l10nOf().split_transactions_breakdown),
            findsOneWidget);
        expect(find.text(l10nOf().transactions_splitParts(2, Numerals.count(2))),
            findsOneWidget);
        await _capture(tester, 'glass-${direction.key}-split-$lang');

        // ── The transfer dialog ────────────────────────────────────────
        await tester.pumpWidget(
            _wrap(app, lang, const TransactionsScreen(), key: const Key('s2')));
        await _settle(tester);
        final transferRow = find.textContaining('→').first;
        await tester.ensureVisible(transferRow);
        await tester.tap(transferRow);
        await _settle(tester);
        expect(find.byType(Dialog), findsOneWidget);
        await _capture(tester, 'glass-${direction.key}-transfer-$lang');

        // ── The certificate dialog ─────────────────────────────────────
        await tester.pumpWidget(
            _wrap(app, lang, const TransactionsScreen(), key: const Key('s3')));
        await _settle(tester);
        final certRow = find.textContaining('شهادة').first;
        await tester.ensureVisible(certRow);
        await tester.tap(certRow);
        await _settle(tester);
        expect(find.byType(Dialog), findsOneWidget);
        await _capture(tester, 'glass-${direction.key}-certificate-$lang');

        // ── The advanced filters, with two of them on ──────────────────
        await tester.pumpWidget(
            _wrap(app, lang, const TransactionsScreen(), key: const Key('s4')));
        await _settle(tester);
        await tester.tap(find.byIcon(Icons.filter_alt_outlined));
        await _settle(tester);
        final l10n = l10nOf();
        expect(find.text(l10n.transactions_advancedFilters), findsOneWidget);
        expect(find.text(l10n.transactions_applyFilters), findsOneWidget);
        // Turn on a category and an account, so the strip that names what is
        // on is in the frame rather than empty.
        final anyChip = find.text(l10n.transactions_anyDebt).first;
        expect(anyChip, findsOneWidget);
        // The ledger behind the sheet also draws "CIB", and it comes first in
        // tree order; the sheet's own pill is the last match.
        final accountChip = find.text('CIB').last;
        await tester.ensureVisible(accountChip);
        await _settle(tester);
        await tester.tap(accountChip);
        await _settle(tester);
        expect(find.text(l10n.transactions_noFilters), findsNothing);
        await _capture(tester, 'glass-${direction.key}-filters-$lang');
      });
    }
  }
}
