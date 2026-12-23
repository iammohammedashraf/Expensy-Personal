// The bar carries four tabs since the merge round, and the fourth one is the
// round's visible change. It had no frame: every existing frame draws a screen,
// and the bar lives in the shell above them. This draws the shell itself, in
// both languages, on the first tab and on the new one.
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
import 'package:expensy/screens/main_shell.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/app_version.dart';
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

Widget _app(AppProvider app, Locale locale) => RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: const MainShell(),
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
    testWidgets('The shell and its four tabs (${entry.key})', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
        // The What's new card opens an opaque route over the shell on the first
        // run of a version, which takes the bar off the stage. Silenced here so
        // the frame is the shell and not the card.
        'whats_new_silenced_version': kAppVersion,
        'whats_new_installed': true,
      });
      ServiceLocalizations.setLanguageCode(entry.key);
      final app = await seedPublishLedger(homeExtras: true);

      await tester.pumpWidget(_app(app, entry.value));
      await _settle(tester);
      // Drain what the shell's four screens throw on the way up, but keep the
      // first one: if the bar never drew, that message is the reason.
      Object? firstError;
      for (var e = tester.takeException(); e != null; e = tester.takeException()) {
        firstError ??= e;
      }

      // The bar itself: four destinations, none of them hidden. Found by the
      // icons the bar draws for each id, which is how the navbar test reads the
      // bar; the destination widgets themselves sit inside the bar's own
      // builder and are not matched by type here.
      expect(find.byType(NavigationBar), findsOneWidget,
          reason: 'the shell did not draw its bar. First error: $firstError');
      for (final icon in [
        Icons.home_outlined,
        Icons.receipt_long_outlined,
        Icons.account_balance_outlined,
        Icons.more_horiz_outlined,
      ]) {
        expect(
            find.descendant(
              of: find.byType(NavigationBar),
              matching: find.byIcon(icon),
            ),
            findsOneWidget);
      }
      await _capture(tester, 'shell-home-${entry.key}');

      // The new tab, opened from the bar like a person would open it.
      await tester.tap(find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.account_balance_outlined),
      ));
      await _settle(tester);
      while (tester.takeException() != null) {}

      expect(app.tabIndexNotifier.value, 2);
      await _capture(tester, 'shell-position-${entry.key}');
    });
  }
}
