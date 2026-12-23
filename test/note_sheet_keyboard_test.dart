// The note sheet with a keyboard up, in Arabic - the state he filmed. The
// sheet must hug its content, sit directly on the keyboard and never climb
// under the status bar, and it must not change height as the inset animates.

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
import 'package:expensy/theme/ember.dart';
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

  testWidgets('the note sheet sits on the keyboard and hugs its content (ar)',
      (tester) async {
    await loadTestFonts();
    Numerals.setLanguageCode('ar');
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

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
          locale: const Locale('ar'),
          theme: testTheme(),
          home: const AddTransactionScreen(initialType: 'expense'),
        ),
      ),
    ));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // The pad starts up and covers the lower rows: it goes away first, the
    // way a person would put it away.
    if (find.byKey(const Key('keyboardToggle')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('keyboardToggle')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    await tester.ensureVisible(find.byKey(const Key('noteRow')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('noteRow')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('emberTextField')), findsOneWidget);

    // viewInsets are physical pixels, like every other tester.view field.
    const keyboardPx = 900.0;
    const keyboard = keyboardPx / 3.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboardPx);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final screenH = tester.view.physicalSize.height / 3.0;
    final ok = tester.getRect(find.byType(EmberSaveButton).last);
    final field = tester.getRect(find.byKey(const Key('emberTextField')));
    // Above the keyboard, and not under the status bar.
    expect(ok.bottom, lessThanOrEqualTo(screenH - keyboard),
        reason: 'the OK button sits on the keyboard, not behind it');
    expect(field.top, greaterThan(24),
        reason: 'the sheet is not drawn under the status bar');
    await captureFrame(tester, 'note-sheet-ar-keyboard');

    // The inset moves as the keyboard animates: the card must keep its height
    // instead of stretching to the space and snapping back.
    final heightAtFull = field.height;
    tester.view.viewInsets = const FakeViewPadding(bottom: 700);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final heightAtHalf = tester
        .getRect(find.byKey(const Key('emberTextField')))
        .height;
    expect(heightAtHalf, closeTo(heightAtFull, 1.0),
        reason: 'the sheet hugs its content, it does not fill the screen');
    await captureFrame(tester, 'note-sheet-ar-keyboard-half');
  });
}
