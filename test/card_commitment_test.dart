// The Accounts screen must not say a card owes nothing while instalment plans
// are still going to bill it. This seeds exactly that card - a zero posted
// balance and running plans - and pins both the copy and the figures, then
// draws the frame in both languages.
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
import 'package:expensy/screens/accounts_screen.dart';
import 'package:expensy/theme/app_theme.dart';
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
  final inter = FontLoader('Inter')
    ..addFont(_fontBytes('assets/fonts/Inter.ttf'));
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

/// A paylater card with nothing posted and two plans still running: the next
/// payment is the January one at 200.98, and 1,149.55 is still to be billed.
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
    id: 'acc_fawry',
    name: 'Fawry+',
    type: 'credit',
    balance: 0,
    currency: 'EGP',
    colorValue: 0xFFC9A227,
    creditLimit: 5000,
    statementDay: 1,
    dueDay: 3,
  ));

  final now = DateTime.now();
  await app.addRecurring(RecurringPayment(
    id: 'rec_1',
    name: 'TNT H7 Mirror',
    accountId: 'acc_fawry',
    categoryId: app.categories.first.id,
    amount: 200.98,
    paymentType: 'expense',
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(now.year, now.month, 1),
    nextDate: DateTime(now.year + 1, 1, 1),
    endDate: DateTime(now.year + 1, 3, 1),
    paidPayments: 0,
    recurringType: 'installment',
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_2',
    name: 'Fuel Bill',
    accountId: 'acc_fawry',
    categoryId: app.categories.first.id,
    amount: 154.99,
    paymentType: 'expense',
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(now.year, now.month, 1),
    nextDate: DateTime(now.year + 1, 1, 10),
    endDate: DateTime(now.year + 1, 3, 10),
    paidPayments: 0,
    recurringType: 'installment',
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget child, String lang) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
        home: RepaintBoundary(key: _shotKey, child: child),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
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
    testWidgets('a card with scheduled instalments never says nothing is due '
        '($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      // A status bar: the header must sit below it.
      tester.view.padding = const FakeViewPadding(top: 72);
      addTearDown(tester.view.resetPadding);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
      await tester.pumpWidget(_app(app, const AccountsScreen(), lang));
      await _settle(tester);

      final headerTitle = find.text(
          AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!
              .accounts_accounts);
      expect(tester.getTopLeft(headerTitle.first).dy, greaterThanOrEqualTo(24.0),
          reason: 'the page title clears the status bar');
      final l10n =
          AppLocalizations.of(tester.element(find.byType(AccountsScreen)))!;
      await tester.tap(find.text(l10n.accounts_tabCards));
      await _settle(tester);

      // The figures the card's own screen shows now reach this one.
      expect(app.cardCommitment('acc_fawry').stillToBeBilled, closeTo(1423.88, 0.01));
      expect(app.cardCommitment('acc_fawry').nextAmount, closeTo(200.98, 0.01));
      expect(app.totalCardsCommitted, closeTo(1423.88, 0.01));

      // Nothing has been billed, so the posted figure stays zero - but the
      // screen must not claim he is caught up.
      expect(find.text(l10n.creditCard_allCaughtUp), findsNothing);
      expect(find.text(l10n.creditCard_nothingDueNow), findsOneWidget);
      expect(find.textContaining(l10n.creditCard_stillToBeBilledShort), findsWidgets);
      expect(find.textContaining(l10n.creditCard_availableAfterInstalments),
          findsWidgets);

      await _capture(tester,
          lang == 'en' ? 'cards-commitment' : 'cards-commitment-$lang');
    });
  }
}
