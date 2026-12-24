// The date and time sheet is a flow now: the date first, Next, then the time -
// an analog clock with the typed time above it, and Done at the foot. This
// drives the flow and writes a frame of each step.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/ember_date_sheet.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

/// The test runner draws every glyph as a box unless a font is loaded, so the
/// frames would show layout and no words. These are the app's own fonts.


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

  testWidgets('the sheet asks for the date, then the time', (tester) async {
    await loadTestFonts();
    final provider = AppProvider();
    await provider.load();
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    DateTime? picked;
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: provider,
      child: RepaintBoundary(
        key: shotKey,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          theme: testTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    picked = await showEmberDateTimeSheet(
                      context,
                      initial: DateTime(2026, 12, 21, 21, 30),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Step one is the date, and nothing competing with it.
    expect(find.byKey(const Key('dateTimeCalendar')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeDial')), findsNothing);
    expect(find.byKey(const Key('dateTimeTypeField')), findsNothing);
    await captureFrame(tester, 'date-sheet-date-step', pixelRatio: 2.0);

    // Picking a day keeps the date on screen; Next is the way on.
    await tester.tap(find.byKey(const Key('day-15')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dateTimeNext')), findsOneWidget);
    await tester.tap(find.byKey(const Key('dateTimeNext')));
    await tester.pumpAndSettle();

    // Step two is the time, and it is the framework's own picker: the sheet
    // no longer draws a dial of its own.
    expect(find.byKey(const Key('dateTimeTimeField')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeDial')), findsNothing);
    await captureFrame(tester, 'date-sheet-time-step', pixelRatio: 2.0);
    await tester.tap(find.byKey(const Key('dateTimeTimeField')));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    // Its own toggle switches the dial for two typed fields.
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
    await captureFrame(tester, 'date-sheet-time-typed', pixelRatio: 2.0);
    // OK hands the time back; the sheet finishes and returns the day it showed.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final done = find.byKey(const Key('dateTimeDone'));
    expect(done, findsOneWidget);
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(picked, isNotNull);
    expect(picked!.day, 15);
    expect(picked!.hour, 21,
        reason: 'the time it opened with is the time it comes back with');
    expect(picked!.minute, 30);
  });

}
