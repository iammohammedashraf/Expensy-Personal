// The entry screen's save says why when the fee cannot be charged.
//
// The provider refuses a fee account in another currency, but the screen is
// where he meets it: a row already carrying a fee, whose entry has since been
// put in another currency, is exactly the legacy shape the guard is for. A save
// that closes over it and writes nothing is the failure this round exists to
// remove, and a provider test passes without the screen's catch clause.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/database/db_helper.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/theme/ember.dart';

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

  testWidgets('a fee in another currency says why and writes nothing',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();

    // A row that carries a fee, written when both were in EGP.
    final parent = AppTransaction(
      id: 'tx_fx_parent',
      type: 'expense',
      amount: 500,
      description: 'Groceries',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );
    await app.addTransaction(parent, feeAmount: 40, feeAccountId: 'acc_cib');
    // Then the entry's currency becomes USD while its fee stays in EGP: the
    // pair the guard refuses. A fresh entry cannot produce it - the chip is
    // gated when no account holds the currency, and a currency change clears
    // the fee - so a row that already carries a fee in the old currency is the
    // only shape in which the guard's message reaches a screen. That is the
    // shape worth proving.
    await db.customStatement(
        "UPDATE transactions SET currency = 'USD' WHERE id = 'tx_fx_parent'");
    await app.load();

    final stored = app.transactions.firstWhere((t) => t.id == 'tx_fx_parent');
    final rowsBefore = app.transactions.length;
    final balanceBefore = app.accountById('acc_cib')!.balance;

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: AddTransactionScreen(existing: stored),
      ),
    ));
    await settle(tester, steps: 24);

    final save = find.byType(EmberSaveButton);
    expect(save, findsOneWidget, reason: 'the edit screen has no save button');
    await tester.ensureVisible(save);
    await settle(tester, steps: 4);
    await tester.tap(save);
    await settle(tester, steps: 20);

    final l10n = AppLocalizations.of(
        tester.element(find.byType(AddTransactionScreen)))!;
    expect(find.text(l10n.entry_fee_currencyMismatch), findsOneWidget,
        reason: 'the refusal has to reach him, not vanish behind a closed '
            'screen');
    expect(app.transactions.length, rowsBefore,
        reason: 'nothing was written, and he was told so');
    expect(app.accountById('acc_cib')!.balance, balanceBefore,
        reason: 'no balance moved');
    expect(app.transactions.any((t) => t.id == parent.id), isTrue,
        reason: 'the row that was there is untouched');

    // Let the snackbar's own timer run out before the tree goes away.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('picking the currency the row already has keeps its fee',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    final parent = AppTransaction(
      id: 'tx_same_currency',
      type: 'expense',
      amount: 500,
      description: 'Groceries',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );
    await app.addTransaction(parent, feeAmount: 40, feeAccountId: 'acc_cib');
    final stored = app.transactions.firstWhere((t) => t.id == parent.id);
    final feeBefore = app.transactions.firstWhere(
        (t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(parent.id));

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: AddTransactionScreen(existing: stored),
      ),
    ));
    await settle(tester, steps: 24);

    // The currency sheet, dismissed by tapping the currency the row already
    // shows - which is how anyone closes it.
    await tester.tap(find.text('EGP').first);
    await settle(tester, steps: 8);
    final sameRow = find.byWidgetPredicate((w) =>
        w is Text && (w.data?.startsWith('EGP ') ?? false));
    await tester.scrollUntilVisible(sameRow, 200,
        scrollable: find.byType(Scrollable).last);
    await settle(tester, steps: 4);
    await tester.tap(sameRow);
    await settle(tester, steps: 12);

    final save = find.byType(EmberSaveButton);
    await tester.ensureVisible(save);
    await settle(tester, steps: 4);
    await tester.tap(save);
    await settle(tester, steps: 20);

    final fees = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(parent.id))
        .toList();
    expect(fees, hasLength(1),
        reason: 'a no-op pick must not delete the charge the row carries');
    expect(fees.first.amount, feeBefore.amount,
        reason: 'the charge is still there, at what it was');
    expect(fees.first.accountId, feeBefore.accountId);

    await tester.pump(const Duration(seconds: 5));
  });
}
