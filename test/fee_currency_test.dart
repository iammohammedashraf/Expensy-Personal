// The extra fee never sits under a row in another currency.
//
// The fee row takes its currency from the account it is charged to, so a
// foreign account writes a charge in one currency beneath a record in another.
// The picker stops offering those accounts, and the provider refuses one that
// is handed to it anyway - the second is what still holds after someone
// rewrites the sheet.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/entry_fee_sheet.dart';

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

  Future<AppProvider> seedWithDollar() async {
    final app = await seedPublishLedger();
    await app.addAccount(Account(
      id: 'acc_usd',
      name: 'USD Wallet',
      type: 'bank',
      balance: 1000,
      currency: 'USD',
      colorValue: 0xFF3949AB,
    ));
    await app.load();
    return app;
  }

  test('the provider refuses a fee charged from another currency', () async {
    final app = await seedWithDollar();
    final before = app.accountById('acc_cib')!.balance;
    final tx = AppTransaction(
      id: 'tx_fee_currency_1',
      type: 'expense',
      amount: 500,
      description: 'Groceries',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );

    await expectLater(
      app.addTransaction(tx, feeAmount: 40, feeAccountId: 'acc_usd'),
      throwsA(isA<FeeCurrencyMismatchException>()),
      reason: 'a USD fee account under an EGP entry is refused',
    );

    // Refused before the mutation opened: no row, no fee, no balance move.
    expect(app.transactions.where((t) => t.id == tx.id), isEmpty);
    expect(app.transactions.where((t) => t.categoryId == 'sys_transfer_fee'),
        isEmpty);
    expect(app.accountById('acc_cib')!.balance, before);
    expect(app.accountById('acc_usd')!.balance, 1000);
  });

  test('the same fee account in the entry currency is still accepted',
      () async {
    final app = await seedWithDollar();
    final tx = AppTransaction(
      id: 'tx_fee_currency_2',
      type: 'expense',
      amount: 500,
      description: 'Groceries',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );

    await app.addTransaction(tx, feeAmount: 40, feeAccountId: 'acc_cib');

    final fee = app.transactions
        .firstWhere((t) => t.categoryId == 'sys_transfer_fee');
    expect(fee.amount, 40);
    expect(fee.currency, 'EGP');
    expect(fee.feeGroupId, AppProvider.xfeeGroupIdFor(tx.id));
  });

  test('an entry in one currency on an account in another cannot carry a fee',
      () async {
    final app = await seedWithDollar();
    // A certificate in EGP deposited from the USD account is the shortest path
    // to the shape: the deposit converts, but its fee would print in dollars.
    await expectLater(
      app.addCertificate(
        Certificate(
          id: 'cert_fx',
          name: 'FX',
          amount: 5000,
          currency: 'EGP',
          startDate: DateTime(2026, 12, 24),
          endDate: DateTime(2027, 9, 24),
          interestRate: 18,
          collectionType: 'monthly',
          collectionDay: 1,
          customPayoutAmount: 0,
          accountId: 'acc_usd',
          reminderEnabled: false,
          reminderTime: '09:00',
          reminderEarlyEnabled: false,
          notes: '',
          createdAt: DateTime(2026, 12, 24),
        ),
        feeAmount: 40,
      ),
      throwsA(isA<FeeCurrencyMismatchException>()),
    );
    expect(app.certificates.where((c) => c.id == 'cert_fx'), isEmpty);
  });

  testWidgets('a pick the narrowed list no longer holds falls back to the '
      'entry account', (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedWithDollar();
    EntryFeeResult? result;
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: TextButton(
                // The USD account is already the pick when the sheet opens.
                onPressed: () async {
                  result = await showEntryFeeSheet(
                    ctx,
                    amountText: '40',
                    target: 'other',
                    otherId: 'acc_usd',
                    currency: 'EGP',
                    currencyCode: 'EGP',
                    sameAccountName: 'CIB',
                    accounts: app.spendableAccounts,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await settle(tester, steps: 16);

    await tester.tap(find.byKey(const Key('feeSheetDone')));
    await settle(tester, steps: 8);

    expect(result, isNotNull);
    expect(result!.target, 'same',
        reason: 'the USD account is not a choice any more, so the sheet '
            'answers with the entry account');
    expect(result!.otherId, isNull,
        reason: 'the stale pick does not survive in the value');
  });

  testWidgets('the picker offers only accounts in the entry currency',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedWithDollar();
    final accounts = app.accounts;
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: TextButton(
                onPressed: () => showEntryFeeSheet(
                  ctx,
                  amountText: '',
                  target: 'same',
                  otherId: null,
                  currency: 'EGP',
                  currencyCode: 'EGP',
                  sameAccountName: 'CIB',
                  accounts: accounts,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await settle(tester, steps: 16);

    // Open the fee account picker.
    await tester.tap(find.text('Fee paid from').first);
    await settle(tester, steps: 16);

    expect(find.text('CIB'), findsWidgets,
        reason: 'an EGP account is offered for an EGP entry');
    expect(find.text('USD Wallet'), findsNothing,
        reason: 'the USD account is not a choice at all');
  });
}
