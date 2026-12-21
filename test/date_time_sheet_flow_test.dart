// The date and time sheet is a flow now: the date first, Next, then the time -
// an analog clock with the typed time above it, and Done at the foot. This
// drives the flow and writes a frame of each step.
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
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/ember_date_sheet.dart';

const Key _shotKey = Key('sheetShot');

/// The test runner draws every glyph as a box unless a font is loaded, so the
/// frames would show layout and no words. These are the app's own fonts.
Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter =
      FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
  await inter.load();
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

  Future<void> shoot(WidgetTester tester, String name) async {
    final boundary =
        tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/screenshots').createSync(recursive: true);
      File('build/screenshots/$name.png')
          .writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('the sheet asks for the date, then the time', (tester) async {
    await _loadFonts();
    final provider = AppProvider();
    await provider.load();
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    DateTime? picked;
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: provider,
      child: RepaintBoundary(
        key: _shotKey,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          theme: ThemeData(fontFamily: 'Inter', useMaterial3: true),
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
    await shoot(tester, 'date-sheet-date-step');

    // Picking a day keeps the date on screen; Next is the way on.
    await tester.tap(find.byKey(const Key('day-15')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dateTimeNext')), findsOneWidget);
    await tester.tap(find.byKey(const Key('dateTimeNext')));
    await tester.pumpAndSettle();

    // Step two is the hour: the dial, the typed time above it, Next at the
    // foot. Choosing an hour does not move the sheet on by itself.
    expect(find.byKey(const Key('dateTimeDial')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeHourSegmentField')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeNext')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeDone')), findsNothing);
    await shoot(tester, 'date-sheet-time-step');

    // Typing drives the dial, and the dial drives the typed value.
    // Typing goes into the active segment itself - there is no second copy of
    // the value on the sheet.
    expect(find.byKey(const Key('dateTimeHourSegmentField')), findsOneWidget);
    await tester.enterText(
        find.byKey(const Key('dateTimeHourSegmentField')), '11');
    await tester.pumpAndSettle();
    expect(find.text('11'), findsWidgets);
    // With the keyboard up the digits have to stay above it.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();
    final digits = tester.getRect(find.byKey(const Key('dateTimeHourSegment')));
    expect(digits.bottom, lessThan(2556 / 3.0 - 300),
        reason: 'the digits sit above the keyboard');
    await shoot(tester, 'cashew-keyboard');
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    // The dial is a two-tap picker now: tapping lifts it and shows the hours,
    // picking an hour hands over to the minutes in fives, picking a minute
    // settles it back.
    await shoot(tester, 'cashew-hour');
    // The active field is the hour; tapping the minute segment switches it.
    expect(find.byKey(const Key('dateTimeHourSegment')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeMinuteSegment')), findsOneWidget);
    // Nine o'clock: left of centre on the face.
    final dialRect = tester.getRect(find.byKey(const Key('dateTimeDial')));
    await tester.tapAt(Offset(dialRect.left + 40, dialRect.center.dy));
    await tester.pumpAndSettle();
    // Next carries him to the minutes; choosing the hour stayed put.
    await tester.tap(find.byKey(const Key('dateTimeNext')));
    await tester.pumpAndSettle();
    await shoot(tester, 'cashew-minute');
    await tester.tapAt(Offset(
        dialRect.center.dx + 70, dialRect.center.dy - 60));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dateTimeDone')), findsOneWidget);
    // What Done returns is what the segments show.
    final minuteShown = tester
        .widget<TextFormField>(find.byKey(const Key('dateTimeMinuteSegmentField')))
        .controller!
        .text;
    await tester.tap(find.byKey(const Key('dateTimeDone')));
    await tester.pumpAndSettle();
    expect(picked, isNotNull);
    expect(picked!.day, 15);
    // The sheet is 12-hour: 11 typed into the hour with PM showing is 23, and
    // the dial tap lands on 9 in the evening, which is 21.
    expect(picked!.hour, 21);
    expect(picked!.minute, int.parse(minuteShown));
  });
}
