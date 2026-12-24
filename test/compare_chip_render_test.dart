// The change chip against an empty previous window.
//
// A percentage of nothing is not a number: when the window before this one
// spent nothing there is no comparison to draw, so the chip says there is
// nothing to compare instead of reading "100% up" on an empty base. Two
// surfaces carry it: the Past band on the Worth screen, and the trend chips on
// the categories inside Trends.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/insights_screen.dart';
import 'package:expensy/screens/position_screen.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  AppProvider seed() {
    final app = AppProvider();
    final now = DateTime.now();
    app.accounts
      ..clear()
      ..add(Account(
        id: 'acc1',
        name: 'Checking',
        type: 'bank',
        balance: 5000,
        currency: 'USD',
        colorValue: 0xFF1E88E5,
      ));
    app.categories
      ..clear()
      ..add(AppCategory(
          id: 'cw_food', name: 'Food', type: 'expense', colorValue: 0xFFE65100));
    app.settings.currency = 'USD';
    app.transactions.clear();
    // One expense this month, nothing in the window before it: the case both
    // chips used to report as a 100% rise.
    app.transactions.add(AppTransaction(
      id: 't1',
      amount: 120,
      type: 'expense',
      accountId: 'acc1',
      date: DateTime(now.year, now.month, 4, 12),
      currency: 'USD',
      description: 'Groceries',
      categoryId: 'cw_food',
    ));
    return app;
  }

  Future<void> pump(WidgetTester tester, AppProvider app, Widget home,
      Locale locale) async {
    await tester.pumpWidget(RepaintBoundary(
      key: shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: testTheme(surface: TestSurface.dark),
          home: home,
        ),
      ),
    ));
    await settle(tester, steps: 20);
    // Both surfaces draw their figures off an isolate; let it answer.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await settle(tester, steps: 10);
  }

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('the change chip with an empty previous window ($tag)',
        (tester) async {
      await loadTestFonts();
      ServiceLocalizations.setLanguageCode(tag);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = seed();
      await pump(tester, app, const PositionScreen(), locale);
      // The Past band, which carries the chip, sits below the month grid.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await settle(tester, steps: 15);

      final l10n = AppLocalizations.of(
          tester.element(find.byType(PositionScreen)))!;
      expect(find.text(l10n.compare_nothingToCompare), findsOneWidget,
          reason: 'the chip must say there is nothing to compare');
      expect(find.textContaining('100%'), findsNothing);
      expect(find.textContaining('١٠٠٪'), findsNothing);
      await captureFrame(tester, 'compare-chip-$tag',
          onStage: find.byType(PositionScreen));
    });

    testWidgets('the trend chip with an empty previous window ($tag)',
        (tester) async {
      await loadTestFonts();
      ServiceLocalizations.setLanguageCode(tag);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = seed();
      await pump(tester, app, const InsightsScreen(), locale);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
      await settle(tester, steps: 12);

      expect(find.textContaining('100%'), findsNothing);
      expect(find.textContaining('١٠٠٪'), findsNothing);
      expect(
          find.text(AppLocalizations.of(
                  tester.element(find.byType(InsightsScreen)))!
              .compare_nothingToCompare),
          findsWidgets,
          reason: 'a category with no previous spend has nothing to compare');
      await captureFrame(tester, 'trend-chip-$tag',
          onStage: find.byType(InsightsScreen));
    });
  }
}
