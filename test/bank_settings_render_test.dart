// Draws the reader's settings screen and a paired transfer, both languages.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/bank_reader_screen.dart';
import 'package:expensy/screens/bank_review_screen.dart';
import 'package:expensy/services/bank_message_parser.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

Widget _app(AppProvider app, Widget child, String lang) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: testTheme(),
        home: RepaintBoundary(key: shotKey, child: child),
      ),
    );

Future<AppProvider> _seed({List<(String, DateTime)> messages = const []}) async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.bankSenders = ['CIB'];
  app.settings.bankSenderAccounts = {'CIB': 'acc_cib'};
  app.settings.bankTransferGapMinutes = 180;
  await app.addAccount(Account(
    id: 'acc_cib',
    name: 'CIB Current',
    type: 'bank',
    balance: 26400,
    currency: 'EGP',
    colorValue: 0xFF1E88E5,
    cardNumberLast4: '1234',
  ));
  await app.addAccount(Account(
    id: 'acc_fawry',
    name: 'Fawry+',
    type: 'wallet',
    balance: 300,
    currency: 'EGP',
    colorValue: 0xFF00897B,
    cardNumberLast4: '5555',
  ));
  var i = 0;
  for (final (body, at) in messages) {
    final parse = BankMessageParser.read(body, receivedAt: at);
    await AppDatabase.instance.customStatement(
      'INSERT OR IGNORE INTO bank_messages '
      '(id, sender, body, received_at, stored_at, state, parse_json) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        'sms:p${i++}',
        'CIB',
        body,
        at.toIso8601String(),
        at.toIso8601String(),
        'pending',
        jsonEncode(parse.toJson()),
      ],
    );
  }
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.bankSenders = ['CIB'];
  app.settings.bankSenderAccounts = {'CIB': 'acc_cib'};
  app.settings.bankTransferGapMinutes = 180;
  await app.loadBankMessages();
  return app;
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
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
    testWidgets('the reader settings, and the gap ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      _phone(tester);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(_app(app, const BankReaderScreen(), lang));
      await settle(tester);
      final l10n = AppLocalizations.of(
          tester.element(find.byType(BankReaderScreen)))!;
      expect(find.text(l10n.bank_mapTitle), findsOneWidget);
      await captureFrame(tester,
          lang == 'en' ? 'bank-7-settings' : 'bank-7-settings-$lang');

      // The gap and the scan window are further down the same screen.
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await settle(tester);
      await captureFrame(tester,
          lang == 'en' ? 'bank-8-settings-gap' : 'bank-8-settings-gap-$lang',
          onStage: find.text(l10n.bank_gapTitle));
    });

    testWidgets('a pair found by its two messages ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      _phone(tester);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      final app = await _seed(messages: [
        (
          'CIB: Purchase of EGP 25.00 on card ending 1234 on 23/12',
          DateTime(2026, 12, 23, 10, 5)
        ),
        (
          'Payment received of EGP 25.00 on card ending 5555 on 23/12',
          DateTime(2026, 12, 23, 10, 40)
        ),
      ]);
      ServiceLocalizations.setLanguageCode(lang);
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(_app(app, const BankReviewScreen(), lang));
      await settle(tester);
      final l10n = AppLocalizations.of(
          tester.element(find.byType(BankReviewScreen)))!;
      expect(find.text(l10n.bank_pairExact), findsOneWidget);
      await captureFrame(tester,
          lang == 'en' ? 'bank-9-pair' : 'bank-9-pair-$lang',
          onStage: find.text(l10n.bank_pairConfirm));
    });
  }
}
