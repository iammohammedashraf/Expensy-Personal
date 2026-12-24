// Paying an unsettled entry does not touch the charges under it.
//
// The detail sheet's Pay pill moves the date and marks the entry settled, and
// it used to call updateTransaction with no fees at all. That path deletes
// every row grouped under the payment, credits each account back, and rebuilds
// only what the caller hands it - so one tap lost both charges and put the
// money back in the accounts without a word.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/transactions/transaction_detail_sheet.dart';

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

  AppTransaction down() => AppTransaction(
        id: 'tx_settle',
        type: 'expense',
        amount: 2000,
        description: 'Future entry',
        accountId: 'acc_cib',
        categoryId: 'sys_other',
        date: DateTime(2026, 12, 30),
        currency: 'EGP',
        settled: false,
      );

  testWidgets('the Pay pill keeps both charges and their money', (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    final t = down();
    await app.addTransaction(
      t,
      feeAmount: 40,
      feeAccountId: 'acc_cib',
      advanceFeeAmount: 60,
      advanceFeeAccountId: 'acc_cash',
    );
    final stored = app.transactions.firstWhere((x) => x.id == t.id);
    final cibBefore = app.accountById('acc_cib')!.balance;
    final cashBefore = app.accountById('acc_cash')!.balance;

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              onPressed: () => showTransactionDetailSheet(ctx, transaction: stored),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await settle(tester, steps: 8);
    await tester.tap(find.text('open'));
    await settle(tester, steps: 12);

    final pay = find.byKey(const Key('transactionDetailPay'));
    expect(pay, findsOneWidget, reason: 'an unsettled entry offers the pill');
    await tester.tap(pay);
    await settle(tester, steps: 20);

    final extra = app.transactions
        .where((x) => x.feeGroupId == AppProvider.xfeeGroupIdFor(t.id))
        .toList();
    final advance = app.transactions
        .where((x) => x.feeGroupId == AppProvider.xadvanceGroupIdFor(t.id))
        .toList();
    expect(extra, hasLength(1), reason: 'the extra fee is still there');
    expect(advance, hasLength(1), reason: 'the advance fees are still there');
    expect(extra.single.amount, 40);
    expect(extra.single.accountId, 'acc_cib');
    expect(advance.single.amount, 60);
    expect(advance.single.accountId, 'acc_cash');
    expect(app.accountById('acc_cib')!.balance, cibBefore,
        reason: 'no charge was credited back');
    expect(app.accountById('acc_cash')!.balance, cashBefore);
    expect(app.transactions.firstWhere((x) => x.id == t.id).settled, isTrue,
        reason: 'the entry itself did settle');

    await tester.pump(const Duration(seconds: 2));
  });

  test('updateTransaction can hand the charges back untouched', () async {
    final app = await seedPublishLedger();
    final t = down();
    await app.addTransaction(
      t,
      feeAmount: 40,
      feeAccountId: 'acc_cib',
      advanceFeeAmount: 60,
      advanceFeeAccountId: 'acc_cash',
    );
    final stored = app.transactions.firstWhere((x) => x.id == t.id);
    final extraId = app.transactions
        .firstWhere((x) => x.feeGroupId == AppProvider.xfeeGroupIdFor(t.id))
        .id;
    final advanceId = app.transactions
        .firstWhere((x) => x.feeGroupId == AppProvider.xadvanceGroupIdFor(t.id))
        .id;

    await app.updateTransaction(
      stored.copyWith(date: DateTime(2026, 12, 25), settled: true),
      stored,
      keepCharges: true,
    );

    final extra = app.transactions
        .where((x) => x.feeGroupId == AppProvider.xfeeGroupIdFor(t.id))
        .toList();
    final advance = app.transactions
        .where((x) => x.feeGroupId == AppProvider.xadvanceGroupIdFor(t.id))
        .toList();
    expect(extra.single.id, extraId,
        reason: 'the row is the same row, not a rebuilt one');
    expect(advance.single.id, advanceId);
  });
}
