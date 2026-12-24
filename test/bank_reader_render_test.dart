// Draws the two bank-reader screens at phone size, in both languages, and
// keeps the pixels in build/screenshots.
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

const _bodies = [
  'CIB: Purchase of EGP 250.00 on card ending 4821 at CARREFOUR on 22/12 14:32. Available limit EGP 58,750.00',
  'CIB: Payment received of EGP 1,000.00 on card ending 4821. Thank you.',
  'CIB Credit Card statement for card ending 4821, period ending 25/12/2026. Total due EGP 7,420.50. Minimum due EGP 371.03. Due date 10/01/2027.',
  'Your CIB verification code is 483920. Do not share it.',
];

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.bankSenders = ['CIB'];
  await app.addAccount(Account(
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    balance: -7420.5,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    cardHolderName: 'MOHAMED ASHRAF',
    cardNumberLast4: '4821',
    cardExpiry: '09/29',
    statementDay: 25,
    dueDay: 10,
    creditLimit: 60000,
  ));

  final received = DateTime(2026, 12, 24, 9, 12);
  var i = 0;
  for (final body in _bodies) {
    final parse = BankMessageParser.read(body, receivedAt: received);
    await AppDatabase.instance.customStatement(
      'INSERT OR IGNORE INTO bank_messages '
      '(id, sender, body, received_at, stored_at, state, parse_json) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        'sms:${i++}',
        'CIB',
        body,
        received.toIso8601String(),
        received.toIso8601String(),
        'pending',
        jsonEncode(parse.toJson()),
      ],
    );
  }
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.bankSenders = ['CIB'];
  await app.loadBankMessages();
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
    testWidgets('Bank reader, senders ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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
      // The sender he configured is on the screen, as a chip he can remove.
      // The sender appears twice now: once as the chip he manages, once as the
      // row that maps it to an account.
      expect(find.text('CIB'), findsWidgets);
      expect(find.text(l10n.bank_sendersTitle), findsOneWidget);
      expect(find.text(l10n.bank_mapTitle), findsOneWidget);
      await captureFrame(tester,
          lang == 'en' ? 'bank-1-senders' : 'bank-1-senders-$lang');
    });

    testWidgets('Bank reader, review ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      final app = await _seed();
      ServiceLocalizations.setLanguageCode(lang);
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(_app(app, const BankReviewScreen(), lang));
      await settle(tester);

      final l10n = AppLocalizations.of(
          tester.element(find.byType(BankReviewScreen)))!;
      // The reading and the sentence that produced it are both on stage.
      expect(find.byKey(const Key('bank_msg_sms:0')), findsOneWidget);
      expect(find.text(l10n.bank_accept), findsWidgets);
      await captureFrame(tester,
          lang == 'en' ? 'bank-2-review' : 'bank-2-review-$lang');

      // The unrecognised message is further down: the last frame proves it is
      // drawn as unrecognised rather than as an empty row.
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await settle(tester);
      await captureFrame(tester,
          lang == 'en' ? 'bank-3-review-unread' : 'bank-3-review-unread-$lang',
          onStage: find.text(l10n.bank_notUnderstood));
    });
  }
}
