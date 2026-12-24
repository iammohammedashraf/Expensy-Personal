// One figure, one currency.
//
// The Accounts section draws the code once, as a small label beside a figure
// that carries none. It used to get that figure by stripping " EGP" off a
// finished amount string; when the amount grew a trailing isolate the strip
// stopped matching and every figure printed "EGP EGP" - on both languages,
// past fourteen commits, because nothing asserted this.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/activity_log_screen.dart';
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/home/accounts_overview.dart';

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

  test('the builder draws the unit once, and the figure without it', () {
    final figure = moneyFigure(1234.5);
    final full = moneyAmount(1234.5, 'EGP');
    expect(figure.contains('EGP'), isFalse,
        reason: 'the figure run carries no currency: the surface draws it');
    expect('EGP'.allMatches(full).length, 1,
        reason: 'an amount carries its unit exactly once: "$full"');
    expect(full.contains(figure), isTrue,
        reason: 'the amount is the same figure run plus its unit: "$full"');
    // The signed form keeps its sign on the figure, not on the unit.
    final signed = moneyAmount(-1234.5, 'EGP');
    expect(signed.contains(moneyFigure(-1234.5)), isTrue);
    expect('EGP'.allMatches(signed).length, 1);
  });

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    Future<AppProvider> seed() async {
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      return seedPublishLedger();
    }

    Widget host(AppProvider app, Widget child) => RepaintBoundary(
          key: shotKey,
          child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(),
            home: child,
          ),
        ),
        );

    testWidgets('the Accounts section draws its code once ($tag)',
        (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await seed();
      await tester.pumpWidget(host(app, const HomeScreen()));
      await settle(tester, steps: 14);

      final section = find.byType(AccountsOverview);
      expect(section, findsOneWidget);
      final unit = Numerals.currency(app.settings.currency);
      // Every figure in the section is handed to the money widget without a
      // unit: the section prints the unit itself, in smaller type.
      final figures = tester.widgetList<EmberMoney>(find.descendant(
          of: section, matching: find.byType(EmberMoney)));
      expect(figures, isNotEmpty,
          reason: 'the section draws figures, or this test proves nothing');
      for (final f in figures) {
        expect(f.text.contains(unit), isFalse,
            reason: 'the section already prints "$unit" beside this figure: '
                '"${f.text}"');
      }
      // The frame the batch lane reads: the section's figures and their one
      // label, side by side. The section sits under the net-worth card, so
      // Home is scrolled to it first.
      await tester.scrollUntilVisible(section, 300,
          scrollable: find.byType(Scrollable).first);
      await settle(tester, steps: 6);
      await captureFrame(tester, 'accounts-currency-$tag', onStage: section);
    });

    for (final surface in const ['Home', 'ledger', 'activity log']) {
      testWidgets('no surface prints its currency twice ($tag, $surface)',
          (tester) async {
        await loadTestFonts();
        tester.view.physicalSize = const Size(1170, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final app = await seed();
        final child = switch (surface) {
          'Home' => const HomeScreen(),
          'ledger' => const TransactionsScreen(),
          _ => const ActivityLogScreen(),
        };
        await tester.pumpWidget(host(app, child));
        await settle(tester, steps: 14);

        final unit = Numerals.currency(app.settings.currency);
        final texts = <String>[
          ...tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? ''),
          ...tester
              .widgetList<RichText>(find.byType(RichText))
              .map((t) => t.text.toPlainText()),
        ];
        final doubled = texts
            .where((d) => RegExp('${RegExp.escape(unit)}(\\s|\\u2069)+'
                    '${RegExp.escape(unit)}')
                .hasMatch(d))
            .toList();
        expect(doubled, isEmpty,
            reason: '$surface prints the currency twice in one line: $doubled');
      });
    }
  }
}
