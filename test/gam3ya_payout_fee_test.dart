// The fee on a gam3ya payout: money in, so the charge comes off what arrived.
//
// The payout still reads as the money that came in - the bank's charge is a
// row inside it, not a smaller payout, so the circle's own figure does not
// move and the ledger explains the difference.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/gam3ya_sheets.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';
import 'support/publish_ledger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'en'}),
    });
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Gam3ya circle() => Gam3ya(
        id: 'g1',
        name: 'Family circle',
        monthlyAmount: 1000,
        durationMonths: 6,
        startDate: DateTime(2026, 1, 1),
        accountId: 'acc_cib',
        currency: 'EGP',
        memberCount: 6,
      );

  test('a fee on a payout is a row inside it, and the account nets the charge',
      () async {
    final app = await seedPublishLedger();
    final g = circle();
    await app.addGam3ya(g);
    final before = app.accountById('acc_cib')!.balance;

    await app.receiveGam3yaPayout(g,
        accountId: 'acc_cib',
        date: DateTime(2026, 12, 24),
        feeAmount: 25,
        feeAccountId: 'acc_cib');

    final payout = app.transactions.firstWhere(
        (t) => t.categoryId == 'sys_gam3ya_payout' && t.feeGroupId == null);
    final fee = app.transactions.firstWhere(
        (t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(payout.id));

    expect(payout.amount, g.payoutAmount,
        reason: 'the payout is what arrived, not what arrived minus the charge');
    expect(fee.amount, 25);
    expect(fee.categoryId, 'sys_transfer_fee');
    expect(app.accountById('acc_cib')!.balance - before, closeTo(5975, 0.01),
        reason: 'money in, so the charge comes off what arrived');
  });

  test('editing the payout keeps its fee instead of deleting it', () async {
    final app = await seedPublishLedger();
    final g = circle();
    await app.addGam3ya(g);
    await app.receiveGam3yaPayout(g,
        accountId: 'acc_cib',
        date: DateTime(2026, 12, 24),
        feeAmount: 25,
        feeAccountId: 'acc_cib');

    // The edit replaces the payout's transaction, and the fee row goes with the
    // old one, so the fee has to be handed to the new payout.
    await app.editGam3yaPayout(app.gam3yas.first,
        accountId: 'acc_cib',
        date: DateTime(2026, 12, 25),
        amount: 6000,
        feeAmount: 25,
        feeAccountId: 'acc_cib');

    final payout = app.transactions.firstWhere(
        (t) => t.categoryId == 'sys_gam3ya_payout' && t.feeGroupId == null);
    expect(
        app.transactions.where(
            (t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(payout.id)),
        hasLength(1),
        reason: 'the edited payout still carries exactly one fee');
  });

  testWidgets('the payout edit opens with the fee it already carries',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    final g = circle();
    await app.addGam3ya(g);
    await app.receiveGam3yaPayout(g,
        accountId: 'acc_cib',
        date: DateTime(2026, 12, 24),
        feeAmount: 25,
        feeAccountId: 'acc_cib');
    final record = app.gam3yaPayoutRecord(g.id)!;

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: buildTheme(seed: 'violet', dark: true, amoled: true),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: TextButton(
                onPressed: () => showGam3yaLogSheet(ctx,
                    circle: app.gam3yas.first,
                    mode: Gam3yaSheetMode.editPayout,
                    record: record),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await settle(tester, steps: 20);

    // The chip has to show the charge that is already on the payout. It used
    // to say "+ Extra fee" over a payout carrying one, and the save then
    // deleted the fee row and put the money back.
    expect(find.textContaining('25.00'), findsWidgets,
        reason: 'the edit opens with the fee it already carries');

    await tester.tap(find.byKey(const Key('gam3yaSave')));
    await settle(tester, steps: 20);

    final payout = app.transactions.firstWhere(
        (t) => t.categoryId == 'sys_gam3ya_payout' && t.feeGroupId == null);
    final fees = app.transactions.where(
        (t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(payout.id));
    expect(fees, hasLength(1),
        reason: 'an edit that does not touch the fee keeps it');
    expect(fees.first.amount, 25);
  });
}
