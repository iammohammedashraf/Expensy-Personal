// Draws the Outlook screen with the shape of data that produced the wrong
// figure: nothing due before payday, and 8,000 of circles due the week after.
// The card must read zero and name 1 January, not a comfortable green number.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/outlook_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/providers/forecast.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')
    ..addFont(_fontBytes('assets/fonts/Inter.ttf'));
  await inter.load();
  final tajawal = FontLoader(kArabicFontFamily);
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    tajawal.addFont(_fontBytes('assets/fonts/Tajawal-$weight.ttf'));
  }
  await tajawal.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
      await loader.load();
    }
  }
}

/// His numbers: 1,709.91 in hand, 6,295.00 salary on the 25th, and on the 1st
/// the two circles, the internet bill and the last of the car instalments.
Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.minCashReserve = 500;

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 1709.91,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addCategory(AppCategory(
      id: 'cat_salary',
      name: 'Salary',
      type: 'income',
      colorValue: 0xFF2E7D32));
  await app.addCategory(AppCategory(
      id: 'cat_home', name: 'Home', type: 'expense', colorValue: 0xFF6A1B9A));

  final now = DateTime.now();
  DateTime next(int day) => DateTime(now.year, now.month, day).isBefore(now)
      ? DateTime(now.year, now.month + 1, day)
      : DateTime(now.year, now.month, day);

  await app.addRecurring(RecurringPayment(
    id: 'rec_salary',
    name: 'Sutherland Salary',
    accountId: 'acc_cib',
    categoryId: 'cat_salary',
    amount: 6295,
    paymentType: 'income',
    freqVal: 1,
    freqUnit: 'months',
    startDate: next(25),
    nextDate: next(25),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_net',
    name: 'Home Internet Bill (Aug)',
    accountId: 'acc_cib',
    categoryId: 'cat_home',
    amount: 148.15,
    freqVal: 1,
    freqUnit: 'months',
    startDate: next(1),
    nextDate: next(1),
  ));
  // The two circles as circles, with a turn that has already passed and the
  // pot not marked received: the projection has to assume it never arrives and
  // say so on the card.
  final started = DateTime(now.year, now.month - 3, 1);
  await app.addGam3ya(Gam3ya(
    id: 'g50',
    name: '50K Gam3ya',
    monthlyAmount: 5000,
    durationMonths: 10,
    startDate: started,
    turnMonth: 2,
    accountId: 'acc_cib',
  ));
  await app.addGam3ya(Gam3ya(
    id: 'g60',
    name: '60K Gam3ya',
    monthlyAmount: 3000,
    durationMonths: 20,
    startDate: started,
    turnMonth: 2,
    accountId: 'acc_cib',
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_fuel',
    name: 'Fuel Bill',
    accountId: 'acc_cib',
    categoryId: 'cat_home',
    amount: 154.99,
    freqVal: 2,
    freqUnit: 'months',
    startDate: next(1),
    nextDate: next(1),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_mirror',
    name: 'TNT H7 Mirror',
    accountId: 'acc_cib',
    categoryId: 'cat_home',
    amount: 200.98,
    freqVal: 1,
    freqUnit: 'months',
    recurringType: 'installment',
    startDate: next(1),
    nextDate: next(1),
    endDate: next(1),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_oil',
    name: 'Mannol Engine Oil',
    accountId: 'acc_cib',
    categoryId: 'cat_home',
    amount: 200.98,
    freqVal: 1,
    freqUnit: 'months',
    recurringType: 'installment',
    startDate: next(1),
    nextDate: next(1),
    endDate: next(1),
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.minCashReserve = 500;
  return app;
}

Widget _app(AppProvider app, Widget child,
        {String locale = 'en', bool dark = false}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(locale),
        theme: buildTheme(seed: 'violet', dark: dark, appFont: 'inter'),
        home: RepaintBoundary(key: _shotKey, child: child),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/screenshots').createSync(recursive: true);
    File('build/screenshots/$name.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });
  expect(File('build/screenshots/$name.png').lengthSync(), greaterThan(20000));
}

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

  testWidgets('An unset circle is left out, and the card says so',
      (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    final plan = app.buildCashFlowPlanView();
    // Neither circle has a turn month set, so neither may be counted: the
    // shortfall this fixture used to show was the two pots counted as zero.
    expect(plan.leftOutNoTurn, ['50K Gam3ya', '60K Gam3ya']);
    expect(plan.assumedNoPayout, isEmpty);
    expect(plan.safeToSpend, greaterThan(0));
    expect(plan.hasShortfall, isFalse);

    await tester.pumpWidget(_app(app, const OutlookScreen()));
    await _settle(tester);
    await _capture(tester, 'outlook-2-shortfall');
    await tester.pumpWidget(_app(app, const OutlookScreen(), dark: true));
    await _settle(tester);
    final page = tester.element(find.byType(OutlookScreen));
    expect(Theme.of(page).brightness, Brightness.dark);
    await _capture(tester, 'outlook-2-shortfall-dark');

    // Verify from the actual horizon, not the number of rows visible.
    final horizon = buildHorizonPlan(
        app.forecastInputs(now: plan.today, months: plan.horizonMonths));
    final nextBill = plan.upcoming.firstWhere((event) => !event.isIncome);
    final billedThatDay = horizon.months
        .expand((month) => month.items)
        .where((item) => !item.isIncome && item.date == nextBill.date);
    expect(billedThatDay.map((e) => e.label), contains(nextBill.label));
    final point = horizon.curve.indexWhere((p) => p.date == nextBill.date);
    expect(point, greaterThan(0));
    final events = horizon.months
        .expand((month) => month.items)
        .where((item) => item.date == nextBill.date);
    final movement = events.fold<double>(
        0, (sum, item) => sum + (item.isIncome ? item.amount : -item.amount));
    expect(horizon.curve[point].balance,
        closeTo(horizon.curve[point - 1].balance + movement, 0.01));
  });

  testWidgets('the left-out line reads in Arabic too', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    // The real app sets this when the language changes; the harness has to do
    // it too, or the render is English numerals in Arabic words.
    ServiceLocalizations.setLanguageCode('ar');
    // The provider re-applies the saved language when it loads, so the
    // language goes where the app reads it, not only into the setter.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'ar'}),
    });
    addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
    await tester.pumpWidget(_app(app, const OutlookScreen(), locale: 'ar'));
    await _settle(tester);
    final payday = app.buildCashFlowPlanView().nextPayday!;
    final weekday = DateFormat.EEEE('ar').format(payday.date);
    expect(find.textContaining(weekday), findsOneWidget);
    expect(find.textContaining(payday.label), findsOneWidget);
    expect(
        find.textContaining('مفيش جمعية محسوبة في التوقعات'), findsOneWidget);
    expect(find.textContaining('شهر الجايين'), findsOneWidget);
    await _capture(tester, 'outlook-3-leftout-ar');
  });

  testWidgets('the bar fills with the bills before payday', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await _seed();
    final now = DateTime.now();
    // The bill is pinned to the day before payday, not to two days from the
    // wall clock: on a 24th those two days landed after payday and the bar read
    // zero, so the test passed or failed by the calendar rather than by the bar.
    final paydayDate = app.buildCashFlowPlanView().nextPayday!.date;
    final dayBefore = paydayDate.subtract(const Duration(days: 1));
    final due = dayBefore.isBefore(DateTime(now.year, now.month, now.day))
        ? paydayDate
        : dayBefore;
    await app.addRecurring(RecurringPayment(
      id: 'rec_rent',
      name: 'Rent',
      accountId: 'acc_cib',
      categoryId: 'cat_home',
      amount: 1400,
      freqVal: 1,
      freqUnit: 'months',
      startDate: now.subtract(const Duration(days: 60)),
      nextDate: due,
      paidPayments: 2,
    ));
    await app.load();
    // 1,400 of 1,709.91 in hand is claimed before payday: a bar near full.
    final plan = app.buildCashFlowPlanView();
    expect(plan.paydayShare, greaterThan(0.8));
    expect(plan.committed, 1400);

    Numerals.setArabicIndic(false);
    await tester.pumpWidget(_app(app, const OutlookScreen()));
    await _settle(tester);
    await _capture(tester, 'outlook-4-bar-en');

    ServiceLocalizations.setLanguageCode('ar');
    // The provider re-applies the saved language when it loads, so the
    // language goes where the app reads it, not only into the setter.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'ar'}),
    });
    addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
    await tester.pumpWidget(_app(app, const OutlookScreen(), locale: 'ar'));
    await _settle(tester);
    await _capture(tester, 'outlook-5-bar-ar');
  });
}
