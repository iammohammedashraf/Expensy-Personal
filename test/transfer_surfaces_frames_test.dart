// The other two places a transfer is drawn, framed in both languages.
//
// The ledger's merged row and the detail card both used to title a transfer
// with the account names. They now read like the shared row: the type is the
// name, and the two accounts sit under it in one faded tab blended from their
// own colours, with the arrow pointing at the account the money reached. The
// frames are the evidence, because the Arabic arrow was wrong while a widget
// test was green.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/widgets/shared_widgets.dart';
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

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    // The fixture anchors its rows two days back; the transfer joins them.
    // Read through the anchor at call time, not when this file registers its
    // tests: the anchor is only set once the fixture has actually seeded.
    DateTime transferDay() =>
        publishLedgerAnchor.subtract(const Duration(days: 2));
    final tag = entry.$1;
    final locale = entry.$2;

    Future<AppProvider> seed() async {
      // The language is in the app's own settings before it loads, which is
      // how the app gets it. Setting it after load left the first frames in
      // the other language: the header was drawn before the app knew.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      final app = await seedPublishLedger();
      // One transfer, out of CIB into Cash, with a name he wrote himself.
      // The day the fixture's own rows sit on, so the transfer shares their
      // group instead of opening a second one below the fold.
      await app.addTransfer(
          fromId: 'acc_cib',
          toId: 'acc_cash',
          fromAmount: 480,
          title: 'Cash top up',
          date: transferDay().add(const Duration(minutes: 16)));
      return app;
    }

    Widget host(AppProvider app, Widget child) =>
        RepaintBoundary(
          key: shotKey,
          child: ChangeNotifierProvider<AppProvider>.value(
            value: app,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: testTheme(surface: TestSurface.dark),
              home: child,
            ),
          ),
        );

    testWidgets('the ledger row for a transfer ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 900);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await seed();
      await tester.pumpWidget(host(app, const TransactionsScreen()));
      await settle(tester, steps: 10);

      final pill = find.byType(AccountBlendPill);
      expect(pill, findsOneWidget);
      final l10n = AppLocalizations.of(tester.element(pill))!;
      expect(find.text(l10n.transfer_transfer), findsWidgets,
          reason: 'the row is titled by its type');
      expect(find.descendant(of: pill, matching: find.text('CIB')),
          findsOneWidget);
      expect(find.descendant(of: pill, matching: find.text('Cash')),
          findsOneWidget);
      await captureFrame(tester, 'pair-row-$tag', onStage: pill);
    });

    testWidgets('a frame does not depend on when the language arrived ($tag)',
        (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 900);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await seed();
      await tester.pumpWidget(host(app, const TransactionsScreen()));
      await settle(tester, steps: 10);

      // The header as the app's own helper spells it in this language: a
      // string built from the locale, not from whatever the global happened
      // to be when the screen was first drawn.
      final header = emberDateLong(transferDay(), tag,
          pattern: 'd MMMM yyyy');
      expect(find.text(header), findsOneWidget,
          reason: 'the day header reads the screen\'s language on the first '
              'draw');
      // And the same words again from a second draw with no reload in
      // between: a frame that changes between two builds is a frame that was
      // waiting for something to load, which is not evidence.
      await tester.pump();
      await settle(tester, steps: 4);
      expect(find.text(header), findsOneWidget,
          reason: 'and the same header on the second draw, with no reload');
      // No frame of its own: this is the same screen the row frame draws, and
      // two identical pictures would prove nothing. The assertions are the
      // proof; the header is cropped from the row frame.
    });

    testWidgets('the delete confirmation for a transfer ($tag)',
        (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 1400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await seed();
      final out = app.transactions.firstWhere((t) => t.type == 'expense');
      await tester.pumpWidget(host(
        app,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    showTransactionDetailSheet(context, transaction: out),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await settle(tester, steps: 14);
      await tester.tap(find.byKey(const Key('transactionDetailDelete')));
      await settle(tester, steps: 12);

      final pill = find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(AccountBlendPill));
      expect(pill, findsOneWidget,
          reason: 'the confirmation names the transfer with its two ends');
      final l10n = AppLocalizations.of(tester.element(pill))!;
      expect(find.text(l10n.shared_widgets_deleteConfirm(l10n.transfer_transfer)),
          findsOneWidget,
          reason: 'and it is a sentence about the transfer, not about a pair '
              'of names glued together');
      await captureFrame(tester, 'delete-confirm-$tag', onStage: pill);
    });

    testWidgets('the detail card for a transfer ($tag)', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 1400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await seed();
      final out = app.transactions.firstWhere((t) => t.type == 'expense');
      await tester.pumpWidget(host(
        app,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    showTransactionDetailSheet(context, transaction: out),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await settle(tester, steps: 14);

      final pill = find.byType(AccountBlendPill);
      expect(pill, findsOneWidget);
      final l10n = AppLocalizations.of(tester.element(pill))!;
      expect(find.text(l10n.transfer_transfer), findsWidgets);
      expect(find.text('CIB → Cash'), findsNothing,
          reason: 'the card no longer titles itself with the account names');
      await captureFrame(tester, 'detail-card-$tag', onStage: pill);
    });
  }
}
