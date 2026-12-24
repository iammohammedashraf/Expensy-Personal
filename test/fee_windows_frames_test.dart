// The fee line on every window that records money, in both languages.
//
// Each frame is the sheet with the extra-fee line on it, so the round can be
// read as a set: the same chip, the same words, on a payment, a payout, a card
// bill, an instalment, a certificate and a history row.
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
import 'package:expensy/widgets/card_instalments_section.dart';
import 'package:expensy/widgets/certificate_sheet.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/theme/glass.dart';
import 'package:expensy/widgets/credit_card_settlement_sheet.dart';
import 'package:expensy/widgets/gam3ya_sheets.dart';
import 'package:expensy/widgets/payment_sheets.dart';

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

    Future<AppProvider> seed() async {
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      final app = await seedPublishLedger(homeExtras: true);
      await app.addGam3ya(Gam3ya(
        id: 'g1',
        name: 'Family circle',
        monthlyAmount: 1000,
        durationMonths: 6,
        startDate: DateTime(2026, 1, 1),
        accountId: 'acc_cib',
        currency: 'EGP',
        memberCount: 6,
      ));
      await app.load();
      return app;
    }

    Widget host(AppProvider app, Widget Function(BuildContext) builder) =>
        RepaintBoundary(
          key: shotKey,
          child: ChangeNotifierProvider<AppProvider>.value(
            value: app,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: testTheme(),
              home: Scaffold(body: Builder(builder: (ctx) => builder(ctx))),
            ),
          ),
        );

    Future<void> open(WidgetTester tester, String label) async {
      await tester.tap(find.text('open'));
      await settle(tester, steps: 20);
      expect(find.text(label), findsWidgets,
          reason: 'the sheet "$label" did not arrive');
    }

    testWidgets('the fee on a recurring payment ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed();
      await tester.pumpWidget(host(
        app,
        (ctx) => Center(
          child: TextButton(
            onPressed: () => showPaymentConfirmSheet(
              ctx,
              skip: false,
              summary: 'Internet · 500.00 EGP',
              initial: DateTime(2026, 12, 24, 22, 0),
              choice: PayChoice('acc_cib'),
            ),
            child: const Text('open'),
          ),
        ),
      ));
      await open(tester, tag == 'ar' ? 'تأكيد الدفع' : 'Confirm payment');
      await captureFrame(tester, 'fee-recurring-$tag',
          onStage: find.byKey(const Key('payConfirmFee')));
    });

    testWidgets('the fee on a gam3ya payout ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed();
      await tester.pumpWidget(host(
        app,
        (ctx) => Center(
          child: TextButton(
            onPressed: () => showGam3yaLogSheet(ctx,
                circle: app.gam3yas.first, mode: Gam3yaSheetMode.payout),
            child: const Text('open'),
          ),
        ),
      ));
      await open(tester, tag == 'ar' ? 'تسجيل القبض' : 'Log payout');
      await captureFrame(tester, 'fee-gam3ya-$tag',
          onStage: find.byKey(const Key('gam3yaPayoutFee')));
    });

    testWidgets('the fee on a credit card bill ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed();
      await tester.pumpWidget(host(
        app,
        (ctx) => Center(
          child: TextButton(
            onPressed: () =>
                CreditCardSettlementSheet.show(ctx, app.accountById('acc_card')!),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await settle(tester, steps: 24);
      await captureFrame(tester, 'fee-settlement-$tag',
          onStage: find.byKey(const Key('settlementFee')));
    });

    testWidgets('the fee on a certificate deposit ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed();
      await tester.pumpWidget(host(
        app,
        (ctx) => Center(
          child: TextButton(
            onPressed: () => showGlassSheet(ctx,
                builder: (_) => const CertificateSheet()),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await settle(tester, steps: 24);
      // A real amount on the hero, so the frame shows the figure he would type
      // rather than an empty field, and scrolled to the fee line under the
      // fields: the top of the form says nothing about the fee.
      final one = tag == 'ar' ? '١' : '1';
      final zero = tag == 'ar' ? '٠' : '0';
      for (final d in [one, zero, zero, zero, zero]) {
        await tester.tap(find.text(d).last);
        await settle(tester, steps: 2);
      }
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -520));
      await settle(tester, steps: 10);
      await captureFrame(tester, 'fee-certificate-$tag',
          onStage: find.byKey(const Key('certificateFee')));
    });

    testWidgets('the fee on an instalment down payment ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed();
      await tester.pumpWidget(host(
        app,
        (ctx) => Center(
          child: TextButton(
            onPressed: () => showModalBottomSheet<void>(
                  context: ctx,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => InstalmentPurchaseSheet(
                      card: app.accountById('acc_card')!),
                ),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await settle(tester, steps: 24);
      // The fee appears with a down payment: there is no transaction without
      // one for it to live inside. The sheet grew three sections and a pinned
      // strip, so the row sits below the fold on this screen size: it is
      // brought into view first, or the tap lands on nothing.
      final downRow = find.byKey(const Key('instalmentDown'));
      await tester.ensureVisible(downRow);
      await settle(tester, steps: 8);
      await tester.tap(downRow);
      await settle(tester, steps: 20);
      await tester.enterText(find.byType(TextField).last, '2000');
      await settle(tester, steps: 6);
      // The text sheet's own action hands the value back to the form.
      await tester.tap(find.byType(EmberSaveButton).last);
      await settle(tester, steps: 20);
      // The fee line sits under the fields, so the frame has to be scrolled to
      // it: a picture of the top of the form proves nothing about the fee.
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -520));
      await settle(tester, steps: 10);
      await captureFrame(tester, 'fee-instalment-$tag',
          onStage: find.byKey(const Key('instalmentFee')));
    });

    testWidgets('the fee on a skipped row turned paid ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed();
      await tester.pumpWidget(host(
        app,
        (ctx) => Center(
          child: TextButton(
            onPressed: () => showRecurringHistoryEditSheet(
              ctx,
              RecurringHistoryEntry(
                id: 'h1',
                recurringId: 'rec_net',
                action: 'skipped',
                date: DateTime(2026, 12, 24),
                amount: 500,
                currency: 'EGP',
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await settle(tester, steps: 20);
      // The fee is offered only where the row will post a transaction: a
      // skipped row turned paid is that case.
      await tester.tap(find.text(tag == 'ar' ? 'دفع' : 'Pay').first);
      await settle(tester, steps: 12);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -320));
      await settle(tester, steps: 10);
      await captureFrame(tester, 'fee-history-$tag',
          onStage: find.byKey(const Key('historyFee')));
    });
  }
}
