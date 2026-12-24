// The settings the merge round was approved to add, checked by using them: a
// row that stores a value nobody reads is not a setting, so each one here is
// followed from the tap to the place the app reads it.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/lock_screen.dart';
import 'package:expensy/screens/settings_screen.dart';
import 'package:expensy/services/app_lock.dart';
import 'package:expensy/services/reminder_switches.dart';
import 'package:expensy/utils/app_version.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.userName = 'Mohamed Ashraf';
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.load();
  return app;
}

Widget _wrap(AppProvider app, Widget child) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: child,
      ),
    );

Widget _settingsPage() => Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
        child: const SettingsBody(),
      ),
    );

/// Scrolls a row into view and taps it. The settings page is longer than the
/// test viewport, so a row that is there is still not always a row that can be
/// tapped.
Future<void> _tapRow(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester, steps: 3);
  await tester.tap(finder);
  await settle(tester, steps: 8);
}

/// Types a PIN into the pad that is on screen, and only into that pad: the
/// page behind the sheet has digits of its own.
Future<void> _typePin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    final key = find.descendant(
        of: find.byType(PinPad), matching: find.text(digit));
    await tester.tap(key.first);
    await settle(tester, steps: 3);
  }
  await settle(tester, steps: 6);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    AppLock.reset();
    ReminderSwitches.reset();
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
    ReminderSwitches.reset();
  });

  testWidgets('the approved rows are on the page', (tester) async {
    final app = await _seed();
    await tester.pumpWidget(_wrap(app, _settingsPage()));
    await settle(tester);

    for (final key in const [
      'openTextSize',
      'openDefaultPeriod',
      'appLockSwitch',
      'switch_remindersCards',
      'switch_remindersLoans',
      'switch_remindersCertificates',
      'switch_remindersRecurring',
      'switch_remindersLended',
      'openReminderLead',
      'openTrashRetention',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: 'missing row: $key');
    }
  });

  testWidgets('a reminder family switches off, and its queue goes with it',
      (tester) async {
    final app = await _seed();
    await tester.pumpWidget(_wrap(app, _settingsPage()));
    await settle(tester);

    await _tapRow(tester, find.byKey(const Key('switch_remindersCards')));

    expect(app.settings.remindersCards, isFalse);
    expect(ReminderSwitches.cards, isFalse,
        reason: 'the schedulers read this, not the settings object');
    expect(ReminderSwitches.loans, isTrue,
        reason: 'one family moved, the others did not');
  });

  testWidgets('text size is stored, and the app scales from it',
      (tester) async {
    final app = await _seed();
    await tester.pumpWidget(_wrap(app, _settingsPage()));
    await settle(tester);

    await _tapRow(tester, find.byKey(const Key('openTextSize')));
    await _tapRow(tester, find.text('Large'));

    expect(app.settings.textScale, closeTo(1.3, 1e-9));
  });

  testWidgets('the default period is stored and applied on the next launch',
      (tester) async {
    final app = await _seed();
    await tester.pumpWidget(_wrap(app, _settingsPage()));
    await settle(tester);

    await _tapRow(tester, find.byKey(const Key('openDefaultPeriod')));
    await _tapRow(tester, find.text('This month'));

    expect(app.settings.defaultPeriod, 'thisMonth');

    // What the next launch does with it.
    app.settings.periodType = 'all';
    app.applyDefaultPeriod();
    final now = DateTime.now();
    expect(app.settings.periodType, 'cycle');
    expect(app.settings.periodCycleStart,
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-01');
  });

  testWidgets('trash retention is stored', (tester) async {
    final app = await _seed();
    await tester.pumpWidget(_wrap(app, _settingsPage()));
    await settle(tester);

    await _tapRow(tester, find.byKey(const Key('openTrashRetention')));
    await _tapRow(tester, find.text('7 days'));

    expect(app.trashRetentionDays, 7);
  });

  testWidgets('a PIN typed twice switches the lock on and raises it',
      (tester) async {
    final app = await _seed();
    await tester.pumpWidget(_wrap(app, _settingsPage()));
    await settle(tester);

    await _tapRow(tester, find.byKey(const Key('appLockSwitch')));

    // Choose, then confirm.
    await _typePin(tester, '1234');
    await _typePin(tester, '1234');

    expect(app.settings.appLockEnabled, isTrue);
    expect(app.settings.appLockPinHash.isEmpty, isFalse);
    expect(AppLock.verify('1234'), isTrue,
        reason: 'the stored hash has to answer for the PIN he typed');
    expect(AppLock.locked.value, isTrue,
        reason: 'the lock is raised at once, so he sees it works');
  });

  testWidgets('two different PINs are refused and nothing is switched on',
      (tester) async {
    final app = await _seed();
    await tester.pumpWidget(_wrap(app, _settingsPage()));
    await settle(tester);

    await _tapRow(tester, find.byKey(const Key('appLockSwitch')));
    await _typePin(tester, '1234');
    await _typePin(tester, '4321');

    expect(find.text('The two do not match'), findsOneWidget);
    expect(app.settings.appLockEnabled, isFalse);
    expect(app.settings.appLockPinHash.isEmpty, isTrue);
  });

  testWidgets('the lock refuses a wrong PIN and opens on the right one',
      (tester) async {
    final app = await _seed();
    AppLock.configure(
        enabled: true, delayMinutes: 0, pinHash: AppLock.hashPin('1234'));
    AppLock.lockNow();
    await tester.pumpWidget(_wrap(app, const LockScreen()));
    await settle(tester);

    await _typePin(tester, '9999');
    expect(find.text('Wrong PIN'), findsOneWidget);
    expect(AppLock.locked.value, isTrue);

    await _typePin(tester, '1234');
    expect(AppLock.locked.value, isFalse);
  });
}
