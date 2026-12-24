// The frames of the merge round: the Position tab as it stands after the four
// screens became one, the More page that now carries the settings, the settings
// rows the round adds, and the lock that covers them. Arabic and English, at
// phone size, drawn through the shared harness so a frame proves the commit it
// came from.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/lock_screen.dart';
import 'package:expensy/screens/more_screen.dart';
import 'package:expensy/screens/position_screen.dart';
import 'package:expensy/screens/settings_screen.dart';
import 'package:expensy/services/app_lock.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

DateTime get _today {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// The same seed the Position frames use: two accounts, one bill of each kind
/// that is due, and a day of small purchases with two transfers.
Future<AppProvider> _seed(String lang) async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.languageCode = lang;
  Numerals.setLanguageCode(lang);
  // The category names come through ServiceLocalizations, which the app sets
  // when the language changes; a seed has to set it the same way or the frame
  // shows English names in an Arabic screen.
  ServiceLocalizations.setLanguageCode(lang);

  await app.addAccount(Account(
      id: 'acc_cib',
      name: lang == 'ar' ? 'البنك التجاري' : 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: lang == 'ar' ? 'نقدي' : 'Cash',
      type: 'cash',
      balance: 3200,
      currency: 'EGP',
      colorValue: 0xFF43A047));

  // A spending category of his own, so the frames do not read a raw id back at
  // him and the three purchases count as spending rather than as a fee.
  const cat = 'cat_daily';
  await app.addCategory(AppCategory(
      id: cat,
      name: lang == 'ar' ? 'مصروف يومي' : 'Daily',
      nameAr: 'مصروف يومي',
      type: 'expense',
      colorValue: 0xFF8E6E53));

  final today = _today;
  final monthEnd = DateTime(today.year, today.month + 1, 0).day;
  int ahead(int days) {
    final d = today.day + days;
    return d <= monthEnd ? d : monthEnd;
  }

  await app.addRecurring(RecurringPayment(
    id: 'rec_net',
    name: lang == 'ar' ? 'الإنترنت' : 'Internet',
    accountId: 'acc_cib',
    categoryId: cat,
    amount: 450,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(today.year, today.month, ahead(1)),
    nextDate: DateTime(today.year, today.month, ahead(1)),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_mobile',
    name: lang == 'ar' ? 'فاتورة الموبايل' : 'Mobile bill',
    accountId: 'acc_cib',
    categoryId: cat,
    amount: 180,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(today.year, today.month, ahead(2)),
    nextDate: DateTime(today.year, today.month, ahead(2)),
  ));
  await app.addLoan(Loan(
    id: 'loan_car',
    name: lang == 'ar' ? 'قرض السيارة' : 'Car loan',
    principal: 24000,
    currency: 'EGP',
    startDate: today,
    endDate: DateTime(today.year + 2, today.month, today.day),
    accountId: 'acc_cib',
    reminderDay: ahead(3),
  ));
  await app.addLendedPerson(LendedPerson(
      id: 'p_omar',
      name: lang == 'ar' ? 'عمر' : 'Omar',
      colorValue: 0xFFE76F51));
  await app.addLended(LendedMoney(
    id: 'l_omar',
    personId: 'p_omar',
    amount: 1200,
    type: 'borrowed',
    accountId: 'acc_cib',
    date: today,
    dueDate: DateTime(today.year, today.month, ahead(5)),
  ));

  final day = DateTime(today.year, today.month, today.day - 1);
  for (final row in [
    ('tx_transport', 56.0, lang == 'ar' ? 'مواصلات العمل' : 'Work Transportation'),
    ('tx_food', 20.0, lang == 'ar' ? 'طعام سريع' : 'Fast Food'),
    ('tx_pharmacy', 20.0, lang == 'ar' ? 'صيدلية' : 'Pharmacy'),
  ]) {
    await app.addTransaction(AppTransaction(
      id: row.$1,
      type: 'expense',
      amount: row.$2,
      description: row.$3,
      accountId: 'acc_cib',
      categoryId: cat,
      date: day,
    ));
  }
  await app.addTransfer(
    fromId: 'acc_cib',
    toId: 'acc_cash',
    fromAmount: 480,
    date: day,
    title: lang == 'ar' ? 'سحب نقدي' : 'Cash top-up',
    feeAmount: 0.5,
  );
  return app;
}

Widget _app(AppProvider app, Widget child, Locale locale) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: testTheme(),
        home: RepaintBoundary(key: shotKey, child: child),
      ),
    );

/// The Past band computes off the main isolate, so pump in steps and give the
/// isolate its moment rather than settling on a spinner.
Future<void> _settleBand(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    AppLock.reset();
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
    AppLock.reset();
  });

  for (final lang in const ['ar', 'en']) {
    final locale = Locale(lang);

    testWidgets('Position, $lang: the three bands', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed(lang);
      await tester.pumpWidget(_app(app, const PositionScreen(), locale));
      await _settleBand(tester);

      await captureFrame(tester, 'merge-position-$lang-now');

      // Down to what came before: the period figures, the change against the
      // window before it, and the row into the full analysis.
      await tester.drag(find.byType(ListView).first, const Offset(0, -1560));
      await _settleBand(tester);
      await captureFrame(tester, 'merge-position-$lang-past');
    });

    testWidgets('More and Settings, $lang: one page', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed(lang);
      app.settings.appLockEnabled = true;
      app.settings.appLockPinHash = AppLock.hashPin('1234');
      app.settings.appLockDelayMinutes = 5;
      AppLock.configure(
          enabled: true, delayMinutes: 5, pinHash: app.settings.appLockPinHash);
      await tester.pumpWidget(_app(app, const MoreScreen(), locale));
      await settle(tester);

      await captureFrame(tester, 'merge-more-$lang');

      // The settings rows themselves, scrolled to the sections this round adds.
      await tester.pumpWidget(_app(
          app,
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
              child: const SettingsBody(),
            ),
          ),
          locale));
      await settle(tester);
      await tester.drag(find.byType(SingleChildScrollView).first,
          const Offset(0, -1560));
      await settle(tester);
      await captureFrame(tester, 'merge-settings-$lang');
    });

    testWidgets('The lock, $lang', (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed(lang);
      AppLock.configure(
          enabled: true, delayMinutes: 0, pinHash: AppLock.hashPin('1234'));
      AppLock.lockNow();
      await tester.pumpWidget(_app(app, const LockScreen(), locale));
      await settle(tester);
      await captureFrame(tester, 'merge-lock-$lang',
          onStage: find.byType(PinPad));
    });
  }
}
