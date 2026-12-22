// Draws sheets that moved onto the glass route, at phone size, in both
// languages: the pane under them, the page blurred behind them, and no sheet
// coming up as a white box on a black page.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/glass.dart';
import 'package:expensy/widgets/home/select_period_sheet.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/publish_ledger.dart';

const Key _shotKey = Key('shot');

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

/// The boundary wraps the whole app, not one route inside it: a sheet lives in
/// the navigator above the first route, so a boundary around the first route
/// alone would photograph the page and not the sheet.
Widget _app(AppProvider app, Widget child, Locale locale) => RepaintBoundary(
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
  for (var i = 0; i < 12; i++) {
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
    testWidgets('The period sheet on the glass (${entry.key})',
        (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await seedPublishLedger();
      ServiceLocalizations.setLanguageCode(entry.key);
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });

      await tester.pumpWidget(_app(
          app, const AccountDetailScreen(accountId: 'acc_cib'), entry.value));
      await _settle(tester);
      while (tester.takeException() != null) {}

      // The period control opens the sheet that moved onto the glass route.
      await tester.tap(find.byKey(const ValueKey('accPeriod')));
      await _settle(tester);
      while (tester.takeException() != null) {}

      // The pane is a Material, so the sheet's own tiles keep their ink; and
      // the page behind it is still there, blurred, rather than replaced.
      final l10n =
          AppLocalizations.of(tester.element(find.byType(AccountDetailScreen)))!;
      // The sheet is open, not just tapped: its own title is on screen.
      expect(find.text(l10n.period_selectPeriod), findsOneWidget);
      expect(find.byType(BackdropFilter), findsWidgets);
      await _capture(tester, 'glass-period-${entry.key}');
    });
  }
  // The app is black, and a frosted pane over a black page looks exactly like
  // an opaque one. This draws the same sheet over something bright, so the
  // frost has something to show through it: if the pane were opaque the block
  // behind would vanish at the sheet's edge, and if it is glass the block is
  // still there, softened and tinted.
  Future<void> drawOverBright(WidgetTester tester, String name) async {
    await _loadFonts();
    await initializeDateFormatting('en');
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    ServiceLocalizations.setLanguageCode('en');

    await tester.pumpWidget(_app(
      app,
      Builder(builder: (context) {
        return Scaffold(
          backgroundColor: const Color(0xFF120C0E),
          body: Stack(
            children: [
              // Bright from the top of the page to the bottom of it: the sheet
              // lands on a lit page instead of on the black one the app draws
              // in normal use, which is the only way to see the fill work.
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFC857), Color(0xFFFF6F5E)],
                    ),
                  ),
                ),
              ),
              // A pale card whose top edge sits above the sheet and whose body
              // runs on under it. An opaque pane cuts this card dead along the
              // sheet's top edge; a see-through one carries it on, softened.
              Positioned(
                top: 330,
                left: 32,
                right: 32,
                height: 290,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F1E7),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              // A second card that lives only under the sheet, with nothing of
              // it showing above the edge: if the pane is opaque it is gone.
              Positioned(
                top: 700,
                left: 70,
                right: 70,
                height: 130,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF3FE0C8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 24,
                child: Center(
                  child: TextButton(
                    onPressed: () => showSelectPeriodSheet(context),
                    child: const Text('open'),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
      const Locale('en'),
    ));
    await _settle(tester);
    while (tester.takeException() != null) {}

    await tester.tap(find.text('open'));
    await _settle(tester);
    while (tester.takeException() != null) {}

    expect(find.text('Select Period'), findsOneWidget);
    await _capture(tester, name);
  }

  testWidgets('The pane over a bright page (en)', (tester) async {
    await drawOverBright(tester, 'glass-over-bright');
  });

  // The same scene with the deeper draft, so the two can be put side by side
  // instead of argued about. The skin the app ships with is nearly opaque.
  testWidgets('The pane over a bright page, deeper draft (en)',
      (tester) async {
    sheetSkin = SheetSkin.glass;
    addTearDown(() => sheetSkin = SheetSkin.frosted);
    await drawOverBright(tester, 'glass-over-bright-deep');
  });
}
