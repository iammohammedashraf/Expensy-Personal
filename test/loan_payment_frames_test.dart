// The loan payment form on the one entry card, in both languages: log a new
// instalment and edit one already logged.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/loan_detail_screen.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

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

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('the loan payment form ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      final app = await seedPublishLedger();
      final loan = Loan(
        id: 'loan_1',
        name: 'Car loan',
        principal: 60000,
        currency: app.settings.currency,
        startDate: DateTime.now().subtract(const Duration(days: 60)),
        endDate: DateTime.now().add(const Duration(days: 300)),
        accountId: app.accounts.first.id,
      );
      await app.addLoan(loan);
      await app.load();

      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(),
            home: LoanDetailScreen(loan: loan),
          ),
        ),
      ));
      await settle(tester, steps: 12);

      final open = find.text(tag == 'ar' ? 'تسجيل دفعة' : 'Log Payment').first;
      await tester.tap(open);
      await settle(tester, steps: 16);
      final title = find.text(tag == 'ar' ? 'تسجيل دفعة' : 'Log Payment');
      expect(title, findsWidgets);
      await captureFrame(tester, 'loan-payment-$tag', onStage: title.first);
    });
  }
}
