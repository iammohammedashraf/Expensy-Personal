// The date and time sheet has to answer the finger in both directions: drag up
// and the dial arrives with a transition; drag down and it leaves; the date
// stays editable while the dial is up. This test drives those three states and
// writes a frame of each to build/screenshots so the motion can be looked at
// rather than taken on trust.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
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

  testWidgets('the sheet opens, grows, and comes back down', (tester) async {
    await _loadFonts();
    final provider = AppProvider();
    await provider.load();
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: provider,
      // The shot boundary wraps the app, not the page: the sheet is an
      // overlay above the page, so a boundary inside the home would photograph
      // an empty screen.
      child: RepaintBoundary(
        key: _shotKey,
        child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        // The app draws with a downloaded family the test runner cannot fetch,
        // which renders every glyph as a box. Inter ships in the app, so the
        // frames show words.
        theme: ThemeData(fontFamily: 'Inter', useMaterial3: true),
        home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showEmberDateTimeSheet(
                    context,
                    initial: DateTime(2026, 12, 21, 21, 30),
                  ),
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

    // At rest: the digital row, no dial.
    expect(find.byKey(const Key('dateTimeDial')), findsNothing,
        reason: 'the sheet opens at rest, with the digital time');
    expect(find.byKey(const Key('dateTimeHourField')), findsOneWidget);
    await shoot(tester, 'date-sheet-collapsed');

    // Drag up: the card follows the finger, then animates the rest of the way.
    final header = find.byKey(const Key('dateTimeHeader'));
    final start = tester.getCenter(header);
    final gesture = await tester.startGesture(start);
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -120));
    await tester.pump();
    final midRect = tester.getRect(find.byKey(const Key('dateTimeHeader')));
    expect(midRect.top, lessThan(start.dy - 60),
        reason: 'the card follows the finger instead of snapping');
    await shoot(tester, 'date-sheet-mid-drag');

    await gesture.moveBy(const Offset(0, -160));
    await gesture.up();
    await tester.pumpAndSettle();

    // Expanded: the date on top, the dial under it, and no digital fields -
    // the two clocks are never on screen together.
    expect(find.byKey(const Key('dateTimeDial')), findsOneWidget,
        reason: 'dragging up brings the dial');
    expect(find.byKey(const Key('dateTimeCompactDate')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeHourField')), findsNothing,
        reason: 'the analog and the digital clock do not coexist');
    final dateRect = tester.getRect(find.byKey(const Key('dateTimeCompactDate')));
    final dialRect = tester.getRect(find.byKey(const Key('dateTimeDial')));
    expect(dateRect.bottom, lessThanOrEqualTo(dialRect.top),
        reason: 'the date sits above the dial');
    await shoot(tester, 'date-sheet-expanded');

    // The date stays editable while expanded.
    await tester.tap(find.byKey(const Key('dateTimeCompactDate')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dateTimeCalendar')), findsOneWidget);
    await tester.tap(find.byKey(const Key('day-15')));
    await tester.pumpAndSettle();

    // Opening the digital clock removes the dial rather than stacking it.
    await tester.tap(find.byKey(const Key('dateTimeToggleClock')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dateTimeHourField')), findsOneWidget);
    expect(find.byKey(const Key('dateTimeDial')), findsNothing,
        reason: 'the dial leaves when the digital clock opens');
    await shoot(tester, 'date-sheet-digital');

    // And the drag works the other way: down collapses back to the digital row.
    // A real finger moves in small steps; one huge jump is eaten by the drag
    // slop and never reaches the handler.
    final gesture2 = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('dateTimeHeader'))));
    for (var i = 0; i < 8; i++) {
      await gesture2.moveBy(const Offset(0, 25));
      await tester.pump();
    }
    await gesture2.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dateTimeDial')), findsNothing,
        reason: 'dragging down puts the dial away again');
    expect(find.byKey(const Key('dateTimeHourField')), findsOneWidget);
  });
}
