// Draws the Position tab's month grid and the day sheet it opens, in both
// languages, and keeps the pixels in build/screenshots. The seed mirrors what
// his own phone showed on 22 Dec: three small purchases and two transfers,
// each transfer stored as two legs with a fee.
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
import 'package:expensy/screens/position_screen.dart';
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

/// Today is the 23rd in the frames this was written for, so the commitments
/// land on the days just ahead and the sheet day is yesterday.
DateTime get _today {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

Future<AppProvider> _seed(String lang) async {
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  app.settings.languageCode = lang;
  Numerals.setLanguageCode(lang);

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

  final today = _today;
  final monthEnd = DateTime(today.year, today.month + 1, 0).day;
  int ahead(int days) {
    final d = today.day + days;
    return d <= monthEnd ? d : monthEnd;
  }

  // One of each part of what is due, so every dot colour is on the grid.
  await app.addRecurring(RecurringPayment(
    id: 'rec_net',
    name: lang == 'ar' ? 'الإنترنت' : 'Internet',
    accountId: 'acc_cib',
    categoryId: 'sys_other',
    amount: 450,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(today.year, today.month, ahead(1)),
    nextDate: DateTime(today.year, today.month, ahead(1)),
  ));
  await app.addRecurring(RecurringPayment(
    id: 'rec_prime',
    name: 'Amazon Prime',
    accountId: 'acc_cib',
    categoryId: 'sys_other',
    amount: 29,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(today.year, today.month, ahead(1)),
    nextDate: DateTime(today.year, today.month, ahead(1)),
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
  await app.addLendedPerson(
      LendedPerson(id: 'p_omar', name: lang == 'ar' ? 'عمر' : 'Omar', colorValue: 0xFFE76F51));
  await app.addLended(LendedMoney(
    id: 'l_omar',
    personId: 'p_omar',
    amount: 1200,
    type: 'borrowed',
    accountId: 'acc_cib',
    date: today,
    dueDate: DateTime(today.year, today.month, ahead(5)),
  ));

  // Yesterday, the shape his 22 Dec sheet had: three purchases and two
  // transfers, each transfer stored as an out leg, an in leg and a fee.
  final day = DateTime(today.year, today.month, today.day - 1);
  await app.addTransaction(AppTransaction(
    id: 'tx_transport',
    type: 'expense',
    amount: 56,
    description: lang == 'ar' ? 'مواصلات العمل' : 'Work Transportation',
    accountId: 'acc_cib',
    categoryId: 'sys_other',
    date: day,
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_food',
    type: 'expense',
    amount: 20,
    description: lang == 'ar' ? 'طعام سريع' : 'Fast Food',
    accountId: 'acc_cib',
    categoryId: 'sys_other',
    date: day,
  ));
  await app.addTransaction(AppTransaction(
    id: 'tx_pharmacy',
    type: 'expense',
    amount: 20,
    description: lang == 'ar' ? 'صيدلية' : 'Pharmacy',
    accountId: 'acc_cib',
    categoryId: 'sys_other',
    date: day,
  ));
  await app.addTransfer(
    fromId: 'acc_cib',
    toId: 'acc_cash',
    fromAmount: 480,
    date: day,
    title: lang == 'ar' ? 'سحب نقدي' : 'Cash top-up',
    feeAmount: 0.5,
  );
  await app.addTransfer(
    fromId: 'acc_cib',
    toId: 'acc_cash',
    fromAmount: 482.50,
    date: day,
    title: lang == 'ar' ? 'مصروف البيت' : 'House money',
    feeAmount: 0.5,
  );
  return app;
}

Widget _app(AppProvider app, Widget child, Locale locale) =>
    RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: child,
        ),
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

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('Position month grid and day sheet, ${entry.key}',
        (tester) async {
      await _loadFonts();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final lang = entry.key;
      final app = await _seed(lang);
      await tester.pumpWidget(_app(app, const PositionScreen(), entry.value));
      await _settle(tester);

      // Bring the whole month grid into the frame, with the card above it.
      await tester.drag(find.byType(ListView).first, const Offset(0, -430));
      await _settle(tester);
      await _capture(tester, 'position-calendar-$lang');

      // A frame with a finger on a card: the press response is motion, so it
      // has to be caught while the finger is down and after the animation has
      // run - one pump only starts it. The gesture is cancelled rather than
      // lifted, because lifting would tap the day and open its sheet.
      final hold = await tester.startGesture(
          tester.getCenter(find.byKey(ValueKey('posDay-${_today.day}'))));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await _capture(tester, 'position-press-$lang');
      await hold.cancel();
      await _settle(tester);

      // Tap the day the seeded transactions sit on, so the frame is the sheet
      // he gets from the grid.
      final sheetDay = _today.day - 1;
      await tester.tap(find.byKey(ValueKey('posDay-$sheetDay')));
      await _settle(tester);
      await _capture(tester, 'position-day-$lang');
    });
  }
}
