// Frames for the activity log round, drawn from the app's own widgets: a
// selection with the actions it enables, the confirmation that names what goes,
// the destination at the peak of the glow, and the same screen after it has
// gone. The glow is captured by pumping the animation to a fixed point rather
// than hoping a screenshot lands on it.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';
import 'package:expensy/screens/activity_log_screen.dart';
import 'package:expensy/screens/budget_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/flash_on_target.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

Future<AppProvider> _seed() async {
  final app = await seedPublishLedger();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  // The ledger seeding wrote the day's real adds. Two more give the selection
  // an account to open and a deletion that is inert by design.
  final cib = app.accounts.firstWhere((a) => a.name == 'CIB');
  await app.logActivity('edited', 'account', cib.id, 'CIB');
  await app.logActivity(
      'deleted', 'wishlist', 'w_gone', 'Noise-cancelling headphones');
  return app;
}

Widget _app(AppProvider app, Locale locale) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: testTheme(),
        builder: (context, child) =>
            RepaintBoundary(key: shotKey, child: child ?? const SizedBox()),
        home: const ActivityLogScreen(),
      ),
    );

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

  Future<AppProvider> open(WidgetTester tester, Locale locale) async {
    final app = await _seed();
    Numerals.setLanguageCode(locale.languageCode);
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(app, locale));
    await settle(tester);
    return app;
  }

  Finder rowFor(AppProvider app, int i) =>
      find.byKey(Key('activity_${app.activity[i].id}'));

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}.entries) {
    final lang = entry.key;
    final locale = entry.value;

    testWidgets('a selection with the actions it enables ($lang)',
        (tester) async {
      await loadTestFonts();
      resetFrames();
      final app = await open(tester, locale);
      await tester.longPress(rowFor(app, 1));
      await tester.pump();
      await tester.tap(rowFor(app, 2));
      // Let the tap's ripple finish, so the frame shows the selection and not
      // a splash frozen mid-animation.
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byKey(const Key('activityDeleteSelected')), findsOneWidget);
      await captureFrame(tester, 'activity-1-selection-$lang',
          onStage: find.byKey(const Key('activityDeleteSelected')));
    });

    testWidgets('the confirmation names what goes ($lang)', (tester) async {
      await loadTestFonts();
      resetFrames();
      final app = await open(tester, locale);
      await tester.longPress(rowFor(app, 1));
      await tester.pump();
      await tester.tap(rowFor(app, 2));
      await tester.pump();
      await tester.tap(find.byKey(const Key('activityDeleteSelected')));
      await settle(tester);
      await captureFrame(tester, 'activity-2-confirm-$lang',
          onStage: find.byKey(const Key('activityDeleteConfirm')));
    });

    testWidgets('the destination at the peak of the glow ($lang)',
        (tester) async {
      await loadTestFonts();
      resetFrames();
      final app = await open(tester, locale);
      // The account row is the one that opens a pushed screen.
      final i = app.activity.indexWhere((e) => e.kind == 'account');
      expect(i, greaterThanOrEqualTo(0));
      await tester.tap(rowFor(app, i));
      // One frame to start the route and the flash, then 320ms: the glow has
      // risen (224ms) and is holding, so the frame is the flash and not its
      // first flicker.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      expect(find.byType(AccountDetailScreen), findsOneWidget);
      expect(find.byType(FlashOnTarget), findsWidgets);
      await captureFrame(tester, 'activity-3-flash-$lang',
          onStage: find.byType(AccountDetailScreen));
    });

    testWidgets('the same screen once the glow has gone ($lang)',
        (tester) async {
      await loadTestFonts();
      resetFrames();
      final app = await open(tester, locale);
      final i = app.activity.indexWhere((e) => e.kind == 'account');
      await tester.tap(rowFor(app, i));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      // Past the 1600ms flash: nothing is lit any more.
      await tester.pump(const Duration(milliseconds: 2000));
      await captureFrame(tester, 'activity-4-after-$lang',
          onStage: find.byType(AccountDetailScreen));
    });
  }

  // The two destinations that are lists rather than one card: the ledger row a
  // payment lives on, and one list screen. Both are shot on the same rebased
  // code as the four above, so the day header under the glow is v6's.
  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}.entries) {
    final lang = entry.key;
    final locale = entry.value;

    testWidgets('the ledger row the log walks to, at the peak ($lang)',
        (tester) async {
      await loadTestFonts();
      resetFrames();
      final app = await seedPublishLedger();
      app.settings.currency = 'EGP';
      app.settings.appFont = 'inter';
      Numerals.setLanguageCode(locale.languageCode);
      addTearDown(() => Numerals.setLanguageCode('en'));
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: testTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: shotKey, child: child ?? const SizedBox()),
          home: const TransactionsScreen(),
        ),
      ));
      await settle(tester);

      // The same request the log makes when a payment row is tapped.
      app.requestReveal('transaction', 'tx_1');
      await tester.pump();
      // The walk settles the row into view first (220ms), then the glow rises.
      await tester.pump(const Duration(milliseconds: 320));
      await tester.pump(const Duration(milliseconds: 320));
      expect(find.byType(FlashOnTarget), findsWidgets);
      await captureFrame(tester, 'activity-5-ledger-$lang',
          onStage: find.byType(TransactionsScreen));
    });

    testWidgets('a list screen row at the peak ($lang)', (tester) async {
      await loadTestFonts();
      resetFrames();
      final app = await seedPublishLedger(homeExtras: true);
      app.settings.currency = 'EGP';
      app.settings.appFont = 'inter';
      Numerals.setLanguageCode(locale.languageCode);
      addTearDown(() => Numerals.setLanguageCode('en'));
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: testTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: shotKey, child: child ?? const SizedBox()),
          home: const BudgetScreen(),
        ),
      ));
      await settle(tester);
      app.requestHighlight('budget', 'b_food');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      expect(find.byType(FlashOnTarget), findsWidgets);
      await captureFrame(tester, 'activity-6-list-$lang',
          onStage: find.byType(BudgetScreen));
    });
  }
}
