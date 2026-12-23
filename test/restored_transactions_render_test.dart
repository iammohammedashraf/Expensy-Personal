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
import 'package:expensy/screens/settings_screen.dart';
import 'package:expensy/screens/theming_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/theme_tints.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

// The settings rows live on the More screen now. This wraps them in a scroll so
// a test can still render them on their own, without a second screen class.
Widget _settingsPage() => Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
        child: const SettingsBody(),
      ),
    );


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
    testWidgets('Transactions restored on main ($lang)', (tester) async {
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
      final app = await _seed();
      // The app's own language setting decides the numeral set and the
      // category names, so the frame has to carry it too.
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      await _capture(tester, 'restored-transactions-$lang');
    });

    // Settings > Theming, and the ledger with a tint on its panels and its
    // ground, so the effect can be seen rather than described.
    testWidgets('Theming ($lang)', (tester) async {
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
        ThemeTints.clear();
      });
      final app = await _seed();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);

      // Someone's own colours, already set, so the picker is shown filled in
      // and reads as the screen in use rather than an untouched one.
      ThemeTints.clear();
      ThemeTints.set(TintTarget.card, const Color(0xFF7B8CF7));
      ThemeTints.set(TintTarget.page, const Color(0xFF2A1B4A));
      ThemeTints.setScreen('transactions', const Color(0xFF4A1B6B));
      ThemeTints.setScreen('home', const Color(0xFF35D6BE));
      ThemeTints.setScreen('certificates', const Color(0xFFF2B544));
      ThemeTints.blend = 0.5;
      ThemeTints.fade = 0.85;
      // Tall enough for the whole page, reset button included: a frame that
      // cuts a slider in half is not something to show anyone.
      tester.view.physicalSize = const Size(1170, 3240);
      await tester.pumpWidget(_wrap(app, lang, const ThemingScreen()));
      await _settle(tester);
      await _capture(tester, 'theming-$lang');

      // Settings itself, in the colour picked for it: the screen the picker
      // lives on, so the list and its result are seen together.
      ThemeTints.setScreen('settings', const Color(0xFF35D6BE));
      // Settings reads the app version through package_info, which has no
      // platform behind it in a test: answer it so the frame can be drawn.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/package_info'),
        (call) async => <String, Object>{
          'appName': 'Expensy',
          'packageName': 'com.expensy.app',
          'version': '1.19.5',
          'buildNumber': '104',
        },
      );
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/package_info'),
          null,
        );
      });
      await tester.pumpWidget(
          _wrap(app, lang, _settingsPage(), dark: true));
      await _settle(tester);
      await _capture(tester, 'tinted-settings-$lang');

      // The same palette on a real destination, so the effect can be read
      // against the picker rather than imagined.
      tester.view.physicalSize = const Size(1170, 2532);
      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      await _capture(tester, 'tinted-transactions-$lang');
      ThemeTints.clear();
    });

    // The ground's warmth follows the filter chip. One frame per state, so the
    // hue shift can be read against the neutral page.
    testWidgets('Filter grounds ($lang)', (tester) async {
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
      final app = await _seed();
      app.settings.languageCode = lang;
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      Numerals.setLanguageCode(lang);
      await tester.pumpWidget(_wrap(app, lang, const TransactionsScreen()));
      await _settle(tester);
      final l10n = AppLocalizations.of(
          tester.element(find.byType(TransactionsScreen)))!;
      for (final chip in [
        ('all', l10n.transactions_all),
        ('income', l10n.transactions_income),
        ('expense', l10n.transactions_expenses),
        ('transfer', l10n.transactions_transfers),
      ]) {
        await tester.tap(find.text(chip.$2).first);
        await _settle(tester);
        await _capture(tester, 'ground-${chip.$1}-$lang');
      }
    });
  }
}
