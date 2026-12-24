// The two ways this feature fails without looking broken: a flash that never
// clears itself, and a delete that removes the log line but leaves the thing it
// names in the app. Both are asserted here rather than trusted.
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
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

Future<AppProvider> _seed() async {
  final app = await seedPublishLedger();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  final cib = app.accounts.firstWhere((a) => a.name == 'CIB');
  await app.logActivity('edited', 'account', cib.id, 'CIB');
  return app;
}

Widget _app(AppProvider app) => ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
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

  Future<AppProvider> open(WidgetTester tester) async {
    final app = await _seed();
    Numerals.setLanguageCode('en');
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(app));
    await settle(tester);
    return app;
  }

  testWidgets('the flash clears itself and a second tap fires again',
      (tester) async {
    await loadTestFonts();
    final app = await open(tester);
    final i = app.activity.indexWhere((e) => e.kind == 'account');
    final row = find.byKey(Key('activity_${app.activity[i].id}'));

    await tester.tap(row);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    expect(find.byType(AccountDetailScreen), findsOneWidget);
    expect(app.highlight, isNotNull,
        reason: 'the request must still be live while the glow is on screen');
    final firstNonce = app.highlight!.nonce;

    // Past the end of the glow: nothing is left to play, and nothing is left
    // waiting to replay on the next rebuild.
    await tester.pump(const Duration(milliseconds: 2200));
    expect(app.highlight, isNull,
        reason: 'a request that outlives its glow would fire again on any '
            'rebuild of the destination');

    // Back to the log and the same row again: a fresh request, not a replay.
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.byKey(Key('activity_${app.activity[i].id}')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    expect(app.highlight, isNotNull);
    expect(app.highlight!.nonce, greaterThan(firstNonce),
        reason: 'the same item tapped twice must flash twice');
  });

  testWidgets('deleting a selection removes the items, not only their rows',
      (tester) async {
    await loadTestFonts();
    final app = await open(tester);
    final txIds = app.transactions.map((t) => t.id).toList();
    expect(txIds.length, greaterThanOrEqualTo(2));
    final before = app.activity.length;

    // The two newest transaction rows in the log.
    final rows = app.activity
        .where((e) => e.kind == 'transaction' && e.action == 'added')
        .take(2)
        .toList();
    expect(rows.length, 2);
    await tester.longPress(find.byKey(Key('activity_${rows[0].id}')));
    await tester.pump();
    await tester.tap(find.byKey(Key('activity_${rows[1].id}')));
    await tester.pump(const Duration(milliseconds: 700));

    await tester.tap(find.byKey(const Key('activityDeleteSelected')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('activityDeleteConfirm')));
    await settle(tester);

    for (final e in rows) {
      expect(app.transactions.where((t) => t.id == e.objectId), isEmpty,
          reason: 'the transaction behind the row is still in the app');
    }
    // The app writes its own deleted rows, so the log grew rather than shrank.
    expect(app.activity.length, greaterThan(before));
    expect(app.activity.where((e) => e.action == 'deleted'), isNotEmpty);

    // The confirmation's snackbar is on a three-second timer; let it run out so
    // the test does not end with a pending timer.
    await tester.pump(const Duration(seconds: 4));
  });
}
