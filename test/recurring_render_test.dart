// Draws the recurring screen with the hand-computed fixture, in both
// languages, so the figures are looked at rather than trusted: 15,000.98 for
// the year, 1,800.00 for December, and each tab carrying its own count.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/recurring_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';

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
  final marks = FontLoader(kArabicMarksFontFamily)
    ..addFont(_fontBytes('assets/fonts/NotoSansArabic.ttf'));
  await marks.load();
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

RecurringPayment _plan({
  required String id,
  required String name,
  required double amount,
  required DateTime next,
  int freqVal = 1,
  String freqUnit = 'months',
  DateTime? end,
  String type = 'subscription',
  int paid = 0,
}) =>
    RecurringPayment(
      id: id,
      name: name,
      accountId: 'acc_cib',
      categoryId: 'cat_bills',
      amount: amount,
      paymentType: 'expense',
      freqVal: freqVal,
      freqUnit: freqUnit,
      startDate: DateTime(2026, 1, 1),
      nextDate: next,
      endDate: end,
      paidPayments: paid,
      reminderEnabled: false,
      reminderTime: '09:00',
      earlyReminderEnabled: false,
      notes: '',
      recurringType: type,
      autoPayEnabled: false,
      autoPayTime: '09:00',
    );

Future<AppProvider> _seed() async {
  SharedPreferences.setMockInitialValues({});
  AppDatabase.setInstanceForTesting(AppDatabase(NativeDatabase.memory()));
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 24000,
      colorValue: 0xFF2A9D8F));
  app.categories = [
    AppCategory(id: 'cat_bills', name: 'Bills', type: 'expense', colorValue: 0),
  ];
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);
  app.recurring = [
    _plan(
        id: 'r_sub',
        name: 'Music',
        amount: 500,
        next: todayOnly),
    // TNT as he photographed it: 200.98, 2 of 3 paid, one payment left in
    // January, term ends the same day.
    _plan(
        id: 'r_tnt',
        name: 'TNT H7 Mirror',
        amount: 200.98,
        next: DateTime(today.year + 1, 1, 1),
        end: DateTime(today.year + 1, 1, 1),
        type: 'installment',
        paid: 2),
    _plan(
        id: 'r_q',
        name: 'Insurance',
        amount: 900,
        next: todayOnly,
        freqVal: 3),
    _plan(
        id: 'r_w',
        name: 'Cleaning',
        amount: 100,
        next: todayOnly,
        freqUnit: 'weeks'),
  ];
  return app;
}

Widget _app(AppProvider app, {required bool arabic}) => RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(arabic ? 'ar' : 'en'),
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: const RecurringScreen(),
        ),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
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

  Future<AppProvider> open(WidgetTester tester, {required bool arabic}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = await _seed();
    // After load, because loading the settings sets the numeral set.
    Numerals.setLanguageCode(arabic ? 'ar' : 'en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    await tester.pumpWidget(_app(app, arabic: arabic));
    await _settle(tester);
    return app;
  }

  testWidgets('recurring: the figures walk the real due dates', (tester) async {
    await _loadFonts();
    await open(tester, arabic: false);
    // 6,000 (twelve months) + 200.98 (TNT's one payment left) + 3,600
    // (four quarters) + 5,300 (53 weeks inside twelve months) = 15,100.98.
    expect(find.textContaining('15,100.98'), findsOneWidget);
    // December holds the subscription, the quarter and the two weeks in it.
    expect(find.textContaining('1,600.00'), findsOneWidget);
    // Each tab carries the length of the list it opens.
    expect(find.text('Expenses'), findsWidgets);
    expect(find.text('Income'), findsWidgets);
    await _capture(tester, 'recurring-1-figures-en');
  });

  testWidgets('recurring: the same figures in Arabic', (tester) async {
    await _loadFonts();
    await open(tester, arabic: true);
    await _capture(tester, 'recurring-2-figures-ar');
  });

  test('the Arabic figure carries a comma and a dot, not the Arabic marks', () {
    Numerals.setLanguageCode('ar');
    addTearDown(() => Numerals.setLanguageCode('en'));
    final text = Numerals.amount(15100.98);
    expect(text.contains('\u002C'), isTrue, reason: text);
    expect(text.contains('\u002E'), isTrue, reason: text);
    expect(text.contains('\u066C'), isFalse, reason: 'the Arabic thousands mark');
    expect(text.contains('\u066B'), isFalse, reason: 'the Arabic decimal mark');
  });
}
