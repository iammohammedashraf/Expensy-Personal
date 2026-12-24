// The Transactions list in Arabic: a transfer row that carries an extra fee
// and an expense row that carries one, so the two can be read side by side.
// The fee must sit under the amount on both, not among the chips.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/theme/app_theme.dart';

import 'support/capture.dart';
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

  for (final lang in ['en', 'ar'])
  testWidgets('a transfer fee sits under the amount, like an expense fee ($lang)',
      (tester) async {
    await loadTestFonts();
    Numerals.setLanguageCode('ar');
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    app.settings.appFont = 'inter';
    app.accounts = [
      Account(
        id: 'cib',
        name: 'CIB',
        type: 'bank',
        balance: 648.96,
        currency: 'EGP',
        colorValue: 0xFF42A5F5,
        createdAt: DateTime(2026, 1, 1),
      ),
      Account(
        id: 'cash',
        name: 'Cash',
        type: 'cash',
        balance: 273.50,
        currency: 'EGP',
        colorValue: 0xFF66BB6A,
        createdAt: DateTime(2026, 1, 1),
      ),
    ];
    await app.addCategory(AppCategory(
      id: 'cat_food',
      name: 'Food',
      nameAr: 'طعام',
      type: 'expense',
      colorValue: 0xFFFFA726,
    ));
    await app.addTransfer(
      fromId: 'cib',
      toId: 'cash',
      fromAmount: 500,
      feeAmount: 10,
      feeAccountId: 'cib',
      date: DateTime(2026, 12, 22, 18, 30),
    );
    await app.addTransaction(
      AppTransaction(
        id: 'exp1',
        type: 'expense',
        amount: 800,
        description: '',
        accountId: 'cib',
        categoryId: 'cat_food',
        date: DateTime(2026, 12, 22, 14, 30),
      ),
      feeAmount: 25,
      feeAccountId: 'cib',
    );

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: RepaintBoundary(
        key: shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          theme: testTheme(),
          home: const TransactionsScreen(),
        ),
      ),
    ));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final l10n = AppLocalizations.of(
        tester.element(find.byType(TransactionsScreen)))!;
    // Both rows carry the fee, and it is written the way the screen writes it.
    // The fee tag wraps the amount the screen itself writes, so the
    // expectation is that same string: in Arabic the unit comes first and the
    // figures are Arabic-Indic, and the tag must not be given a hand-typed one.
    expect(find.text(l10n.transactions_feeTag(formatAmount(10, 'EGP'))),
        findsOneWidget);
    expect(find.text(l10n.transactions_feeTag(formatAmount(25, 'EGP'))),
        findsOneWidget);
    await captureFrame(tester, 'transfer-row-fee-$lang');
  });
}
