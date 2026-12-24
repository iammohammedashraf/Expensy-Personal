// Draws stage 2 at phone size, in both languages: a transfer the reader
// recognised, one it left in review, and an entry edited after it was written.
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
import 'package:expensy/screens/bank_entry_edit_screen.dart';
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

Future<AppProvider> _seed({List<String> bodies = const []}) async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.bankSenders = ['CIB'];
  await app.addAccount(Account(
    id: 'acc_bank',
    name: 'CIB Current',
    type: 'bank',
    balance: 26400,
    currency: 'EGP',
    colorValue: 0xFF1E88E5,
    cardNumberLast4: '1234',
  ));
  await app.addAccount(Account(
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    balance: -7420.5,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    cardNumberLast4: '4821',
    statementDay: 25,
    dueDay: 10,
    creditLimit: 60000,
  ));

  final received = DateTime(2026, 12, 24, 9, 12);
  var i = 0;
  for (final body in bodies) {
    final parse = BankMessageParser.read(body, receivedAt: received);
    await AppDatabase.instance.customStatement(
      'INSERT OR IGNORE INTO bank_messages '
      '(id, sender, body, received_at, stored_at, state, parse_json) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        'sms:t${i++}',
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
    testWidgets('a transfer between two of his accounts ($lang)',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      _phone(tester);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      final app = await _seed(bodies: const [
        'CIB: Transfer of EGP 5,000.00 from account ending 1234 to account ending 4821 on 23/12. Fees EGP 25.00',
      ]);
      ServiceLocalizations.setLanguageCode(lang);
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(_app(app, const BankReviewScreen(), lang));
      await settle(tester);

      final l10n = AppLocalizations.of(
          tester.element(find.byType(BankReviewScreen)))!;
      expect(find.text(l10n.bank_kindTransfer), findsOneWidget);
      expect(find.text(l10n.bank_accept), findsOneWidget);
      await captureFrame(tester,
          lang == 'en' ? 'bank-4-transfer' : 'bank-4-transfer-$lang');
    });

    testWidgets('a transfer with an end it cannot place ($lang)',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      _phone(tester);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      final app = await _seed(bodies: const [
        'CIB: Transfer of EGP 900.00 from account ending 1234 to account ending 9999 on 23/12',
      ]);
      ServiceLocalizations.setLanguageCode(lang);
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      await tester.pumpWidget(_app(app, const BankReviewScreen(), lang));
      await settle(tester);

      final l10n = AppLocalizations.of(
          tester.element(find.byType(BankReviewScreen)))!;
      // The reason it was left alone is on the row, not only in a message.
      expect(find.text(l10n.bank_transferUnclear), findsOneWidget);
      await captureFrame(tester,
          lang == 'en' ? 'bank-5-transfer-unclear' : 'bank-5-transfer-unclear-$lang');
    });

    testWidgets('an entry edited after it was written ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      _phone(tester);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': lang}),
      });
      final app = await _seed(bodies: const [
        'CIB: Transfer of EGP 5,000.00 from account ending 1234 to account ending 4821 on 23/12. Fees EGP 25.00',
      ]);
      ServiceLocalizations.setLanguageCode(lang);
      addTearDown(() => ServiceLocalizations.setLanguageCode('en'));

      // Accepted, then corrected: the amount and the fee he actually paid.
      final m = app.bankMessages.first;
      await app.decideBankMessage(m, accept: true);
      final accepted = app.bankMessages.first;
      await app.saveBankEdit(
        accepted,
        const BankDraft(amount: 5200.00, feeAmount: 30.00, isTransfer: true),
      );
      final edited = app.bankMessages.first;

      await tester.pumpWidget(
          _app(app, BankEntryEditScreen(message: edited), lang));
      await settle(tester);

      final l10n =
          AppLocalizations.of(tester.element(find.byType(BankEntryEditScreen)))!;
      expect(find.text(l10n.bank_editTitle), findsOneWidget);
      await captureFrame(tester,
          lang == 'en' ? 'bank-6-edited-after' : 'bank-6-edited-after-$lang');
    });
  }
}
