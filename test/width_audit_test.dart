// The width audit: every screen the revamp touched, drawn at 360 and 400.
// A RenderFlex overflow fails the test; the screenshots are for the amounts
// and labels that truncate without overflowing.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/screens/accounts_screen.dart';
import 'package:expensy/screens/analysis_screen.dart';
import 'package:expensy/screens/budget_screen.dart';
import 'package:expensy/screens/card_instalments_screen.dart';
import 'package:expensy/screens/financial_calendar_screen.dart';
import 'package:expensy/screens/gam3ya_screen.dart';
import 'package:expensy/screens/goals_screen.dart';
import 'package:expensy/screens/outlook_screen.dart';
import 'package:expensy/screens/recurring_screen.dart';
import 'package:expensy/screens/settings_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/app_version.dart';

// The settings rows live on the More screen now. This wraps them in a scroll so
// a test can still render them on their own, without a second screen class.
Widget _settingsPage() => Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
        child: const SettingsBody(),
      ),
    );


const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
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

Future<AppProvider> _seed() async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF43A047));
  await app.addAccount(Account(
    id: 'acc_card',
    name: 'CIB Credit',
    type: 'credit',
    balance: -7420.5,
    currency: 'EGP',
    colorValue: 0xFF8E24AA,
    creditLimit: 60000,
    statementDay: 25,
    dueDay: 10,
  ));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final catId = app.categories.isNotEmpty
      ? app.categories
          .firstWhere((c) => c.type != 'income',
              orElse: () => app.categories.first)
          .id
      : 'sys_other';
  await app.addTransaction(AppTransaction(
    id: 'tx_1',
    type: 'expense',
    amount: 1840,
    description: 'Groceries',
    accountId: 'acc_cib',
    categoryId: catId,
    date: today.subtract(const Duration(days: 2)),
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_2',
    type: 'income',
    amount: 21000,
    description: 'Salary',
    accountId: 'acc_cib',
    categoryId: catId,
    date: today.subtract(const Duration(days: 6)),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_net',
    name: 'Internet',
    accountId: 'acc_cib',
    categoryId: catId,
    amount: 450,
    freqVal: 1,
    freqUnit: 'months',
    startDate: today.subtract(const Duration(days: 200)),
    nextDate: today,
    paidPayments: 6,
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_phone',
    name: 'Phone',
    accountId: 'acc_cib',
    categoryId: catId,
    amount: 1200,
    freqVal: 1,
    freqUnit: 'months',
    startDate: today.subtract(const Duration(days: 120)),
    nextDate: today.add(const Duration(days: 9)),
    endDate: today.add(const Duration(days: 400)),
    paidPayments: 4,
    recurringType: 'installment',
  ));
  await app.addBudget(Budget(
    id: 'b_food',
    categoryId: catId,
    amount: 4000,
    period: 'monthly',
    createdAt: today.subtract(const Duration(days: 60)),
  ));
  await app.addSavingsGoal(SavingsGoal(
    id: 'g_trip',
    name: 'Alexandria trip',
    targetAmount: 8000,
    currentAmount: 3200,
    currency: 'EGP',
    colorValue: 0xFF2E7D32,
    createdAt: today.subtract(const Duration(days: 90)),
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.userName = 'Mohamed Ashraf';
  return app;
}

Widget _app(AppProvider app, Widget child) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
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

  testWidgets('every touched screen at 360 and 400', (tester) async {
    final spec = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'))
        .split(':')
        .last
        .trim();
    PackageInfo.setMockInitialValues(
      appName: 'Qirsh',
      packageName: 'com.egyqirsh',
      version: kAppVersion,
      buildNumber: spec.split('+').last,
      buildSignature: '',
    );
    await _loadFonts();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 3.0;

    final app = await _seed();
    final screens = <String, Widget>{
      'home': const HomeScreen(),
      'accounts': const AccountsScreen(),
      'analysis': const AnalysisScreen(),
      'gam3ya': const Gam3yaScreen(),
      'instalments': const CardInstalmentsScreen(),
      'outlook': const OutlookScreen(),
      'calendar': const FinancialCalendarScreen(),
      'settings': _settingsPage(),
      'recurring': const RecurringScreen(),
      'budgets': const BudgetScreen(),
      'goals': const GoalsScreen(),
    };
    for (final width in const [1080, 1200]) {
      final label = width == 1080 ? '360' : '400';
      tester.view.physicalSize = Size(width.toDouble(), width * 2.2);
      for (final entry in screens.entries) {
        await tester.pumpWidget(_app(app, entry.value));
        await _settle(tester);
        await _capture(tester, 'w$label-${entry.key}');
      }
    }
  });
}
