// The fee, through the sheet that offers it.
//
// The provider test proves where a fee lands once it is given one. This proves
// the other half: the chip opens the fee sheet, the sheet's answer comes back
// into the chip, the confirmation carries it to the caller, and a payment that
// posts nothing has no chip at all rather than one that will be dropped.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/providers/app_provider.dart';
import 'support/publish_ledger.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/entry_fee_sheet.dart';
import 'package:expensy/widgets/payment_sheets.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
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

  Widget host(AppProvider app, Widget Function(BuildContext) builder) =>
      ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: buildTheme(seed: 'violet', dark: true, amoled: true),
          home: Scaffold(body: Builder(builder: (ctx) => builder(ctx))),
        ),
      );

  testWidgets('the fee typed on the fee sheet comes back in the confirmation',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    PaymentConfirmResult? result;
    final choice = PayChoice('acc_cib');
    await tester.pumpWidget(host(app, (ctx) => Center(
          child: TextButton(
            onPressed: () async {
              result = await showPaymentConfirmSheet(
                ctx,
                skip: false,
                summary: 'Internet · 500.00 EGP',
                initial: DateTime(2026, 12, 24, 10, 0),
                choice: choice,
              );
            },
            child: const Text('open'),
          ),
        )));
    await tester.tap(find.text('open'));
    await settle(tester, steps: 16);

    expect(find.byKey(const Key('payConfirmFee')), findsOneWidget,
        reason: 'a payment that comes out of an account can carry a fee');

    await tester.ensureVisible(find.textContaining('Extra fee').first);
    await settle(tester, steps: 4);
    // The key is on the chip's row, which stretches; the label is the part
    // with the tap handler under it.
    await tester.tap(find.textContaining('Extra fee').first);
    await settle(tester, steps: 24);
    expect(find.byKey(const Key('feeSheetDone')), findsOneWidget,
        reason: 'the chip opens the fee sheet');

    // 12.00 on the sheet's own keypad.
    await tester.tap(find.text('1').first);
    await settle(tester, steps: 2);
    await tester.tap(find.text('2').first);
    await settle(tester, steps: 2);
    await tester.tap(find.byKey(const Key('feeSheetDone')));
    await settle(tester, steps: 16);

    final chip = tester.widget<Text>(find.byKey(const Key('feeChipLabel')));
    expect(chip.data, contains('12.00'),
        reason: 'the chip reads back the fee he just entered; a chip that still '
            'says "+ Extra fee" while the payment carries one is the state the '
            'payout edit was lost from');

    await tester.tap(find.byKey(const Key('payConfirmBtn')));
    await settle(tester, steps: 16);

    expect(result, isNotNull);
    expect(result!.feeAmount, 12,
        reason: 'the fee confirmed on the sheet is the fee the caller gets; a '
            'confirmation that dropped it would write a payment without the '
            'charge he entered');
    expect(result!.feeAccountId, 'acc_cib',
        reason: 'the fee is charged to the account the payment uses unless the '
            'sheet was told another');
  });

  testWidgets('a payment in cash has no fee line at all', (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    PaymentConfirmResult? result;
    final choice = PayChoice('acc_cib')..noTx = true;
    await tester.pumpWidget(host(app, (ctx) => Center(
          child: TextButton(
            onPressed: () async {
              result = await showPaymentConfirmSheet(
                ctx,
                skip: false,
                summary: 'Internet · 500.00 EGP',
                initial: DateTime(2026, 12, 24, 10, 0),
                choice: choice,
              );
            },
            child: const Text('open'),
          ),
        )));
    await tester.tap(find.text('open'));
    await settle(tester, steps: 16);

    expect(find.byKey(const Key('payConfirmFee')), findsNothing,
        reason: 'cash moves no account, so there is nothing to charge the fee '
            'to and the line is not offered');

    await tester.tap(find.byKey(const Key('payConfirmBtn')));
    await settle(tester, steps: 16);
    expect(result, isNotNull);
    expect(result!.feeAmount, 0);
  });

  testWidgets('the fee sheet hands back a second account when one is chosen',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    EntryFeeResult? result;
    await tester.pumpWidget(host(app, (ctx) => Center(
          child: TextButton(
            onPressed: () async {
              result = await showEntryFeeSheet(
                ctx,
                amountText: '5',
                target: 'same',
                otherId: null,
                currency: 'EGP',
                currencyCode: 'EGP',
                sameAccountName: 'CIB',
                accounts: app.spendableAccounts,
              );
            },
            child: const Text('open'),
          ),
        )));
    await tester.tap(find.text('open'));
    await settle(tester, steps: 24);

    // The row that says where the fee is paid from opens the app's own picker;
    // picking a second account is the branch the confirm's feeAccountId reads.
    await tester.tap(find.textContaining('Same account').first);
    await settle(tester, steps: 24);
    await tester.tap(find.text('Cash').last);
    await settle(tester, steps: 16);
    await tester.tap(find.byKey(const Key('feeSheetDone')));
    await settle(tester, steps: 16);

    expect(result, isNotNull);
    expect(result!.target, 'other',
        reason: 'a fee charged to another account is not the payment\'s own');
    expect(result!.otherId, 'acc_cash');
  });

  testWidgets('switching a payment to cash clears the fee it was given',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    PaymentConfirmResult? result;
    final choice = PayChoice('acc_cib');
    await tester.pumpWidget(host(app, (ctx) => Center(
          child: TextButton(
            onPressed: () async {
              result = await showPaymentConfirmSheet(
                ctx,
                skip: false,
                summary: 'Internet · 500.00 EGP',
                initial: DateTime(2026, 12, 24, 10, 0),
                choice: choice,
              );
            },
            child: const Text('open'),
          ),
        )));
    await tester.tap(find.text('open'));
    await settle(tester, steps: 16);

    await tester.ensureVisible(find.textContaining('Extra fee').first);
    await settle(tester, steps: 4);
    await tester.tap(find.textContaining('Extra fee').first);
    await settle(tester, steps: 24);
    await tester.tap(find.text('1').first);
    await settle(tester, steps: 2);
    await tester.tap(find.byKey(const Key('feeSheetDone')));
    await settle(tester, steps: 16);

    // Now pay it in cash: the fee has nowhere to go, so it goes with it.
    await tester.tap(find.byKey(const Key('noTxToggle')));
    await settle(tester, steps: 16);
    expect(find.byKey(const Key('payConfirmFee')), findsNothing,
        reason: 'a cash payment offers no fee line');

    await tester.tap(find.byKey(const Key('payConfirmBtn')));
    await settle(tester, steps: 16);
    expect(result!.feeAmount, 0,
        reason: 'the fee typed before the switch is cleared, not carried into '
            'a payment that cannot charge it');
  });
}
