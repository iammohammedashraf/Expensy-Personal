// The windows in the debts family, in both languages, for the round that put
// them on one glass pane, one inset and one action.
//
// The receive-debt-payment sheet is the one he screenshotted: the blurred page
// had washed out to a grey cloud, the corner of the sheet met the screen edge
// with a light arc, and the action sat on the gesture bar. This file draws it,
// and the person and record forms, so the before and the after can be compared
// on the same harness instead of by memory.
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
import 'package:expensy/screens/lended_person_screen.dart';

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

    Future<(AppProvider, LendedPerson, LendedMoney)> seed() async {
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      final app = await seedPublishLedger();
      final person =
          LendedPerson(id: 'p_ayat', name: 'Ayat', colorValue: 0xFF8B5CF6);
      await app.addLendedPerson(person);
      final record = LendedMoney(
        id: 'l1',
        personId: person.id,
        amount: 518,
        type: 'lent',
        accountId: app.accounts.first.id,
        currency: app.settings.currency,
        date: DateTime(2026, 12, 13, 23, 30),
        notes: 'Home Internet & Landline Bill (Dec)',
      );
      await app.addLended(record);
      await app.recordLendedPayment(record, 500,
          date: DateTime(2026, 12, 16, 17, 30), noTransaction: true);
      await app.load();
      return (app, app.personById(person.id)!, record);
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
              home: Scaffold(
                body: Builder(builder: (ctx) => builder(ctx)),
              ),
            ),
          ),
        );

    testWidgets('the receive-debt-payment sheet ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      // A phone with a gesture bar, so the inset the action clears is in the
      // picture rather than assumed.
      // viewPadding, not padding: the sheets read viewPaddingOf, and a
      // frame shot without it cannot show the inset the round adds.
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewPadding);
      final (app, _, record) = await seed();
      final l10n = await AppLocalizations.delegate.load(locale);
      await tester.pumpWidget(host(
        app,
        (ctx) => Center(
          child: TextButton(
            onPressed: () => openDebtPaymentSheet(ctx, record),
            child: const Text('open'),
          ),
        ),
      ));
      await settle(tester, steps: 6);
      await tester.tap(find.text('open'));
      await settle(tester, steps: 16);
      await captureFrame(tester, 'receive-$tag',
          onStage: find.byKey(const Key('debtPaySave')));
      // The action clears the phone's gesture bar, so the frame is taken with
      // one present: without it the inset this round adds is invisible.
      expect(find.text(l10n.lended_payment_receive), findsOneWidget);
    });

    testWidgets('the sheet over a bright card ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      // viewPadding, not padding: the sheets read viewPaddingOf, and a
      // frame shot without it cannot show the inset the round adds.
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewPadding);
      final (app, _, record) = await seed();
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
            home: Scaffold(
              body: Builder(
                builder: (ctx) => Column(children: [
                  // A bright card, like the debt card the sheet opens over:
                  // the corner seam only shows where the page is not black.
                  Container(
                    height: 420,
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9543F),
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () => openDebtPaymentSheet(ctx, record),
                      child: const Text('open'),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ));
      await settle(tester, steps: 6);
      await tester.tap(find.text('open'));
      await settle(tester, steps: 16);
      await captureFrame(tester, 'seam-$tag',
          onStage: find.byKey(const Key('debtPaySave')));
    });

    testWidgets('the person editor, scrolled to its colour row ($tag)',
        (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      // viewPadding, not padding: the sheets read viewPaddingOf, and a
      // frame shot without it cannot show the inset the round adds.
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewPadding);
      final (app, person, _) = await seed();
      await tester.pumpWidget(host(
        app,
        (ctx) => Center(
          child: TextButton(
            onPressed: () =>
                LendedPersonScreen.editEntry(ctx, person),
            child: const Text('open'),
          ),
        ),
      ));
      await settle(tester, steps: 6);
      await tester.tap(find.text('open'));
      await settle(tester, steps: 16);
      // The bottom of the form: the colour row, the action and the bar under
      // it, which is where the swatches were cut in half.
      // Past the end, so the frame shows the true bottom of the form rather
      // than a viewport that happens to stop mid-row.
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -2400));
      await settle(tester, steps: 8);
      await captureFrame(tester, 'person-bottom-$tag',
          onStage: find.byKey(const Key('personSave')));
    });
  }
}
