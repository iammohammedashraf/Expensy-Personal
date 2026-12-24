// The gate, not just the pad: the app stays mounted under the lock, the lock
// covers it when it is raised, and unlocking brings the app back rather than
// rebuilding it from nothing.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/lock_screen.dart';
import 'package:expensy/services/app_lock.dart';
import 'package:expensy/utils/app_version.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    AppLock.reset();
    PackageInfo.setMockInitialValues(
      appName: 'Qirsh',
      packageName: 'com.egyqirsh',
      version: kAppVersion,
      buildNumber: File('pubspec.yaml')
          .readAsLinesSync()
          .firstWhere((l) => l.startsWith('version:'))
          .split('+')
          .last
          .trim(),
      buildSignature: '',
    );
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
    AppLock.reset();
  });

  testWidgets('the lock covers the app and leaves it mounted', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = AppProvider();
    await app.load();
    AppLock.configure(
        enabled: true, delayMinutes: 0, pinHash: AppLock.hashPin('1234'));
    AppLock.lockNow();

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: const LockGate(child: Scaffold(body: Text('the app'))),
      ),
    ));
    await settle(tester);

    expect(find.byType(PinPad), findsOneWidget);
    // The app is still mounted, but nothing of it is spoken or tappable while
    // the lock is up.
    expect(find.text('the app', skipOffstage: false), findsOneWidget,
        reason: 'the shell stays mounted, so unlocking is not a rebuild');
    expect(find.bySemanticsLabel('the app'), findsNothing,
        reason: 'a balance must not be readable over the lock');

    // The right PIN, typed on the pad.
    for (final digit in ['1', '2', '3', '4']) {
      await tester.tap(find.descendant(
          of: find.byType(PinPad), matching: find.text(digit)).first);
      await settle(tester, steps: 3);
    }
    await settle(tester);

    expect(find.byType(PinPad), findsNothing);
    expect(find.text('the app'), findsOneWidget,
        reason: 'unlocking returns to the same app, not a rebuilt one');
    expect(find.bySemanticsLabel('the app'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('with the lock off the gate is not in the way', (tester) async {
    final app = AppProvider();
    await app.load();

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: const LockGate(child: Scaffold(body: Text('the app'))),
      ),
    ));
    await settle(tester);

    expect(find.text('the app'), findsOneWidget);
    expect(find.byType(PinPad), findsNothing);
  });
}
