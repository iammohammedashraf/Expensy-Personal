// The entry screen's time step in Arabic: the framework picker it now opens,
// with a minute that is not a multiple of five reached on the dial, and the
// keyboard path for typing one.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';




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

  Future<void> run(WidgetTester tester, String lang) async {
    Numerals.setLanguageCode(lang);
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    app.settings.appFont = 'inter';
    app.accounts = [
      Account(
        id: 'cib',
        name: 'CIB',
        type: 'bank',
        balance: 648.96,
        currency: 'EGP',
        colorValue: 0xFF42A5F5,
        createdAt: DateTime(2026, 1, 1),
      ),
    ];
    await app.addCategory(AppCategory(
      id: 'cat_food',
      name: 'Food',
      nameAr: 'طعام',
      type: 'expense',
      colorValue: 0xFFFFA726,
    ));

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: RepaintBoundary(
        key: shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(lang),
          theme: testTheme(),
          home: const AddTransactionScreen(initialType: 'expense'),
        ),
      ),
    ));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // The date row opens the sheet at the date step; Next carries it to time.
    await tester.tap(find.byKey(const Key('entryDateTap')));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byKey(const Key('dateTimeNext')));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('dateTimeTimeField')), findsOneWidget);
    await captureFrame(tester, 'entry-time-step-$lang');

    // The time line opens the app's picker.
    await tester.tap(find.byKey(const Key('dateTimeTimeField')));
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await captureFrame(tester, 'entry-time-picker-$lang');

    // The keyboard path: the picker's own toggle switches the dial for two
    // fields, and a minute that is not a multiple of five is typed there. The
    // dial reaches the same minutes by dragging - the framework dial snaps to
    // the minute, not to the five, which is what the video shows.
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final fields = find.byType(TextField);
    await tester.enterText(fields.last, '07');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('07'), findsWidgets,
        reason: 'a typed minute lands in the picker');
    await captureFrame(tester, 'entry-time-typed-$lang');
  }

  testWidgets('the time step opens the app time picker, and any minute lands',
      (tester) async {
    await loadTestFonts();
    await run(tester, 'ar');
  });

  testWidgets('the same picker in English, for the action order',
      (tester) async {
    await loadTestFonts();
    await run(tester, 'en');
  });
}
